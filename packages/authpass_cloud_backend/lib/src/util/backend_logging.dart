import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:logging_appenders/logging_appenders.dart';

/// Only backend events are safe to print. Dependencies log SQL parameters,
/// SMTP conversations and request URLs, even on some error paths.
void configureBackendLogging({Level level = Level.ALL}) {
  hierarchicalLoggingEnabled = true;
  Logger.root.level = Level.OFF;
  final backend = Logger('authpass')
    ..clearListeners()
    ..level = level;
  // Keep the plain line format, the default prefixes the isolate name.
  PrintAppender(formatter: const DefaultLogRecordFormatter())
      .attachToLogger(backend);
}

/// Report a fixed event at most once per minute for each retrying operation.
/// The caller still owns the error and its retry policy.
class RateLimitedFailureLog(final Logger _logger, final String _message) {
  DateTime? _lastFailure;

  Future<T> run<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (_) {
      final now = clock.now();
      final last = _lastFailure;
      if (last == null ||
          now.isBefore(last) ||
          now.difference(last) >= const Duration(minutes: 1)) {
        _lastFailure = now;
        _logger.severe(_message);
      }
      rethrow;
    }
  }
}

/// Libraries print request URLs, malformed MIME headers and YAML source
/// lines directly. The backend log listener runs in its original, outer zone.
T withoutLibraryPrints<T>(T Function() action, {void Function()? onPrint}) =>
    runZoned(
      action,
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, _) {
          onPrint?.call();
        },
      ),
    );

/// Shelf's IO adapter writes parse and asynchronous errors directly to
/// stderr, outside the handler. Scope this override to its server listener.
T withSafeHttpErrors<T>(T Function() start) {
  final sink = _HttpErrorSink();
  return IOOverrides.runZoned(start, stderr: () => sink);
}

class _HttpErrorSink implements Stdout {
  static final _logger = Logger('authpass.http');

  @override
  void writeln([Object? value = '']) {
    // Shelf writes a timestamp, error and stack separately. Emit one event
    // per error and never stringify the subsequent payloads.
    if (value is String && value.startsWith('ERROR - ')) {
      _logger.severe('HTTP adapter error.');
    }
  }

  @override
  void write(Object? object) {}
  @override
  void writeAll(Iterable<Object?> objects, [String sep = '']) {}
  @override
  void writeCharCode(int charCode) {}
  @override
  void add(List<int> data) {}
  @override
  void addError(Object error, [StackTrace? stackTrace]) {}
  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();
  @override
  Future<void> flush() async {}
  @override
  Future<void> close() async {}
  @override
  Future<void> get done => Future<void>.value();
  @override
  Encoding encoding = utf8;
  @override
  String lineTerminator = '\n';
  @override
  bool get hasTerminal => false;
  @override
  bool get supportsAnsiEscapes => false;
  @override
  int get terminalColumns => throw const StdoutException('No terminal');
  @override
  int get terminalLines => throw const StdoutException('No terminal');
  @override
  Stdout get nonBlocking => this;
}
