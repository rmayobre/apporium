import 'dart:async';

import 'package:apporium_shared/client.dart';
import 'package:flutter/foundation.dart';

import 'servers.dart';

/// One server's listing of an app.
typedef Offer = ({ServerConnection server, CatalogApp app});

/// An app as the combined store shows it: once, however many servers list it.
class StoreApp {
  StoreApp(this.offers);

  final List<Offer> offers;

  /// The listing shown in lists. The person picks another on the app's page.
  CatalogApp get app => offers.first.app;
}

/// The apps of every server, kept up to date while the client is open
/// (specs 007 and 009). All loading happens here, outside the widgets.
class Catalog extends ChangeNotifier {
  Catalog(this._servers, {this.live = true}) {
    _servers.addListener(_serversChanged);
    _serversChanged();
  }

  final Servers _servers;

  /// Whether to keep a live connection to each server.
  final bool live;

  final _apps = <String, List<CatalogApp>>{};

  /// What went wrong, per server address.
  final errors = <String, String>{};
  final _seen = <String, String?>{};
  final _listening = <String, StreamSubscription<String>>{};
  final _retries = <String, Timer>{};
  int _loading = 0;
  bool _disposed = false;

  bool get loading => _loading > 0;

  List<StoreApp> get apps {
    final combined = <String, List<Offer>>{};
    for (final server in _servers.all) {
      for (final app in _apps[server.url] ?? const <CatalogApp>[]) {
        // The same package, or the same web app, is the same app.
        final key = app.appId ?? app.webUrl ?? app.repositoryUrl;
        (combined[key] ??= []).add((server: server, app: app));
      }
    }
    return [for (final offers in combined.values) StoreApp(offers)]..sort(
      (a, b) => a.app.name.toLowerCase().compareTo(b.app.name.toLowerCase()),
    );
  }

  Future<void> refresh() =>
      Future.wait([for (final s in _servers.all) _load(s)]);

  /// Loads the servers that are new, or where the person signed in or out.
  void _serversChanged() {
    final urls = {for (final s in _servers.all) s.url};
    for (final url in _seen.keys.toList()) {
      if (urls.contains(url)) continue;
      _stop(url);
      _seen.remove(url);
      _apps.remove(url);
      errors.remove(url);
    }
    for (final server in _servers.all) {
      if (_seen.containsKey(server.url) &&
          _seen[server.url] == server.api.token) {
        continue;
      }
      _seen[server.url] = server.api.token;
      _stop(server.url);
      unawaited(_load(server));
      if (live) _listen(server);
    }
    _notify();
  }

  Future<void> _load(ServerConnection server) async {
    _loading++;
    _notify();
    try {
      _apps[server.url] = await server.api.apps();
      errors.remove(server.url);
    } on ApiException catch (error) {
      if (error.error.code == 'not-signed-in') {
        // The session ended. Browse without it.
        await _servers.forget(server);
      } else {
        errors[server.url] = error.error.message;
      }
    } finally {
      _loading--;
      _notify();
    }
  }

  void _listen(ServerConnection server) {
    void again() {
      if (_disposed) return;
      _retries[server.url] = Timer(const Duration(seconds: 30), () {
        // Changes may have been missed while the connection was down.
        unawaited(_load(server));
        _listen(server);
      });
    }

    _listening[server.url] = server.api.changes().listen(
      // The message only says which app, and the list is small enough to
      // fetch whole.
      (_) => unawaited(_load(server)),
      onError: (Object _) => again(),
      onDone: again,
      cancelOnError: true,
    );
  }

  void _stop(String url) {
    unawaited(_listening.remove(url)?.cancel());
    _retries.remove(url)?.cancel();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _servers.removeListener(_serversChanged);
    _seen.keys.toList().forEach(_stop);
    super.dispose();
  }
}
