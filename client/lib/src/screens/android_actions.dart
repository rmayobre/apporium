import 'package:apporium_shared/client.dart';
import 'package:material_ui/material_ui.dart';

import '../common.dart';
import '../install/library.dart';
import '../scope.dart';
import '../servers.dart';

/// Installs or updates, after what has to be asked first. An update that wants
/// new access says so, and can be skipped (spec 006).
Future<void> installOrUpdate(
  BuildContext context,
  ServerConnection server,
  CatalogApp app,
  Choice choice,
) async {
  final library = Scope.of(context).library!;
  final file = choice.file!;
  if (!await library.installer.canInstall()) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: const Text(
          'Android needs your permission before Apporium can install apps. '
          'Allow it in the settings, then try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialog);
              library.installer.openInstallSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    return;
  }
  final wanted = library.newPermissions(app.appId!, file);
  if (wanted.isNotEmpty) {
    if (!context.mounted) return;
    final answer = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${app.name} asks for new access'),
        content: SingleChildScrollView(child: Text(wanted.join('\n'))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Skip this version'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    final record = library.records[app.appId];
    if (answer == false && record != null) {
      await library.skip(record, file.versionCode);
    }
    if (answer != true) return;
  }
  if (!context.mounted) return;
  await attempt(
    context,
    () => library.install(server, app, choice.release!, file),
  );
}

/// The buttons of an app's page on a phone.
class AndroidActions extends StatelessWidget {
  const AndroidActions({
    super.key,
    required this.server,
    required this.app,
    required this.onUnsafe,
  });

  final ServerConnection server;
  final CatalogApp app;
  final VoidCallback onUnsafe;

  @override
  Widget build(BuildContext context) {
    final scope = Scope.of(context);
    final library = scope.library!;
    final appId = app.appId!;
    final phone = library.device;
    if (phone == null) return const LinearProgressIndicator();
    final installed = library.installed(appId);
    final record = library.records[appId];
    final choice = choose(app, phone);
    final file = choice.file;
    final known = scope.servers.byUrl(server.url) != null;

    Widget install(String label) => FilledButton(
      style: app.unsafe == null
          ? null
          : FilledButton.styleFrom(
              backgroundColor: Theme.of(context).disabledColor,
            ),
      // An unsafe app has no download, so the button only says why.
      onPressed: app.unsafe != null
          ? onUnsafe
          : () => installOrUpdate(context, server, app, choice),
      child: Text(label),
    );

    final children = <Widget>[];
    if (library.busy.contains(appId)) {
      children.addAll(const [Text('Installing'), LinearProgressIndicator()]);
    } else if (!known) {
      // A link must not be able to install from a server the person never
      // chose.
      children.add(
        FilledButton(
          onPressed: () =>
              attempt(context, () => scope.servers.add(server.url)),
          child: Text('Add ${server.name} to install'),
        ),
      );
    } else if (installed == null) {
      if (choice.problem case final problem?) {
        children.add(Text(problem));
      } else if (file != null || app.unsafe != null) {
        children.add(install('Install'));
      }
    } else {
      children.add(
        Wrap(
          spacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: () => library.installer.launch(appId),
              child: const Text('Open'),
            ),
            TextButton(
              onPressed: () => library.uninstall(appId),
              child: const Text('Uninstall'),
            ),
          ],
        ),
      );
      final newer = file != null && file.versionCode > installed.versionCode;
      if (record == null) {
        children.add(
          const Text(
            'This app was installed another way, so Apporium does not '
            'update it.',
          ),
        );
      } else if (record.server != server.url) {
        final offer = library
            .others(record)
            .where((o) => o.server.url == server.url)
            .firstOrNull;
        children.add(Text('Updates come from ${_host(record.server)}.'));
        if (offer != null) {
          children.add(
            TextButton(
              onPressed: () => library.switchServer(record, offer),
              child: Text('Get updates from ${server.name}'),
            ),
          );
        }
      } else if (newer && !sameKey(installed, file)) {
        children.add(
          const Text(
            'The new version is signed with another key, so Android cannot '
            'update this app. Uninstall it first, then install it again.',
          ),
        );
      } else if (newer) {
        children.add(install('Update'));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

String _host(String url) => url.replaceFirst(RegExp('^https?://'), '');
