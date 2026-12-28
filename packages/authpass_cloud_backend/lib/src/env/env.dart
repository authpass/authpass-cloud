import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/server.dart';
import 'package:logging/logging.dart';
import 'package:postgres_utils/postgres_utils.dart';

final _logger = Logger('authpass.env');

class EmptySecrets implements SecretsConfig {
  @override
  String get emailReceiveToken => '';

  @override
  String get systemStatusSecret => 'secret';

  @override
  Map<String, dynamic> toJson() => throw UnimplementedError();
}

class BuildInfo {
  static const host = String.fromEnvironment('HOST', defaultValue: 'unknown');
  static const date = String.fromEnvironment(
    'BUILD_DATE',
    defaultValue: 'unknown',
  );
  static const number = String.fromEnvironment(
    'BUILD_NUMBER',
    defaultValue: '-1',
  );

  static String asString() =>
      'AuthPass Backend '
      '(Build $number from $date @ $host)';
}

abstract class Env {
  Env() {
    assert(
      (() {
        assertEnabled = true;
        return true;
      })(),
    );
    if (!assertEnabled && debug) {
      _logger.warning(
        'Assertions are disabled, but you still use dev environment',
      );
    }
  }

  bool assertEnabled = false;

  bool get debug;

  Uri get baseUri;

  /// Where the links for signing in with a code lead. On a host of its own, as
  /// phones open whatever is there in AuthPass.
  Uri get signInUri;

  ConfigFileRoot get config;

  Future<void> run() async {
    await Server(env: this).run();
  }
}

class DevEnv extends Env {
  @override
  bool get debug => true;

  @override
  final Uri baseUri = Uri.parse('https://cloud.authpass.app');

  @override
  final Uri signInUri = Uri.parse('https://in.authpass.app');

  @override
  final config = ConfigFileRoot(
    mailbox: MailboxConfig(defaultHost: 'localhost'),
    http: HttpConfig.defaults(),
    email: EmailConfig(fromAddress: 'fake@address.com'),
    secrets: EmptySecrets(),
    database: DatabaseConfig.fromEnvironment(defaults: defaultDatabaseConfig),
  );
}
