import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../common.dart';
import '../scope.dart';

/// Servers and the accounts on them (spec 009).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _address = TextEditingController();

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servers = Scope.of(context).servers;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: servers,
        builder: (context, _) => PageBody(
          children: [
            Text('Servers', style: Theme.of(context).textTheme.titleMedium),
            for (final server in servers.all)
              ListTile(
                title: Text(server.name),
                subtitle: Text(
                  server.signedIn
                      ? 'Signed in as ${server.username}'
                      : 'Not signed in',
                ),
                trailing: IconButton(
                  tooltip: 'Remove ${server.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => servers.remove(server),
                ),
                onTap: () => context.go(
                  Uri(
                    path: '/settings/server',
                    queryParameters: {'server': server.url},
                  ).toString(),
                ),
              ),
            TextField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Server address'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () async {
                if (await attempt(context, () => servers.add(_address.text))) {
                  _address.clear();
                }
              },
              child: const Text('Add server'),
            ),
            if (Scope.of(context).scan case final scan?)
              TextButton.icon(
                onPressed: () async {
                  final code = await scan(context);
                  if (code == null || !context.mounted) return;
                  await attempt(context, () => servers.add(code));
                },
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan a QR code'),
              ),
          ],
        ),
      ),
    );
  }
}
