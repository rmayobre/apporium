import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

typedef Json = Map<String, Object?>;

/// `openapi.yaml`, used to check every answer the tests get (spec 011). It
/// knows only the parts of JSON Schema the file uses.
class OpenApi {
  OpenApi._(this.document);

  static final instance = OpenApi._(
    jsonDecode(jsonEncode(loadYaml(File('openapi.yaml').readAsStringSync())))
        as Json,
  );

  final Json document;

  Json get paths => document['paths']! as Json;

  /// The operation a request is for, or null if the file has none.
  Json? operation(String method, String path) {
    final asked = path.split('/');
    Json? found;
    for (final MapEntry(:key, :value) in paths.entries) {
      final parts = key.split('/');
      if (parts.length != asked.length) continue;
      var matches = true;
      for (var i = 0; i < parts.length; i++) {
        if (!parts[i].startsWith('{') && parts[i] != asked[i]) matches = false;
      }
      final operation = (value! as Json)[method.toLowerCase()];
      // A path without placeholders wins over one with.
      if (matches && operation != null && (found == null || key == path)) {
        found = operation as Json;
      }
    }
    return found;
  }

  /// Fails the test if the answer is not one the file describes.
  void check(String method, String path, int status, String type, String body) {
    final described = operation(method, path);
    // Addresses the file does not have must answer with an error.
    final responses = described?['responses'] as Json?;
    final response =
        (responses?['$status'] ?? (status >= 400 ? _error : null)) as Json?;
    expect(response, isNotNull, reason: '$method $path answered $status');
    final content = response!['content'] as Json?;
    if (content == null) {
      expect(body, isEmpty, reason: '$method $path has no body');
      return;
    }
    final media = type.split(';').first;
    expect(content.keys, contains(media), reason: '$method $path');
    if (media == 'application/json') {
      final schema = (content[media]! as Json)['schema']! as Json;
      final problem = validate(jsonDecode(body), schema, 'body');
      expect(problem, isNull, reason: '$method $path $status: $body');
    }
  }

  static const _error = {
    'content': {
      'application/json': {
        'schema': {r'$ref': '#/components/schemas/Error'},
      },
    },
  };

  /// What is wrong with [value], or null.
  String? validate(Object? value, Json schema, String at) {
    final ref = schema[r'$ref'] as String?;
    if (ref != null) {
      final schemas = (document['components']! as Json)['schemas']! as Json;
      return validate(value, schemas[ref.split('/').last]! as Json, at);
    }
    final anyOf = schema['anyOf'] as List<Object?>?;
    if (anyOf != null) {
      return anyOf.any((s) => validate(value, s! as Json, at) == null)
          ? null
          : '$at matches nothing';
    }
    final types = switch (schema['type']) {
      final String type => [type],
      final List<Object?> list => list.cast<String>(),
      _ => const <String>[],
    };
    bool isA(String type) => switch (type) {
      'null' => value == null,
      'string' => value is String,
      'integer' => value is int,
      'boolean' => value is bool,
      'array' => value is List<Object?>,
      'object' => value is Json,
      _ => false,
    };
    if (types.isNotEmpty && !types.any(isA)) return '$at is not $types';
    final allowed = schema['enum'] as List<Object?>?;
    if (allowed != null && !allowed.contains(value)) return '$at is not listed';
    if (value is List<Object?> && schema['items'] != null) {
      for (final item in value) {
        final problem = validate(item, schema['items']! as Json, '$at[]');
        if (problem != null) return problem;
      }
    }
    if (value is Json && schema['properties'] != null) {
      final properties = schema['properties']! as Json;
      for (final name in (schema['required'] as List<Object?>? ?? const [])) {
        if (!value.containsKey(name)) return '$at.$name is missing';
      }
      for (final MapEntry(:key, value: item) in value.entries) {
        final property = properties[key] as Json?;
        if (property == null) return '$at.$key is not described';
        final problem = validate(item, property, '$at.$key');
        if (problem != null) return problem;
      }
    }
    return null;
  }
}
