import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  test('a new server logs where to set it up, with a one-time code', () async {
    final harness = await Harness.start();
    expect(harness.log.join('\n'), contains('https://apps.example.org/setup'));
    expect(harness.setupCode, hasLength(greaterThanOrEqualTo(8)));
  });

  test('the setup page asks for the code', () async {
    final harness = await Harness.start();
    final page = await harness.call('GET', '/setup');
    expect(page.status, 200);
    expect(page.response.headers['content-type'], contains('text/html'));
    expect(page.text, contains('name="code"'));
  });

  test('the right code creates the admin', () async {
    final harness = await Harness.start();
    final token = await harness.createAdmin();
    final me = await harness.call('GET', '/api/v1/account', token: token);
    expect(me.json['role'], 'admin');
  });

  test('a wrong code creates nothing', () async {
    final harness = await Harness.start();
    final reply = await harness.call(
      'POST',
      '/setup',
      body: {'code': 'nope', 'username': 'x1x', 'password': 'long-password'},
    );
    expect(reply.status, 403);
  });

  test('wrong codes are limited', () async {
    final harness = await Harness.start();
    final body = {
      'code': 'nope',
      'username': 'owner',
      'password': 'owner-password',
    };
    for (var i = 0; i < 5; i++) {
      await harness.call('POST', '/setup', body: body);
    }
    final reply = await harness.call(
      'POST',
      '/setup',
      body: {...body, 'code': harness.setupCode},
    );
    expect(reply.status, 429);
  });

  test('the page is gone once an admin exists, also after a restart', () async {
    final harness = await Harness.start();
    await harness.createAdmin();
    expect((await harness.call('GET', '/setup')).status, 404);

    await harness.server.close();
    harness.log.clear();
    await harness.boot();
    expect((await harness.call('GET', '/setup')).status, 404);
    expect(harness.log.join('\n'), isNot(contains('Setup code')));
  });
}
