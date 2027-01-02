// Runs the Android install tests on a running emulator (spec 011). It refuses
// to run on a physical phone.
//
//   dart run tool/android_install_test.dart emulator-5554
//
// Needs ANDROID_HOME, flutter on the PATH, and the sample apps in
// tool/install_trial/out, which tool/install_trial/run.dart builds.

import 'dart:convert';
import 'dart:io';

const app = 'io.github.rmayobre.apporium';
const sample = '$app.sample';
const names = ['sample-34-1.apk', 'sample-34-2.apk', 'other-key.apk'];

late final String serial;
late final String sdk;

Future<void> main(List<String> args) async {
  serial = args.isEmpty ? 'emulator-5554' : args.first;
  sdk = Platform.environment['ANDROID_HOME'] ?? '';
  if (sdk.isEmpty) fail('Set ANDROID_HOME to the Android SDK.');
  if (!serial.startsWith('emulator-') ||
      !(await shell('getprop ro.kernel.qemu; getprop ro.boot.qemu'))
          .contains('1')) {
    fail('$serial is not an emulator.');
  }

  final root = File.fromUri(Platform.script).parent.parent.path;
  final samples = '$root/tool/install_trial/out';
  if (!names.every((n) => File('$samples/$n').existsSync())) {
    fail('Build the sample apps with tool/install_trial/run.dart first.');
  }

  // The emulator reaches this machine at 10.0.2.2.
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final name = request.uri.pathSegments.lastOrNull;
    if (names.contains(name)) {
      await request.response.addStream(File('$samples/$name').openRead());
    } else {
      request.response.statusCode = 404;
    }
    await request.response.close();
  });

  final files = [
    for (final name in names)
      '$name=${await sha256('$samples/$name')}:'
          '${File('$samples/$name').lengthSync()}',
  ].join(',');

  await adb(['uninstall', sample], allowFailure: true);
  await adb(['uninstall', app], allowFailure: true);
  await shell('svc power stayon true');
  await shell('input keyevent KEYCODE_WAKEUP');
  await shell('wm dismiss-keyguard');
  // A slow emulator shows "isn't responding" dialogs over the app under test.
  await shell('settings put global hide_error_dialogs 1');
  for (final scale in ['window', 'transition']) {
    await shell('settings put global ${scale}_animation_scale 0');
  }

  var running = true;
  var updating = false;
  var updateTaps = 0;
  final test = await Process.start('flutter', [
    'test',
    'integration_test/install_test.dart',
    '-d',
    serial,
    '--dart-define=SAMPLES=http://10.0.2.2:${server.port}',
    '--dart-define=FILES=$files',
    '--dart-define=CERTIFICATE=${await certificate('$samples/${names.first}')}',
  ], workingDirectory: '$root/client');
  void read(Stream<List<int>> output) {
    output.transform(utf8.decoder).transform(const LineSplitter()).listen((l) {
      stdout.writeln(l);
      if (l.contains('APPORIUM update starts')) updating = true;
      if (l.contains('APPORIUM update ended')) updating = false;
    });
  }

  read(test.stdout);
  read(test.stderr);

  // Allows installs, and approves the dialogs Android shows.
  final helper = () async {
    var allowed = false;
    while (running) {
      if (!allowed &&
          (await shell(
            'pm list packages $app',
            allowFailure: true,
          )).split('\n').contains('package:$app')) {
        await shell('appops set $app REQUEST_INSTALL_PACKAGES allow');
        allowed = true;
      }
      if (allowed && await tapConfirm() && updating) updateTaps++;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }();

  final code = await test.exitCode;
  running = false;
  await helper;
  await server.close(force: true);
  final api = await shell('getprop ro.build.version.sdk');
  stdout.writeln(
    'API $api: ${code == 0 ? 'passed' : 'FAILED'}. The update took '
    '${updateTaps == 0 ? 'no tap' : 'a tap'}.',
  );
  // From Android 12, an update of an app Apporium installed needs no tap.
  exit(code != 0 || (int.parse(api) >= 31 && updateTaps > 0) ? 1 : 0);
}

/// Taps the button that approves Android's install dialog, if it is showing.
Future<bool> tapConfirm() async {
  await shell('uiautomator dump /sdcard/window.xml', allowFailure: true);
  final xml = await shell('cat /sdcard/window.xml', allowFailure: true);
  await shell('rm -f /sdcard/window.xml', allowFailure: true);
  for (final node in RegExp('<node [^>]*>').allMatches(xml)) {
    final text = RegExp(' text="([^"]*)"').firstMatch(node[0]!)?[1];
    // A slow emulator's "isn't responding" dialog hides the install dialog.
    final label = text?.toLowerCase();
    if (!['install', 'update', 'wait'].contains(label)) continue;
    final bounds = RegExp(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"')
        .firstMatch(node[0]!)!;
    final n = [for (var i = 1; i <= 4; i++) int.parse(bounds[i]!)];
    await shell('input tap ${(n[0] + n[2]) ~/ 2} ${(n[1] + n[3]) ~/ 2}');
    if (label != 'wait') return true;
  }
  return false;
}

Future<String> sha256(String path) async =>
    (await run('sha256sum', [path])).split(' ').first;

Future<String> certificate(String path) async {
  final tools = Directory('$sdk/build-tools').listSync().map((e) => e.path);
  final apksigner = '${(tools.toList()..sort()).last}/apksigner';
  final out = await run(apksigner, ['verify', '--print-certs', path]);
  return RegExp('SHA-256 digest: ([0-9a-f]{64})').firstMatch(out)![1]!;
}

Future<String> run(
  String command,
  List<String> args, {
  bool allowFailure = false,
}) async {
  final result = await Process.run(command, args);
  if (result.exitCode != 0 && !allowFailure) {
    fail('$command ${args.join(' ')} failed: ${result.stderr}');
  }
  return '${result.stdout}'.trim();
}

Future<String> adb(List<String> args, {bool allowFailure = false}) => run(
  '$sdk/platform-tools/adb',
  ['-s', serial, ...args],
  allowFailure: allowFailure,
);

Future<String> shell(String command, {bool allowFailure = false}) =>
    adb(['shell', command], allowFailure: allowFailure);

Never fail(String message) {
  stderr.writeln(message);
  exit(1);
}
