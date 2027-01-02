// Tries, on a running emulator, whether an app can install an update without a
// tap (spec 008). It refuses to run on a physical phone (spec 011).
//
//   dart run tool/install_trial/run.dart emulator-5554
//
// Needs ANDROID_HOME, and the installer built with ./gradlew (see README.md).

import 'dart:io';

const installerId = 'io.github.rmayobre.apporium.trial';
const sampleId = 'io.github.rmayobre.apporium.sample';
const stepLimit = Duration(minutes: 10);

late final String serial;
late final String sdk;
late final Directory here;
late final Directory out;

final results = <({String scenario, String expected, String got})>[];

Future<void> main(List<String> args) async {
  serial = args.isEmpty ? 'emulator-5554' : args.first;
  sdk = Platform.environment['ANDROID_HOME'] ?? '';
  if (sdk.isEmpty) fail('Set ANDROID_HOME to the Android SDK.');
  here = File.fromUri(Platform.script).parent;
  out = Directory('${here.path}/out')..createSync();

  await refusePhysicalDevice();
  final api = int.parse(await shell('getprop ro.build.version.sdk'));
  stdout.writeln('Emulator $serial runs API $api.');

  await buildSamples();
  await prepareDevice();

  // Before Android 12 every update needs a tap. From Android 12 the target the
  // sample must have rises with the Android version.
  final minimumTarget = switch (api) {
    < 31 => null,
    < 33 => 29,
    33 => 30,
    34 => 31,
    _ => 33,
  };
  final targets = minimumTarget == null
      ? [36]
      : api >= 36
      ? [28, 33, 34, 35, 36]
      : [28, 29, 36];

  for (final target in targets) {
    await uninstall(sampleId);
    final first = await tryInstall('sample-$target-1.apk', tap: true);
    record('target $target: first install', 'needs-tap, success', first);

    final expected = minimumTarget == null
        ? 'needs-tap'
        : target < minimumTarget
        ? 'needs-tap'
        // The documentation says this number rises, without saying how far
        // on Android 16 and newer, so lower targets there are only reported.
        : api >= 36 && target < 36
        ? 'report'
        : 'success';
    record(
      'target $target: update, app on screen',
      expected,
      await tryInstall('sample-$target-2.apk'),
    );

    // Android limits how often an app can update silently.
    await Future<void>.delayed(const Duration(seconds: 40));
    record(
      'target $target: update, from the background',
      expected,
      await tryInstall('sample-$target-3.apk', background: true),
    );

    if (target == targets.last && minimumTarget != null) {
      record(
        'target $target: second update right after',
        'report',
        await tryInstall('sample-$target-4.apk', background: true),
      );
    }
  }

  await uninstall(sampleId);
  await adb(['install', '${out.path}/sample-36-1.apk']);
  record(
    'app installed by someone else: update',
    'needs-tap',
    await tryInstall('sample-36-2.apk'),
  );

  await uninstall(sampleId);
  await tryInstall('sample-36-1.apk', tap: true);
  // Android 8 asks for the tap first and only then compares the keys.
  final otherKey = await tryInstall('other-key.apk', tap: true);
  record(
    'update signed with another key',
    'refused',
    otherKey.split(', ').last,
  );
  await uninstall(sampleId);

  record(
    'installer updates itself',
    minimumTarget == null ? 'needs-tap' : 'success',
    await tryInstall('installer-2.apk', package: installerId),
  );

  report(api);
}

Future<void> refusePhysicalDevice() async {
  if (!serial.startsWith('emulator-')) fail('$serial is not an emulator.');
  final qemu = await shell('getprop ro.kernel.qemu; getprop ro.boot.qemu');
  if (!qemu.contains('1')) fail('$serial is not an emulator.');
}

/// Builds the sample APKs. They hold no code, so no Gradle build is needed.
Future<void> buildSamples() async {
  final tools = Directory('$sdk/build-tools').listSync().map((e) => e.path);
  final buildTools = (tools.toList()..sort()).last;
  final platform = '$sdk/platforms/android-36/android.jar';

  Future<String> key(String name) async {
    final path = '${out.path}/$name.jks';
    if (!File(path).existsSync()) {
      await run('keytool', [
        '-genkeypair',
        '-keystore',
        path,
        '-storepass',
        'android',
        '-keypass',
        'android',
        '-alias',
        'trial',
        '-keyalg',
        'RSA',
        '-keysize',
        '2048',
        '-validity',
        '30',
        '-dname',
        'CN=$name',
      ]);
    }
    return path;
  }

  Future<void> sample(
    String file,
    int target,
    int version,
    String keystore,
  ) async {
    final unsigned = '${out.path}/unsigned.apk';
    await run('$buildTools/aapt2', [
      'link',
      '-I',
      platform,
      '--manifest',
      '${here.path}/sample/AndroidManifest.xml',
      '--min-sdk-version',
      '26',
      '--target-sdk-version',
      '$target',
      '--version-code',
      '$version',
      '--version-name',
      '$version',
      '-o',
      unsigned,
    ]);
    await run('$buildTools/zipalign', [
      '-f',
      '4',
      unsigned,
      '${out.path}/$file',
    ]);
    await run('$buildTools/apksigner', [
      'sign',
      '--ks',
      keystore,
      '--ks-pass',
      'pass:android',
      '${out.path}/$file',
    ]);
  }

  final main = await key('trial');
  for (final target in [28, 29, 33, 34, 35, 36]) {
    for (var version = 1; version <= 4; version++) {
      await sample('sample-$target-$version.apk', target, version, main);
    }
  }
  await sample('other-key.apk', 36, 2, await key('other'));
}

Future<void> prepareDevice() async {
  await shell('svc power stayon true');
  await shell('input keyevent KEYCODE_WAKEUP');
  await shell('wm dismiss-keyguard');
  for (final scale in [
    'window_animation_scale',
    'transition_animation_scale',
    'animator_duration_scale',
  ]) {
    await shell('settings put global $scale 0');
  }

  await uninstall(sampleId);
  await uninstall(installerId);
  await buildInstaller(1);
  await adb(['install', '${out.path}/installer-1.apk']);
  await buildInstaller(2);
  await shell('appops set $installerId REQUEST_INSTALL_PACKAGES allow');
  await shell('run-as $installerId mkdir -p files');
}

Future<void> buildInstaller(int version) async {
  await run('${here.path}/gradlew', [
    '-p',
    here.path,
    '-q',
    ':installer:assembleDebug',
    '-PtrialVersion=$version',
  ]);
  File('${here.path}/installer/build/outputs/apk/debug/installer-debug.apk')
      .copySync('${out.path}/installer-$version.apk');
}

var _runs = 0;

/// Asks the installer to install [file] and returns what Android did.
Future<String> tryInstall(
  String file, {
  bool tap = false,
  bool background = false,
  String package = sampleId,
}) async {
  final id = 'r${++_runs}-${DateTime.now().millisecondsSinceEpoch}';
  stdout.writeln('Installing $file (${background ? 'background' : 'screen'})');

  await adb(['push', '${out.path}/$file', '/data/local/tmp/$file']);
  await shell(
    'cat /data/local/tmp/$file | '
    "run-as $installerId sh -c 'cat > files/$file'",
  );
  await shell('rm /data/local/tmp/$file');
  await shell('input keyevent KEYCODE_HOME');
  // Keeps the log short. Android 8 sometimes refuses, which does no harm.
  await shell('logcat -c', allowFailure: true);

  final extras = '--es run $id --es file $file';
  await shell(
    background
        ? 'am broadcast -n $installerId/.InstallReceiver $extras'
        : // A new screen each time, or Android only brings the old one forward.
          'am start --activity-clear-task -n '
              '$installerId/.InstallActivity $extras',
  );

  var status = await waitForStatus(id);
  if (status != 'needs-tap') return describe(status);
  if (!tap) {
    await shell('input keyevent KEYCODE_BACK');
    return 'needs-tap';
  }
  await tapConfirm();
  status = await waitForStatus(id, after: 'needs-tap');
  return 'needs-tap, ${describe(status)}';
}

String describe(String status) =>
    status.contains(
      RegExp(
        'INSTALL_FAILED_UPDATE_INCOMPATIBLE|signatures? do',
        caseSensitive: false,
      ),
    )
    ? 'refused'
    : status;

Future<String> waitForStatus(String id, {String? after}) async {
  final end = DateTime.now().add(stepLimit);
  while (DateTime.now().isBefore(end)) {
    final log = await shell('logcat -d -s ApporiumTrial');
    for (final line in log.split('\n')) {
      final match = RegExp('run=$id status=(.*)').firstMatch(line);
      if (match != null && match[1]!.trim() != after) return match[1]!.trim();
    }
    await Future<void>.delayed(const Duration(seconds: 2));
  }
  return 'no answer';
}

/// Taps the button that approves Android's install dialog.
Future<void> tapConfirm() async {
  final end = DateTime.now().add(stepLimit);
  while (DateTime.now().isBefore(end)) {
    await shell('uiautomator dump /sdcard/window.xml', allowFailure: true);
    final xml = await shell('cat /sdcard/window.xml', allowFailure: true);
    for (final node in RegExp('<node [^>]*>').allMatches(xml)) {
      final text = RegExp(' text="([^"]*)"').firstMatch(node[0]!)?[1];
      if (!['install', 'update'].contains(text?.toLowerCase())) continue;
      final bounds = RegExp(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"')
          .firstMatch(node[0]!)!;
      final n = [for (var i = 1; i <= 4; i++) int.parse(bounds[i]!)];
      await shell('input tap ${(n[0] + n[2]) ~/ 2} ${(n[1] + n[3]) ~/ 2}');
      await shell('rm /sdcard/window.xml');
      return;
    }
    await Future<void>.delayed(const Duration(seconds: 3));
  }
  fail('The install dialog never showed an Install or Update button.');
}

void record(String scenario, String expected, String got) {
  results.add((scenario: scenario, expected: expected, got: got));
  stdout.writeln('  $scenario: $got (expected $expected)');
}

void report(int api) {
  var failures = 0;
  final table = StringBuffer()
    ..writeln('## API $api')
    ..writeln()
    ..writeln('| Scenario | Expected | Got |')
    ..writeln('|---|---|---|');
  for (final r in results) {
    final ok = r.expected == 'report' || r.expected == r.got;
    if (!ok) failures++;
    table.writeln(
      '| ${r.scenario} | ${r.expected} | ${r.got}${ok ? '' : ' **differs**'} |',
    );
  }
  File('${out.path}/api$api.md').writeAsStringSync('$table');
  stdout
    ..writeln()
    ..writeln(table)
    ..writeln(failures == 0 ? 'All as expected.' : '$failures differ.');
  exitCode = failures == 0 ? 0 : 1;
}

Future<void> uninstall(String package) =>
    adb(['uninstall', package], allowFailure: true);

Future<String> shell(String command, {bool allowFailure = false}) =>
    adb(['shell', command], allowFailure: allowFailure);

Future<String> adb(List<String> args, {bool allowFailure = false}) => run(
  '$sdk/platform-tools/adb',
  ['-s', serial, ...args],
  allowFailure: allowFailure,
);

Future<String> run(
  String program,
  List<String> args, {
  bool allowFailure = false,
}) async {
  final process = await Process.start(program, args);
  final output = process.stdout.transform(systemEncoding.decoder).join();
  final errors = process.stderr.transform(systemEncoding.decoder).join();
  final code = await process.exitCode.timeout(
    stepLimit,
    onTimeout: () {
      process.kill();
      return -1;
    },
  );
  if (code != 0 && !allowFailure) {
    fail('$program ${args.join(' ')} failed ($code): ${await errors}');
  }
  return (await output).trim();
}

Never fail(String message) {
  stderr.writeln(message);
  exit(2);
}
