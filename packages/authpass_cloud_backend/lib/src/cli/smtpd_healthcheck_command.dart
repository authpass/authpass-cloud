import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:authpass_cloud_backend/src/cli/smtpd_command.dart';
import 'package:logging/logging.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart' as mailer;

final _logger = Logger('authpass.smtpd_healthcheck_command');

const _argPort = 'port';
const _argHost = 'host';
const _argFrom = 'from';
const _argRcptPrefix = 'rcptPrefix';

class SmtpdHealthCheckCommand extends Command<void> {
  SmtpdHealthCheckCommand() {
    argParser.addOption(_argHost, defaultsTo: 'localhost');
    argParser.addOption(_argPort, defaultsTo: '25');
    argParser.addOption(
      _argFrom,
      defaultsTo: '$healthCheckLocal@$healthCheckHost',
    );
    argParser.addOption(_argRcptPrefix, defaultsTo: '');
  }

  @override
  String get name => 'smtpd-healthcheck';

  @override
  String get description => 'Checks if smtpd is correctly running';

  @override
  Future<void> run() async {
    final argResults = ArgumentError.checkNotNull(this.argResults);
    final watch = Stopwatch()..start();
    try {
      final host = argResults[_argHost] as String;
      final port = int.parse(argResults[_argPort] as String);
      final from = argResults[_argFrom] as String?;
      final prefix = argResults[_argRcptPrefix] as String?;
      final server = mailer.SmtpServer(host, port: port, allowInsecure: true);
      final conn = mailer.PersistentConnection(server);
      final message = mailer.Message()
        ..from = from
        ..recipients.add(healthcheckAddress(prefix))
        ..subject = 'Health check'
        ..text = 'Health Check';
      try {
        await conn.send(message);
        _logger.fine('SMTP health check mail sent.');
      } catch (e) {
        _logger.warning('SMTP health check send failed (${e.runtimeType}).');
        exitCode = 1;
        return;
      } finally {
        await conn.close();
      }

      exitCode = 0;
    } catch (e) {
      _logger.severe('SMTP health check failed (${e.runtimeType}).');
      exitCode = 1;
    } finally {
      print('@@@@ RESULT: ${exitCode == 0 ? 'SUCCESS' : 'ERROR'}');
      print('@@@@ EXIT_CODE: $exitCode');
      print('@@@@ DURATION: ${watch.elapsedMilliseconds}');
    }
  }
}
