import 'package:apporium_server/apporium_server.dart';
import 'package:test/test.dart';

void main() {
  test('reads only what the server needs to start', () {
    final config = Config.fromEnvironment({
      'APPORIUM_URL': 'https://apps.example.org',
      'APPORIUM_DATA_DIR': '/data',
      'APPORIUM_PORT': '9000',
      'APPORIUM_TRUST_PROXY': 'true',
    });
    expect(config.url, Uri.parse('https://apps.example.org'));
    expect(config.dataDir, '/data');
    expect(config.port, 9000);
    expect(config.trustProxy, isTrue);
  });

  test('has defaults for all but the web address', () {
    final config = Config.fromEnvironment({
      'APPORIUM_URL': 'http://localhost:8080',
    });
    expect(
      (config.dataDir, config.port, config.trustProxy),
      ('data', 8080, false),
    );
  });

  test('says which setting is wrong', () {
    for (final environment in [
      <String, String>{},
      {'APPORIUM_URL': 'apps.example.org'},
      {'APPORIUM_URL': 'https://a.example', 'APPORIUM_PORT': 'x'},
    ]) {
      expect(() => Config.fromEnvironment(environment), throwsFormatException);
    }
  });
}
