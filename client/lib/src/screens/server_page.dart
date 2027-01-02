import 'package:apporium_shared/client.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../common.dart';
import '../scope.dart';
import '../servers.dart';
import 'app_page.dart';

/// The account on one server.
class ServerScreen extends StatelessWidget {
  const ServerScreen({super.key, required this.server});

  final String server;

  @override
  Widget build(BuildContext context) {
    final servers = Scope.of(context).servers;
    return ListenableBuilder(
      listenable: servers,
      builder: (context, _) {
        final connection = servers.byUrl(server);
        return Scaffold(
          appBar: AppBar(
            title: Text(connection?.name ?? 'Server'),
            leading: BackButton(onPressed: () => context.go('/settings')),
          ),
          body: connection == null
              ? const Center(child: Text('This server was removed.'))
              : Column(
                  children: [
                    if (Scope.of(context).library == null)
                      TextButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Add this server on a phone'),
                            content: SizedBox(
                              width: 240,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  QrView(data: connection.url),
                                  SelectableText(connection.url),
                                ],
                              ),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.qr_code),
                        label: const Text('Add this server on a phone'),
                      ),
                    Expanded(
                      child: connection.signedIn
                          ? _Account(
                              connection,
                              key: ValueKey(connection.api.token),
                            )
                          : _SignIn(connection),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _SignIn extends StatefulWidget {
  const _SignIn(this.server);

  final ServerConnection server;

  @override
  State<_SignIn> createState() => _SignInState();
}

class _SignInState extends State<_SignIn> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _invite = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _invite.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final servers = Scope.of(context).servers;
    final api = widget.server.api;
    final name = _username.text.trim();
    final invite = _invite.text.trim();
    await attempt(context, () async {
      await servers.signedIn(
        widget.server,
        _creating
            ? await api.signUp(
                name,
                _password.text,
                invite: invite.isEmpty ? null : invite,
              )
            : await api.signIn(name, _password.text),
      );
    });
  }

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const Text('Browsing needs no account. Sign in to suggest apps.'),
      TextField(
        controller: _username,
        decoration: const InputDecoration(labelText: 'Username'),
      ),
      TextField(
        controller: _password,
        obscureText: true,
        decoration: const InputDecoration(labelText: 'Password'),
        onSubmitted: (_) => _submit(),
      ),
      if (_creating)
        TextField(
          controller: _invite,
          decoration: const InputDecoration(labelText: 'Invite code'),
        ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _submit,
        child: Text(_creating ? 'Create account' : 'Sign in'),
      ),
      TextButton(
        onPressed: () => setState(() => _creating = !_creating),
        child: Text(_creating ? 'I have an account' : 'Create an account'),
      ),
    ],
  );
}

class _Account extends StatefulWidget {
  const _Account(this.server, {super.key});

  final ServerConnection server;

  @override
  State<_Account> createState() => _AccountState();
}

class _AccountState extends State<_Account> {
  final _repository = TextEditingController();

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }

  ApiClient get _api => widget.server.api;

  Future<void> _password() async {
    final answers = await ask(context, 'Change password', [
      ('Current password', ''),
      ('New password', ''),
    ], secret: true);
    if (answers == null || !mounted) return;
    await attempt(context, () => _api.changePassword(answers[0], answers[1]));
  }

  Future<void> _delete() async {
    final servers = Scope.of(context).servers;
    final answers = await ask(context, 'Delete your account', [
      ('Password', ''),
    ], secret: true);
    if (answers == null || !mounted) return;
    await attempt(context, () async {
      await _api.deleteAccount(answers.single);
      await servers.forget(widget.server);
    });
  }

  @override
  Widget build(BuildContext context) {
    final servers = Scope.of(context).servers;
    final heading = Theme.of(context).textTheme.titleMedium;
    return PageBody(
      children: [
        Text('Signed in as ${widget.server.username}', style: heading),
        const SizedBox(height: 16),
        Text('Suggest an app', style: heading),
        TextField(
          controller: _repository,
          decoration: const InputDecoration(labelText: 'Repository address'),
        ),
        const SizedBox(height: 8),
        Loaded<List<SuggestionInfo>>(
          load: _api.mySuggestions,
          builder: (context, suggestions, reload) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.tonal(
                onPressed: () async {
                  final sent = await attempt(
                    context,
                    () => _api.suggest(_repository.text.trim()),
                  );
                  if (sent) {
                    _repository.clear();
                    await reload();
                  }
                },
                child: const Text('Suggest'),
              ),
              for (final suggestion in suggestions)
                ListTile(
                  title: Text(suggestion.url),
                  subtitle: Text(suggestion.status),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Loaded<({Map<String, Object?> preferences, bool saveApps})>(
          load: _api.preferences,
          builder: (context, saved, reload) => SwitchListTile(
            title: const Text('Save the list of apps I install'),
            subtitle: const Text(
              'A new device can offer them again. The admin can see the list.',
            ),
            value: saved.saveApps,
            onChanged: (on) async {
              await attempt(
                context,
                () => _api.savePreferences(saved.preferences, saveApps: on),
              );
              await reload();
            },
          ),
        ),
        const SizedBox(height: 16),
        Text('Where you are signed in', style: heading),
        Loaded<List<SessionInfo>>(
          load: _api.sessions,
          builder: (context, sessions, reload) => Column(
            children: [
              for (final session in sessions)
                ListTile(
                  title: Text(
                    session.client.isEmpty ? 'Unknown' : session.client,
                  ),
                  subtitle: Text(
                    session.current
                        ? 'This device'
                        : 'Last used ${session.lastUsedAt.toLocal()}',
                  ),
                  trailing: session.current
                      ? null
                      : TextButton(
                          onPressed: () async {
                            await attempt(
                              context,
                              () => _api.endSession(session.id),
                            );
                            await reload();
                          },
                          child: const Text('End'),
                        ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => servers.signOut(widget.server),
              child: const Text('Sign out'),
            ),
            TextButton(
              onPressed: _password,
              child: const Text('Change password'),
            ),
            TextButton(onPressed: _delete, child: const Text('Delete account')),
          ],
        ),
      ],
    );
  }
}
