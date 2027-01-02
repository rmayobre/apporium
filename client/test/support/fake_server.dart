import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Stands in for the servers the client talks to. Answers are set per
/// `METHOD address/path`, and every request is kept.
class FakeServers {
  final answers = <String, (int, Object?)>{};
  final requests = <http.Request>[];

  late final http.Client client = MockClient((request) async {
    requests.add(request);
    final url = request.url;
    final key =
        '${request.method} ${url.origin}${url.path.replaceFirst('/api/v1', '')}';
    final (status, body) =
        answers[key] ??
        (404, {'code': 'not-found', 'message': 'No such address.'});
    return http.Response(body == null ? '' : jsonEncode(body), status);
  });

  void on(String request, Object? body, {int status = 200}) =>
      answers[request] = (status, body);

  /// A server with [apps], signed in as [role] if given.
  void server(
    String url, {
    List<Map<String, Object?>> apps = const [],
    String? role,
  }) {
    on('GET $url/server', {
      'version': '0.1.0',
      'apiVersions': ['v1'],
      'signUps': 'inviteOnly',
    });
    on('GET $url/apps', apps);
    for (final app in apps) {
      on('GET $url/apps/${app['id']}', app);
    }
    if (role != null) {
      on('POST $url/sessions', {
        'token': 'token-of-$role',
        'account': {
          'id': 'me',
          'username': 'pat',
          'role': role,
          'createdAt': '2027-01-01T00:00:00Z',
        },
      }, status: 201);
    }
  }

  List<String> get sent => [
    for (final r in requests) '${r.method} ${r.url.path} ${r.body}'.trim(),
  ];
}

Map<String, Object?> androidApp(
  String id,
  String name, {
  String? appId,
  String summary = '',
  Map<String, Object?>? unsafe,
  int minSdk = 26,
}) => {
  'id': id,
  'appId': appId ?? 'org.example.$id',
  'name': name,
  'summary': summary,
  'description': 'About $name.',
  'category': 'Tools',
  'iconUrl': null,
  'screenshots': <String>[],
  'webUrl': null,
  'repositoryUrl': 'https://codeberg.org/ada/$id',
  'private': false,
  'unsafe': unsafe,
  'releases': [
    {
      'tag': 'v1.2',
      'name': 'Version 1.2',
      'notes': 'Fixed the clock.',
      'prerelease': false,
      'publishedAt': '2027-01-01T00:00:00Z',
      'files': [
        {
          'name': '$id.apk',
          'url': unsafe == null ? 'https://codeberg.org/$id.apk' : null,
          'sha256': 'ab' * 32,
          'size': 2500000,
          'versionCode': 12,
          'versionName': '1.2',
          'minSdk': minSdk,
          'targetSdk': 35,
          'abis': <String>[],
          'permissions': ['android.permission.CAMERA'],
          'certificates': ['cd' * 32],
        },
      ],
    },
  ],
};

Map<String, Object?> webApp(String id, String name) => {
  ...androidApp(id, name),
  'appId': null,
  'webUrl': 'https://$id.example.org/',
  'releases': <Object>[],
};
