import 'dart:io';

import 'package:apporium_shared/client.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:http/http.dart' as http;

const _mismatch = ApiException(
  0,
  ApiError(
    code: 'checksum-mismatch',
    message:
        'The downloaded file is not the one the server checked, so it was '
        'not installed.',
  ),
);

const _failed = ApiException(
  0,
  ApiError(code: 'download-failed', message: 'The download did not work.'),
);

/// Downloads a file into [folder] and returns its path. It is kept only if it
/// is exactly the file the server recorded (spec 006).
Future<String> downloadFile(
  http.Client client,
  Uri url, {
  required String folder,
  required String sha256,
  required int size,
  Map<String, String> headers = const {},
}) async {
  final file = File('$folder/$sha256.apk');
  final sink = file.openWrite();
  var done = false;
  try {
    final response = await client
        .send(http.Request('GET', url)..headers.addAll(headers))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw _failed;
    var received = 0;
    final digest = await crypto.sha256
        .bind(
          response.stream.timeout(const Duration(seconds: 60)).map((chunk) {
            received += chunk.length;
            // Stops a file that would fill the phone.
            if (received > size) throw _mismatch;
            sink.add(chunk);
            return chunk;
          }),
        )
        .first;
    if (received != size || '$digest' != sha256) throw _mismatch;
    done = true;
    return file.path;
  } on ApiException {
    rethrow;
  } on Exception {
    throw _failed;
  } finally {
    await sink.close();
    if (!done && file.existsSync()) file.deleteSync();
  }
}
