import 'package:apporium_server/apporium_server.dart';
import 'package:test/test.dart';

void main() {
  test('the startup message names the version', () {
    expect(startupMessage(), 'Apporium server 0.1.0');
  });
}
