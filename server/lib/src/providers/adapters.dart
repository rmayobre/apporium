import 'provider.dart';

/// Lists from a provider, read without trusting their shape.
List<Map<String, Object?>> _objects(Object? value) => [
  if (value is List<Object?>)
    for (final item in value)
      if (item is Map<String, Object?>) item,
];

Map<String, Object?> _object(Object? value) =>
    value is Map<String, Object?> ? value : const {};

String _string(Object? value) => value is String ? value : '';

DateTime _date(Object? value) =>
    DateTime.tryParse(_string(value))?.toUtc() ?? DateTime.utc(1970);

String _encoded(String file) =>
    file.split('/').map(Uri.encodeComponent).join('/');

/// github.com.
final class GitHubProvider extends RestProvider {
  GitHubProvider(super.web, super.transport, {super.token})
    : super(api: Uri.parse('https://api.github.com'));

  @override
  Map<String, String> get auth => {'authorization': 'Bearer $token'};

  @override
  Map<String, String> get headers => const {
    'accept': 'application/vnd.github+json',
    'x-github-api-version': '2022-11-28',
  };

  @override
  Future<RepositoryInfo> repository(String path) async {
    final body = _object(await json(await get(endpoint('/repos/$path'))));
    return (
      name: _string(body['name']),
      description: _string(body['description']),
      private: body['private'] == true,
      iconUrl: _object(body['owner'])['avatar_url'] as String?,
    );
  }

  @override
  Future<ReleasePage> releases(String path, {String? etag}) async {
    final response = await get(
      endpoint('/repos/$path/releases?per_page=30'),
      extra: {'if-none-match': ?etag},
    );
    if (response.statusCode == 304) return (releases: null, etag: etag);
    return (
      etag: response.headers['etag'],
      releases: [
        for (final r in _objects(await json(response)))
          if (r['draft'] != true)
            (
              tag: _string(r['tag_name']),
              name: _string(r['name']),
              notes: _string(r['body']),
              prerelease: r['prerelease'] == true,
              publishedAt: _date(r['published_at']),
              assets: [
                for (final a in _objects(r['assets']))
                  (
                    name: _string(a['name']),
                    // The API address also works for private repositories.
                    url: _string(
                      token == null ? a['browser_download_url'] : a['url'],
                    ),
                    publicUrl: _string(a['browser_download_url']),
                    stamp: '${a['id']} ${a['size']} ${a['updated_at']}',
                  ),
              ],
            ),
      ],
    );
  }

  @override
  Future<String?> readFile(String path, String file) => text(
    endpoint('/repos/$path/contents/${_encoded(file)}'),
    extra: const {'accept': 'application/vnd.github.raw+json'},
  );

  @override
  String fileUrl(String path, String file) =>
      'https://raw.githubusercontent.com/$path/HEAD/${_encoded(file)}';
}

/// gitlab.com and privately run GitLab servers.
final class GitLabProvider extends RestProvider {
  GitLabProvider(super.web, super.transport, {super.token})
    : super(api: Uri.parse('$web/api/v4'));

  @override
  Map<String, String> get auth => {'private-token': token!};

  Uri _project(String path, [String rest = '']) =>
      endpoint('/projects/${Uri.encodeComponent(path)}$rest');

  @override
  Future<RepositoryInfo> repository(String path) async {
    final body = _object(await json(await get(_project(path))));
    return (
      name: _string(body['name']),
      description: _string(body['description']),
      private: body['visibility'] != 'public',
      iconUrl: body['avatar_url'] as String?,
    );
  }

  /// GitLab does not mark pre-releases, so the version in the tag decides.
  static final _preRelease = RegExp(
    r'\d[-.]?(alpha|beta|rc|pre|dev)([-.]?\d+)*$',
    caseSensitive: false,
  );

  @override
  Future<ReleasePage> releases(String path, {String? etag}) async {
    final response = await get(
      _project(path, '/releases?per_page=30'),
      extra: {'if-none-match': ?etag},
    );
    if (response.statusCode == 304) return (releases: null, etag: etag);
    return (
      etag: response.headers['etag'],
      releases: [
        for (final r in _objects(await json(response)))
          if (r['upcoming_release'] != true)
            (
              tag: _string(r['tag_name']),
              name: _string(r['name']),
              notes: _string(r['description']),
              prerelease: _preRelease.hasMatch(_string(r['tag_name'])),
              publishedAt: _date(r['released_at']),
              assets: [
                for (final a in _objects(_object(r['assets'])['links']))
                  (
                    name: _fileName(a),
                    url: _string(a['direct_asset_url'] ?? a['url']),
                    publicUrl: _string(a['direct_asset_url'] ?? a['url']),
                    stamp: '${a['id']} ${a['url']}',
                  ),
              ],
            ),
      ],
    );
  }

  /// A link has a title, which need not be the name of the file.
  String _fileName(Map<String, Object?> link) {
    final segments = Uri.tryParse(_string(link['url']))?.pathSegments;
    final last = segments == null || segments.isEmpty ? '' : segments.last;
    return last.toLowerCase().endsWith('.apk') ? last : _string(link['name']);
  }

  /// GitLab says nothing about the content behind a link, so the server asks
  /// the address itself.
  @override
  Future<String> stamp(ProviderAsset asset) async {
    final url = Uri.parse(asset.url);
    final response = await transport.send(
      url,
      trusted: web,
      method: 'HEAD',
      secret: token == null ? const {} : auth,
    );
    await response.stream.drain<void>();
    final h = response.headers;
    return '${asset.stamp} ${h['etag']} ${h['last-modified']} '
        '${h['content-length']}';
  }

  @override
  Future<String?> readFile(String path, String file) => text(
    _project(
      path,
      '/repository/files/${Uri.encodeComponent(file)}/raw?ref=HEAD',
    ),
  );

  @override
  String fileUrl(String path, String file) =>
      '$web/$path/-/raw/HEAD/${_encoded(file)}';
}

/// Gitea and Forgejo, which share an API. Codeberg runs Forgejo.
final class GiteaProvider extends RestProvider {
  GiteaProvider(super.web, super.transport, {super.token})
    : super(api: Uri.parse('$web/api/v1'));

  @override
  Map<String, String> get auth => {'authorization': 'token $token'};

  @override
  Future<RepositoryInfo> repository(String path) async {
    final body = _object(await json(await get(endpoint('/repos/$path'))));
    final own = _string(body['avatar_url']);
    return (
      name: _string(body['name']),
      description: _string(body['description']),
      private: body['private'] == true,
      iconUrl: own.isNotEmpty
          ? own
          : _object(body['owner'])['avatar_url'] as String?,
    );
  }

  @override
  Future<ReleasePage> releases(String path, {String? etag}) async {
    final response = await get(
      endpoint('/repos/$path/releases?limit=30'),
      extra: {'if-none-match': ?etag},
    );
    if (response.statusCode == 304) return (releases: null, etag: etag);
    return (
      etag: response.headers['etag'],
      releases: [
        for (final r in _objects(await json(response)))
          if (r['draft'] != true)
            (
              tag: _string(r['tag_name']),
              name: _string(r['name']),
              notes: _string(r['body']),
              prerelease: r['prerelease'] == true,
              publishedAt: _date(r['published_at']),
              assets: [
                for (final a in _objects(r['assets']))
                  (
                    name: _string(a['name']),
                    url: _string(a['browser_download_url']),
                    publicUrl: _string(a['browser_download_url']),
                    stamp:
                        '${a['id']} ${a['uuid']} ${a['size']} '
                        '${a['created_at']}',
                  ),
              ],
            ),
      ],
    );
  }

  @override
  Future<String?> readFile(String path, String file) =>
      text(endpoint('/repos/$path/raw/${_encoded(file)}'));

  @override
  String fileUrl(String path, String file) =>
      '$web/$path/raw/branch/HEAD/${_encoded(file)}';
}

GitProvider providerFor(
  ProviderKind kind,
  Uri web,
  Transport transport, {
  String? token,
}) => switch (kind) {
  ProviderKind.github => GitHubProvider(web, transport, token: token),
  ProviderKind.gitlab => GitLabProvider(web, transport, token: token),
  ProviderKind.gitea ||
  ProviderKind.forgejo => GiteaProvider(web, transport, token: token),
};
