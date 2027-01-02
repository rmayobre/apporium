import 'dart:async';

import 'package:apporium_shared/client.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog.dart';
import '../common.dart';
import '../install/library.dart';
import '../scope.dart';
import 'android_actions.dart';

void _open(BuildContext context, String server, String listing) => context.go(
  Uri(
    path: '/app',
    queryParameters: {'server': server, 'id': listing},
  ).toString(),
);

/// Installed apps, waiting updates, and what an account had elsewhere
/// (spec 009).
class MyAppsScreen extends StatelessWidget {
  const MyAppsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = Scope.of(context);
    final library = scope.library!;
    return Scaffold(
      appBar: AppBar(title: const Text('My apps')),
      body: ListenableBuilder(
        listenable: Listenable.merge([library, scope.catalog, scope.servers]),
        builder: (context, _) {
          final heading = Theme.of(context).textTheme.titleMedium;
          final records = library.records.values
              .where((r) => library.installed(r.appId) != null)
              .toList();
          final updates = [
            for (final record in records)
              if (library.update(record) case final choice?) (record, choice),
          ];
          return PageBody(
            children: [
              if (updates.isNotEmpty) Text('Updates', style: heading),
              for (final (record, choice) in updates)
                ListTile(
                  title: Text(record.name),
                  subtitle: Text('Version ${choice.release!.tag}'),
                  trailing: library.busy.contains(record.appId)
                      ? const CircularProgressIndicator()
                      : FilledButton(
                          onPressed: () => installOrUpdate(
                            context,
                            scope.servers.byUrl(record.server)!,
                            library.listing(record)!,
                            choice,
                          ),
                          child: const Text('Update'),
                        ),
                  onTap: () => _open(context, record.server, record.listing),
                ),
              Text('Installed', style: heading),
              if (records.isEmpty)
                const Text('Apps you install with Apporium show here.'),
              for (final record in records) _installed(context, record),
              const _FromAccount(),
            ],
          );
        },
      ),
    );
  }

  Widget _installed(BuildContext context, Record record) {
    final library = Scope.of(context).library!;
    final orphaned = library.orphaned(record);
    final unsafe = library.listing(record)?.unsafe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(record.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Version ${library.installed(record.appId)!.versionName}'),
              if (orphaned) const Text('No longer updated'),
              if (unsafe != null) Text('Unsafe: ${unsafe.reason}'),
            ],
          ),
          trailing: TextButton(
            onPressed: () => library.installer.launch(record.appId),
            child: const Text('Open'),
          ),
          onTap: orphaned
              ? null
              : () => _open(context, record.server, record.listing),
        ),
        if (orphaned)
          for (final offer in library.others(record))
            TextButton(
              onPressed: () => library.switchServer(record, offer),
              child: Text('Get updates from ${offer.server.name}'),
            ),
      ],
    );
  }
}

/// Apps the accounts remember that are not on this phone (spec 004).
class _FromAccount extends StatelessWidget {
  const _FromAccount();

  @override
  Widget build(BuildContext context) {
    final scope = Scope.of(context);
    final signedIn = scope.servers.all.where((s) => s.signedIn).toList();
    if (signedIn.isEmpty) return const SizedBox.shrink();
    return Loaded<List<(String, String)>>(
      key: ValueKey(signedIn.map((s) => s.url).join()),
      load: () async {
        final found = <(String, String)>[];
        for (final server in signedIn) {
          try {
            for (final appId in await server.api.installedApps()) {
              found.add((server.url, appId));
            }
          } on ApiException {
            // One server that does not answer must not hide the others.
          }
        }
        return found;
      },
      builder: (context, saved, _) {
        final missing = <Offer>[
          for (final (url, appId) in saved)
            if (scope.library!.installed(appId) == null)
              ?scope.catalog.apps
                  .expand((e) => e.offers)
                  .where((o) => o.server.url == url && o.app.appId == appId)
                  .firstOrNull,
        ];
        if (missing.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'From your account',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final offer in missing)
              ListTile(
                title: Text(offer.app.name),
                subtitle: Text(offer.server.name),
                onTap: () => _open(context, offer.server.url, offer.app.id),
              ),
          ],
        );
      },
    );
  }
}

/// Warns, once each time the app runs, about installed apps that have been
/// marked unsafe (spec 006).
class UnsafeWarnings extends StatefulWidget {
  const UnsafeWarnings({super.key, required this.child});

  final Widget child;

  @override
  State<UnsafeWarnings> createState() => _UnsafeWarningsState();
}

class _UnsafeWarningsState extends State<UnsafeWarnings> {
  final _warned = <String>{};
  Library? _library;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_library != null) return;
    _library = Scope.of(context).library!..addListener(_check);
    _check();
  }

  @override
  void dispose() {
    _library?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    for (final (record, app) in _library!.unsafe) {
      if (!_warned.add(record.appId)) continue;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_warn(record, app));
      });
    }
  }

  Future<void> _warn(Record record, CatalogApp app) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text('${app.name} is unsafe'),
      content: Text('Its curators marked it as unsafe: ${app.unsafe!.reason}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Keep it for now'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialog);
            unawaited(_library!.uninstall(record.appId));
          },
          child: const Text('Uninstall'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => widget.child;
}
