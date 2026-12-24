import 'package:postgres/postgres.dart';

class DbUpdateTracker(final String prefix) {
  factory merge(List<DbUpdateTracker> trackers) {
    final merged = DbUpdateTracker('');
    for (final tracker in trackers) {
      for (final MapEntry(:key, :value) in tracker.results.entries) {
        merged.results['${tracker.prefix}.$key'] = value;
      }
    }
    return merged;
  }

  final Map<String, ({int affectedRowCount})> results = {};

  Future<void> track(String label, Future<Result> Function() run) async {
    final result = await run();
    results[label] = (affectedRowCount: result.affectedRows);
  }
}
