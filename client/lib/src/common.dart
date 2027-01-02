import 'package:apporium_shared/client.dart';
import 'package:material_ui/material_ui.dart';

/// Runs an action and shows what went wrong. True if it worked.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on ApiException catch (error) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(error.error.message)));
    return false;
  }
}

/// A question to answer with yes or no.
Future<bool> confirm(BuildContext context, String question) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    ) ??
    false;

/// Asks for a few lines of text. Each field is `(label, starting value)`, and
/// the answers come back in the same order, or null if the person cancels.
Future<List<String>?> ask(
  BuildContext context,
  String title,
  List<(String, String)> fields, {
  bool secret = false,
}) => showDialog<List<String>>(
  context: context,
  builder: (context) => _Form(title, fields, secret),
);

class _Form extends StatefulWidget {
  const _Form(this.title, this.fields, this.secret);

  final String title;
  final List<(String, String)> fields;
  final bool secret;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _controllers = [
    for (final (_, value) in widget.fields) TextEditingController(text: value),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, (label, _)) in widget.fields.indexed)
              TextField(
                controller: _controllers[i],
                obscureText: widget.secret,
                minLines: 1,
                maxLines: widget.secret ? 1 : 6,
                decoration: InputDecoration(labelText: label),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, [
          for (final c in _controllers) c.text.trim(),
        ]),
        child: const Text('Save'),
      ),
    ],
  );
}

/// Something fetched from a server, with a way to fetch it again.
class Loaded<T> extends StatefulWidget {
  const Loaded({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(
    BuildContext context,
    T value,
    Future<void> Function() reload,
  )
  builder;

  @override
  State<Loaded<T>> createState() => _LoadedState<T>();
}

class _LoadedState<T> extends State<Loaded<T>> {
  T? _value;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await widget.load();
      if (mounted) {
        setState(() {
          _value = value;
          _error = null;
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    final value = _value;
    if (value == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return widget.builder(context, value, _load);
  }
}

/// A picture from another site. Where the browser will not let the app read it,
/// it is shown as a plain page element.
class Picture extends StatelessWidget {
  const Picture(this.url, {super.key, this.width, this.height});

  final String? url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox(
      width: width,
      height: height,
      child: const Icon(Icons.apps),
    );
    return url == null
        ? fallback
        : Image.network(
            url!,
            width: width,
            height: height,
            webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
            errorBuilder: (_, _, _) => fallback,
          );
  }
}

/// Keeps pages readable on wide screens.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}
