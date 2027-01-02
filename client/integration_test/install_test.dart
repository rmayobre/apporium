// The Android install tests (spec 011). Run them with
// tool/android_install_test.dart, which serves the sample apps, approves
// Android's dialogs, and refuses to use a physical phone.

import 'package:apporium_client/src/install/download.dart';
import 'package:apporium_client/src/install/installer.dart';
import 'package:apporium_shared/client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const sample = 'io.github.rmayobre.apporium.sample';
const server = String.fromEnvironment('SAMPLES');

/// `file=sha256:size,…`, and the digest of the samples' signing certificate.
const files = String.fromEnvironment('FILES');
const certificate = String.fromEnvironment('CERTIFICATE');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('installs, updates and refuses what it must', (tester) async {
    // Android only opens its dialog for an app that is on screen.
    await tester.pumpWidget(const MaterialApp(home: Text('Install tests')));
    final installer = AndroidInstaller();
    final client = http.Client();
    final phone = await installer.device();
    final known = {
      for (final entry in files.split(','))
        entry.split('=').first: entry.split('=').last.split(':'),
    };
    Future<String> fetch(String name, {String? checksum}) => downloadFile(
      client,
      Uri.parse('$server/$name'),
      folder: phone.cache,
      sha256: checksum ?? known[name]![0],
      size: int.parse(known[name]![1]),
    );

    // The runner allows installs once the app is on the emulator.
    for (var i = 0; !await installer.canInstall(); i++) {
      expect(i, lessThan(120), reason: 'Installs were never allowed.');
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    expect(await installer.installed(sample), isNull);

    await expectLater(
      fetch('sample-34-1.apk', checksum: '00' * 32),
      throwsA(isA<ApiException>()),
    );

    final other = await installer.install(
      await fetch('sample-34-1.apk'),
      'org.example.not.this',
    );
    expect(other.ok, isFalse, reason: 'A different package was accepted.');

    final first = await installer.install(
      await fetch('sample-34-1.apk'),
      sample,
    );
    expect(first.problem, isNull);
    var installed = (await installer.installed(sample))!;
    expect(installed.versionCode, 1);
    expect(installed.certificates, [certificate]);
    expect(installed.permissions, isNot(contains('android.permission.NFC')));

    // Without a tap from Android 12 (spec 008); the runner reports which.
    debugPrint('APPORIUM update starts');
    final update = await installer.install(
      await fetch('sample-34-2.apk'),
      sample,
    );
    debugPrint('APPORIUM update ended');
    expect(update.problem, isNull);
    installed = (await installer.installed(sample))!;
    expect(installed.versionCode, 2);

    final otherKey = await installer.install(
      await fetch('other-key.apk'),
      sample,
    );
    expect(otherKey.ok, isFalse, reason: 'Another key was accepted.');
    expect((await installer.installed(sample))!.certificates, [certificate]);

    client.close();
  }, timeout: const Timeout(Duration(minutes: 10)));
}
