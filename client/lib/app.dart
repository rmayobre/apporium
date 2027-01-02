import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'src/catalog.dart';
import 'src/device.dart';
import 'src/scope.dart';
import 'src/screens/admin.dart';
import 'src/screens/app_page.dart';
import 'src/screens/discover.dart';
import 'src/screens/server_page.dart';
import 'src/screens/settings.dart';
import 'src/servers.dart';
import 'src/store.dart';

/// The root of the Apporium client.
class ApporiumApp extends StatefulWidget {
  const ApporiumApp({
    super.key,
    required this.store,
    required this.client,
    required this.defaultServer,
    required this.device,
    required this.openLink,
    this.live = true,
  });

  final Store store;
  final http.Client client;

  /// The server to start with, on first launch.
  final String? defaultServer;
  final Device device;
  final Future<void> Function(Uri) openLink;
  final bool live;

  @override
  State<ApporiumApp> createState() => _ApporiumAppState();
}

class _ApporiumAppState extends State<ApporiumApp> {
  late final _servers = Servers(
    widget.store,
    widget.client,
    defaultServer: widget.defaultServer,
  );
  late final _catalog = Catalog(_servers, live: widget.live);

  late final _router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            _Shell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DiscoverScreen()),
          GoRoute(
            path: '/app',
            builder: (_, state) => AppScreen(
              server: state.uri.queryParameters['server'] ?? '',
              id: state.uri.queryParameters['id'] ?? '',
            ),
          ),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(
            path: '/settings/server',
            builder: (_, state) =>
                ServerScreen(server: state.uri.queryParameters['server'] ?? ''),
          ),
          GoRoute(path: '/admin', builder: (_, _) => const AdminScreen()),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _catalog.dispose();
    _servers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scope(
    servers: _servers,
    catalog: _catalog,
    device: widget.device,
    openLink: widget.openLink,
    child: MaterialApp.router(
      title: 'Apporium',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      routerConfig: _router,
    ),
  );
}

class _Shell extends StatelessWidget {
  const _Shell({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final servers = Scope.of(context).servers;
    return ListenableBuilder(
      listenable: servers,
      builder: (context, _) {
        final pages = [
          ('/', Icons.search, 'Discover'),
          ('/settings', Icons.settings, 'Settings'),
          if (servers.all.any((s) => s.isCurator))
            ('/admin', Icons.admin_panel_settings, 'Admin'),
        ];
        final at = pages.lastIndexWhere((p) => location.startsWith(p.$1));
        return Scaffold(
          body: child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: at < 0 ? 0 : at,
            onDestinationSelected: (i) => context.go(pages[i].$1),
            destinations: [
              for (final (_, icon, label) in pages)
                NavigationDestination(icon: Icon(icon), label: label),
            ],
          ),
        );
      },
    );
  }
}
