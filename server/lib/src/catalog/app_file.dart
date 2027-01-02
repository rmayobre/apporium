import 'package:yaml/yaml.dart';

/// The optional `apporium.yaml` at the top of a repository (spec 004). Every
/// field is optional, and a field of the wrong kind is ignored.
final class AppFile {
  const AppFile({
    this.name,
    this.summary,
    this.description,
    this.category,
    this.icon,
    this.screenshots = const [],
    this.filePattern,
    this.liveUrl,
  });

  factory AppFile.parse(String? text) {
    if (text == null) return const AppFile();
    final Object? yaml;
    try {
      yaml = loadYaml(text);
    } on YamlException {
      return const AppFile();
    }
    if (yaml is! YamlMap) return const AppFile();

    String? string(String key, int limit) => switch (yaml as YamlMap) {
      final map when map[key] is String => _shortened(
        (map[key] as String).trim(),
        limit,
      ),
      _ => null,
    };
    final screenshots = yaml['screenshots'];
    final live = Uri.tryParse(string('url', 2000) ?? '');
    return AppFile(
      name: string('name', 80),
      summary: string('summary', 200),
      description: string('description', 8000),
      category: string('category', 40),
      icon: _path(string('icon', 300)),
      screenshots: [
        if (screenshots is YamlList)
          for (final item in screenshots.take(10))
            if (item is String) ?_path(item),
      ],
      filePattern: string('files', 200),
      liveUrl: live != null && live.isScheme('https') ? '$live' : null,
    );
  }

  final String? name;
  final String? summary;
  final String? description;
  final String? category;

  /// Paths inside the repository.
  final String? icon;
  final List<String> screenshots;

  /// Which files of a release to take, with `*` and `?`.
  final String? filePattern;

  /// Where a web app lives.
  final String? liveUrl;

  static String? _shortened(String value, int limit) => value.isEmpty
      ? null
      : value.length > limit
      ? value.substring(0, limit)
      : value;

  /// A path that stays inside the repository.
  static String? _path(String? value) {
    if (value == null) return null;
    final parts = value.split('/')..removeWhere((p) => p.isEmpty || p == '.');
    return parts.isEmpty || parts.contains('..') ? null : parts.join('/');
  }
}
