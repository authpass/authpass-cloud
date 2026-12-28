import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:checked_yaml/checked_yaml.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:test/test.dart';

const _required = '''
email: {fromAddress: a@example.com}
secrets:
  emailReceiveToken: c
  systemStatusSecret: d
mailbox: {defaultHost: example.com}
''';

ConfigFileRoot _parse(String database) => checkedYamlDecode(
  '$_required\ndatabase: $database',
  (json) => ConfigFileRoot.fromJson(json!),
);

void main() {
  test('reads secrets which an earlier version needed', () {
    final secrets = SecretsConfig.fromJson({
      'recaptchaSecretKey': 'a',
      'recaptchaSiteKey': 'b',
      'emailReceiveToken': 'c',
      'systemStatusSecret': 'd',
    });
    expect(secrets.emailReceiveToken, 'c');
    expect(secrets.systemStatusSecret, 'd');
  });

  test('fills in what the database config leaves out', () {
    final database = _parse('{host: pgdb}').database;
    expect(database.host, 'pgdb');
    expect(database.port, 5432);
    expect(database.databaseName, 'authpass');
    expect(database.username, 'authpass');
    expect(database.password, 'blubb');
  });

  test('fills in empty values of the database config', () {
    final database = _parse(
      '{host: pgdb, databaseName: , username: null, password: }',
    ).database;
    expect(database.toJson(), {
      ...defaultDatabaseConfig.toJson(),
      'host': 'pgdb',
    });
  });

  test('uses all values of the database config', () {
    final database = _parse(
      '{host: h, port: 1, databaseName: d, username: u, password: p}',
    ).database;
    expect(database.toJson(), {
      'host': 'h',
      'port': 1,
      'databaseName': 'd',
      'username': 'u',
      'password': 'p',
    });
  });

  test('has limits for emails, which the config can change', () {
    final defaults = _parse('{host: h}').email.limits;
    expect((defaults.perAddress, defaults.inTotal), (15, 1000));
    final changed = EmailConfig.fromJson({
      'fromAddress': 'a@example.com',
      'limits': {'inTotal': 50},
    }).limits;
    expect((changed.perAddress, changed.inTotal), (15, 50));
    for (final limits in [defaults, changed]) {
      expect(limits.perSenderAndAddress, 5);
      expect(limits.addressesPerSender, 30);
      expect(limits.addressesPerSenderAndHour, 10);
    }
  });

  test('knows no sender unless the config names the header', () {
    expect(_parse('{host: h}').http.senderHeader, isNull);
    final http = HttpConfig.fromJson({'senderHeader': 'X-Real-IP'});
    expect(http.senderHeader, 'X-Real-IP');
    expect(http.port, 8080);
  });

  test('refuses limits which let nobody in', () {
    for (final limits in [
      {'perAddress': 0},
      {'inTotal': -1},
      {'perSenderAndAddress': 0},
      {'addressesPerSender': 0},
      {'addressesPerSenderAndHour': 0},
    ]) {
      expect(
        () => EmailLimitConfig.fromJson(limits),
        throwsA(isA<CheckedFromJsonException>()),
      );
    }
  });
}
