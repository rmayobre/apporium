import 'fake_provider.dart';

/// A repository on a fake Gitea or Forgejo server.
class Gitea {
  Gitea(this.provider, this.server, this.path) {
    _publish();
  }

  final FakeProvider provider;
  final String server;
  final String path;
  final _releases = <String, Map<String, Object?>>{};
  var _version = 0;

  String get address => '$server/$path';
  String get _api => '$server/api/v1/repos/$path';

  String downloadUrl(String tag, [String name = 'app.apk']) =>
      '$address/releases/download/$tag/$name';

  set appFile(String text) => provider.text('$_api/raw/apporium.yaml', text);

  /// Publishes a release whose `app.apk` is [fixture], on a day of 2026.
  void release(
    String tag,
    String? fixture, {
    required int day,
    bool prerelease = false,
    String notes = '',
    Map<String, String> extra = const {},
  }) {
    final files = {'app.apk': ?fixture, ...extra};
    for (final MapEntry(key: name, value: file) in files.entries) {
      provider.file(downloadUrl(tag, name), file);
    }
    _releases[tag] = {
      'tag_name': tag,
      'name': tag,
      'body': notes,
      'draft': false,
      'prerelease': prerelease,
      // Later days of 2027 are after the listing, which the clock puts on 1
      // January.
      'published_at': DateTime.utc(2027, 1, day).toIso8601String(),
      'assets': [
        for (final name in files.keys)
          {
            'id': name.hashCode,
            'uuid': '$tag-$name',
            'name': name,
            'size': 1,
            'created_at': '2027-01-01T00:00:00Z',
            'browser_download_url': downloadUrl(tag, name),
          },
      ],
    };
    _publish();
  }

  /// Puts another file behind a release that is already published.
  void replace(String tag, String fixture) {
    provider.file(downloadUrl(tag), fixture);
    final assets = _releases[tag]!['assets']! as List<Map<String, Object?>>;
    assets.first['uuid'] = '$tag-replaced';
    _publish();
  }

  void _publish() {
    provider.json(_api, {
      'name': path.split('/').last,
      'description': 'A sample.',
      'private': false,
      'avatar_url': '',
      'owner': {'avatar_url': '$server/avatar.png'},
    });
    provider.json('$_api/releases?limit=30', [
      ..._releases.values,
    ], etag: '"${_version++}"');
  }
}
