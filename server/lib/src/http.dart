import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';

import 'accounts.dart';

const _maximumBody = 16 * 1024;

const badRequest = Refused(400, 'bad-request', 'The request was not valid.');

Response json(Object? body, {int status = 200}) => Response(
  status,
  body: jsonEncode(body),
  headers: {
    'content-type': 'application/json; charset=utf-8',
    'cache-control': 'no-store',
  },
);

Future<String> readText(Request request, {int limit = _maximumBody}) async {
  final bytes = <int>[];
  await for (final chunk in request.read()) {
    bytes.addAll(chunk);
    if (bytes.length > limit) {
      throw const Refused(413, 'too-large', 'The request is too large.');
    }
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    throw badRequest;
  }
}

Future<Map<String, Object?>> readJson(
  Request request, {
  int limit = _maximumBody,
}) async {
  try {
    final body = jsonDecode(await readText(request, limit: limit));
    if (body is Map<String, Object?>) return body;
  } on FormatException {
    // Refused below.
  }
  throw badRequest;
}

/// The text in [body] under [name], which must be there.
String field(Map<String, Object?> body, String name) => switch (body[name]) {
  final String value => value,
  _ => throw badRequest,
};

/// The address asking. Behind a trusted proxy, it is the last one the proxy
/// added, since a client can make up the earlier ones.
String addressOf(Request request, {required bool trustProxy}) {
  final forwarded = request.headers['x-forwarded-for'];
  if (trustProxy && forwarded != null) return forwarded.split(',').last.trim();
  final connection = request.context['shelf.io.connection_info'];
  return connection is HttpConnectionInfo
      ? connection.remoteAddress.address
      : 'unknown';
}
