import 'package:apporium_shared/apporium_shared.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../accounts.dart';
import '../catalog/catalog.dart';
import '../database.dart';
import '../http.dart';
import '../providers/provider.dart';
import 'catalog.dart';
import 'common.dart';
import 'views.dart';

const _limits = {
  'name': 80,
  'summary': 200,
  'description': 8000,
  'category': 40,
};

/// What curators do with apps, and what only the admin does with providers and
/// access.
void manageRoutes(Router router, Auth auth, Views views) {
  final catalog = views.catalog;
  final community = views.community;
  const base = '$apiPrefix/manage';
  const admin = '$apiPrefix/admin';

  /// A curator works only on apps they can see.
  Future<Signed> curatorOf(Request request, String listingId) async {
    final signed = await auth.curator(request);
    await views.visible(signed.account, listingId);
    return signed;
  }

  Future<Map<String, Object?>> managed(
    Listing listing,
    Repository repository,
  ) async => {
    'id': listing.id,
    'appId': listing.appId,
    'name': listing.name,
    'private': repository.private,
    'filePattern': listing.filePattern,
    'unsafeReason': listing.unsafeReason,
    'lastCheckedAt': switch (repository.lastCheckedAt) {
      null => null,
      final at => time(at),
    },
    'lastError': repository.lastError,
    'held': (await catalog.releasesOf(listing.id))
        .where((r) => r.heldFor.isNotEmpty)
        .length,
  };

  Future<Response> added(List<Listing> listings) async => json([
    for (final l in listings) await managed(l, await catalog.repositoryOf(l)),
  ], status: 201);

  String? httpsUrl(String? value) {
    if (value == null) return null;
    final url = Uri.tryParse(value);
    if (url == null || !url.isScheme('https') || url.host.isEmpty) {
      throw const Refused(400, 'url-invalid', 'Use an https address.');
    }
    return '$url';
  }

  Details detailsIn(Map<String, Object?> body) {
    String? text(String name) {
      final value = optionalField(body, name)?.trim();
      if (value != null && (value.isEmpty || value.length > _limits[name]!)) {
        throw badRequest;
      }
      return value;
    }

    return (
      name: text('name'),
      summary: text('summary'),
      description: text('description'),
      category: text('category'),
      iconUrl: httpsUrl(optionalField(body, 'iconUrl')),
      screenshots: body['screenshots'] == null
          ? null
          : [
              for (final s in strings(body, 'screenshots').take(10))
                httpsUrl(s)!,
            ],
      liveUrl: optionalField(body, 'webUrl'),
    );
  }

  Map<String, Object?> providerJson(Provider provider) => {
    'id': provider.id,
    'kind': provider.kind,
    'url': provider.url,
    // The token itself is never shown again (spec 006).
    'hasToken': provider.token != null,
    'builtIn': builtInProviders.any((p) => p.id == provider.id),
  };

  router
    ..get('$base/suggestions', (Request request) async {
      await auth.curator(request);
      return json([
        for (final s in await catalog.suggestions()) suggestionJson(s),
      ]);
    })
    ..post('$base/suggestions/<id>/approve', (
      Request request,
      String id,
    ) async {
      final signed = await auth.curator(request);
      return added(
        await catalog.approve(
          id,
          allowPrivate: signed.account.role == Role.admin.name,
        ),
      );
    })
    ..post('$base/suggestions/<id>/reject', (Request request, String id) async {
      await auth.curator(request);
      await catalog.reject(id);
      return noContent();
    })
    ..get('$base/apps', (Request request) async {
      final signed = await auth.curator(request);
      return json([
        for (final (l, r) in await views.allVisible(signed.account))
          await managed(l, r),
      ]);
    })
    ..post('$base/apps', (Request request) async {
      final signed = await auth.curator(request);
      final body = await readJson(request);
      return added(
        await catalog.add(
          field(body, 'url'),
          liveUrl: optionalField(body, 'webUrl'),
          allowPrivate: signed.account.role == Role.admin.name,
        ),
      );
    })
    ..patch('$base/apps/<id>', (Request request, String id) async {
      await curatorOf(request, id);
      final body = await readJson(request);
      final details = detailsIn(body);
      if (body.containsKey('filePattern')) {
        final pattern = optionalField(body, 'filePattern');
        if (pattern != null && pattern.length > 200) throw badRequest;
        await catalog.setFilePattern(id, pattern);
      }
      await catalog.edit(id, details);
      return noContent();
    })
    ..delete('$base/apps/<id>', (Request request, String id) async {
      await curatorOf(request, id);
      await catalog.remove(id);
      return noContent();
    })
    ..post('$base/apps/<id>/check', (Request request, String id) async {
      await curatorOf(request, id);
      final listing = await catalog.listing(id);
      await catalog.check(listing.repositoryId);
      return json(await managed(listing, await catalog.repositoryOf(listing)));
    })
    ..put('$base/apps/<id>/unsafe', (Request request, String id) async {
      await curatorOf(request, id);
      final body = await readJson(request);
      await community.markUnsafe(id, field(body, 'reason'));
      return noContent();
    })
    ..delete('$base/apps/<id>/unsafe', (Request request, String id) async {
      await curatorOf(request, id);
      await community.clearUnsafe(id);
      return noContent();
    })
    ..get('$base/held', (Request request) async {
      final signed = await auth.curator(request);
      final seen = {
        for (final (l, _) in await views.allVisible(signed.account)) l.id,
      };
      return json([
        for (final (:listing, :release) in await catalog.held())
          if (seen.contains(listing.id))
            {
              'listingId': listing.id,
              'appName': listing.name,
              'tag': release.tag,
              'reasons': release.heldFor,
              'publishedAt': time(release.publishedAt),
            },
      ]);
    })
    ..post('$base/apps/<id>/release-held', (Request request, String id) async {
      await curatorOf(request, id);
      final body = await readJson(request);
      await catalog.releaseHeld(id, field(body, 'tag'));
      return noContent();
    })
    ..get('$base/reports', (Request request) async {
      final signed = await auth.curator(request);
      final seen = {
        for (final (l, _) in await views.allVisible(signed.account)) l.id: l,
      };
      final names = {
        for (final a in await auth.accounts.all()) a.id: a.username,
      };
      return json([
        for (final r in await community.reports())
          if (seen[r.listingId] case final listing?)
            {
              'id': r.id,
              'listingId': listing.id,
              'appName': listing.name,
              'username': names[r.accountId],
              'reason': r.reason,
              'createdAt': time(r.createdAt),
            },
      ]);
    })
    ..delete('$base/reports/<id>', (Request request, String id) async {
      final signed = await auth.curator(request);
      final report = (await community.reports())
          .where((r) => r.id == id)
          .firstOrNull;
      if (report == null) {
        throw const Refused(404, 'not-found', 'No such report.');
      }
      await views.visible(signed.account, report.listingId);
      await community.closeReport(id);
      return noContent();
    })
    ..get('$admin/providers', (Request request) async {
      await auth.admin(request);
      return json([for (final p in await catalog.providers()) providerJson(p)]);
    })
    ..post('$admin/providers', (Request request) async {
      await auth.admin(request);
      final body = await readJson(request);
      final kind =
          ProviderKind.values.asNameMap()[field(body, 'kind')] ??
          (throw badRequest);
      return json(
        providerJson(await catalog.addProvider(kind, field(body, 'url'))),
        status: 201,
      );
    })
    ..delete('$admin/providers/<id>', (Request request, String id) async {
      await auth.admin(request);
      await catalog.removeProvider(id);
      return noContent();
    })
    ..put('$admin/providers/<id>/token', (Request request, String id) async {
      await auth.admin(request);
      final token = field(await readJson(request), 'token').trim();
      if (token.isEmpty) throw badRequest;
      await catalog.setToken(id, token);
      return noContent();
    })
    ..delete('$admin/providers/<id>/token', (Request request, String id) async {
      await auth.admin(request);
      await catalog.setToken(id, null);
      return noContent();
    })
    ..get('$admin/apps/<id>/access', (Request request, String id) async {
      await auth.admin(request);
      await catalog.listing(id);
      return json({'accounts': await community.grantedAccounts(id)});
    })
    ..put('$admin/apps/<id>/access/<account>', (
      Request request,
      String id,
      String account,
    ) async {
      await auth.admin(request);
      await community.grant(id, account);
      return noContent();
    })
    ..delete('$admin/apps/<id>/access/<account>', (
      Request request,
      String id,
      String account,
    ) async {
      await auth.admin(request);
      await community.revoke(id, account);
      return noContent();
    });
}
