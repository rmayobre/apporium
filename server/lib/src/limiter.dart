/// Blocks a key after [limit] failures within [window].
class Limiter {
  Limiter(
    this._now, {
    this.limit = 5,
    this.window = const Duration(minutes: 15),
  });

  final DateTime Function() _now;
  final int limit;
  final Duration window;
  final _failures = <String, List<DateTime>>{};

  bool isBlocked(String key) => _recent(key).length >= limit;

  void fail(String key) => _failures[key] = [..._recent(key), _now()];

  void succeed(String key) => _failures.remove(key);

  List<DateTime> _recent(String key) {
    final now = _now();
    final recent = [
      for (final at in _failures[key] ?? const <DateTime>[])
        if (now.difference(at) < window) at,
    ];
    if (recent.isEmpty) _failures.remove(key);
    return recent;
  }
}
