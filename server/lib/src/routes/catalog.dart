import 'dart:async';
import 'dart:convert';

import 'package:apporium_shared/apporium_shared.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../accounts.dart';
import '../catalog/catalog.dart';
import '../database.dart';
import '../http.dart';
import 'common.dart';
import 'views.dart';

const _mostListeners = 1000;

Map<String, Object?> suggestionJson(Suggestion suggestion) => {
  'id': suggestion.id,
  'url': suggestion.url,
  'status': suggestion.status,
  'createdAt': time(suggestion.createdAt),
};

/// Browsing, downloading, suggesting, reporting and live messages.
void catalogRoutes(Router router, Auth auth, Views views) {
  final catalog = views.catalog;
  var listeners = 0;

  Future<Account?> who(Request request) async =>
      (await auth.optional(request))?.account;

  router
    ..get('$apiPrefix/apps', (Request request) async {
      final account = await who(request);
      return json([
        for (final (listing, repository) in await views.allVisible(account))
          (await views.app(listing, repository, newestOnly: true)).toJson(),
      ]);
    })
    ..get('$apiPrefix/apps/<id>', (Request request, String id) async {
      final (listing, repository) = await views.visible(await who(request), id);
      return json(
        (await views.app(listing, repository, newestOnly: false)).toJson(),
      );
    })
    // Private files only. Public ones come straight from the provider.
    ..get('$apiPrefix/apps/<id>/download', (Request request, String id) async {
      final (listing, repository) = await views.visible(await who(request), id);
      final tag = request.url.queryParameters['tag'];
      final name = request.url.queryParameters['file'];
      const missing = Refused(404, 'not-found', 'No such file.');
      if (!repository.private || tag == null || name == null) throw missing;
      if (listing.unsafeReason != null) {
        throw const Refused(403, 'unsafe', 'This app is marked as unsafe.');
      }
      final published = (await catalog.releasesOf(id))
          .any((r) => r.tag == tag && r.heldFor.isEmpty);
      if (!published) throw missing;
      final file = (await catalog.filesOf(
        id,
        tag,
      )).where((f) => f.name == name).firstOrNull;
      if (file == null) throw missing;

      final download = await catalog.fetch(listing, file);
      return Response.ok(
        download.content,
        headers: {
          'content-type': 'application/vnd.android.package-archive',
          'cache-control': 'no-store',
          'content-length': ?download.length?.toString(),
        },
      );
    })
    ..post('$apiPrefix/apps/<id>/reports', (Request request, String id) async {
      final signed = await auth.signedIn(request);
      await views.visible(signed.account, id);
      final body = await readJson(request);
      await views.community.report(
        id,
        signed.account.id,
        field(body, 'reason'),
      );
      return noContent();
    })
    ..get('$apiPrefix/suggestions', (Request request) async {
      final signed = await auth.signedIn(request);
      return json([
        for (final s in await catalog.suggestionsBy(signed.account.id))
          suggestionJson(s),
      ]);
    })
    ..post('$apiPrefix/suggestions', (Request request) async {
      final signed = await auth.signedIn(request);
      final body = await readJson(request);
      return json(
        suggestionJson(
          await catalog.suggest(field(body, 'url'), by: signed.account.id),
        ),
        status: 201,
      );
    })
    // Server-sent events: only which app changed (spec 007).
    ..get('$apiPrefix/events', (Request request) async {
      final account = await who(request);
      if (listeners >= _mostListeners) {
        throw const Refused(503, 'busy', 'Too many clients are listening.');
      }

      late final StreamController<List<int>> events;
      StreamSubscription<Change>? changes;
      Timer? heartbeat;

      void send(String text) {
        if (!events.isClosed) events.add(utf8.encode(text));
      }

      Future<void> stop() async {
        listeners--;
        heartbeat?.cancel();
        await changes?.cancel();
      }

      events = StreamController<List<int>>(
        onListen: () {
          listeners++;
          changes = catalog.changes.listen((change) async {
            var allowed = !change.private;
            if (!allowed && account != null) {
              // Asked again, since the session or the access may have ended.
              try {
                final signed = await auth.optional(request);
                allowed = await views.maySee(
                  signed?.account,
                  change.listingId,
                  true,
                );
              } on Refused {
                await events.close();
              }
            }
            if (allowed) {
              send(
                'event: app-changed\n'
                'data: ${jsonEncode({'id': change.listingId})}\n\n',
              );
            }
          }, onDone: events.close);
          // Keeps proxies from closing a quiet connection.
          heartbeat = Timer.periodic(
            const Duration(seconds: 30),
            (_) => send(':\n\n'),
          );
          send(':\n\n');
        },
        onCancel: stop,
      );

      return Response.ok(
        events.stream,
        headers: {
          'content-type': 'text/event-stream',
          'cache-control': 'no-store',
          'x-accel-buffering': 'no',
        },
        context: {'shelf.io.buffer_output': false},
      );
    });
}
