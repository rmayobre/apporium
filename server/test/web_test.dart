import 'dart:io';

import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  late Directory web;

  setUp(() {
    web = Directory.systemTemp.createTempSync('apporium-web-');
    File('${web.path}/index.html').writeAsStringSync('<p>the web client</p>');
    File('${web.path}/main.dart.js').writeAsStringSync('// code');
    addTearDown(() => web.deleteSync(recursive: true));
  });

  test('the server serves the web client (spec 001)', () async {
    final harness = await Harness.start(webDir: web.path);
    final home = await harness.call('GET', '/');
    expect(home.status, 200);
    expect(home.text, contains('the web client'));
    expect(home.response.headers['cache-control'], 'no-cache');
    final code = await harness.call('GET', '/main.dart.js');
    expect(code.response.headers['content-type'], contains('javascript'));
    expect((await harness.call('GET', '/setup')).text, contains('<form'));
    expect((await harness.call('GET', '/api/v1/nothing')).error, 'not-found');
    expect((await harness.call('GET', '/missing.js')).status, 404);
  });

  test('a server without the web client says nothing is there', () async {
    final harness = await Harness.start(webDir: '${web.path}/no-such-folder');
    expect((await harness.call('GET', '/')).error, 'not-found');
  });
}
