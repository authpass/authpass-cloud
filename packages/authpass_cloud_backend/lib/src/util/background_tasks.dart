import 'dart:async';

import 'package:logging/logging.dart';
import 'package:meta/meta.dart';

final _logger = Logger('authpass.background');

/// What a request starts, but doesn't wait for.
class BackgroundTasks {
  final _running = <Future<void>>{};
  final _keys = <Object>{};

  /// Runs [task] after the current request got as far as it can on its own.
  /// Failing only ends up in the log, as nobody waits for it. Does nothing
  /// while another task with the same [key] is running.
  void run(String name, Future<void> Function() task, {Object? key}) {
    if (key != null && !_keys.add(key)) {
      return;
    }
    late final Future<void> running;
    running = Future(task)
        .catchError((Object e) {
          _logger.severe('$name failed (${e.runtimeType}).');
        })
        .whenComplete(() {
          _running.remove(running);
          _keys.remove(key);
        });
    _running.add(running);
  }

  /// Completes once nothing is running any more.
  @visibleForTesting
  Future<void> idle() async {
    while (_running.isNotEmpty) {
      await Future.wait(_running.toList());
    }
  }
}
