import 'dart:convert';
import 'dart:io';

import 'package:apporium_server/apporium_server.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Answers like GitHub, GitLab, Gitea and Forgejo, from what a test puts in
/// it. Nothing leaves the machine.
class FakeProvider {
  /// Answers by full address.
  final answers = <String, http.Response Function(http.BaseRequest)>{};
  final requests = <http.BaseRequest>[];

  late final transport = Transport(
    MockClient.streaming((request, _) async {
      requests.add(request);
      final response =
          answers['${request.url}']?.call(request) ??
          http.Response('{"message":"Not Found"}', 404);
      return http.StreamedResponse(
        Stream.value(response.bodyBytes),
        response.statusCode,
        headers: response.headers,
      );
    }),
    // Every other host counts as being on the internet.
    lookup: (host) async => [
      InternetAddress(
        host.endsWith('.internal') ? '10.0.0.7' : '93.184.216.34',
      ),
    ],
  );

  void json(String url, Object? body, {String? etag}) {
    answers[url] = (request) =>
        etag != null && request.headers['if-none-match'] == etag
        ? http.Response('', 304)
        : http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            200,
            headers: {'etag': ?etag},
          );
  }

  void text(String url, String body) =>
      answers[url] = (_) => http.Response(body, 200);

  void file(String url, String fixture) {
    final bytes = File('test/fixtures/apk/$fixture').readAsBytesSync();
    answers[url] = (_) => http.Response.bytes(bytes, 200);
  }

  int count(String url) => requests.where((r) => '${r.url}' == url).length;
}
