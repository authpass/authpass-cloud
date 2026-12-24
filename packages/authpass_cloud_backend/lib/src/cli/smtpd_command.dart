import 'dart:async';
import 'dart:io';

import 'package:authpass_cloud_backend/src/cli/serve_command.dart';
import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/server.dart';
import 'package:authpass_cloud_backend/src/service/service_provider.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:logging/logging.dart';
import 'package:smtpd/smtpd.dart';

final _logger = Logger('authpass.smtpd_command');

const healthCheckLocal = 'HealthCheck';
const healthCheckHost = 'mail.authpass.app';
final healthCheckPattern = RegExp(
  [
    RegExp.escape(healthCheckLocal),
    r'-([a-z0-9\-\.]+)@',
    RegExp.escape(healthCheckHost),
  ].join(''),
);
String healthcheckAddress([String? prefix = '']) =>
    '$healthCheckLocal-$prefix${DateTime.now().millisecondsSinceEpoch}'
    '@$healthCheckHost';

class SmtpdCommand extends BaseBackendCommand {
  SmtpdCommand() {
    argParser.addOption(
      'port',
      abbr: 'p',
      help: 'Port to bind to.',
      defaultsTo: '25',
    );
    argParser.addOption(
      'hostname',
      help: 'Local hostname to announce to clients.',
      defaultsTo: Platform.localHostname,
    );
  }

  @override
  final String name = 'smtpd';

  @override
  final String description = 'Launch smtp daemon process to receive mails.';

  @override
  Future<void> run() async {
    final argResults = ArgumentError.checkNotNull(this.argResults);
    final port = int.parse(argResults['port'] as String);
    final hostname = argResults['hostname'] as String;

    final env = await loadEnv();

    await SmtpBackendServer(
      env: env,
      config: SmtpConfig(
        address: InternetAddress.anyIPv4,
        port: port,
        hostname: hostname,
      ),
    ).start();
  }
}

class SmtpBackendServer extends BackendServer {
  SmtpBackendServer({required super.env, required this.config});

  final SmtpConfig config;

  Future<void> start() async {
    _logger.fine('Starting SMTP server.');
    final serviceProvider = await prepareServiceProviderAndDatabase();
    final server = SmtpServer(
      config,
      mailHandler: AuthPassMailHandler(
        serviceProvider,
        serviceProvider.createDatabaseAccess(),
      ),
    );

    await withSmtpBindLogging(server.start);
  }
}

/// smtpd catches bind errors and retries every second. Observe the bind
/// before that catch, without enabling the daemon's raw protocol logs.
Future<void> withSmtpBindLogging(Future<void> Function() start) {
  final parent = Zone.current;
  final failures = RateLimitedFailureLog(_logger, 'SMTP listener bind failed.');
  return IOOverrides.runZoned(
    start,
    serverSocketBind:
        (address, port, {backlog = 0, v6Only = false, shared = false}) {
          // Bind outside this override to avoid recursively intercepting it.
          return failures.run(
            () => parent.run(
              () => ServerSocket.bind(
                address,
                port,
                backlog: backlog,
                v6Only: v6Only,
                shared: shared,
              ),
            ),
          );
        },
  );
}

class AuthPassMailHandler extends MailHandler {
  AuthPassMailHandler(this.serviceProvider, this.databaseAccess);

  final ServiceProvider serviceProvider;
  final DatabaseAccess databaseAccess;

  Future<SmtpStatusMessage> _run(
    String operation,
    Future<SmtpStatusMessage> Function(DatabaseTransaction) action,
  ) async {
    try {
      return await databaseAccess.run(action);
    } catch (e) {
      _logger.severe('SMTP $operation failed (${e.runtimeType}).');
      // smtpd includes the exception text in its 451 reply before closing.
      throw Exception('Mail processing failed.');
    }
  }

  @override
  Future<SmtpStatusMessage> handleMail(
    SmtpClient client,
    MailObject mailObject,
  ) async {
    if (healthCheckPattern.hasMatch(mailObject.envelope.recipient.first)) {
      return SmtpStatusMessage.successCompleted;
    }
    return await _run('delivery', (db) async {
      for (final recipient in mailObject.envelope.recipient) {
        await serviceProvider.emailDeliveryService.deliverEmailTo(
          db,
          sender: mailObject.envelope.sender,
          recipient: recipient,
          content: mailObject.content ?? '',
        );
      }
      return SmtpStatusMessage.successCompleted;
    });
  }

  @override
  Future<SmtpStatusMessage> verifyAddress(
    SmtpClient client,
    String address,
  ) async {
    return await _run('address verification', (db) async {
      if (!await serviceProvider.emailDeliveryService.verifyAddressValid(
        db,
        address,
      )) {
        if (healthCheckPattern.hasMatch(address)) {
          return SmtpStatusMessage.successCompleted;
        }

        return SmtpStatusMessage.errorMailboxUnavailable;
      }
      return SmtpStatusMessage.successCompleted;
    });
  }
}
