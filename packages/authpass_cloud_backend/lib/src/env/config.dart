import 'package:json_annotation/json_annotation.dart';
import 'package:postgres_utils/postgres_utils.dart';

part 'config.g.dart';

@JsonSerializable(anyMap: true, checked: true)
class ConfigFileRoot {
  ConfigFileRoot({
    HttpConfig? http,
    required this.email,
    required this.secrets,
    required this.database,
    required this.mailbox,
  }) : http = http ?? HttpConfig.defaults();
  factory ConfigFileRoot.fromJson(Map<dynamic, dynamic> json) =>
      _$ConfigFileRootFromJson(json);
  Map<String, dynamic> toJson() => _$ConfigFileRootToJson(this);

  final HttpConfig http;
  final EmailConfig email;
  final SecretsConfig secrets;
  @JsonKey(required: true, fromJson: _databaseConfigFromJson)
  final DatabaseConfig database;
  final MailboxConfig mailbox;
}

/// Used for everything the configuration file or `DBCONFIG` leaves out or
/// leaves empty.
final defaultDatabaseConfig = DatabaseConfig(
  host: 'localhost',
  port: 5432,
  databaseName: 'authpass',
  username: 'authpass',
  password: 'blubb',
);

DatabaseConfig _databaseConfigFromJson(Map<dynamic, dynamic> json) =>
    DatabaseConfig.fromJson({
      ...defaultDatabaseConfig.toJson(),
      for (final MapEntry(:key, :value) in json.entries)
        if (value != null) ...{key as String: value},
    });

@JsonSerializable()
class MailboxConfig {
  MailboxConfig({required this.defaultHost});
  factory MailboxConfig.fromJson(Map<String, dynamic> json) =>
      _$MailboxConfigFromJson(json);
  Map<String, dynamic> toJson() => _$MailboxConfigToJson(this);

  final String defaultHost;
}

@JsonSerializable(anyMap: true, checked: true)
class HttpConfig {
  const HttpConfig({required this.host, required this.port, this.senderHeader});
  factory HttpConfig.fromJson(Map<String, dynamic> json) =>
      _$HttpConfigFromJson(json);
  factory HttpConfig.defaults() => HttpConfig.fromJson(<String, dynamic>{});
  Map<String, dynamic> toJson() => _$HttpConfigToJson(this);

  @JsonKey(defaultValue: 'localhost')
  final String host;
  @JsonKey(defaultValue: 8080)
  final int port;

  /// The header in which the proxy says who sent a request. It has to replace
  /// whatever the request says there itself.
  final String? senderHeader;
}

@JsonSerializable(anyMap: true, checked: true)
class EmailConfig {
  EmailConfig({
    required this.fromAddress,
    this.fromName,
    this.smtp,
    EmailLimitConfig? limits,
  }) : limits = limits ?? EmailLimitConfig();
  factory EmailConfig.fromJson(Map<dynamic, dynamic> json) =>
      _$EmailConfigFromJson(json);
  Map<String, dynamic> toJson() => _$EmailConfigToJson(this);

  final EmailSmtpConfig? smtp;
  @JsonKey(required: true)
  final String fromAddress;
  final String? fromName;
  final EmailLimitConfig limits;
}

/// How many emails can be asked for within 24 hours without being signed in.
@JsonSerializable(anyMap: true, checked: true)
class EmailLimitConfig {
  EmailLimitConfig({
    this.perAddress = 15,
    this.inTotal = 1000,
    this.perSenderAndAddress = 5,
    this.addressesPerSender = 30,
    this.addressesPerSenderAndHour = 10,
  }) {
    // The server must not start with these, as nobody could sign in.
    for (final (value, name) in [
      (perAddress, 'perAddress'),
      (inTotal, 'inTotal'),
      (perSenderAndAddress, 'perSenderAndAddress'),
      (addressesPerSender, 'addressesPerSender'),
      (addressesPerSenderAndHour, 'addressesPerSenderAndHour'),
    ]) {
      RangeError.checkValueInInterval(value, 1, 1 << 31, name);
    }
  }
  factory EmailLimitConfig.fromJson(Map<dynamic, dynamic> json) =>
      _$EmailLimitConfigFromJson(json);
  Map<String, dynamic> toJson() => _$EmailLimitConfigToJson(this);

  final int perAddress;
  final int inTotal;

  /// How many of them one sender can ask for to the same address.
  final int perSenderAndAddress;

  /// To how many different addresses.
  final int addressesPerSender;
  final int addressesPerSenderAndHour;
}

@JsonSerializable(anyMap: true, checked: true)
class EmailSmtpConfig {
  EmailSmtpConfig({
    required this.host,
    this.port = 25,
    this.ssl = false,
    this.username,
    this.password,
    this.allowInsecure = false,
    this.ignoreBadCertificate = false,
  });
  factory EmailSmtpConfig.fromJson(Map<dynamic, dynamic> json) =>
      _$EmailSmtpConfigFromJson(json);
  Map<String, dynamic> toJson() => _$EmailSmtpConfigToJson(this);

  @JsonKey(required: true)
  final String host;
  final int port;
  final bool ssl;
  final String? username;
  final String? password;

  final bool allowInsecure;
  final bool ignoreBadCertificate;
}

@JsonSerializable(anyMap: true, checked: true)
class SecretsConfig {
  SecretsConfig({
    required this.emailReceiveToken,
    required this.systemStatusSecret,
  });
  factory SecretsConfig.fromJson(Map<dynamic, dynamic> json) =>
      _$SecretsConfigFromJson(json);
  Map<String, dynamic> toJson() => _$SecretsConfigToJson(this);

  final String emailReceiveToken;

  final String systemStatusSecret;
}
