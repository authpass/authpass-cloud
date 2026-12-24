import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:checked_yaml/checked_yaml.dart';
import 'package:test/test.dart';

const _required = '''
email: {fromAddress: a@example.com}
secrets:
  recaptchaSecretKey: a
  recaptchaSiteKey: b
  emailReceiveToken: c
  systemStatusSecret: d
mailbox: {defaultHost: example.com}
''';

ConfigFileRoot _parse(String database) => checkedYamlDecode(
  '$_required\ndatabase: $database',
  (json) => ConfigFileRoot.fromJson(json!),
);

void main() {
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
}
