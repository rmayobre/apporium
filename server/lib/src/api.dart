import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'accounts.dart';
import 'catalog/catalog.dart';
import 'catalog/community.dart';
import 'routes/accounts.dart';
import 'routes/catalog.dart';
import 'routes/common.dart';
import 'routes/manage.dart';
import 'routes/views.dart';

/// The routes under `/api/v1`, as `openapi.yaml` describes them.
Handler apiHandler(
  AccountService accounts,
  Catalog catalog,
  Community community, {
  required Uri publicUrl,
  required bool trustProxy,
}) {
  final auth = Auth(accounts);
  final views = Views(catalog, community, publicUrl);
  final router = Router(
    notFoundHandler: (_) =>
        throw const Refused(404, 'not-found', 'No such address.'),
  );
  accountRoutes(router, auth, catalog, community, trustProxy: trustProxy);
  catalogRoutes(router, auth, views);
  manageRoutes(router, auth, views);
  return router.call;
}

const _cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-methods': 'GET, POST, PUT, PATCH, DELETE',
  'access-control-allow-headers': 'authorization, content-type',
  'access-control-max-age': '86400',
};

/// Lets a web client from another server call the API (spec 002). It is safe
/// for any origin, because a session is a header a page must know, never a
/// cookie the browser adds by itself.
Middleware allowOtherOrigins() =>
    (inner) => (request) async {
      if (!request.url.path.startsWith('api/')) return inner(request);
      if (request.method == 'OPTIONS') return Response(204, headers: _cors);
      final response = await inner(request);
      return response.change(headers: _cors);
    };
