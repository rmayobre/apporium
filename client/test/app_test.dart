import 'package:apporium_client/src/device.dart';
import 'package:apporium_client/src/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app.dart';
import 'support/fake_server.dart';

void main() {
  late FakeServers fake;

  setUp(() {
    fake = FakeServers()
      ..server(
        home,
        apps: [
          androidApp('clock', 'Clock', summary: 'Tells the time.'),
          webApp('notes', 'Notes'),
        ],
      )
      ..server(work, apps: [androidApp('clock', 'Clock')]);
  });

  /// A store that already has both servers.
  Store both() => MemoryStore({'servers': '[{"url":"$home"},{"url":"$work"}]'});

  group('Discover', () {
    testWidgets('starts with the server it came from', (tester) async {
      await startApp(tester, fake);
      expect(find.text('Clock'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Android'), findsWidgets);
      expect(find.text('Web app'), findsWidgets);
    });

    testWidgets('combines servers and lists an app once', (tester) async {
      await startApp(tester, fake, store: both());
      expect(find.text('Clock'), findsOneWidget);
      expect(find.textContaining('home.example, work.example'), findsOneWidget);
    });

    testWidgets('searches, and filters by server', (tester) async {
      await startApp(tester, fake, store: both());
      await type(tester, 'Search apps', 'time');
      expect(find.text('Notes'), findsNothing);
      expect(find.text('Clock'), findsOneWidget);
      await type(tester, 'Search apps', '');
      await tap(tester, find.widgetWithText(FilterChip, 'work.example'));
      expect(find.text('Clock'), findsOneWidget);
      expect(find.text('Notes'), findsNothing);
    });

    testWidgets('can hide apps that do not work here', (tester) async {
      await startApp(tester, fake);
      await tap(tester, find.text('Works on this device'));
      expect(find.text('Clock'), findsNothing);
      expect(find.text('Notes'), findsOneWidget);
    });

    testWidgets('says which server could not be reached', (tester) async {
      fake.answers.remove('GET $work/apps');
      await startApp(tester, fake, store: both());
      expect(find.textContaining('work.example: '), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
    });
  });

  group('an app page', () {
    testWidgets('shows details and a QR code for a phone', (tester) async {
      await startApp(tester, fake);
      await tap(tester, find.text('Clock'));
      expect(find.text('About Clock.'), findsOneWidget);
      expect(find.text('Fixed the clock.'), findsOneWidget);
      expect(find.text('android.permission.CAMERA'), findsOneWidget);
      expect(find.byKey(const Key('qr')), findsOneWidget);
      // The web client never hands out Android files (spec 009).
      expect(find.text('Download'), findsNothing);
    });

    testWidgets('offers Apporium on an Android phone', (tester) async {
      final opened = await startApp(tester, fake, device: Device.android);
      await tap(tester, find.text('Clock'));
      expect(find.byKey(const Key('qr')), findsNothing);
      await tap(tester, find.text('Open in Apporium'));
      expect(opened.single.scheme, 'apporium');
      expect(opened.single.queryParameters, {'server': home, 'id': 'clock'});
      opened.clear();
      await tap(tester, find.text('Get Apporium'));
      expect(opened.single.host, 'github.com');
    });

    testWidgets('opens a web app on its own site', (tester) async {
      final opened = await startApp(tester, fake);
      await tap(tester, find.text('Notes'));
      await tap(tester, find.text('Open web app'));
      expect(opened.single, Uri.parse('https://notes.example.org/'));
    });

    testWidgets('lets the person pick the server', (tester) async {
      await startApp(tester, fake, store: both());
      await tap(tester, find.text('Clock'));
      await tap(tester, find.widgetWithText(ChoiceChip, 'work.example'));
      expect(fake.sent, contains('GET /api/v1/apps/clock'));
      expect(fake.requests.last.url.host, 'work.example');
    });

    testWidgets('warns about an unsafe app', (tester) async {
      fake.server(
        home,
        apps: [
          androidApp(
            'clock',
            'Clock',
            unsafe: {
              'reason': 'It steals contacts.',
              'since': '2027-01-01T00:00:00Z',
            },
          ),
        ],
      );
      await startApp(tester, fake, device: Device.android);
      await tap(tester, find.text('Clock'));
      await tap(tester, find.text('Install'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('It steals contacts.'), findsWidgets);
    });
  });

  group('Settings', () {
    testWidgets('adds and removes a server by its address', (tester) async {
      fake.server('https://friend.example');
      fake.answers.remove('GET $work/server');
      await startApp(tester, fake);
      await tap(tester, find.text('Settings'));
      await type(tester, 'Server address', 'nothing here ::');
      await tap(tester, find.text('Add server'));
      expect(find.text('That is not a web address.'), findsOneWidget);
      await type(tester, 'Server address', 'friend.example/');
      await tap(tester, find.text('Add server'));
      expect(find.text('friend.example'), findsOneWidget);
      await tap(tester, find.byTooltip('Remove home.example'));
      expect(find.text('home.example'), findsNothing);
    });

    testWidgets('signs in, suggests an app and signs out', (tester) async {
      fake
        ..server(home, role: 'member')
        ..on('GET $home/suggestions', <Object>[])
        ..on('POST $home/suggestions', null, status: 201)
        ..on('GET $home/sessions', <Object>[])
        ..on('GET $home/account/preferences', {
          'preferences': <String, Object>{},
          'saveApps': true,
        });
      final store = MemoryStore();
      await startApp(tester, fake, store: store);
      await tap(tester, find.text('Settings'));
      await tap(tester, find.text('home.example'));
      await type(tester, 'Username', 'pat');
      await type(tester, 'Password', 'pat-password');
      await tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
      expect(find.text('Signed in as pat'), findsOneWidget);
      expect(store.read('servers'), contains('token-of-member'));

      await type(tester, 'Repository address', 'https://codeberg.org/a/b');
      await tap(tester, find.text('Suggest'));
      expect(fake.sent.join('\n'), contains('https://codeberg.org/a/b'));

      await tap(tester, find.text('Sign out'));
      expect(store.read('servers'), isNot(contains('token-of-member')));
      // A member has no admin area.
      expect(find.text('Admin'), findsNothing);
    });

    testWidgets('signs up with an invite code', (tester) async {
      fake
        ..server(home)
        ..on('POST $home/accounts', {
          'code': 'invite-invalid',
          'message': 'That invite code does not work.',
        }, status: 403);
      await startApp(tester, fake);
      await tap(tester, find.text('Settings'));
      await tap(tester, find.text('home.example'));
      await tap(tester, find.text('Create an account'));
      await type(tester, 'Username', 'pat');
      await type(tester, 'Password', 'pat-password');
      await type(tester, 'Invite code', 'abc');
      await tap(tester, find.widgetWithText(FilledButton, 'Create account'));
      expect(find.text('That invite code does not work.'), findsOneWidget);
      expect(fake.sent.last, contains('"invite":"abc"'));
    });
  });

  group('Admin', () {
    Future<void> open(WidgetTester tester, String role) async {
      fake
        ..server(home, role: role)
        ..on('GET $home/manage/suggestions', [
          {
            'id': 's1',
            'url': 'https://codeberg.org/a/b',
            'status': 'pending',
            'createdAt': '2027-01-01T00:00:00Z',
          },
        ])
        ..on(
          'POST $home/manage/suggestions/s1/approve',
          <Object>[],
          status: 201,
        )
        ..on('GET $home/manage/apps', [
          {
            'id': 'clock',
            'appId': 'org.example.clock',
            'name': 'Clock',
            'private': false,
            'filePattern': null,
            'unsafeReason': null,
            'lastCheckedAt': null,
            'lastError': 'The repository was not found.',
            'held': 0,
          },
        ])
        ..on('PUT $home/manage/apps/clock/unsafe', null, status: 204);
      await startApp(
        tester,
        fake,
        store: MemoryStore({
          'servers':
              '[{"url":"$home","token":"t","username":"pat","role":"$role"}]',
        }),
      );
      await tap(tester, find.text('Admin'));
    }

    testWidgets('lets a curator approve and mark unsafe', (tester) async {
      await open(tester, 'curator');
      expect(find.text('Providers'), findsNothing);
      expect(find.text('Accounts'), findsNothing);
      await tap(tester, find.byTooltip('Approve'));
      expect(fake.sent, contains('POST /api/v1/manage/suggestions/s1/approve'));
      await tap(tester, find.text('Apps'));
      expect(find.text('The repository was not found.'), findsOneWidget);
      await tap(tester, find.byTooltip('Actions for Clock'));
      await tap(tester, find.text('Mark unsafe'));
      await type(tester, 'Why people should not use it', 'Harmful.');
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(
        fake.sent,
        contains('PUT /api/v1/manage/apps/clock/unsafe {"reason":"Harmful."}'),
      );
      expect(fake.requests.last.headers['authorization'], 'Bearer t');
    });

    testWidgets('gives the admin accounts, providers and settings', (
      tester,
    ) async {
      await open(tester, 'admin');
      for (final tab in ['Accounts', 'Providers', 'Server']) {
        expect(find.widgetWithText(Tab, tab), findsOneWidget);
      }
    });
  });
}
