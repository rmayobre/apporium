import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// The kinds of git provider of the first release (spec 005).
enum ProviderKind { github, gitlab, gitea, forgejo }

/// Why a provider could not answer.
final class ProviderException implements Exception {
  const ProviderException(this.message, {this.notFound = false});

  final String message;
  final bool notFound;

  @override
  String toString() => message;
}

typedef RepositoryInfo = ({
  String name,
  String description,
  bool private,
  String? iconUrl,
});

/// A file attached to a release. [stamp] changes when the file is replaced,
/// as far as the provider tells.
typedef ProviderAsset = ({
  String name,
  String url,

  /// Where anyone can download it from a public repository.
  String publicUrl,
  String stamp,
});

typedef ProviderRelease = ({
  String tag,
  String name,
  String notes,
  bool prerelease,
  DateTime publishedAt,
  List<ProviderAsset> assets,
});

/// The releases of a repository, or null if they are the same as at [etag].
typedef ReleasePage = ({List<ProviderRelease>? releases, String? etag});

/// One adapter per provider, behind this one interface (spec 005).
abstract class GitProvider {
  GitProvider(this.web, this.transport);

  /// Where people browse this provider, such as `https://codeberg.org`.
  final Uri web;
  final Transport transport;

  Future<RepositoryInfo> repository(String path);

  /// The newest releases, without drafts.
  Future<ReleasePage> releases(String path, {String? etag});

  /// The text of a file at the top of the default branch, or null.
  Future<String?> readFile(String path, String file);

  /// An address for a file in the repository, for clients to load.
  String fileUrl(String path, String file);

  /// The content of a release file at [address].
  Future<http.StreamedResponse> open(String address);

  /// Saves a release file to [target], at most [limit] bytes.
  Future<void> download(ProviderAsset asset, File target, {required int limit});

  /// A release file's stamp as it is now, for providers whose list of releases
  /// does not say when a file was replaced.
  Future<String> stamp(ProviderAsset asset) async => asset.stamp;
}

/// Looks up the addresses of a host. Replaced in tests.
typedef Lookup = Future<List<InternetAddress>> Function(String host);

/// Requests to providers. It follows redirects itself, so that a token is only
/// ever sent to the provider it belongs to, and so that a link in a release
/// cannot reach into the server's own network.
class Transport {
  Transport(this.client, {Lookup? lookup})
    : _lookup = lookup ?? InternetAddress.lookup;

  final http.Client client;
  final Lookup _lookup;

  static const _timeout = Duration(seconds: 30);

  Future<http.StreamedResponse> send(
    Uri url, {
    required Uri trusted,
    Map<String, String> headers = const {},
    Map<String, String> secret = const {},
    String method = 'GET',
  }) async {
    var address = url;
    for (var hop = 0; hop < 5; hop++) {
      final own = _sameOrigin(address, trusted);
      if (!own) await _requirePublic(address);
      final request = http.Request(method, address)
        ..followRedirects = false
        ..headers.addAll({
          'user-agent': 'Apporium',
          ...headers,
          if (own) ...secret,
        });
      final http.StreamedResponse response;
      try {
        response = await client.send(request).timeout(_timeout);
      } on TimeoutException {
        throw ProviderException('${address.host} did not answer in time.');
      } on Exception {
        throw ProviderException('${address.host} could not be reached.');
      }
      final location = response.headers['location'];
      if (response.statusCode < 300 ||
          response.statusCode >= 400 ||
          response.statusCode == 304 ||
          location == null) {
        return response;
      }
      unawaited(response.stream.drain<void>());
      address = address.resolve(location);
    }
    throw const ProviderException('Too many redirects.');
  }

  /// The body of a successful answer, refused if larger than [limit].
  Future<Uint8List> bytes(
    http.StreamedResponse response, {
    int limit = 4 * 1024 * 1024,
  }) async {
    final result = BytesBuilder(copy: false);
    await for (final chunk in _body(response)) {
      result.add(chunk);
      if (result.length > limit) {
        throw const ProviderException('The answer is too large.');
      }
    }
    return result.takeBytes();
  }

  Future<void> save(
    http.StreamedResponse response,
    File target, {
    required int limit,
  }) async {
    final sink = target.openWrite();
    var length = 0;
    try {
      await for (final chunk in _body(response)) {
        length += chunk.length;
        if (length > limit) {
          throw const ProviderException('The file is too large.');
        }
        sink.add(chunk);
      }
    } finally {
      await sink.close();
    }
  }

  Stream<List<int>> _body(http.StreamedResponse response) =>
      response.stream.timeout(
        _timeout,
        onTimeout: (sink) =>
            sink.addError(const ProviderException('The download stopped.')),
      );

  bool _sameOrigin(Uri a, Uri b) =>
      a.scheme == b.scheme && a.host == b.host && a.port == b.port;

  Future<void> _requirePublic(Uri url) async {
    const refused = ProviderException(
      'A link points somewhere this server does not follow.',
    );
    if (!url.isScheme('https')) throw refused;
    final List<InternetAddress> addresses;
    try {
      addresses = await _lookup(url.host);
    } on SocketException {
      throw ProviderException('${url.host} could not be found.');
    }
    if (addresses.isEmpty || addresses.any((a) => !_isPublic(a))) {
      throw refused;
    }
  }

  bool _isPublic(InternetAddress address) {
    if (address.isLoopback || address.isLinkLocal || address.isMulticast) {
      return false;
    }
    final b = address.rawAddress;
    if (address.type == InternetAddressType.IPv4) return _isPublicV4(b);
    // An IPv4 address written as IPv6 is judged as IPv4.
    if (b.take(10).every((x) => x == 0) && b[10] == 0xff && b[11] == 0xff) {
      return _isPublicV4(b.sublist(12));
    }
    // Only global unicast, 2000::/3.
    return b[0] & 0xe0 == 0x20;
  }

  bool _isPublicV4(List<int> b) =>
      !(b[0] == 0 ||
          b[0] == 10 ||
          b[0] == 127 ||
          b[0] >= 224 ||
          (b[0] == 100 && b[1] >= 64 && b[1] < 128) ||
          (b[0] == 169 && b[1] == 254) ||
          (b[0] == 172 && b[1] >= 16 && b[1] < 32) ||
          (b[0] == 192 && b[1] == 168));
}

/// What the three adapters share: asking an API for JSON and fetching files.
abstract class RestProvider extends GitProvider {
  RestProvider(super.web, super.transport, {required this.api, this.token});

  final Uri api;
  final String? token;

  /// The headers that prove who is asking.
  Map<String, String> get auth;

  Map<String, String> get headers => const {'accept': 'application/json'};

  Uri endpoint(String path) => Uri.parse('$api$path');

  Future<http.StreamedResponse> get(
    Uri url, {
    Map<String, String> extra = const {},
    String method = 'GET',
  }) async {
    final response = await transport.send(
      url,
      trusted: api,
      method: method,
      headers: {...headers, ...extra},
      secret: token == null ? const {} : auth,
    );
    final status = response.statusCode;
    if (status == 200 || status == 304) return response;
    unawaited(response.stream.drain<void>());
    final limited =
        status == 429 ||
        (status == 403 && response.headers['x-ratelimit-remaining'] == '0');
    throw ProviderException(
      limited
          ? '${api.host} limits how often it can be asked. A token raises the '
                'limit.'
          : status == 404
          ? 'Not found on ${api.host}.'
          : '${api.host} answered with error $status.',
      notFound: status == 404,
    );
  }

  Future<Object?> json(http.StreamedResponse response) async {
    try {
      return jsonDecode(utf8.decode(await transport.bytes(response)));
    } on FormatException {
      throw ProviderException('${api.host} sent an answer that is not JSON.');
    }
  }

  Future<String?> text(Uri url, {Map<String, String> extra = const {}}) async {
    try {
      final response = await get(url, extra: extra);
      return utf8.decode(
        await transport.bytes(response, limit: 64 * 1024),
        allowMalformed: true,
      );
    } on ProviderException catch (error) {
      if (error.notFound) return null;
      rethrow;
    }
  }

  @override
  Future<http.StreamedResponse> open(String address) async {
    // The token goes along only if the file is on the provider itself.
    final url = Uri.parse(address);
    final response = await transport.send(
      url,
      trusted: api.host == url.host ? api : web,
      headers: const {'accept': 'application/octet-stream'},
      secret: token == null ? const {} : auth,
    );
    if (response.statusCode != 200) {
      unawaited(response.stream.drain<void>());
      throw ProviderException(
        'The file could not be downloaded (error ${response.statusCode}).',
      );
    }
    return response;
  }

  @override
  Future<void> download(
    ProviderAsset asset,
    File target, {
    required int limit,
  }) async => transport.save(await open(asset.url), target, limit: limit);
}
