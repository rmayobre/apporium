import 'package:http/http.dart' as http;

/// A browser installs no Android files.
Future<String> downloadFile(
  http.Client client,
  Uri url, {
  required String folder,
  required String sha256,
  required int size,
  Map<String, String> headers = const {},
}) => throw UnsupportedError('No downloads in a browser.');
