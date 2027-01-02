import 'dart:io';

import 'package:test/test.dart';

import 'support/openapi.dart';

void main() {
  test('openapi.yaml lists exactly the routes the server has', () {
    final prefixes = {
      'apiPrefix': '/api/v1',
      'base': '/api/v1/manage',
      'admin': '/api/v1/admin',
    };
    final route = RegExp(
      r"\.\.(get|post|put|patch|delete)\(\s*'\$(apiPrefix|base|admin)([^']*)'",
    );
    final served = {
      for (final file in Directory('lib/src/routes').listSync())
        for (final match in route.allMatches((file as File).readAsStringSync()))
          '${match[1]} ${prefixes[match[2]]}'
              '${match[3]!.replaceAllMapped(RegExp('<(\\w+)>'), (m) => '{${m[1]}}')}',
    };
    final described = {
      for (final MapEntry(key: path, value: operations)
          in OpenApi.instance.paths.entries)
        for (final method in (operations! as Map<String, Object?>).keys)
          '$method $path',
    };
    expect(served.difference(described), isEmpty, reason: 'not described');
    expect(described.difference(served), isEmpty, reason: 'not served');
  });
}
