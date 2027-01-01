/// The settings the server needs to start. Everything else is changed in the
/// admin area (spec 010).
final class Config {
  const Config({
    required this.url,
    this.dataDir = 'data',
    this.port = 8080,
    this.trustProxy = false,
  });

  factory Config.fromEnvironment(Map<String, String> environment) {
    final url = Uri.tryParse(environment['APPORIUM_URL'] ?? '');
    if (url == null || !(url.isScheme('http') || url.isScheme('https'))) {
      throw const FormatException(
        'Set APPORIUM_URL to the web address of this server, '
        'such as https://apps.example.org.',
      );
    }
    final port = int.tryParse(environment['APPORIUM_PORT'] ?? '8080');
    if (port == null || port < 0 || port > 65535) {
      throw const FormatException('APPORIUM_PORT is not a port number.');
    }
    return Config(
      url: url,
      dataDir: environment['APPORIUM_DATA_DIR'] ?? 'data',
      port: port,
      trustProxy: environment['APPORIUM_TRUST_PROXY'] == 'true',
    );
  }

  /// The address people reach the server at.
  final Uri url;

  /// The one folder to back up.
  final String dataDir;

  final int port;

  /// Whether a reverse proxy in front of the server says, in
  /// `X-Forwarded-For`, who is asking.
  final bool trustProxy;
}
