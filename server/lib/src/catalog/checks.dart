import '../apk/apk.dart';

/// The parts of a published or new file that the checks of spec 006 compare.
typedef CheckedFile = ({
  String appId,
  int versionCode,
  List<String> certificates,
  List<String> abis,
});

CheckedFile checked(ApkInfo apk) => (
  appId: apk.packageName,
  versionCode: apk.versionCode,
  certificates: apk.certificates,
  abis: apk.abis,
);

const appIdChanged = 'The app ID changed.';

/// Why a release with [files] waits for a curator, or nothing if it passes.
///
/// [published] holds the files of the newest release published before it.
List<String> releaseProblems(
  List<CheckedFile> files, {
  required String appId,
  required List<String> certificates,
  required List<CheckedFile> published,
}) {
  final problems = <String>{};
  for (final file in files) {
    if (file.appId != appId) problems.add(appIdChanged);
    if (!_same(file.certificates, certificates)) {
      problems.add('The signing key changed.');
    }
    final last = _versionBefore(file, published);
    if (last != null && file.versionCode <= last) {
      problems.add('The version is not newer than the last one published.');
    }
  }
  return problems.toList();
}

/// A release may hold one file for each kind of processor, each with its own
/// version code, so a file is compared with the one for the same kinds.
int? _versionBefore(CheckedFile file, List<CheckedFile> published) {
  if (published.isEmpty) return null;
  final alike = [
    for (final other in published)
      if (_same(other.abis, file.abis)) other.versionCode,
  ];
  if (alike.isNotEmpty) return alike.reduce((a, b) => a > b ? a : b);
  return published.map((f) => f.versionCode).reduce((a, b) => a < b ? a : b);
}

bool _same(List<String> a, List<String> b) =>
    a.length == b.length && a.toSet().containsAll(b);

/// Whether a file name matches a curator's [pattern] of `*` and `?`.
bool matchesPattern(String pattern, String name) {
  final p = pattern.toLowerCase();
  final n = name.toLowerCase();
  var i = 0, j = 0, star = -1, resume = 0;
  while (j < n.length) {
    if (i < p.length && p[i] == '*') {
      star = i++;
      resume = j;
    } else if (i < p.length && (p[i] == '?' || p[i] == n[j])) {
      i++;
      j++;
    } else if (star >= 0) {
      i = star + 1;
      j = ++resume;
    } else {
      return false;
    }
  }
  while (i < p.length && p[i] == '*') {
    i++;
  }
  return i == p.length;
}
