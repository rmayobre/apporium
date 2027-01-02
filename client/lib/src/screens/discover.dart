import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog.dart';
import '../common.dart';
import '../scope.dart';

/// Browse and search the combined store (spec 009).
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _search = '';
  String? _server;
  bool _onlyWorking = false;

  @override
  Widget build(BuildContext context) {
    final scope = Scope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: scope.catalog.refresh,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([scope.catalog, scope.servers]),
        builder: (context, _) {
          final servers = scope.servers.all;
          // A removed server cannot stay selected.
          final chosen = scope.servers.byUrl(_server ?? '')?.url;
          final words = _search.toLowerCase();
          final apps = [
            for (final entry in scope.catalog.apps)
              if ([
                    entry.app.name,
                    entry.app.summary,
                    entry.app.description,
                    entry.app.category,
                  ].join('\n').toLowerCase().contains(words) &&
                  (chosen == null ||
                      entry.offers.any((o) => o.server.url == chosen)) &&
                  (!_onlyWorking ||
                      entry.offers.any((o) => scope.device.runs(o.app))))
                entry,
          ];
          return PageBody(
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search apps',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (text) => setState(() => _search = text),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Works on this device'),
                    selected: _onlyWorking,
                    onSelected: (on) => setState(() => _onlyWorking = on),
                  ),
                  if (servers.length > 1)
                    for (final server in servers)
                      FilterChip(
                        label: Text(server.name),
                        selected: chosen == server.url,
                        onSelected: (on) =>
                            setState(() => _server = on ? server.url : null),
                      ),
                ],
              ),
              for (final server in servers)
                if (scope.catalog.errors[server.url] case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('${server.name}: $error'),
                  ),
              if (scope.catalog.loading) const LinearProgressIndicator(),
              if (apps.isEmpty && !scope.catalog.loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No apps to show.')),
                ),
              for (final entry in apps) _tile(context, entry),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, StoreApp entry) {
    final app = entry.app;
    return ListTile(
      leading: Picture(app.iconUrl, width: 48, height: 48),
      title: Text(app.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (app.summary.isNotEmpty) Text(app.summary),
          Wrap(
            spacing: 8,
            children: [
              if (app.appId != null) const Text('Android'),
              if (app.webUrl != null) const Text('Web app'),
              if (app.private) const Text('Private'),
              if (entry.offers.any((o) => o.app.unsafe != null))
                Text(
                  'Unsafe',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              Text(entry.offers.map((o) => o.server.name).join(', ')),
            ],
          ),
        ],
      ),
      onTap: () => context.go(
        Uri(
          path: '/app',
          queryParameters: {
            'server': entry.offers.first.server.url,
            'id': app.id,
          },
        ).toString(),
      ),
    );
  }
}
