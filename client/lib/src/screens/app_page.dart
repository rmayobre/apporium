import 'package:apporium_shared/client.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../catalog.dart';
import '../common.dart';
import '../device.dart';
import '../scope.dart';
import '../servers.dart';
import 'android_actions.dart';

/// Where people get the Android app (spec 012).
final apporiumDownload = Uri.parse(
  'https://github.com/rmayobre/apporium/releases',
);

/// Description, screenshots, release notes, permissions, server and the
/// button to get the app (spec 009).
class AppScreen extends StatelessWidget {
  const AppScreen({super.key, required this.server, required this.id});

  final String server;
  final String id;

  @override
  Widget build(BuildContext context) {
    final scope = Scope.of(context);
    final connection = scope.servers.visit(server);
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.go('/'))),
      body: Loaded<CatalogApp>(
        key: ValueKey('$server $id'),
        load: () => connection.api.app(id),
        builder: (context, app, reload) => _AppBody(connection, app),
      ),
    );
  }
}

class _AppBody extends StatelessWidget {
  const _AppBody(this.server, this.app);

  final ServerConnection server;
  final CatalogApp app;

  /// The same app on other servers.
  List<Offer> _offers(Scope scope) =>
      scope.catalog.apps
          .where(
            (e) => e.offers.any(
              (o) => o.server.url == server.url && o.app.id == app.id,
            ),
          )
          .firstOrNull
          ?.offers ??
      const [];

  Future<void> _warn(BuildContext context) => showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('This app is unsafe'),
      content: Text(
        'The curators of ${server.name} marked it as unsafe: '
        '${app.unsafe!.reason}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  Future<void> _report(BuildContext context) async {
    final answers = await ask(context, 'Report ${app.name}', [
      ('What is wrong with it', ''),
    ]);
    if (answers == null || !context.mounted) return;
    final sent = await attempt(
      context,
      () => server.api.report(app.id, answers.single),
    );
    if (sent && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reported.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = Scope.of(context);
    final theme = Theme.of(context);
    final release =
        app.releases.where((r) => !r.prerelease).firstOrNull ??
        app.releases.firstOrNull;
    final permissions = {
      for (final file in release?.files ?? const <AppFileInfo>[])
        ...file.permissions,
    }.toList()..sort();
    final unsafe = app.unsafe;

    return ListenableBuilder(
      listenable: Listenable.merge([
        scope.catalog,
        scope.servers,
        ?scope.library,
      ]),
      builder: (context, _) {
        final offers = _offers(scope);
        return PageBody(
          children: [
            Row(
              children: [
                Picture(app.iconUrl, width: 72, height: 72),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.name, style: theme.textTheme.headlineSmall),
                      Text(app.summary),
                      if (release != null) Text('Version ${release.tag}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (offers.length > 1)
              Wrap(
                spacing: 8,
                children: [
                  for (final offer in offers)
                    ChoiceChip(
                      label: Text(offer.server.name),
                      selected: offer.server.url == server.url,
                      onSelected: (_) => context.go(
                        Uri(
                          path: '/app',
                          queryParameters: {
                            'server': offer.server.url,
                            'id': offer.app.id,
                          },
                        ).toString(),
                      ),
                    ),
                ],
              )
            else
              Text('From ${server.name}'),
            if (unsafe != null)
              Card(
                color: theme.colorScheme.errorContainer,
                child: ListTile(
                  leading: const Icon(Icons.warning),
                  title: const Text('Marked as unsafe'),
                  subtitle: Text(unsafe.reason),
                ),
              ),
            const SizedBox(height: 16),
            ..._actions(context, scope),
            const SizedBox(height: 16),
            if (app.screenshots.isNotEmpty)
              SizedBox(
                height: 320,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final url in app.screenshots)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Picture(url, height: 320, width: 180),
                      ),
                  ],
                ),
              ),
            Text(app.description),
            if (release != null && release.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('What changed', style: theme.textTheme.titleMedium),
              Text(release.notes),
            ],
            if (permissions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Permissions', style: theme.textTheme.titleMedium),
              for (final permission in permissions) Text(permission),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => scope.openLink(Uri.parse(app.repositoryUrl)),
                  child: const Text('Source repository'),
                ),
                if (server.signedIn)
                  TextButton(
                    onPressed: () => _report(context),
                    child: const Text('Report this app'),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  List<Widget> _actions(BuildContext context, Scope scope) {
    final webUrl = app.webUrl;
    final android = app.appId != null;
    // The install button of an unsafe app looks disabled, and says why when
    // tapped (spec 006).
    Widget button(String label, VoidCallback onPressed) => FilledButton(
      style: app.unsafe == null
          ? null
          : FilledButton.styleFrom(
              backgroundColor: Theme.of(context).disabledColor,
            ),
      onPressed: app.unsafe == null ? onPressed : () => _warn(context),
      child: Text(label),
    );

    return [
      if (webUrl != null)
        button('Open web app', () => scope.openLink(Uri.parse(webUrl))),
      if (android && scope.library != null)
        AndroidActions(
          server: server,
          app: app,
          onUnsafe: () => _warn(context),
        ),
      if (android &&
          scope.library == null &&
          scope.device == Device.android) ...[
        if (app.unsafe != null)
          button('Install', () {})
        else ...[
          const Text('Android apps are installed with the Apporium app.'),
          button(
            'Open in Apporium',
            () => scope.openLink(
              Uri(
                scheme: 'apporium',
                host: 'app',
                queryParameters: {'server': server.url, 'id': app.id},
              ),
            ),
          ),
          TextButton(
            onPressed: () => scope.openLink(apporiumDownload),
            child: const Text('Get Apporium'),
          ),
        ],
      ],
      if (android &&
          scope.library == null &&
          scope.device != Device.android) ...[
        const Text('An Android app. Scan this with an Android phone:'),
        Center(
          child: QrView(
            key: const Key('qr'),
            data: Uri.parse(server.url)
                .replace(
                  path: '${Uri.parse(server.url).path}/',
                  fragment: Uri(
                    path: '/app',
                    queryParameters: {'server': server.url, 'id': app.id},
                  ).toString(),
                )
                .toString(),
          ),
        ),
      ],
    ];
  }
}

/// A QR code, dark on light so that cameras read it in any theme.
class QrView extends StatelessWidget {
  const QrView({super.key, required this.data});

  final String data;

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.all(16),
    child: CustomPaint(size: const Size.square(160), painter: _QrPainter(data)),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    final cell = size.width / image.moduleCount;
    final paint = Paint()..color = Colors.black;
    for (var y = 0; y < image.moduleCount; y++) {
      for (var x = 0; x < image.moduleCount; x++) {
        if (image.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
