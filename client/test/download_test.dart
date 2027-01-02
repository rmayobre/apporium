import 'dart:io';

import 'package:apporium_client/src/install/download.dart';
import 'package:apporium_shared/client.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory folder;
  final bytes = List.generate(5000, (i) => i % 251);
  final digest = '${sha256.convert(bytes)}';
  late List<http.BaseRequest> requests;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('apporium-dl-');
    addTearDown(() => folder.deleteSync(recursive: true));
    requests = [];
  });

  Future<String> fetch({String? sum, int? size, int status = 200}) {
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response.bytes(bytes, status);
    });
    return downloadFile(
      client,
      Uri.parse('https://example.org/a.apk'),
      folder: folder.path,
      sha256: sum ?? digest,
      size: size ?? bytes.length,
      headers: {'authorization': 'Bearer t'},
    );
  }

  test('keeps a file that matches its checksum', () async {
    final path = await fetch();
    expect(File(path).readAsBytesSync(), bytes);
    expect(requests.single.headers['authorization'], 'Bearer t');
  });

  test('refuses and deletes a file that does not match', () async {
    for (final wrong in [
      () => fetch(sum: '00' * 32),
      () => fetch(size: bytes.length - 1),
      () => fetch(size: bytes.length + 1),
    ]) {
      await expectLater(
        wrong(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.error.code,
            'code',
            'checksum-mismatch',
          ),
        ),
      );
      expect(folder.listSync(), isEmpty);
    }
  });

  test('says when the file is not there', () async {
    await expectLater(fetch(status: 404), throwsA(isA<ApiException>()));
    expect(folder.listSync(), isEmpty);
  });
}
