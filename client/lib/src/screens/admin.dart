import 'package:apporium_shared/client.dart';
import 'package:material_ui/material_ui.dart';

import '../common.dart';
import '../scope.dart';
import '../servers.dart';

typedef _Reload = Future<void> Function();

/// Runs an action, then shows what the server now says.
Future<void> _do(
  BuildContext context,
  _Reload reload,
  Future<void> Function() action,
) async {
  await attempt(context, action);
  await reload();
}

Widget _list<T>({
  required Future<List<T>> Function() load,
  required String empty,
  required Widget Function(BuildContext, T, _Reload) item,
  List<Widget> Function(BuildContext, _Reload)? actions,
}) => Loaded<List<T>>(
  load: load,
  builder: (context, items, reload) => PageBody(
    children: [
      if (actions != null) Wrap(spacing: 8, children: actions(context, reload)),
      if (items.isEmpty) Center(child: Text(empty)),
      for (final value in items) item(context, value, reload),
    ],
  ),
);

IconButton _icon(String tooltip, IconData icon, VoidCallback onPressed) =>
    IconButton(tooltip: tooltip, icon: Icon(icon), onPressed: onPressed);

/// The admin area, in the web client only. Curators see the parts their role
/// allows (spec 009).
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String? _chosen;

  @override
  Widget build(BuildContext context) {
    final servers = Scope.of(context).servers;
    return ListenableBuilder(
      listenable: servers,
      builder: (context, _) {
        final mine = servers.all.where((s) => s.isCurator).toList();
        if (mine.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Sign in as a curator or the admin.')),
          );
        }
        final server =
            mine.where((s) => s.url == _chosen).firstOrNull ?? mine.first;
        final tabs = <(String, Widget)>[
          ('Suggestions', _suggestions(server)),
          ('Reports', _reports(server)),
          ('Held', _held(server)),
          ('Apps', _apps(server)),
          if (server.isAdmin) ...[
            ('Accounts', _accounts(server)),
            ('Providers', _providers(server)),
            ('Server', _settings(server)),
          ],
        ];
        return DefaultTabController(
          key: ValueKey('${server.url} ${server.role}'),
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              title: mine.length == 1
                  ? Text('Admin: ${server.name}')
                  : DropdownButton<String>(
                      value: server.url,
                      items: [
                        for (final s in mine)
                          DropdownMenuItem(value: s.url, child: Text(s.name)),
                      ],
                      onChanged: (url) => setState(() => _chosen = url),
                    ),
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [for (final (name, _) in tabs) Tab(text: name)],
              ),
            ),
            body: TabBarView(children: [for (final (_, body) in tabs) body]),
          ),
        );
      },
    );
  }

  Widget _suggestions(ServerConnection server) => _list<SuggestionInfo>(
    load: server.api.waitingSuggestions,
    empty: 'No suggestions are waiting.',
    item: (context, s, reload) => ListTile(
      title: Text(s.url),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _icon(
            'Approve',
            Icons.check,
            () =>
                _do(context, reload, () => server.api.approveSuggestion(s.id)),
          ),
          _icon(
            'Reject',
            Icons.close,
            () => _do(context, reload, () => server.api.rejectSuggestion(s.id)),
          ),
        ],
      ),
    ),
  );

  Widget _reports(ServerConnection server) => _list<ReportInfo>(
    load: server.api.reports,
    empty: 'No reports.',
    item: (context, r, reload) => ListTile(
      title: Text('${r.appName}: ${r.reason}'),
      subtitle: Text('Reported by ${r.username}'),
      trailing: _icon(
        'Close report',
        Icons.done,
        () => _do(context, reload, () => server.api.closeReport(r.id)),
      ),
    ),
  );

  Widget _held(ServerConnection server) => _list<HeldReleaseInfo>(
    load: server.api.heldReleases,
    empty: 'No releases are held.',
    item: (context, h, reload) => ListTile(
      title: Text('${h.appName} ${h.tag}'),
      subtitle: Text(h.reasons.join(', ')),
      trailing: TextButton(
        onPressed: () async {
          final sure = await confirm(
            context,
            'Publish ${h.appName} ${h.tag}, and trust its signing key from '
            'now on?',
          );
          if (!sure || !context.mounted) return;
          await _do(
            context,
            reload,
            () => server.api.publishHeld(h.listingId, h.tag),
          );
        },
        child: const Text('Publish'),
      ),
    ),
  );

  Widget _apps(ServerConnection server) => _list<ManagedApp>(
    load: server.api.managedApps,
    empty: 'Nothing is listed yet.',
    actions: (context, reload) => [
      FilledButton(
        onPressed: () async {
          final answers = await ask(context, 'List a repository', [
            ('Repository address', ''),
            ('Web address, for a web app', ''),
          ]);
          if (answers == null || !context.mounted) return;
          await _do(
            context,
            reload,
            () => server.api.addApp(
              answers[0],
              webUrl: answers[1].isEmpty ? null : answers[1],
            ),
          );
        },
        child: const Text('Add app'),
      ),
    ],
    item: (context, app, reload) => ListTile(
      title: Text(app.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(app.appId ?? 'Web app'),
          if (app.private) const Text('Private'),
          if (app.held > 0) Text('${app.held} held'),
          if (app.unsafeReason case final reason?) Text('Unsafe: $reason'),
          if (app.lastError case final error?) Text(error),
        ],
      ),
      trailing: PopupMenuButton<Future<void> Function()>(
        tooltip: 'Actions for ${app.name}',
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: () =>
                _do(context, reload, () => server.api.checkApp(app.id)),
            child: const Text('Check now'),
          ),
          PopupMenuItem(
            value: () => _edit(context, server, app, reload),
            child: const Text('Edit details'),
          ),
          if (app.unsafeReason == null)
            PopupMenuItem(
              value: () async {
                final answers = await ask(context, 'Mark ${app.name} unsafe', [
                  ('Why people should not use it', ''),
                ]);
                if (answers == null || !context.mounted) return;
                await _do(
                  context,
                  reload,
                  () => server.api.markUnsafe(app.id, answers.single),
                );
              },
              child: const Text('Mark unsafe'),
            )
          else
            PopupMenuItem(
              value: () =>
                  _do(context, reload, () => server.api.clearUnsafe(app.id)),
              child: const Text('Remove unsafe mark'),
            ),
          if (app.private && server.isAdmin)
            PopupMenuItem(
              value: () => showDialog<void>(
                context: context,
                builder: (_) => _Access(server, app),
              ),
              child: const Text('Who can see it'),
            ),
          PopupMenuItem(
            value: () async {
              final sure = await confirm(
                context,
                'Remove ${app.name} from this server?',
              );
              if (!sure || !context.mounted) return;
              await _do(context, reload, () => server.api.removeApp(app.id));
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    ),
  );

  /// Only the fields that were changed are sent, so that the rest keep
  /// following the repository (spec 004).
  Future<void> _edit(
    BuildContext context,
    ServerConnection server,
    ManagedApp app,
    _Reload reload,
  ) async {
    CatalogApp? current;
    if (!await attempt(context, () async {
          current = await server.api.app(app.id);
        }) ||
        !context.mounted) {
      return;
    }
    final c = current!;
    final before = [
      c.name,
      c.summary,
      c.description,
      c.category,
      c.iconUrl ?? '',
      c.screenshots.join('\n'),
      c.webUrl ?? '',
      app.filePattern ?? '',
    ];
    const names = [
      'name',
      'summary',
      'description',
      'category',
      'iconUrl',
      'screenshots',
      'webUrl',
      'filePattern',
    ];
    const labels = [
      'Name',
      'Short summary',
      'Description',
      'Category',
      'Icon address',
      'Screenshot addresses, one per line',
      'Web address',
      'File name pattern',
    ];
    final after = await ask(context, 'Edit ${app.name}', [
      for (var i = 0; i < names.length; i++) (labels[i], before[i]),
    ]);
    if (after == null || !context.mounted) return;
    final changes = <String, Object?>{
      for (var i = 0; i < names.length; i++)
        if (after[i] != before[i].trim())
          names[i]: switch (names[i]) {
            'screenshots' => [
              for (final line in after[i].split('\n'))
                if (line.trim().isNotEmpty) line.trim(),
            ],
            'filePattern' when after[i].isEmpty => null,
            _ => after[i],
          },
    };
    if (changes.isEmpty) return;
    await _do(context, reload, () => server.api.editApp(app.id, changes));
  }

  Widget _accounts(ServerConnection server) => _list<AccountInfo>(
    load: server.api.accounts,
    empty: 'No accounts.',
    actions: (context, reload) => [
      FilledButton(
        onPressed: () async {
          InviteInfo? invite;
          await attempt(context, () async {
            invite = await server.api.createInvite();
          });
          if (invite == null || !context.mounted) return;
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Invite code'),
              content: SelectableText(
                '${invite!.code}\n\nIt works once, for 7 days.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        child: const Text('New invite code'),
      ),
    ],
    item: (context, account, reload) => ListTile(
      title: Text(account.username),
      subtitle: Text(account.role),
      trailing: PopupMenuButton<Future<void> Function()>(
        tooltip: 'Actions for ${account.username}',
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          if (!account.isAdmin)
            PopupMenuItem(
              value: () => _do(
                context,
                reload,
                () => server.api.setRole(
                  account.id,
                  account.isCurator ? 'member' : 'curator',
                ),
              ),
              child: Text(
                account.isCurator ? 'Make a member' : 'Make a curator',
              ),
            ),
          PopupMenuItem(
            value: () async {
              final answers = await ask(context, 'Reset password', [
                ('New password', ''),
              ], secret: true);
              if (answers == null || !context.mounted) return;
              await _do(
                context,
                reload,
                () => server.api.resetPassword(account.id, answers.single),
              );
            },
            child: const Text('Reset password'),
          ),
        ],
      ),
    ),
  );

  Widget _providers(ServerConnection server) => _list<ProviderInfo>(
    load: server.api.providers,
    empty: 'No providers.',
    actions: (context, reload) => [
      FilledButton(
        onPressed: () async {
          final answers = await ask(context, 'Add a provider', [
            ('Kind: gitlab, gitea or forgejo', ''),
            ('Address', ''),
          ]);
          if (answers == null || !context.mounted) return;
          await _do(
            context,
            reload,
            () => server.api.addProvider(answers[0], answers[1]),
          );
        },
        child: const Text('Add provider'),
      ),
    ],
    item: (context, p, reload) => ListTile(
      title: Text(p.url),
      subtitle: Text('${p.kind}, ${p.hasToken ? 'token saved' : 'no token'}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _icon('Set token', Icons.key, () async {
            final answers = await ask(context, 'Token for ${p.url}', [
              ('A token that can only read', ''),
            ], secret: true);
            if (answers == null || !context.mounted) return;
            await _do(
              context,
              reload,
              () => server.api.saveToken(p.id, answers.single),
            );
          }),
          if (p.hasToken)
            _icon(
              'Remove token',
              Icons.key_off,
              () => _do(context, reload, () => server.api.removeToken(p.id)),
            ),
          if (!p.builtIn)
            _icon(
              'Remove provider',
              Icons.delete_outline,
              () => _do(context, reload, () => server.api.removeProvider(p.id)),
            ),
        ],
      ),
    ),
  );

  Widget _settings(ServerConnection server) => Loaded<ServerSettings>(
    load: server.api.settings,
    builder: (context, settings, reload) {
      Future<void> save(Map<String, Object?> changes) =>
          _do(context, reload, () => server.api.saveSettings(changes));
      return PageBody(
        children: [
          SwitchListTile(
            title: const Text('Anyone can sign up'),
            subtitle: const Text('Otherwise people need an invite code.'),
            value: settings.signUpsOpen,
            onChanged: (on) => save({'signUps': on ? 'open' : 'inviteOnly'}),
          ),
          ListTile(
            title: const Text('Apps from'),
            trailing: DropdownButton<String>(
              value: settings.sources,
              items: const [
                DropdownMenuItem(
                  value: 'public',
                  child: Text('Public repositories'),
                ),
                DropdownMenuItem(
                  value: 'private',
                  child: Text('Private repositories'),
                ),
                DropdownMenuItem(value: 'both', child: Text('Both')),
              ],
              onChanged: (value) => save({'sources': value}),
            ),
          ),
          ListTile(
            title: const Text('Check for releases every'),
            subtitle: Text('${settings.checkMinutes} minutes'),
            trailing: const Icon(Icons.edit),
            onTap: () async {
              final answers = await ask(context, 'Minutes between checks', [
                ('Minutes', '${settings.checkMinutes}'),
              ]);
              final minutes = int.tryParse(answers?.single ?? '');
              if (minutes == null || !context.mounted) return;
              await save({'checkMinutes': minutes});
            },
          ),
        ],
      );
    },
  );
}

/// The accounts that may see a private app.
class _Access extends StatelessWidget {
  const _Access(this.server, this.app);

  final ServerConnection server;
  final ManagedApp app;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Who can see ${app.name}'),
    content: SizedBox(
      width: 420,
      height: 320,
      child: Loaded<(List<AccountInfo>, List<String>)>(
        load: () async =>
            (await server.api.accounts(), await server.api.access(app.id)),
        builder: (context, data, reload) => ListView(
          children: [
            for (final account in data.$1)
              if (!account.isAdmin)
                CheckboxListTile(
                  title: Text(account.username),
                  value: data.$2.contains(account.id),
                  onChanged: (on) => _do(
                    context,
                    reload,
                    () => on!
                        ? server.api.grant(app.id, account.id)
                        : server.api.revoke(app.id, account.id),
                  ),
                ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}
