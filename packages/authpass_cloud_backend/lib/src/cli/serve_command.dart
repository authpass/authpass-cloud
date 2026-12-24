import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:authpass_cloud_backend/src/cli/command_runner.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/env/prod.dart';
import 'package:authpass_cloud_backend/src/server.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:logging/logging.dart';
import 'package:yaml/yaml.dart';

final _logger = Logger('authpass.serve_command');

abstract class BaseBackendCommand extends Command<void> {
  BaseBackendCommand() {
    argParser.addOption(argConfig, defaultsTo: '', abbr: 'c');
  }

  Future<Env> loadEnv() async {
    final argResults = ArgumentError.checkNotNull(this.argResults);
    final configFile = argResults[argConfig] as String;
    if (configFile == '') {
      return DevEnv();
    } else {
      final file = File(configFile);
      if (!file.existsSync()) {
        throw StateError('File not found ${file.absolute}');
      }
      final config = parseBackendConfig(
        await file.readAsString(),
        sourceUrl: file.path,
      );

      return ProdEnv(config);
    }
  }
}

ConfigFileRoot parseBackendConfig(
  String yamlContent, {
  required String sourceUrl,
}) {
  final yamlMap = withoutLibraryPrints(
    () =>
        loadYaml(yamlContent, sourceUrl: Uri.parse(sourceUrl))
            as Map<dynamic, dynamic>,
    onPrint: () => _logger.warning('Configuration YAML parser warning.'),
  );
  return ConfigFileRoot.fromJson(yamlMap);
}

class ServeCommand extends BaseBackendCommand {
  @override
  final String name = 'serve';

  @override
  final String description = 'Starts the backend server.';

  @override
  Future<void> run() async {
    final env = await loadEnv();
    await env.run();
  }
}

class SetupDbCommand extends BaseBackendCommand {
  @override
  final String name = 'setupdb';

  @override
  final String description = 'Sets up database and runs migration.';

  @override
  Future<void> run() async {
    final env = await loadEnv();
    await Server(env: env).prepareServiceProviderAndDatabase();
    _logger.info('Done.');
  }
}
