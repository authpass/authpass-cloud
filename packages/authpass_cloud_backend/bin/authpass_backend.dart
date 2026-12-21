import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:authpass_cloud_backend/src/cli/command_runner.dart';

Future<void> main(List<String> args) async {
  try {
    await MainCommandRunner().run(args);
  } on UsageException catch (e) {
    print('Invalid command arguments.\n${e.usage}');
    exit(64);
  } catch (e) {
    // Uncaught errors can include configuration values and command arguments.
    stderr.writeln('Backend command failed (${e.runtimeType}).');
    exit(255);
  }
}
