// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: prefer_initializing_formals, library_private_types_in_public_api, annotate_overrides

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:typed_data' as _i1;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:openapi_base/openapi_base.dart';
part 'authpass_cloud.openapi.g.dart';

@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatusUser implements OpenApiContent {
  const SystemStatusUser({
    required this.emailConfirmed,
    required this.userConfirmed,
    required this.emailUnconfirmed,
  });

  factory SystemStatusUser.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusUserFromJson(jsonMap);

  @JsonKey(name: 'emailConfirmed', includeIfNull: false)
  final int emailConfirmed;

  @JsonKey(name: 'userConfirmed', includeIfNull: false)
  final int userConfirmed;

  @JsonKey(name: 'emailUnconfirmed', includeIfNull: false)
  final int emailUnconfirmed;

  Map<String, dynamic> toJson() => _$SystemStatusUserToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatusWebsite implements OpenApiContent {
  const SystemStatusWebsite({
    required this.websiteCount,
    required this.urlCanonicalCount,
  });

  factory SystemStatusWebsite.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusWebsiteFromJson(jsonMap);

  @JsonKey(name: 'websiteCount', includeIfNull: false)
  final int websiteCount;

  @JsonKey(name: 'urlCanonicalCount', includeIfNull: false)
  final int urlCanonicalCount;

  Map<String, dynamic> toJson() => _$SystemStatusWebsiteToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatusMailbox implements OpenApiContent {
  const SystemStatusMailbox({
    required this.mailboxCount,
    required this.messageCount,
    required this.messageReadCount,
  });

  factory SystemStatusMailbox.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusMailboxFromJson(jsonMap);

  @JsonKey(name: 'mailboxCount', includeIfNull: false)
  final int mailboxCount;

  @JsonKey(name: 'messageCount', includeIfNull: false)
  final int messageCount;

  @JsonKey(name: 'messageReadCount', includeIfNull: false)
  final int messageReadCount;

  Map<String, dynamic> toJson() => _$SystemStatusMailboxToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatusFileCloud implements OpenApiContent {
  const SystemStatusFileCloud({
    required this.fileCount,
    required this.fileTotalLength,
    required this.fileContentCount,
    required this.attachmentLength,
    required this.attachmentCount,
    required this.attachmentUntouchedMonth,
    required this.countRecentlyAccessed,
    required this.countWeekAccessed,
  });

  factory SystemStatusFileCloud.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusFileCloudFromJson(jsonMap);

  @JsonKey(name: 'fileCount', includeIfNull: false)
  final int fileCount;

  @JsonKey(name: 'fileTotalLength', includeIfNull: false)
  final int fileTotalLength;

  @JsonKey(name: 'fileContentCount', includeIfNull: false)
  final int fileContentCount;

  @JsonKey(name: 'attachmentLength', includeIfNull: false)
  final int attachmentLength;

  @JsonKey(name: 'attachmentCount', includeIfNull: false)
  final int attachmentCount;

  @JsonKey(name: 'attachmentUntouchedMonth', includeIfNull: false)
  final int attachmentUntouchedMonth;

  /// Number of files accessed in the last 24 hours, but are older than 48 hours.
  @JsonKey(name: 'countRecentlyAccessed', includeIfNull: false)
  final int countRecentlyAccessed;

  /// Number of files older than 14 days, accessed within the last 7 days.
  @JsonKey(name: 'countWeekAccessed', includeIfNull: false)
  final int countWeekAccessed;

  Map<String, dynamic> toJson() => _$SystemStatusFileCloudToJson(this);

  @override
  String toString() => toJson().toString();
}

/// Emails of the last 24 hours which somebody asked for without being signed in.
@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatusSentEmail implements OpenApiContent {
  const SystemStatusSentEmail({
    required this.count,
    required this.limit,
    required this.isLimitNear,
    required this.withoutSender,
  });

  factory SystemStatusSentEmail.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusSentEmailFromJson(jsonMap);

  @JsonKey(name: 'count', includeIfNull: false)
  final int count;

  @JsonKey(name: 'limit', includeIfNull: false)
  final int limit;

  /// Whether half of the limit is used up.
  @JsonKey(name: 'isLimitNear', includeIfNull: false)
  final bool isLimitNear;

  /// For how many of them the server doesn't know who asked. The limits for each sender don't apply to those.
  @JsonKey(name: 'withoutSender', includeIfNull: false)
  final int withoutSender;

  Map<String, dynamic> toJson() => _$SystemStatusSentEmailToJson(this);

  @override
  String toString() => toJson().toString();
}

/// Codes for signing in, of the last 24 hours.
@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatusSignIn implements OpenApiContent {
  const SystemStatusSignIn({
    required this.wrongTries,
    required this.addressesWithWrongTries,
    required this.isUnusual,
  });

  factory SystemStatusSignIn.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusSignInFromJson(jsonMap);

  @JsonKey(name: 'wrongTries', includeIfNull: false)
  final int wrongTries;

  /// For how many addresses there were three or more wrong codes.
  @JsonKey(name: 'addressesWithWrongTries', includeIfNull: false)
  final int addressesWithWrongTries;

  /// Whether so many of them look like somebody is guessing.
  @JsonKey(name: 'isUnusual', includeIfNull: false)
  final bool isUnusual;

  Map<String, dynamic> toJson() => _$SystemStatusSignInToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SystemStatus implements OpenApiContent {
  const SystemStatus({
    required this.user,
    required this.website,
    required this.mailbox,
    required this.fileCloud,
    required this.sentEmail,
    required this.signIn,
    required this.queryTime,
  });

  factory SystemStatus.fromJson(Map<String, dynamic> jsonMap) =>
      _$SystemStatusFromJson(jsonMap);

  @JsonKey(name: 'user', includeIfNull: false)
  final SystemStatusUser user;

  @JsonKey(name: 'website', includeIfNull: false)
  final SystemStatusWebsite website;

  @JsonKey(name: 'mailbox', includeIfNull: false)
  final SystemStatusMailbox mailbox;

  @JsonKey(name: 'fileCloud', includeIfNull: false)
  final SystemStatusFileCloud fileCloud;

  /// Emails of the last 24 hours which somebody asked for without being signed in.
  @JsonKey(name: 'sentEmail', includeIfNull: false)
  final SystemStatusSentEmail sentEmail;

  /// Codes for signing in, of the last 24 hours.
  @JsonKey(name: 'signIn', includeIfNull: false)
  final SystemStatusSignIn signIn;

  @JsonKey(name: 'queryTime', includeIfNull: false)
  final int queryTime;

  Map<String, dynamic> toJson() => _$SystemStatusToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SignInRequest implements OpenApiContent {
  const SignInRequest({required this.email, this.secret});

  factory SignInRequest.fromJson(Map<String, dynamic> jsonMap) =>
      _$SignInRequestFromJson(jsonMap);

  @JsonKey(name: 'email', includeIfNull: false)
  final String email;

  /// From an earlier request of this device. If that one still waits for a code to the same address, the same code is sent again. Otherwise it ends.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String? secret;

  Map<String, dynamic> toJson() => _$SignInRequestToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SignInStarted implements OpenApiContent {
  const SignInStarted({
    required this.secret,
    required this.linkId,
    required this.codeLength,
    required this.expiresInSeconds,
  });

  factory SignInStarted.fromJson(Map<String, dynamic> jsonMap) =>
      _$SignInStartedFromJson(jsonMap);

  /// The code only works together with it. It must stay on the device.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String secret;

  /// The link in the email ends with this, a dot and the code. Another one is from another email.
  @JsonKey(name: 'linkId', includeIfNull: false)
  final String linkId;

  @JsonKey(name: 'codeLength', includeIfNull: false)
  final int codeLength;

  @JsonKey(name: 'expiresInSeconds', includeIfNull: false)
  final int expiresInSeconds;

  Map<String, dynamic> toJson() => _$SignInStartedToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SignInCode implements OpenApiContent {
  const SignInCode({
    required this.secret,
    required this.code,
    this.asksAboutDeleted,
  });

  factory SignInCode.fromJson(Map<String, dynamic> jsonMap) =>
      _$SignInCodeFromJson(jsonMap);

  @JsonKey(name: 'secret', includeIfNull: false)
  final String secret;

  @JsonKey(name: 'code', includeIfNull: false)
  final String code;

  /// Whether the app asks before it takes back a deleted account. Without it, signing in takes the account back.
  @JsonKey(name: 'asksAboutDeleted', includeIfNull: false)
  final bool? asksAboutDeleted;

  Map<String, dynamic> toJson() => _$SignInCodeToJson(this);

  @override
  String toString() => toJson().toString();
}

/// What is left of an account until it is erased.
@JsonSerializable()
@ApiUuidJsonConverter()
class DeletedAccount implements OpenApiContent {
  const DeletedAccount({
    required this.deletedAt,
    required this.erasedAt,
    required this.vaultCount,
    required this.mailboxCount,
  });

  factory DeletedAccount.fromJson(Map<String, dynamic> jsonMap) =>
      _$DeletedAccountFromJson(jsonMap);

  @JsonKey(name: 'deletedAt', includeIfNull: false)
  final DateTime deletedAt;

  @JsonKey(name: 'erasedAt', includeIfNull: false)
  final DateTime erasedAt;

  @JsonKey(name: 'vaultCount', includeIfNull: false)
  final int vaultCount;

  @JsonKey(name: 'mailboxCount', includeIfNull: false)
  final int mailboxCount;

  Map<String, dynamic> toJson() => _$DeletedAccountToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SignInDone implements OpenApiContent {
  const SignInDone({
    required this.authToken,
    required this.isNewAccount,
    this.deletedAccount,
  });

  factory SignInDone.fromJson(Map<String, dynamic> jsonMap) =>
      _$SignInDoneFromJson(jsonMap);

  @JsonKey(name: 'authToken', includeIfNull: false)
  final String authToken;

  @JsonKey(name: 'isNewAccount', includeIfNull: false)
  final bool isNewAccount;

  /// What is left of an account until it is erased.
  @JsonKey(name: 'deletedAccount', includeIfNull: false)
  final DeletedAccount? deletedAccount;

  Map<String, dynamic> toJson() => _$SignInDoneToJson(this);

  @override
  String toString() => toJson().toString();
}

enum SignInRefusedReason {
  @JsonValue('wrongCode')
  wrongCode,
  @JsonValue('expired')
  expired,
  @JsonValue('ended')
  ended,
}

extension SignInRefusedReasonExt on SignInRefusedReason {
  static final Map<String, SignInRefusedReason> _names = {
    'wrongCode': SignInRefusedReason.wrongCode,
    'expired': SignInRefusedReason.expired,
    'ended': SignInRefusedReason.ended,
  };
  static SignInRefusedReason fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for SignInRefusedReason');
  String get name => toString().substring(20);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class SignInRefused implements OpenApiContent {
  const SignInRefused({required this.reason, required this.triesLeft});

  factory SignInRefused.fromJson(Map<String, dynamic> jsonMap) =>
      _$SignInRefusedFromJson(jsonMap);

  /// After wrongCode there are more tries. The others need a new email. ended means that it was used, replaced or tried too often.
  @JsonKey(name: 'reason', includeIfNull: false)
  final SignInRefusedReason reason;

  @JsonKey(name: 'triesLeft', includeIfNull: false)
  final int triesLeft;

  Map<String, dynamic> toJson() => _$SignInRefusedToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserEmail implements OpenApiContent {
  const UserEmail({required this.address, required this.confirmedAt});

  factory UserEmail.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserEmailFromJson(jsonMap);

  @JsonKey(name: 'address', includeIfNull: false)
  final String address;

  @JsonKey(name: 'confirmedAt', includeIfNull: false)
  final DateTime confirmedAt;

  Map<String, dynamic> toJson() => _$UserEmailToJson(this);

  @override
  String toString() => toJson().toString();
}

enum EmailChangeSystem {
  @JsonValue('android')
  android,
  @JsonValue('ios')
  ios,
  @JsonValue('macos')
  macos,
  @JsonValue('windows')
  windows,
  @JsonValue('linux')
  linux,
  @JsonValue('web')
  web,
  @JsonValue('unknown')
  unknown,
}

extension EmailChangeSystemExt on EmailChangeSystem {
  static final Map<String, EmailChangeSystem> _names = {
    'android': EmailChangeSystem.android,
    'ios': EmailChangeSystem.ios,
    'macos': EmailChangeSystem.macos,
    'windows': EmailChangeSystem.windows,
    'linux': EmailChangeSystem.linux,
    'web': EmailChangeSystem.web,
    'unknown': EmailChangeSystem.unknown,
  };
  static EmailChangeSystem fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for EmailChangeSystem');
  String get name => toString().substring(18);
}

/// The address of the account is going to change.
@JsonSerializable()
@ApiUuidJsonConverter()
class EmailChange implements OpenApiContent {
  const EmailChange({
    required this.address,
    required this.requestedAt,
    required this.changesAt,
    required this.system,
    required this.isCurrentDevice,
  });

  factory EmailChange.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailChangeFromJson(jsonMap);

  /// The new one. Only the device which asked gets all of it, others something like a…@example.org.
  @JsonKey(name: 'address', includeIfNull: false)
  final String address;

  @JsonKey(name: 'requestedAt', includeIfNull: false)
  final DateTime requestedAt;

  /// Until then it can be stopped.
  @JsonKey(name: 'changesAt', includeIfNull: false)
  final DateTime changesAt;

  /// What the device which asked says about itself.
  @JsonKey(name: 'system', includeIfNull: false)
  final EmailChangeSystem system;

  /// Whether it was the device which asks now.
  @JsonKey(name: 'isCurrentDevice', includeIfNull: false)
  final bool isCurrentDevice;

  Map<String, dynamic> toJson() => _$EmailChangeToJson(this);

  @override
  String toString() => toJson().toString();
}

enum AccountDeletionSystem {
  @JsonValue('android')
  android,
  @JsonValue('ios')
  ios,
  @JsonValue('macos')
  macos,
  @JsonValue('windows')
  windows,
  @JsonValue('linux')
  linux,
  @JsonValue('web')
  web,
  @JsonValue('unknown')
  unknown,
}

extension AccountDeletionSystemExt on AccountDeletionSystem {
  static final Map<String, AccountDeletionSystem> _names = {
    'android': AccountDeletionSystem.android,
    'ios': AccountDeletionSystem.ios,
    'macos': AccountDeletionSystem.macos,
    'windows': AccountDeletionSystem.windows,
    'linux': AccountDeletionSystem.linux,
    'web': AccountDeletionSystem.web,
    'unknown': AccountDeletionSystem.unknown,
  };
  static AccountDeletionSystem fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for AccountDeletionSystem');
  String get name => toString().substring(22);
}

/// The account is going to be closed.
@JsonSerializable()
@ApiUuidJsonConverter()
class AccountDeletion implements OpenApiContent {
  const AccountDeletion({
    required this.requestedAt,
    required this.closesAt,
    required this.system,
    required this.isCurrentDevice,
  });

  factory AccountDeletion.fromJson(Map<String, dynamic> jsonMap) =>
      _$AccountDeletionFromJson(jsonMap);

  @JsonKey(name: 'requestedAt', includeIfNull: false)
  final DateTime requestedAt;

  /// Until then it can be stopped.
  @JsonKey(name: 'closesAt', includeIfNull: false)
  final DateTime closesAt;

  /// What the device which asked says about itself.
  @JsonKey(name: 'system', includeIfNull: false)
  final AccountDeletionSystem system;

  /// Whether it was the device which asks now.
  @JsonKey(name: 'isCurrentDevice', includeIfNull: false)
  final bool isCurrentDevice;

  Map<String, dynamic> toJson() => _$AccountDeletionToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserInfo implements OpenApiContent {
  const UserInfo({
    this.id,
    required this.emails,
    this.emailChange,
    this.deletion,
  });

  factory UserInfo.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserInfoFromJson(jsonMap);

  /// Stays the same if the email address changes.
  @JsonKey(name: 'id', includeIfNull: false)
  @ApiUuidJsonConverter()
  final ApiUuid? id;

  @JsonKey(name: 'emails', includeIfNull: false)
  final List<UserEmail> emails;

  /// The address of the account is going to change.
  @JsonKey(name: 'emailChange', includeIfNull: false)
  final EmailChange? emailChange;

  /// The account is going to be closed.
  @JsonKey(name: 'deletion', includeIfNull: false)
  final AccountDeletion? deletion;

  Map<String, dynamic> toJson() => _$UserInfoToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AccountDeletionRequest implements OpenApiContent {
  const AccountDeletionRequest({this.secret, this.code});

  factory AccountDeletionRequest.fromJson(Map<String, dynamic> jsonMap) =>
      _$AccountDeletionRequestFromJson(jsonMap);

  /// From the request which sent a code for deleteAccount. Without it and its code, the deletion waits. Only a device which signed in with a code can ask for that.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String? secret;

  @JsonKey(name: 'code', includeIfNull: false)
  final String? code;

  Map<String, dynamic> toJson() => _$AccountDeletionRequestToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AccountDeletionStarted implements OpenApiContent {
  const AccountDeletionStarted({
    required this.isClosed,
    required this.closesAt,
    required this.erasedAt,
  });

  factory AccountDeletionStarted.fromJson(Map<String, dynamic> jsonMap) =>
      _$AccountDeletionStartedFromJson(jsonMap);

  /// Whether that happened already. Then this device is signed out, too.
  @JsonKey(name: 'isClosed', includeIfNull: false)
  final bool isClosed;

  @JsonKey(name: 'closesAt', includeIfNull: false)
  final DateTime closesAt;

  /// Until then, whoever signs in can take the account back.
  @JsonKey(name: 'erasedAt', includeIfNull: false)
  final DateTime erasedAt;

  Map<String, dynamic> toJson() => _$AccountDeletionStartedToJson(this);

  @override
  String toString() => toJson().toString();
}

enum AccountDeletionRefusedReason {
  @JsonValue('wrongCode')
  wrongCode,
  @JsonValue('expired')
  expired,
  @JsonValue('ended')
  ended,
  @JsonValue('deviceWithoutCode')
  deviceWithoutCode,
}

extension AccountDeletionRefusedReasonExt on AccountDeletionRefusedReason {
  static final Map<String, AccountDeletionRefusedReason> _names = {
    'wrongCode': AccountDeletionRefusedReason.wrongCode,
    'expired': AccountDeletionRefusedReason.expired,
    'ended': AccountDeletionRefusedReason.ended,
    'deviceWithoutCode': AccountDeletionRefusedReason.deviceWithoutCode,
  };
  static AccountDeletionRefusedReason fromName(String name) =>
      _names[name] ??
      _throwStateError(
        'Invalid enum name: $name for AccountDeletionRefusedReason',
      );
  String get name => toString().substring(29);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AccountDeletionRefused implements OpenApiContent {
  const AccountDeletionRefused({required this.reason, required this.triesLeft});

  factory AccountDeletionRefused.fromJson(Map<String, dynamic> jsonMap) =>
      _$AccountDeletionRefusedFromJson(jsonMap);

  /// wrongCode, expired and ended are like for signing in. deviceWithoutCode means that this device needs a code, as it signed in with a link.
  @JsonKey(name: 'reason', includeIfNull: false)
  final AccountDeletionRefusedReason reason;

  @JsonKey(name: 'triesLeft', includeIfNull: false)
  final int triesLeft;

  Map<String, dynamic> toJson() => _$AccountDeletionRefusedToJson(this);

  @override
  String toString() => toJson().toString();
}

enum AccountCodeRequestPurpose {
  @JsonValue('changeEmail')
  changeEmail,
  @JsonValue('deleteAccount')
  deleteAccount,
}

extension AccountCodeRequestPurposeExt on AccountCodeRequestPurpose {
  static final Map<String, AccountCodeRequestPurpose> _names = {
    'changeEmail': AccountCodeRequestPurpose.changeEmail,
    'deleteAccount': AccountCodeRequestPurpose.deleteAccount,
  };
  static AccountCodeRequestPurpose fromName(String name) =>
      _names[name] ??
      _throwStateError(
        'Invalid enum name: $name for AccountCodeRequestPurpose',
      );
  String get name => toString().substring(26);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AccountCodeRequest implements OpenApiContent {
  const AccountCodeRequest({required this.purpose, this.secret});

  factory AccountCodeRequest.fromJson(Map<String, dynamic> jsonMap) =>
      _$AccountCodeRequestFromJson(jsonMap);

  /// What the code confirms. The email says it, and the code works for nothing else.
  @JsonKey(name: 'purpose', includeIfNull: false)
  final AccountCodeRequestPurpose purpose;

  /// From an earlier request of this device. If that one still waits for its code, the same code is sent again. Otherwise it ends.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String? secret;

  Map<String, dynamic> toJson() => _$AccountCodeRequestToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AccountCodeSent implements OpenApiContent {
  const AccountCodeSent({
    required this.secret,
    required this.codeLength,
    required this.expiresInSeconds,
  });

  factory AccountCodeSent.fromJson(Map<String, dynamic> jsonMap) =>
      _$AccountCodeSentFromJson(jsonMap);

  /// The code only works together with it. It must stay on the device.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String secret;

  @JsonKey(name: 'codeLength', includeIfNull: false)
  final int codeLength;

  @JsonKey(name: 'expiresInSeconds', includeIfNull: false)
  final int expiresInSeconds;

  Map<String, dynamic> toJson() => _$AccountCodeSentToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailChangeRequest implements OpenApiContent {
  const EmailChangeRequest({required this.email, this.secret});

  factory EmailChangeRequest.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailChangeRequestFromJson(jsonMap);

  /// The new address.
  @JsonKey(name: 'email', includeIfNull: false)
  final String email;

  /// Like the one of AccountCodeRequest, for the same new address.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String? secret;

  Map<String, dynamic> toJson() => _$EmailChangeRequestToJson(this);

  @override
  String toString() => toJson().toString();
}

enum EmailAddressRefusedReason {
  @JsonValue('ownAddress')
  ownAddress,
  @JsonValue('currentAddress')
  currentAddress,
}

extension EmailAddressRefusedReasonExt on EmailAddressRefusedReason {
  static final Map<String, EmailAddressRefusedReason> _names = {
    'ownAddress': EmailAddressRefusedReason.ownAddress,
    'currentAddress': EmailAddressRefusedReason.currentAddress,
  };
  static EmailAddressRefusedReason fromName(String name) =>
      _names[name] ??
      _throwStateError(
        'Invalid enum name: $name for EmailAddressRefusedReason',
      );
  String get name => toString().substring(26);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailAddressRefused implements OpenApiContent {
  const EmailAddressRefused({required this.reason});

  factory EmailAddressRefused.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailAddressRefusedFromJson(jsonMap);

  /// ownAddress means that its mail arrives in AuthPass Cloud itself. currentAddress is what the account has already.
  @JsonKey(name: 'reason', includeIfNull: false)
  final EmailAddressRefusedReason reason;

  Map<String, dynamic> toJson() => _$EmailAddressRefusedToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailChangeCodes implements OpenApiContent {
  const EmailChangeCodes({
    required this.secret,
    required this.code,
    this.currentSecret,
    this.currentCode,
  });

  factory EmailChangeCodes.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailChangeCodesFromJson(jsonMap);

  /// From the request which sent the code to the new address.
  @JsonKey(name: 'secret', includeIfNull: false)
  final String secret;

  @JsonKey(name: 'code', includeIfNull: false)
  final String code;

  /// From the request which sent a code to the current address. Without it and its code, the change waits. Only a device which signed in with a code can ask for that.
  @JsonKey(name: 'currentSecret', includeIfNull: false)
  final String? currentSecret;

  @JsonKey(name: 'currentCode', includeIfNull: false)
  final String? currentCode;

  Map<String, dynamic> toJson() => _$EmailChangeCodesToJson(this);

  @override
  String toString() => toJson().toString();
}

enum EmailChangeRefusedReason {
  @JsonValue('wrongCode')
  wrongCode,
  @JsonValue('expired')
  expired,
  @JsonValue('ended')
  ended,
  @JsonValue('deviceWithoutCode')
  deviceWithoutCode,
  @JsonValue('addressInUse')
  addressInUse,
}

extension EmailChangeRefusedReasonExt on EmailChangeRefusedReason {
  static final Map<String, EmailChangeRefusedReason> _names = {
    'wrongCode': EmailChangeRefusedReason.wrongCode,
    'expired': EmailChangeRefusedReason.expired,
    'ended': EmailChangeRefusedReason.ended,
    'deviceWithoutCode': EmailChangeRefusedReason.deviceWithoutCode,
    'addressInUse': EmailChangeRefusedReason.addressInUse,
  };
  static EmailChangeRefusedReason fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for EmailChangeRefusedReason');
  String get name => toString().substring(25);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailChangeRefused implements OpenApiContent {
  const EmailChangeRefused({
    required this.reason,
    required this.isCurrentAddress,
    required this.triesLeft,
  });

  factory EmailChangeRefused.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailChangeRefusedFromJson(jsonMap);

  /// wrongCode, expired and ended are about one of the codes, like for signing in. deviceWithoutCode means that this device needs both codes, as it signed in with a link. addressInUse means that the new address has an account of its own.
  @JsonKey(name: 'reason', includeIfNull: false)
  final EmailChangeRefusedReason reason;

  /// Whether it is about the code from the current address, and not the one from the new address.
  @JsonKey(name: 'isCurrentAddress', includeIfNull: false)
  final bool isCurrentAddress;

  @JsonKey(name: 'triesLeft', includeIfNull: false)
  final int triesLeft;

  Map<String, dynamic> toJson() => _$EmailChangeRefusedToJson(this);

  @override
  String toString() => toJson().toString();
}

enum UserDeviceSystem {
  @JsonValue('android')
  android,
  @JsonValue('ios')
  ios,
  @JsonValue('macos')
  macos,
  @JsonValue('windows')
  windows,
  @JsonValue('linux')
  linux,
  @JsonValue('web')
  web,
  @JsonValue('unknown')
  unknown,
}

extension UserDeviceSystemExt on UserDeviceSystem {
  static final Map<String, UserDeviceSystem> _names = {
    'android': UserDeviceSystem.android,
    'ios': UserDeviceSystem.ios,
    'macos': UserDeviceSystem.macos,
    'windows': UserDeviceSystem.windows,
    'linux': UserDeviceSystem.linux,
    'web': UserDeviceSystem.web,
    'unknown': UserDeviceSystem.unknown,
  };
  static UserDeviceSystem fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for UserDeviceSystem');
  String get name => toString().substring(17);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserDevice implements OpenApiContent {
  const UserDevice({
    required this.id,
    required this.system,
    this.appVersion,
    required this.signedInAt,
    this.lastUsedAt,
    required this.isCurrent,
    required this.withCode,
  });

  factory UserDevice.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserDeviceFromJson(jsonMap);

  @JsonKey(name: 'id', includeIfNull: false)
  @ApiUuidJsonConverter()
  final ApiUuid id;

  /// What the device says about itself.
  @JsonKey(name: 'system', includeIfNull: false)
  final UserDeviceSystem system;

  /// For example 2.0.0. Missing if the device doesn't tell.
  @JsonKey(name: 'appVersion', includeIfNull: false)
  final String? appVersion;

  @JsonKey(name: 'signedInAt', includeIfNull: false)
  final DateTime signedInAt;

  /// Can be up to an hour older than the last use. Missing if the device wasn't used since the server records it.
  @JsonKey(name: 'lastUsedAt', includeIfNull: false)
  final DateTime? lastUsedAt;

  /// Whether this is the device which asks.
  @JsonKey(name: 'isCurrent', includeIfNull: false)
  final bool isCurrent;

  /// Whether it signed in with a code. Older versions of AuthPass use a link.
  @JsonKey(name: 'withCode', includeIfNull: false)
  final bool withCode;

  Map<String, dynamic> toJson() => _$UserDeviceToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserDeviceList implements OpenApiContent {
  const UserDeviceList({required this.devices});

  factory UserDeviceList.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserDeviceListFromJson(jsonMap);

  @JsonKey(name: 'devices', includeIfNull: false)
  final List<UserDevice> devices;

  Map<String, dynamic> toJson() => _$UserDeviceListToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class DeviceSignOutRequest implements OpenApiContent {
  const DeviceSignOutRequest({this.deviceIds, this.isLost});

  factory DeviceSignOutRequest.fromJson(Map<String, dynamic> jsonMap) =>
      _$DeviceSignOutRequestFromJson(jsonMap);

  /// Which devices to sign out. If missing, the one which asks.
  @JsonKey(name: 'deviceIds', includeIfNull: false)
  final List<ApiUuid>? deviceIds;

  /// Whether they were lost or stolen. Then they forget Quick Unlock once they are online. Only a device which signed in with a code can ask for that.
  @JsonKey(name: 'isLost', includeIfNull: false)
  final bool? isLost;

  Map<String, dynamic> toJson() => _$DeviceSignOutRequestToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class DeviceEnded implements OpenApiContent {
  const DeviceEnded({required this.isLost});

  factory DeviceEnded.fromJson(Map<String, dynamic> jsonMap) =>
      _$DeviceEndedFromJson(jsonMap);

  /// Somebody reported this device as lost. It has to forget what opens its vaults without the master password.
  @JsonKey(name: 'isLost', includeIfNull: false)
  final bool isLost;

  Map<String, dynamic> toJson() => _$DeviceEndedToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class RegisterRequest implements OpenApiContent {
  const RegisterRequest({required this.email});

  factory RegisterRequest.fromJson(Map<String, dynamic> jsonMap) =>
      _$RegisterRequestFromJson(jsonMap);

  /// Email address for the current user.
  @JsonKey(name: 'email', includeIfNull: false)
  final String email;

  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailLimitReached implements OpenApiContent {
  const EmailLimitReached({required this.nextAt});

  factory EmailLimitReached.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailLimitReachedFromJson(jsonMap);

  /// When the next email can be sent.
  @JsonKey(name: 'nextAt', includeIfNull: false)
  final DateTime nextAt;

  Map<String, dynamic> toJson() => _$EmailLimitReachedToJson(this);

  @override
  String toString() => toJson().toString();
}

enum RegisterResponseStatus {
  @JsonValue('created')
  created,
  @JsonValue('confirmed')
  confirmed,
}

extension RegisterResponseStatusExt on RegisterResponseStatus {
  static final Map<String, RegisterResponseStatus> _names = {
    'created': RegisterResponseStatus.created,
    'confirmed': RegisterResponseStatus.confirmed,
  };
  static RegisterResponseStatus fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for RegisterResponseStatus');
  String get name => toString().substring(23);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class RegisterResponse implements OpenApiContent {
  const RegisterResponse({
    required this.userUuid,
    required this.authToken,
    required this.status,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> jsonMap) =>
      _$RegisterResponseFromJson(jsonMap);

  /// Uuid of the newly registered user.
  @JsonKey(name: 'userUuid', includeIfNull: false)
  final String userUuid;

  /// Auth token which can be used for authentication, once email is confirmed.
  @JsonKey(name: 'authToken', includeIfNull: false)
  final String authToken;

  /// Status of the user and auth token (created or confirmed).
  @JsonKey(name: 'status', includeIfNull: false)
  final RegisterResponseStatus status;

  Map<String, dynamic> toJson() => _$RegisterResponseToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class Page implements OpenApiContent {
  const Page({this.nextPageToken, this.sinceToken});

  factory Page.fromJson(Map<String, dynamic> jsonMap) =>
      _$PageFromJson(jsonMap);

  /// Token for the next page, might be null if there are no more pages.
  @JsonKey(name: 'nextPageToken', includeIfNull: false)
  final String? nextPageToken;

  /// Once everything is synced, this token can be used for subsequent syncs.
  @JsonKey(name: 'sinceToken', includeIfNull: false)
  final String? sinceToken;

  Map<String, dynamic> toJson() => _$PageToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailMessage implements OpenApiContent {
  const EmailMessage({
    required this.id,
    required this.subject,
    required this.sender,
    required this.mailboxEntryUuid,
    required this.createdAt,
    required this.size,
    required this.isRead,
  });

  factory EmailMessage.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailMessageFromJson(jsonMap);

  @JsonKey(name: 'id', includeIfNull: false)
  @ApiUuidJsonConverter()
  final ApiUuid id;

  @JsonKey(name: 'subject', includeIfNull: false)
  final String subject;

  @JsonKey(name: 'sender', includeIfNull: false)
  final String sender;

  @JsonKey(name: 'mailboxEntryUuid', includeIfNull: false)
  @ApiUuidJsonConverter()
  final ApiUuid mailboxEntryUuid;

  @JsonKey(name: 'createdAt', includeIfNull: false)
  final DateTime createdAt;

  /// Body size in bytes.
  @JsonKey(name: 'size', includeIfNull: false)
  final int size;

  /// true if this mail was marked as read.
  @JsonKey(name: 'isRead', includeIfNull: false)
  final bool isRead;

  Map<String, dynamic> toJson() => _$EmailMessageToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class Mailbox implements OpenApiContent {
  const Mailbox({
    required this.id,
    required this.address,
    required this.label,
    required this.entryUuid,
    required this.createdAt,
    required this.isDisabled,
  });

  factory Mailbox.fromJson(Map<String, dynamic> jsonMap) =>
      _$MailboxFromJson(jsonMap);

  @JsonKey(name: 'id', includeIfNull: false)
  @ApiUuidJsonConverter()
  final ApiUuid id;

  /// Unique email address (a@example.com)
  @JsonKey(name: 'address', includeIfNull: false)
  final String address;

  /// Label as given during create. (Can be empty string)
  @JsonKey(name: 'label', includeIfNull: false)
  final String label;

  /// Entry uuid given during create. (Can be empty string)
  @JsonKey(name: 'entryUuid', includeIfNull: false)
  final String entryUuid;

  @JsonKey(name: 'createdAt', includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: 'isDisabled', includeIfNull: false)
  final bool isDisabled;

  Map<String, dynamic> toJson() => _$MailboxToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FileInfo implements OpenApiContent {
  const FileInfo({
    required this.fileToken,
    required this.versionToken,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.readOnly,
    required this.size,
  });

  factory FileInfo.fromJson(Map<String, dynamic> jsonMap) =>
      _$FileInfoFromJson(jsonMap);

  @JsonKey(name: 'fileToken', includeIfNull: false)
  final String fileToken;

  @JsonKey(name: 'versionToken', includeIfNull: false)
  final String versionToken;

  @JsonKey(name: 'name', includeIfNull: false)
  final String name;

  @JsonKey(name: 'createdAt', includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt', includeIfNull: false)
  final DateTime updatedAt;

  @JsonKey(name: 'readOnly', includeIfNull: false)
  final bool readOnly;

  @JsonKey(name: 'size', includeIfNull: false)
  final int size;

  Map<String, dynamic> toJson() => _$FileInfoToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FileListResponse implements OpenApiContent {
  const FileListResponse({required this.files});

  factory FileListResponse.fromJson(Map<String, dynamic> jsonMap) =>
      _$FileListResponseFromJson(jsonMap);

  @JsonKey(name: 'files', includeIfNull: false)
  final List<FileInfo> files;

  Map<String, dynamic> toJson() => _$FileListResponseToJson(this);

  @override
  String toString() => toJson().toString();
}

/// Object wrapping a [attachmentToken].
@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentId implements OpenApiContent {
  const AttachmentId({required this.attachmentToken});

  factory AttachmentId.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentIdFromJson(jsonMap);

  @JsonKey(name: 'attachmentToken', includeIfNull: false)
  final String attachmentToken;

  Map<String, dynamic> toJson() => _$AttachmentIdToJson(this);

  @override
  String toString() => toJson().toString();
}

/// Object wrapping a [fileToken].
@JsonSerializable()
@ApiUuidJsonConverter()
class FileId implements OpenApiContent {
  const FileId({required this.fileToken});

  factory FileId.fromJson(Map<String, dynamic> jsonMap) =>
      _$FileIdFromJson(jsonMap);

  @JsonKey(name: 'fileToken', includeIfNull: false)
  final String fileToken;

  Map<String, dynamic> toJson() => _$FileIdToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentTouch implements OpenApiContent {
  const AttachmentTouch({required this.file, required this.attachmentTokens});

  factory AttachmentTouch.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentTouchFromJson(jsonMap);

  /// Object wrapping a [fileToken].
  @JsonKey(name: 'file', includeIfNull: false)
  final FileId file;

  @JsonKey(name: 'attachmentTokens', includeIfNull: false)
  final List<String> attachmentTokens;

  Map<String, dynamic> toJson() => _$AttachmentTouchToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentTokens implements OpenApiContent {
  const AttachmentTokens({required this.attachmentTokens});

  factory AttachmentTokens.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentTokensFromJson(jsonMap);

  @JsonKey(name: 'attachmentTokens', includeIfNull: false)
  final List<String> attachmentTokens;

  Map<String, dynamic> toJson() => _$AttachmentTokensToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentUsage implements OpenApiContent {
  const AttachmentUsage({
    required this.file,
    required this.versionToken,
    required this.inUse,
    required this.earlierVersions,
    required this.remembered,
  });

  factory AttachmentUsage.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentUsageFromJson(jsonMap);

  /// Object wrapping a [fileToken].
  @JsonKey(name: 'file', includeIfNull: false)
  final FileId file;

  @JsonKey(name: 'versionToken', includeIfNull: false)
  final String versionToken;

  /// In the current version of an entry.
  @JsonKey(name: 'inUse', includeIfNull: false)
  final List<String> inUse;

  /// Only in the history of entries.
  @JsonKey(name: 'earlierVersions', includeIfNull: false)
  final List<String> earlierVersions;

  /// No longer in the file. Not stored, only checked whether they still exist.
  @JsonKey(name: 'remembered', includeIfNull: false)
  final List<String> remembered;

  Map<String, dynamic> toJson() => _$AttachmentUsageToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentName implements OpenApiContent {
  const AttachmentName({required this.attachmentToken, required this.name});

  factory AttachmentName.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentNameFromJson(jsonMap);

  @JsonKey(name: 'attachmentToken', includeIfNull: false)
  final String attachmentToken;

  @JsonKey(name: 'name', includeIfNull: false)
  final String name;

  Map<String, dynamic> toJson() => _$AttachmentNameToJson(this);

  @override
  String toString() => toJson().toString();
}

enum AttachmentFileUsage {
  @JsonValue('inUse')
  inUse,
  @JsonValue('earlierVersion')
  earlierVersion,
  @JsonValue('savedState')
  savedState,
  @JsonValue('unknown')
  unknown,
}

extension AttachmentFileUsageExt on AttachmentFileUsage {
  static final Map<String, AttachmentFileUsage> _names = {
    'inUse': AttachmentFileUsage.inUse,
    'earlierVersion': AttachmentFileUsage.earlierVersion,
    'savedState': AttachmentFileUsage.savedState,
    'unknown': AttachmentFileUsage.unknown,
  };
  static AttachmentFileUsage fromName(String name) =>
      _names[name] ??
      _throwStateError('Invalid enum name: $name for AttachmentFileUsage');
  String get name => toString().substring(20);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentFile implements OpenApiContent {
  const AttachmentFile({this.fileToken, this.name, required this.usage});

  factory AttachmentFile.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentFileFromJson(jsonMap);

  /// Missing if the user has no access to the file.
  @JsonKey(name: 'fileToken', includeIfNull: false)
  final String? fileToken;

  /// Missing if the user has no access to the file.
  @JsonKey(name: 'name', includeIfNull: false)
  final String? name;

  /// inUse: in the current version of an entry. earlierVersion: only in the history of entries. savedState: only in an earlier version of the file. unknown: the file was last saved by an app which doesn't tell.
  @JsonKey(name: 'usage', includeIfNull: false)
  final AttachmentFileUsage usage;

  Map<String, dynamic> toJson() => _$AttachmentFileToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class AttachmentInfo implements OpenApiContent {
  const AttachmentInfo({
    required this.attachmentToken,
    this.name,
    required this.createdAt,
    required this.size,
    this.seenAt,
    this.deletedUntil,
    required this.deletable,
    required this.files,
  });

  factory AttachmentInfo.fromJson(Map<String, dynamic> jsonMap) =>
      _$AttachmentInfoFromJson(jsonMap);

  @JsonKey(name: 'attachmentToken', includeIfNull: false)
  final String attachmentToken;

  /// Only for older attachments, until a file remembers it.
  @JsonKey(name: 'name', includeIfNull: false)
  final String? name;

  @JsonKey(name: 'createdAt', includeIfNull: false)
  final DateTime createdAt;

  /// Of the encrypted content.
  @JsonKey(name: 'size', includeIfNull: false)
  final int size;

  /// When a file last contained it.
  @JsonKey(name: 'seenAt', includeIfNull: false)
  final DateTime? seenAt;

  /// Only if it was deleted. Until then, it can be brought back.
  @JsonKey(name: 'deletedUntil', includeIfNull: false)
  final DateTime? deletedUntil;

  @JsonKey(name: 'deletable', includeIfNull: false)
  final bool deletable;

  /// All files which contain it or might do so.
  @JsonKey(name: 'files', includeIfNull: false)
  final List<AttachmentFile> files;

  Map<String, dynamic> toJson() => _$AttachmentInfoToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FileTokenInfo implements OpenApiContent {
  const FileTokenInfo({
    required this.fileToken,
    required this.createdAt,
    required this.label,
    required this.readOnly,
  });

  factory FileTokenInfo.fromJson(Map<String, dynamic> jsonMap) =>
      _$FileTokenInfoFromJson(jsonMap);

  @JsonKey(name: 'fileToken', includeIfNull: false)
  final String fileToken;

  @JsonKey(name: 'createdAt', includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: 'label', includeIfNull: false)
  final String label;

  @JsonKey(name: 'readOnly', includeIfNull: false)
  final bool readOnly;

  Map<String, dynamic> toJson() => _$FileTokenInfoToJson(this);

  @override
  String toString() => toJson().toString();
}

class CheckGetResponse200 extends CheckGetResponse {
  /// Everything OK
  CheckGetResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class CheckGetResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  CheckGetResponse();

  /// Everything OK
  factory CheckGetResponse.response200() => CheckGetResponse200.response200();

  R map<R>({
    required ResponseMap<CheckGetResponse200, R> on200,
    ResponseMap<CheckGetResponse, R>? onElse,
  }) {
    if (this is CheckGetResponse200) {
      return on200((this as CheckGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Everything OK
  @override
  void requireSuccess() {
    if (this is CheckGetResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class CheckStatusPostResponse200 extends CheckStatusPostResponse
    implements OpenApiResponseBodyJson {
  /// Status
  CheckStatusPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final SystemStatus body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class CheckStatusPostResponse extends OpenApiResponse
    implements HasSuccessResponse<SystemStatus> {
  CheckStatusPostResponse();

  /// Status
  factory CheckStatusPostResponse.response200(SystemStatus body) =>
      CheckStatusPostResponse200.response200(body);

  R map<R>({
    required ResponseMap<CheckStatusPostResponse200, R> on200,
    ResponseMap<CheckStatusPostResponse, R>? onElse,
  }) {
    if (this is CheckStatusPostResponse200) {
      return on200((this as CheckStatusPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Status
  @override
  SystemStatus requireSuccess() {
    if (this is CheckStatusPostResponse200) {
      return (this as CheckStatusPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserGetResponse200 extends UserGetResponse
    implements OpenApiResponseBodyJson {
  /// OK
  UserGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final UserInfo body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserGetResponse extends OpenApiResponse
    implements HasSuccessResponse<UserInfo> {
  UserGetResponse();

  /// OK
  factory UserGetResponse.response200(UserInfo body) =>
      UserGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<UserGetResponse200, R> on200,
    ResponseMap<UserGetResponse, R>? onElse,
  }) {
    if (this is UserGetResponse200) {
      return on200((this as UserGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  UserInfo requireSuccess() {
    if (this is UserGetResponse200) {
      return (this as UserGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserAccountDeletePostResponse200 extends UserAccountDeletePostResponse
    implements OpenApiResponseBodyJson {
  /// Says when that happens, or happened.
  UserAccountDeletePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final AccountDeletionStarted body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserAccountDeletePostResponse403 extends UserAccountDeletePostResponse
    implements OpenApiResponseBodyJson {
  /// The account stays as it is.
  UserAccountDeletePostResponse403.response403(this.body)
    : status = 403,
      bodyJson = body.toJson();

  @override
  final int status;

  final AccountDeletionRefused body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserAccountDeletePostResponse429 extends UserAccountDeletePostResponse
    implements OpenApiResponseBodyJson {
  /// Without a code, the address gets an email about it, and that can't be sent at the moment.
  UserAccountDeletePostResponse429.response429(this.body)
    : status = 429,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailLimitReached body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserAccountDeletePostResponse extends OpenApiResponse
    implements HasSuccessResponse<AccountDeletionStarted> {
  UserAccountDeletePostResponse();

  /// Says when that happens, or happened.
  factory UserAccountDeletePostResponse.response200(
    AccountDeletionStarted body,
  ) => UserAccountDeletePostResponse200.response200(body);

  /// The account stays as it is.
  factory UserAccountDeletePostResponse.response403(
    AccountDeletionRefused body,
  ) => UserAccountDeletePostResponse403.response403(body);

  /// Without a code, the address gets an email about it, and that can't be sent at the moment.
  factory UserAccountDeletePostResponse.response429(EmailLimitReached body) =>
      UserAccountDeletePostResponse429.response429(body);

  R map<R>({
    required ResponseMap<UserAccountDeletePostResponse200, R> on200,
    required ResponseMap<UserAccountDeletePostResponse403, R> on403,
    required ResponseMap<UserAccountDeletePostResponse429, R> on429,
    ResponseMap<UserAccountDeletePostResponse, R>? onElse,
  }) {
    if (this is UserAccountDeletePostResponse200) {
      return on200((this as UserAccountDeletePostResponse200));
    } else if (this is UserAccountDeletePostResponse403) {
      return on403((this as UserAccountDeletePostResponse403));
    } else if (this is UserAccountDeletePostResponse429) {
      return on429((this as UserAccountDeletePostResponse429));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Says when that happens, or happened.
  @override
  AccountDeletionStarted requireSuccess() {
    if (this is UserAccountDeletePostResponse200) {
      return (this as UserAccountDeletePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserAccountDeleteCancelPostResponse200
    extends UserAccountDeleteCancelPostResponse {
  /// The account stays.
  UserAccountDeleteCancelPostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class UserAccountDeleteCancelPostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  UserAccountDeleteCancelPostResponse();

  /// The account stays.
  factory UserAccountDeleteCancelPostResponse.response200() =>
      UserAccountDeleteCancelPostResponse200.response200();

  R map<R>({
    required ResponseMap<UserAccountDeleteCancelPostResponse200, R> on200,
    ResponseMap<UserAccountDeleteCancelPostResponse, R>? onElse,
  }) {
    if (this is UserAccountDeleteCancelPostResponse200) {
      return on200((this as UserAccountDeleteCancelPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The account stays.
  @override
  void requireSuccess() {
    if (this is UserAccountDeleteCancelPostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserAccountDeleteStopGetResponse200
    extends UserAccountDeleteStopGetResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserAccountDeleteStopGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserAccountDeleteStopGetResponse400
    extends UserAccountDeleteStopGetResponse
    implements OpenApiResponseBodyString {
  /// Invalid token.
  UserAccountDeleteStopGetResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserAccountDeleteStopGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserAccountDeleteStopGetResponse();

  /// OK
  factory UserAccountDeleteStopGetResponse.response200(String body) =>
      UserAccountDeleteStopGetResponse200.response200(body);

  /// Invalid token.
  factory UserAccountDeleteStopGetResponse.response400(String body) =>
      UserAccountDeleteStopGetResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserAccountDeleteStopGetResponse200, R> on200,
    required ResponseMap<UserAccountDeleteStopGetResponse400, R> on400,
    ResponseMap<UserAccountDeleteStopGetResponse, R>? onElse,
  }) {
    if (this is UserAccountDeleteStopGetResponse200) {
      return on200((this as UserAccountDeleteStopGetResponse200));
    } else if (this is UserAccountDeleteStopGetResponse400) {
      return on400((this as UserAccountDeleteStopGetResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserAccountDeleteStopGetResponse200) {
      return (this as UserAccountDeleteStopGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserAccountDeleteStopPostResponse200
    extends UserAccountDeleteStopPostResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserAccountDeleteStopPostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserAccountDeleteStopPostResponse400
    extends UserAccountDeleteStopPostResponse
    implements OpenApiResponseBodyString {
  /// Invalid token.
  UserAccountDeleteStopPostResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserAccountDeleteStopPostResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserAccountDeleteStopPostResponse();

  /// OK
  factory UserAccountDeleteStopPostResponse.response200(String body) =>
      UserAccountDeleteStopPostResponse200.response200(body);

  /// Invalid token.
  factory UserAccountDeleteStopPostResponse.response400(String body) =>
      UserAccountDeleteStopPostResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserAccountDeleteStopPostResponse200, R> on200,
    required ResponseMap<UserAccountDeleteStopPostResponse400, R> on400,
    ResponseMap<UserAccountDeleteStopPostResponse, R>? onElse,
  }) {
    if (this is UserAccountDeleteStopPostResponse200) {
      return on200((this as UserAccountDeleteStopPostResponse200));
    } else if (this is UserAccountDeleteStopPostResponse400) {
      return on400((this as UserAccountDeleteStopPostResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserAccountDeleteStopPostResponse200) {
      return (this as UserAccountDeleteStopPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserAccountDeleteStopPostSchema implements OpenApiContent {
  const UserAccountDeleteStopPostSchema({required this.token});

  factory UserAccountDeleteStopPostSchema.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$UserAccountDeleteStopPostSchemaFromJson(jsonMap);

  @JsonKey(name: 'token', includeIfNull: false)
  final String token;

  Map<String, dynamic> toJson() =>
      _$UserAccountDeleteStopPostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class UserAccountRestorePostResponse200 extends UserAccountRestorePostResponse {
  /// The account is there again, and this device is signed in.
  UserAccountRestorePostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class UserAccountRestorePostResponse401 extends UserAccountRestorePostResponse {
  /// The account was erased or taken back meanwhile.
  UserAccountRestorePostResponse401.response401() : status = 401;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class UserAccountRestorePostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  UserAccountRestorePostResponse();

  /// The account is there again, and this device is signed in.
  factory UserAccountRestorePostResponse.response200() =>
      UserAccountRestorePostResponse200.response200();

  /// The account was erased or taken back meanwhile.
  factory UserAccountRestorePostResponse.response401() =>
      UserAccountRestorePostResponse401.response401();

  R map<R>({
    required ResponseMap<UserAccountRestorePostResponse200, R> on200,
    required ResponseMap<UserAccountRestorePostResponse401, R> on401,
    ResponseMap<UserAccountRestorePostResponse, R>? onElse,
  }) {
    if (this is UserAccountRestorePostResponse200) {
      return on200((this as UserAccountRestorePostResponse200));
    } else if (this is UserAccountRestorePostResponse401) {
      return on401((this as UserAccountRestorePostResponse401));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The account is there again, and this device is signed in.
  @override
  void requireSuccess() {
    if (this is UserAccountRestorePostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserAccountErasePostResponse200 extends UserAccountErasePostResponse {
  /// Nothing is left of the account.
  UserAccountErasePostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class UserAccountErasePostResponse401 extends UserAccountErasePostResponse {
  /// The account was erased or taken back meanwhile.
  UserAccountErasePostResponse401.response401() : status = 401;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class UserAccountErasePostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  UserAccountErasePostResponse();

  /// Nothing is left of the account.
  factory UserAccountErasePostResponse.response200() =>
      UserAccountErasePostResponse200.response200();

  /// The account was erased or taken back meanwhile.
  factory UserAccountErasePostResponse.response401() =>
      UserAccountErasePostResponse401.response401();

  R map<R>({
    required ResponseMap<UserAccountErasePostResponse200, R> on200,
    required ResponseMap<UserAccountErasePostResponse401, R> on401,
    ResponseMap<UserAccountErasePostResponse, R>? onElse,
  }) {
    if (this is UserAccountErasePostResponse200) {
      return on200((this as UserAccountErasePostResponse200));
    } else if (this is UserAccountErasePostResponse401) {
      return on401((this as UserAccountErasePostResponse401));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Nothing is left of the account.
  @override
  void requireSuccess() {
    if (this is UserAccountErasePostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserCodePostResponse200 extends UserCodePostResponse
    implements OpenApiResponseBodyJson {
  /// The email is on its way.
  UserCodePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final AccountCodeSent body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserCodePostResponse429 extends UserCodePostResponse
    implements OpenApiResponseBodyJson {
  /// No email can be sent at the moment. An earlier request goes on.
  UserCodePostResponse429.response429(this.body)
    : status = 429,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailLimitReached body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserCodePostResponse extends OpenApiResponse
    implements HasSuccessResponse<AccountCodeSent> {
  UserCodePostResponse();

  /// The email is on its way.
  factory UserCodePostResponse.response200(AccountCodeSent body) =>
      UserCodePostResponse200.response200(body);

  /// No email can be sent at the moment. An earlier request goes on.
  factory UserCodePostResponse.response429(EmailLimitReached body) =>
      UserCodePostResponse429.response429(body);

  R map<R>({
    required ResponseMap<UserCodePostResponse200, R> on200,
    required ResponseMap<UserCodePostResponse429, R> on429,
    ResponseMap<UserCodePostResponse, R>? onElse,
  }) {
    if (this is UserCodePostResponse200) {
      return on200((this as UserCodePostResponse200));
    } else if (this is UserCodePostResponse429) {
      return on429((this as UserCodePostResponse429));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The email is on its way.
  @override
  AccountCodeSent requireSuccess() {
    if (this is UserCodePostResponse200) {
      return (this as UserCodePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserEmailChangePostResponse200 extends UserEmailChangePostResponse
    implements OpenApiResponseBodyJson {
  /// The email is on its way.
  UserEmailChangePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final AccountCodeSent body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserEmailChangePostResponse400 extends UserEmailChangePostResponse {
  /// This is not an email address.
  UserEmailChangePostResponse400.response400() : status = 400;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class UserEmailChangePostResponse403 extends UserEmailChangePostResponse
    implements OpenApiResponseBodyJson {
  /// The account can't have this address.
  UserEmailChangePostResponse403.response403(this.body)
    : status = 403,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailAddressRefused body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserEmailChangePostResponse429 extends UserEmailChangePostResponse
    implements OpenApiResponseBodyJson {
  /// No email can be sent at the moment. An earlier request goes on.
  UserEmailChangePostResponse429.response429(this.body)
    : status = 429,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailLimitReached body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserEmailChangePostResponse extends OpenApiResponse
    implements HasSuccessResponse<AccountCodeSent> {
  UserEmailChangePostResponse();

  /// The email is on its way.
  factory UserEmailChangePostResponse.response200(AccountCodeSent body) =>
      UserEmailChangePostResponse200.response200(body);

  /// This is not an email address.
  factory UserEmailChangePostResponse.response400() =>
      UserEmailChangePostResponse400.response400();

  /// The account can't have this address.
  factory UserEmailChangePostResponse.response403(EmailAddressRefused body) =>
      UserEmailChangePostResponse403.response403(body);

  /// No email can be sent at the moment. An earlier request goes on.
  factory UserEmailChangePostResponse.response429(EmailLimitReached body) =>
      UserEmailChangePostResponse429.response429(body);

  R map<R>({
    required ResponseMap<UserEmailChangePostResponse200, R> on200,
    required ResponseMap<UserEmailChangePostResponse400, R> on400,
    required ResponseMap<UserEmailChangePostResponse403, R> on403,
    required ResponseMap<UserEmailChangePostResponse429, R> on429,
    ResponseMap<UserEmailChangePostResponse, R>? onElse,
  }) {
    if (this is UserEmailChangePostResponse200) {
      return on200((this as UserEmailChangePostResponse200));
    } else if (this is UserEmailChangePostResponse400) {
      return on400((this as UserEmailChangePostResponse400));
    } else if (this is UserEmailChangePostResponse403) {
      return on403((this as UserEmailChangePostResponse403));
    } else if (this is UserEmailChangePostResponse429) {
      return on429((this as UserEmailChangePostResponse429));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The email is on its way.
  @override
  AccountCodeSent requireSuccess() {
    if (this is UserEmailChangePostResponse200) {
      return (this as UserEmailChangePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserEmailChangeConfirmPostResponse200
    extends UserEmailChangeConfirmPostResponse
    implements OpenApiResponseBodyJson {
  /// The address changed, or emailChange says when it will.
  UserEmailChangeConfirmPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final UserInfo body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserEmailChangeConfirmPostResponse403
    extends UserEmailChangeConfirmPostResponse
    implements OpenApiResponseBodyJson {
  /// The address doesn't change.
  UserEmailChangeConfirmPostResponse403.response403(this.body)
    : status = 403,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailChangeRefused body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserEmailChangeConfirmPostResponse extends OpenApiResponse
    implements HasSuccessResponse<UserInfo> {
  UserEmailChangeConfirmPostResponse();

  /// The address changed, or emailChange says when it will.
  factory UserEmailChangeConfirmPostResponse.response200(UserInfo body) =>
      UserEmailChangeConfirmPostResponse200.response200(body);

  /// The address doesn't change.
  factory UserEmailChangeConfirmPostResponse.response403(
    EmailChangeRefused body,
  ) => UserEmailChangeConfirmPostResponse403.response403(body);

  R map<R>({
    required ResponseMap<UserEmailChangeConfirmPostResponse200, R> on200,
    required ResponseMap<UserEmailChangeConfirmPostResponse403, R> on403,
    ResponseMap<UserEmailChangeConfirmPostResponse, R>? onElse,
  }) {
    if (this is UserEmailChangeConfirmPostResponse200) {
      return on200((this as UserEmailChangeConfirmPostResponse200));
    } else if (this is UserEmailChangeConfirmPostResponse403) {
      return on403((this as UserEmailChangeConfirmPostResponse403));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The address changed, or emailChange says when it will.
  @override
  UserInfo requireSuccess() {
    if (this is UserEmailChangeConfirmPostResponse200) {
      return (this as UserEmailChangeConfirmPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserEmailChangeCancelPostResponse200
    extends UserEmailChangeCancelPostResponse {
  /// The address stays.
  UserEmailChangeCancelPostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class UserEmailChangeCancelPostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  UserEmailChangeCancelPostResponse();

  /// The address stays.
  factory UserEmailChangeCancelPostResponse.response200() =>
      UserEmailChangeCancelPostResponse200.response200();

  R map<R>({
    required ResponseMap<UserEmailChangeCancelPostResponse200, R> on200,
    ResponseMap<UserEmailChangeCancelPostResponse, R>? onElse,
  }) {
    if (this is UserEmailChangeCancelPostResponse200) {
      return on200((this as UserEmailChangeCancelPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The address stays.
  @override
  void requireSuccess() {
    if (this is UserEmailChangeCancelPostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserEmailChangeStopGetResponse200 extends UserEmailChangeStopGetResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserEmailChangeStopGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserEmailChangeStopGetResponse400 extends UserEmailChangeStopGetResponse
    implements OpenApiResponseBodyString {
  /// Invalid token.
  UserEmailChangeStopGetResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserEmailChangeStopGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserEmailChangeStopGetResponse();

  /// OK
  factory UserEmailChangeStopGetResponse.response200(String body) =>
      UserEmailChangeStopGetResponse200.response200(body);

  /// Invalid token.
  factory UserEmailChangeStopGetResponse.response400(String body) =>
      UserEmailChangeStopGetResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserEmailChangeStopGetResponse200, R> on200,
    required ResponseMap<UserEmailChangeStopGetResponse400, R> on400,
    ResponseMap<UserEmailChangeStopGetResponse, R>? onElse,
  }) {
    if (this is UserEmailChangeStopGetResponse200) {
      return on200((this as UserEmailChangeStopGetResponse200));
    } else if (this is UserEmailChangeStopGetResponse400) {
      return on400((this as UserEmailChangeStopGetResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserEmailChangeStopGetResponse200) {
      return (this as UserEmailChangeStopGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserEmailChangeStopPostResponse200 extends UserEmailChangeStopPostResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserEmailChangeStopPostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserEmailChangeStopPostResponse400 extends UserEmailChangeStopPostResponse
    implements OpenApiResponseBodyString {
  /// Invalid token.
  UserEmailChangeStopPostResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserEmailChangeStopPostResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserEmailChangeStopPostResponse();

  /// OK
  factory UserEmailChangeStopPostResponse.response200(String body) =>
      UserEmailChangeStopPostResponse200.response200(body);

  /// Invalid token.
  factory UserEmailChangeStopPostResponse.response400(String body) =>
      UserEmailChangeStopPostResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserEmailChangeStopPostResponse200, R> on200,
    required ResponseMap<UserEmailChangeStopPostResponse400, R> on400,
    ResponseMap<UserEmailChangeStopPostResponse, R>? onElse,
  }) {
    if (this is UserEmailChangeStopPostResponse200) {
      return on200((this as UserEmailChangeStopPostResponse200));
    } else if (this is UserEmailChangeStopPostResponse400) {
      return on400((this as UserEmailChangeStopPostResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserEmailChangeStopPostResponse200) {
      return (this as UserEmailChangeStopPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserEmailChangeStopPostSchema implements OpenApiContent {
  const UserEmailChangeStopPostSchema({required this.token});

  factory UserEmailChangeStopPostSchema.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$UserEmailChangeStopPostSchemaFromJson(jsonMap);

  @JsonKey(name: 'token', includeIfNull: false)
  final String token;

  Map<String, dynamic> toJson() => _$UserEmailChangeStopPostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class UserDeviceGetResponse200 extends UserDeviceGetResponse
    implements OpenApiResponseBodyJson {
  /// OK
  UserDeviceGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final UserDeviceList body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserDeviceGetResponse extends OpenApiResponse
    implements HasSuccessResponse<UserDeviceList> {
  UserDeviceGetResponse();

  /// OK
  factory UserDeviceGetResponse.response200(UserDeviceList body) =>
      UserDeviceGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<UserDeviceGetResponse200, R> on200,
    ResponseMap<UserDeviceGetResponse, R>? onElse,
  }) {
    if (this is UserDeviceGetResponse200) {
      return on200((this as UserDeviceGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  UserDeviceList requireSuccess() {
    if (this is UserDeviceGetResponse200) {
      return (this as UserDeviceGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserDeviceSignoutPostResponse200 extends UserDeviceSignoutPostResponse {
  /// They are signed out now, or were already.
  UserDeviceSignoutPostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class UserDeviceSignoutPostResponse403 extends UserDeviceSignoutPostResponse {
  /// They were reported as lost, but the device which asks didn't sign in with a code. Nothing changed.
  UserDeviceSignoutPostResponse403.response403() : status = 403;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class UserDeviceSignoutPostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  UserDeviceSignoutPostResponse();

  /// They are signed out now, or were already.
  factory UserDeviceSignoutPostResponse.response200() =>
      UserDeviceSignoutPostResponse200.response200();

  /// They were reported as lost, but the device which asks didn't sign in with a code. Nothing changed.
  factory UserDeviceSignoutPostResponse.response403() =>
      UserDeviceSignoutPostResponse403.response403();

  R map<R>({
    required ResponseMap<UserDeviceSignoutPostResponse200, R> on200,
    required ResponseMap<UserDeviceSignoutPostResponse403, R> on403,
    ResponseMap<UserDeviceSignoutPostResponse, R>? onElse,
  }) {
    if (this is UserDeviceSignoutPostResponse200) {
      return on200((this as UserDeviceSignoutPostResponse200));
    } else if (this is UserDeviceSignoutPostResponse403) {
      return on403((this as UserDeviceSignoutPostResponse403));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  They are signed out now, or were already.
  @override
  void requireSuccess() {
    if (this is UserDeviceSignoutPostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserDeviceEndedGetResponse200 extends UserDeviceEndedGetResponse
    implements OpenApiResponseBodyJson {
  /// The token worked once, and was ended.
  UserDeviceEndedGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final DeviceEnded body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserDeviceEndedGetResponse401 extends UserDeviceEndedGetResponse {
  /// The token still works, or never did.
  UserDeviceEndedGetResponse401.response401() : status = 401;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class UserDeviceEndedGetResponse extends OpenApiResponse
    implements HasSuccessResponse<DeviceEnded> {
  UserDeviceEndedGetResponse();

  /// The token worked once, and was ended.
  factory UserDeviceEndedGetResponse.response200(DeviceEnded body) =>
      UserDeviceEndedGetResponse200.response200(body);

  /// The token still works, or never did.
  factory UserDeviceEndedGetResponse.response401() =>
      UserDeviceEndedGetResponse401.response401();

  R map<R>({
    required ResponseMap<UserDeviceEndedGetResponse200, R> on200,
    required ResponseMap<UserDeviceEndedGetResponse401, R> on401,
    ResponseMap<UserDeviceEndedGetResponse, R>? onElse,
  }) {
    if (this is UserDeviceEndedGetResponse200) {
      return on200((this as UserDeviceEndedGetResponse200));
    } else if (this is UserDeviceEndedGetResponse401) {
      return on401((this as UserDeviceEndedGetResponse401));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The token worked once, and was ended.
  @override
  DeviceEnded requireSuccess() {
    if (this is UserDeviceEndedGetResponse200) {
      return (this as UserDeviceEndedGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserDeviceEndGetResponse200 extends UserDeviceEndGetResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserDeviceEndGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserDeviceEndGetResponse400 extends UserDeviceEndGetResponse
    implements OpenApiResponseBodyString {
  /// Invalid token.
  UserDeviceEndGetResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserDeviceEndGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserDeviceEndGetResponse();

  /// OK
  factory UserDeviceEndGetResponse.response200(String body) =>
      UserDeviceEndGetResponse200.response200(body);

  /// Invalid token.
  factory UserDeviceEndGetResponse.response400(String body) =>
      UserDeviceEndGetResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserDeviceEndGetResponse200, R> on200,
    required ResponseMap<UserDeviceEndGetResponse400, R> on400,
    ResponseMap<UserDeviceEndGetResponse, R>? onElse,
  }) {
    if (this is UserDeviceEndGetResponse200) {
      return on200((this as UserDeviceEndGetResponse200));
    } else if (this is UserDeviceEndGetResponse400) {
      return on400((this as UserDeviceEndGetResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserDeviceEndGetResponse200) {
      return (this as UserDeviceEndGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserDeviceEndPostResponse200 extends UserDeviceEndPostResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserDeviceEndPostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserDeviceEndPostResponse400 extends UserDeviceEndPostResponse
    implements OpenApiResponseBodyString {
  /// Invalid token.
  UserDeviceEndPostResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserDeviceEndPostResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserDeviceEndPostResponse();

  /// OK
  factory UserDeviceEndPostResponse.response200(String body) =>
      UserDeviceEndPostResponse200.response200(body);

  /// Invalid token.
  factory UserDeviceEndPostResponse.response400(String body) =>
      UserDeviceEndPostResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserDeviceEndPostResponse200, R> on200,
    required ResponseMap<UserDeviceEndPostResponse400, R> on400,
    ResponseMap<UserDeviceEndPostResponse, R>? onElse,
  }) {
    if (this is UserDeviceEndPostResponse200) {
      return on200((this as UserDeviceEndPostResponse200));
    } else if (this is UserDeviceEndPostResponse400) {
      return on400((this as UserDeviceEndPostResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserDeviceEndPostResponse200) {
      return (this as UserDeviceEndPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserDeviceEndPostSchema implements OpenApiContent {
  const UserDeviceEndPostSchema({required this.token});

  factory UserDeviceEndPostSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserDeviceEndPostSchemaFromJson(jsonMap);

  @JsonKey(name: 'token', includeIfNull: false)
  final String token;

  Map<String, dynamic> toJson() => _$UserDeviceEndPostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class UserRegisterPostResponse200 extends UserRegisterPostResponse
    implements OpenApiResponseBodyJson {
  /// OK
  UserRegisterPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final RegisterResponse body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserRegisterPostResponse400 extends UserRegisterPostResponse {
  /// This is not an email address.
  UserRegisterPostResponse400.response400() : status = 400;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class UserRegisterPostResponse429 extends UserRegisterPostResponse
    implements OpenApiResponseBodyJson {
  /// No email can be sent at the moment.
  UserRegisterPostResponse429.response429(this.body)
    : status = 429,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailLimitReached body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserRegisterPostResponse extends OpenApiResponse
    implements HasSuccessResponse<RegisterResponse> {
  UserRegisterPostResponse();

  /// OK
  factory UserRegisterPostResponse.response200(RegisterResponse body) =>
      UserRegisterPostResponse200.response200(body);

  /// This is not an email address.
  factory UserRegisterPostResponse.response400() =>
      UserRegisterPostResponse400.response400();

  /// No email can be sent at the moment.
  factory UserRegisterPostResponse.response429(EmailLimitReached body) =>
      UserRegisterPostResponse429.response429(body);

  R map<R>({
    required ResponseMap<UserRegisterPostResponse200, R> on200,
    required ResponseMap<UserRegisterPostResponse400, R> on400,
    required ResponseMap<UserRegisterPostResponse429, R> on429,
    ResponseMap<UserRegisterPostResponse, R>? onElse,
  }) {
    if (this is UserRegisterPostResponse200) {
      return on200((this as UserRegisterPostResponse200));
    } else if (this is UserRegisterPostResponse400) {
      return on400((this as UserRegisterPostResponse400));
    } else if (this is UserRegisterPostResponse429) {
      return on429((this as UserRegisterPostResponse429));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  RegisterResponse requireSuccess() {
    if (this is UserRegisterPostResponse200) {
      return (this as UserRegisterPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserSigninPostResponse200 extends UserSigninPostResponse
    implements OpenApiResponseBodyJson {
  /// The email is on its way. Says the same whether there is an account or not.
  UserSigninPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final SignInStarted body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserSigninPostResponse400 extends UserSigninPostResponse {
  /// This is not an email address.
  UserSigninPostResponse400.response400() : status = 400;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class UserSigninPostResponse429 extends UserSigninPostResponse
    implements OpenApiResponseBodyJson {
  /// No email can be sent at the moment. An earlier request goes on.
  UserSigninPostResponse429.response429(this.body)
    : status = 429,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailLimitReached body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserSigninPostResponse extends OpenApiResponse
    implements HasSuccessResponse<SignInStarted> {
  UserSigninPostResponse();

  /// The email is on its way. Says the same whether there is an account or not.
  factory UserSigninPostResponse.response200(SignInStarted body) =>
      UserSigninPostResponse200.response200(body);

  /// This is not an email address.
  factory UserSigninPostResponse.response400() =>
      UserSigninPostResponse400.response400();

  /// No email can be sent at the moment. An earlier request goes on.
  factory UserSigninPostResponse.response429(EmailLimitReached body) =>
      UserSigninPostResponse429.response429(body);

  R map<R>({
    required ResponseMap<UserSigninPostResponse200, R> on200,
    required ResponseMap<UserSigninPostResponse400, R> on400,
    required ResponseMap<UserSigninPostResponse429, R> on429,
    ResponseMap<UserSigninPostResponse, R>? onElse,
  }) {
    if (this is UserSigninPostResponse200) {
      return on200((this as UserSigninPostResponse200));
    } else if (this is UserSigninPostResponse400) {
      return on400((this as UserSigninPostResponse400));
    } else if (this is UserSigninPostResponse429) {
      return on429((this as UserSigninPostResponse429));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The email is on its way. Says the same whether there is an account or not.
  @override
  SignInStarted requireSuccess() {
    if (this is UserSigninPostResponse200) {
      return (this as UserSigninPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserSigninCodePostResponse200 extends UserSigninCodePostResponse
    implements OpenApiResponseBodyJson {
  /// The device is signed in.
  UserSigninCodePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final SignInDone body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class UserSigninCodePostResponse403 extends UserSigninCodePostResponse
    implements OpenApiResponseBodyJson {
  /// The code doesn't count.
  UserSigninCodePostResponse403.response403(this.body)
    : status = 403,
      bodyJson = body.toJson();

  @override
  final int status;

  final SignInRefused body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class UserSigninCodePostResponse extends OpenApiResponse
    implements HasSuccessResponse<SignInDone> {
  UserSigninCodePostResponse();

  /// The device is signed in.
  factory UserSigninCodePostResponse.response200(SignInDone body) =>
      UserSigninCodePostResponse200.response200(body);

  /// The code doesn't count.
  factory UserSigninCodePostResponse.response403(SignInRefused body) =>
      UserSigninCodePostResponse403.response403(body);

  R map<R>({
    required ResponseMap<UserSigninCodePostResponse200, R> on200,
    required ResponseMap<UserSigninCodePostResponse403, R> on403,
    ResponseMap<UserSigninCodePostResponse, R>? onElse,
  }) {
    if (this is UserSigninCodePostResponse200) {
      return on200((this as UserSigninCodePostResponse200));
    } else if (this is UserSigninCodePostResponse403) {
      return on403((this as UserSigninCodePostResponse403));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The device is signed in.
  @override
  SignInDone requireSuccess() {
    if (this is UserSigninCodePostResponse200) {
      return (this as UserSigninCodePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

enum EmailStatusGetResponseBody200Status {
  @JsonValue('created')
  created,
  @JsonValue('confirmed')
  confirmed,
}

extension EmailStatusGetResponseBody200StatusExt
    on EmailStatusGetResponseBody200Status {
  static final Map<String, EmailStatusGetResponseBody200Status> _names = {
    'created': EmailStatusGetResponseBody200Status.created,
    'confirmed': EmailStatusGetResponseBody200Status.confirmed,
  };
  static EmailStatusGetResponseBody200Status fromName(String name) =>
      _names[name] ??
      _throwStateError(
        'Invalid enum name: $name for EmailStatusGetResponseBody200Status',
      );
  String get name => toString().substring(36);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailStatusGetResponseBody200 implements OpenApiContent {
  const EmailStatusGetResponseBody200({this.status});

  factory EmailStatusGetResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$EmailStatusGetResponseBody200FromJson(jsonMap);

  @JsonKey(name: 'status', includeIfNull: false)
  final EmailStatusGetResponseBody200Status? status;

  Map<String, dynamic> toJson() => _$EmailStatusGetResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class EmailStatusGetResponse200 extends EmailStatusGetResponse
    implements OpenApiResponseBodyJson {
  /// Whether it was confirmed or not.
  EmailStatusGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final EmailStatusGetResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class EmailStatusGetResponse extends OpenApiResponse
    implements HasSuccessResponse<EmailStatusGetResponseBody200> {
  EmailStatusGetResponse();

  /// Whether it was confirmed or not.
  factory EmailStatusGetResponse.response200(
    EmailStatusGetResponseBody200 body,
  ) => EmailStatusGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<EmailStatusGetResponse200, R> on200,
    ResponseMap<EmailStatusGetResponse, R>? onElse,
  }) {
    if (this is EmailStatusGetResponse200) {
      return on200((this as EmailStatusGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Whether it was confirmed or not.
  @override
  EmailStatusGetResponseBody200 requireSuccess() {
    if (this is EmailStatusGetResponse200) {
      return (this as EmailStatusGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class EmailConfirmGetResponse200 extends EmailConfirmGetResponse
    implements OpenApiResponseBodyString {
  /// OK
  EmailConfirmGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class EmailConfirmGetResponse400 extends EmailConfirmGetResponse
    implements OpenApiResponseBodyString {
  /// Invalid token or email address.
  EmailConfirmGetResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class EmailConfirmGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  EmailConfirmGetResponse();

  /// OK
  factory EmailConfirmGetResponse.response200(String body) =>
      EmailConfirmGetResponse200.response200(body);

  /// Invalid token or email address.
  factory EmailConfirmGetResponse.response400(String body) =>
      EmailConfirmGetResponse400.response400(body);

  R map<R>({
    required ResponseMap<EmailConfirmGetResponse200, R> on200,
    required ResponseMap<EmailConfirmGetResponse400, R> on400,
    ResponseMap<EmailConfirmGetResponse, R>? onElse,
  }) {
    if (this is EmailConfirmGetResponse200) {
      return on200((this as EmailConfirmGetResponse200));
    } else if (this is EmailConfirmGetResponse400) {
      return on400((this as EmailConfirmGetResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is EmailConfirmGetResponse200) {
      return (this as EmailConfirmGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class EmailConfirmPostResponse200 extends EmailConfirmPostResponse
    implements OpenApiResponseBodyString {
  /// OK
  EmailConfirmPostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class EmailConfirmPostResponse400 extends EmailConfirmPostResponse
    implements OpenApiResponseBodyString {
  /// Invalid token or email address.
  EmailConfirmPostResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class EmailConfirmPostResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  EmailConfirmPostResponse();

  /// OK
  factory EmailConfirmPostResponse.response200(String body) =>
      EmailConfirmPostResponse200.response200(body);

  /// Invalid token or email address.
  factory EmailConfirmPostResponse.response400(String body) =>
      EmailConfirmPostResponse400.response400(body);

  R map<R>({
    required ResponseMap<EmailConfirmPostResponse200, R> on200,
    required ResponseMap<EmailConfirmPostResponse400, R> on400,
    ResponseMap<EmailConfirmPostResponse, R>? onElse,
  }) {
    if (this is EmailConfirmPostResponse200) {
      return on200((this as EmailConfirmPostResponse200));
    } else if (this is EmailConfirmPostResponse400) {
      return on400((this as EmailConfirmPostResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is EmailConfirmPostResponse200) {
      return (this as EmailConfirmPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class EmailConfirmPostSchema implements OpenApiContent {
  const EmailConfirmPostSchema({required this.token});

  factory EmailConfirmPostSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$EmailConfirmPostSchemaFromJson(jsonMap);

  @JsonKey(name: 'token', includeIfNull: false)
  final String token;

  Map<String, dynamic> toJson() => _$EmailConfirmPostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class UserDeleteGetResponse200 extends UserDeleteGetResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserDeleteGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserDeleteGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserDeleteGetResponse();

  /// OK
  factory UserDeleteGetResponse.response200(String body) =>
      UserDeleteGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<UserDeleteGetResponse200, R> on200,
    ResponseMap<UserDeleteGetResponse, R>? onElse,
  }) {
    if (this is UserDeleteGetResponse200) {
      return on200((this as UserDeleteGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserDeleteGetResponse200) {
      return (this as UserDeleteGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserDeletePostResponse200 extends UserDeletePostResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserDeletePostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserDeletePostResponse400 extends UserDeletePostResponse
    implements OpenApiResponseBodyString {
  /// This is not an email address.
  UserDeletePostResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserDeletePostResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserDeletePostResponse();

  /// OK
  factory UserDeletePostResponse.response200(String body) =>
      UserDeletePostResponse200.response200(body);

  /// This is not an email address.
  factory UserDeletePostResponse.response400(String body) =>
      UserDeletePostResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserDeletePostResponse200, R> on200,
    required ResponseMap<UserDeletePostResponse400, R> on400,
    ResponseMap<UserDeletePostResponse, R>? onElse,
  }) {
    if (this is UserDeletePostResponse200) {
      return on200((this as UserDeletePostResponse200));
    } else if (this is UserDeletePostResponse400) {
      return on400((this as UserDeletePostResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserDeletePostResponse200) {
      return (this as UserDeletePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserDeletePostSchema implements OpenApiContent {
  const UserDeletePostSchema({required this.email});

  factory UserDeletePostSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserDeletePostSchemaFromJson(jsonMap);

  @JsonKey(name: 'email', includeIfNull: false)
  final String email;

  Map<String, dynamic> toJson() => _$UserDeletePostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class UserDeleteConfirmGetResponse200 extends UserDeleteConfirmGetResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserDeleteConfirmGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserDeleteConfirmGetResponse400 extends UserDeleteConfirmGetResponse
    implements OpenApiResponseBodyString {
  /// Invalid token or email address.
  UserDeleteConfirmGetResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserDeleteConfirmGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserDeleteConfirmGetResponse();

  /// OK
  factory UserDeleteConfirmGetResponse.response200(String body) =>
      UserDeleteConfirmGetResponse200.response200(body);

  /// Invalid token or email address.
  factory UserDeleteConfirmGetResponse.response400(String body) =>
      UserDeleteConfirmGetResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserDeleteConfirmGetResponse200, R> on200,
    required ResponseMap<UserDeleteConfirmGetResponse400, R> on400,
    ResponseMap<UserDeleteConfirmGetResponse, R>? onElse,
  }) {
    if (this is UserDeleteConfirmGetResponse200) {
      return on200((this as UserDeleteConfirmGetResponse200));
    } else if (this is UserDeleteConfirmGetResponse400) {
      return on400((this as UserDeleteConfirmGetResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserDeleteConfirmGetResponse200) {
      return (this as UserDeleteConfirmGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class UserDeleteConfirmPostResponse200 extends UserDeleteConfirmPostResponse
    implements OpenApiResponseBodyString {
  /// OK
  UserDeleteConfirmPostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class UserDeleteConfirmPostResponse400 extends UserDeleteConfirmPostResponse
    implements OpenApiResponseBodyString {
  /// Invalid token or email address.
  UserDeleteConfirmPostResponse400.response400(this.body) : status = 400;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/html');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class UserDeleteConfirmPostResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  UserDeleteConfirmPostResponse();

  /// OK
  factory UserDeleteConfirmPostResponse.response200(String body) =>
      UserDeleteConfirmPostResponse200.response200(body);

  /// Invalid token or email address.
  factory UserDeleteConfirmPostResponse.response400(String body) =>
      UserDeleteConfirmPostResponse400.response400(body);

  R map<R>({
    required ResponseMap<UserDeleteConfirmPostResponse200, R> on200,
    required ResponseMap<UserDeleteConfirmPostResponse400, R> on400,
    ResponseMap<UserDeleteConfirmPostResponse, R>? onElse,
  }) {
    if (this is UserDeleteConfirmPostResponse200) {
      return on200((this as UserDeleteConfirmPostResponse200));
    } else if (this is UserDeleteConfirmPostResponse400) {
      return on400((this as UserDeleteConfirmPostResponse400));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  OK
  @override
  String requireSuccess() {
    if (this is UserDeleteConfirmPostResponse200) {
      return (this as UserDeleteConfirmPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class UserDeleteConfirmPostSchema implements OpenApiContent {
  const UserDeleteConfirmPostSchema({required this.token});

  factory UserDeleteConfirmPostSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$UserDeleteConfirmPostSchemaFromJson(jsonMap);

  @JsonKey(name: 'token', includeIfNull: false)
  final String token;

  Map<String, dynamic> toJson() => _$UserDeleteConfirmPostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class StatusGetResponseBody200Mail implements OpenApiContent {
  const StatusGetResponseBody200Mail({required this.messagesUnread});

  factory StatusGetResponseBody200Mail.fromJson(Map<String, dynamic> jsonMap) =>
      _$StatusGetResponseBody200MailFromJson(jsonMap);

  @JsonKey(name: 'messagesUnread', includeIfNull: false)
  final int messagesUnread;

  Map<String, dynamic> toJson() => _$StatusGetResponseBody200MailToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class StatusGetResponseBody200 implements OpenApiContent {
  const StatusGetResponseBody200({required this.mail});

  factory StatusGetResponseBody200.fromJson(Map<String, dynamic> jsonMap) =>
      _$StatusGetResponseBody200FromJson(jsonMap);

  @JsonKey(name: 'mail', includeIfNull: false)
  final StatusGetResponseBody200Mail mail;

  Map<String, dynamic> toJson() => _$StatusGetResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class StatusGetResponse200 extends StatusGetResponse
    implements OpenApiResponseBodyJson {
  /// Information of the logged in account.
  StatusGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final StatusGetResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class StatusGetResponse extends OpenApiResponse
    implements HasSuccessResponse<StatusGetResponseBody200> {
  StatusGetResponse();

  /// Information of the logged in account.
  factory StatusGetResponse.response200(StatusGetResponseBody200 body) =>
      StatusGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<StatusGetResponse200, R> on200,
    ResponseMap<StatusGetResponse, R>? onElse,
  }) {
    if (this is StatusGetResponse200) {
      return on200((this as StatusGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Information of the logged in account.
  @override
  StatusGetResponseBody200 requireSuccess() {
    if (this is StatusGetResponse200) {
      return (this as StatusGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailboxGetResponseBody200 implements OpenApiContent {
  const MailboxGetResponseBody200({this.data});

  factory MailboxGetResponseBody200.fromJson(Map<String, dynamic> jsonMap) =>
      _$MailboxGetResponseBody200FromJson(jsonMap);

  @JsonKey(name: 'data', includeIfNull: false)
  final List<Mailbox>? data;

  Map<String, dynamic> toJson() => _$MailboxGetResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class MailboxGetResponse200 extends MailboxGetResponse
    implements OpenApiResponseBodyJson {
  /// On Success returns unpaginated list (right now) of all mailboxes.
  MailboxGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final MailboxGetResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class MailboxGetResponse extends OpenApiResponse
    implements HasSuccessResponse<MailboxGetResponseBody200> {
  MailboxGetResponse();

  /// On Success returns unpaginated list (right now) of all mailboxes.
  factory MailboxGetResponse.response200(MailboxGetResponseBody200 body) =>
      MailboxGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<MailboxGetResponse200, R> on200,
    ResponseMap<MailboxGetResponse, R>? onElse,
  }) {
    if (this is MailboxGetResponse200) {
      return on200((this as MailboxGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  On Success returns unpaginated list (right now) of all mailboxes.
  @override
  MailboxGetResponseBody200 requireSuccess() {
    if (this is MailboxGetResponse200) {
      return (this as MailboxGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailboxCreatePostResponseBody200 implements OpenApiContent {
  const MailboxCreatePostResponseBody200({this.address});

  factory MailboxCreatePostResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$MailboxCreatePostResponseBody200FromJson(jsonMap);

  /// The address of the new mailbox.
  @JsonKey(name: 'address', includeIfNull: false)
  final String? address;

  Map<String, dynamic> toJson() =>
      _$MailboxCreatePostResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class MailboxCreatePostResponse200 extends MailboxCreatePostResponse
    implements OpenApiResponseBodyJson {
  /// Successfully created mailbox.
  MailboxCreatePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final MailboxCreatePostResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class MailboxCreatePostResponse extends OpenApiResponse
    implements HasSuccessResponse<MailboxCreatePostResponseBody200> {
  MailboxCreatePostResponse();

  /// Successfully created mailbox.
  factory MailboxCreatePostResponse.response200(
    MailboxCreatePostResponseBody200 body,
  ) => MailboxCreatePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<MailboxCreatePostResponse200, R> on200,
    ResponseMap<MailboxCreatePostResponse, R>? onElse,
  }) {
    if (this is MailboxCreatePostResponse200) {
      return on200((this as MailboxCreatePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully created mailbox.
  @override
  MailboxCreatePostResponseBody200 requireSuccess() {
    if (this is MailboxCreatePostResponse200) {
      return (this as MailboxCreatePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailboxCreatePostSchema implements OpenApiContent {
  const MailboxCreatePostSchema({required this.label, required this.entryUuid});

  factory MailboxCreatePostSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$MailboxCreatePostSchemaFromJson(jsonMap);

  /// label for this mailbox, can be an empty string.
  @JsonKey(name: 'label', includeIfNull: false)
  final String label;

  /// Client provided entry uuid to match with password entry, can be an empty string.
  @JsonKey(name: 'entryUuid', includeIfNull: false)
  final String entryUuid;

  Map<String, dynamic> toJson() => _$MailboxCreatePostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailboxListGetResponseBody200 implements OpenApiContent {
  const MailboxListGetResponseBody200({required this.page, required this.data});

  factory MailboxListGetResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$MailboxListGetResponseBody200FromJson(jsonMap);

  @JsonKey(name: 'page', includeIfNull: false)
  final Page page;

  @JsonKey(name: 'data', includeIfNull: false)
  final List<EmailMessage> data;

  Map<String, dynamic> toJson() => _$MailboxListGetResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class MailboxListGetResponse200 extends MailboxListGetResponse
    implements OpenApiResponseBodyJson {
  /// Successful list
  MailboxListGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final MailboxListGetResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class MailboxListGetResponse extends OpenApiResponse
    implements HasSuccessResponse<MailboxListGetResponseBody200> {
  MailboxListGetResponse();

  /// Successful list
  factory MailboxListGetResponse.response200(
    MailboxListGetResponseBody200 body,
  ) => MailboxListGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<MailboxListGetResponse200, R> on200,
    ResponseMap<MailboxListGetResponse, R>? onElse,
  }) {
    if (this is MailboxListGetResponse200) {
      return on200((this as MailboxListGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successful list
  @override
  MailboxListGetResponseBody200 requireSuccess() {
    if (this is MailboxListGetResponse200) {
      return (this as MailboxListGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class MailMassupdatePostResponse200 extends MailMassupdatePostResponse {
  /// Update finished.
  MailMassupdatePostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class MailMassupdatePostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  MailMassupdatePostResponse();

  /// Update finished.
  factory MailMassupdatePostResponse.response200() =>
      MailMassupdatePostResponse200.response200();

  R map<R>({
    required ResponseMap<MailMassupdatePostResponse200, R> on200,
    ResponseMap<MailMassupdatePostResponse, R>? onElse,
  }) {
    if (this is MailMassupdatePostResponse200) {
      return on200((this as MailMassupdatePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Update finished.
  @override
  void requireSuccess() {
    if (this is MailMassupdatePostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

enum MailMassupdatePostSchemaFilter {
  @JsonValue('messageIds')
  messageIds,
  @JsonValue('all')
  all,
}

extension MailMassupdatePostSchemaFilterExt on MailMassupdatePostSchemaFilter {
  static final Map<String, MailMassupdatePostSchemaFilter> _names = {
    'messageIds': MailMassupdatePostSchemaFilter.messageIds,
    'all': MailMassupdatePostSchemaFilter.all,
  };
  static MailMassupdatePostSchemaFilter fromName(String name) =>
      _names[name] ??
      _throwStateError(
        'Invalid enum name: $name for MailMassupdatePostSchemaFilter',
      );
  String get name => toString().substring(31);
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailMassupdatePostSchema implements OpenApiContent {
  const MailMassupdatePostSchema({
    required this.filter,
    this.messageIds,
    this.isRead,
  });

  factory MailMassupdatePostSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$MailMassupdatePostSchemaFromJson(jsonMap);

  @JsonKey(name: 'filter', includeIfNull: false)
  final MailMassupdatePostSchemaFilter filter;

  /// Only used if filter=messageIds
  @JsonKey(name: 'messageIds', includeIfNull: false)
  final List<String>? messageIds;

  @JsonKey(name: 'isRead', includeIfNull: false)
  final bool? isRead;

  Map<String, dynamic> toJson() => _$MailMassupdatePostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class MailboxUpdateResponse200 extends MailboxUpdateResponse {
  /// Success.
  MailboxUpdateResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class MailboxUpdateResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  MailboxUpdateResponse();

  /// Success.
  factory MailboxUpdateResponse.response200() =>
      MailboxUpdateResponse200.response200();

  R map<R>({
    required ResponseMap<MailboxUpdateResponse200, R> on200,
    ResponseMap<MailboxUpdateResponse, R>? onElse,
  }) {
    if (this is MailboxUpdateResponse200) {
      return on200((this as MailboxUpdateResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Success.
  @override
  void requireSuccess() {
    if (this is MailboxUpdateResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailboxUpdateSchema implements OpenApiContent {
  const MailboxUpdateSchema({
    this.label,
    this.entryUuid,
    this.isDeleted,
    this.isDisabled,
    this.isHidden,
  });

  factory MailboxUpdateSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$MailboxUpdateSchemaFromJson(jsonMap);

  @JsonKey(name: 'label', includeIfNull: false)
  final String? label;

  @JsonKey(name: 'entryUuid', includeIfNull: false)
  final String? entryUuid;

  @JsonKey(name: 'isDeleted', includeIfNull: false)
  final bool? isDeleted;

  @JsonKey(name: 'isDisabled', includeIfNull: false)
  final bool? isDisabled;

  @JsonKey(name: 'isHidden', includeIfNull: false)
  final bool? isHidden;

  Map<String, dynamic> toJson() => _$MailboxUpdateSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class MailboxMessageGetResponse200 extends MailboxMessageGetResponse
    implements OpenApiResponseBodyString {
  /// Raw email message incluuding all headers, body and attachment.
  MailboxMessageGetResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/plain');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class MailboxMessageGetResponse extends OpenApiResponse
    implements HasSuccessResponse<String> {
  MailboxMessageGetResponse();

  /// Raw email message incluuding all headers, body and attachment.
  factory MailboxMessageGetResponse.response200(String body) =>
      MailboxMessageGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<MailboxMessageGetResponse200, R> on200,
    ResponseMap<MailboxMessageGetResponse, R>? onElse,
  }) {
    if (this is MailboxMessageGetResponse200) {
      return on200((this as MailboxMessageGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Raw email message incluuding all headers, body and attachment.
  @override
  String requireSuccess() {
    if (this is MailboxMessageGetResponse200) {
      return (this as MailboxMessageGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class MailboxMessageDeleteResponse200 extends MailboxMessageDeleteResponse {
  /// Message was deleted successfully.
  MailboxMessageDeleteResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class MailboxMessageDeleteResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  MailboxMessageDeleteResponse();

  /// Message was deleted successfully.
  factory MailboxMessageDeleteResponse.response200() =>
      MailboxMessageDeleteResponse200.response200();

  R map<R>({
    required ResponseMap<MailboxMessageDeleteResponse200, R> on200,
    ResponseMap<MailboxMessageDeleteResponse, R>? onElse,
  }) {
    if (this is MailboxMessageDeleteResponse200) {
      return on200((this as MailboxMessageDeleteResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Message was deleted successfully.
  @override
  void requireSuccess() {
    if (this is MailboxMessageDeleteResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class MailboxMessageForwardResponse200 extends MailboxMessageForwardResponse {
  /// Successfully forwarded message.
  MailboxMessageForwardResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class MailboxMessageForwardResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  MailboxMessageForwardResponse();

  /// Successfully forwarded message.
  factory MailboxMessageForwardResponse.response200() =>
      MailboxMessageForwardResponse200.response200();

  R map<R>({
    required ResponseMap<MailboxMessageForwardResponse200, R> on200,
    ResponseMap<MailboxMessageForwardResponse, R>? onElse,
  }) {
    if (this is MailboxMessageForwardResponse200) {
      return on200((this as MailboxMessageForwardResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully forwarded message.
  @override
  void requireSuccess() {
    if (this is MailboxMessageForwardResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class MailboxMessageForwardSchema implements OpenApiContent {
  const MailboxMessageForwardSchema({this.email});

  factory MailboxMessageForwardSchema.fromJson(Map<String, dynamic> jsonMap) =>
      _$MailboxMessageForwardSchemaFromJson(jsonMap);

  @JsonKey(name: 'email', includeIfNull: false)
  final String? email;

  Map<String, dynamic> toJson() => _$MailboxMessageForwardSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class MailboxMessageMarkReadResponse200 extends MailboxMessageMarkReadResponse {
  /// Successfully marked as read.
  MailboxMessageMarkReadResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class MailboxMessageMarkReadResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  MailboxMessageMarkReadResponse();

  /// Successfully marked as read.
  factory MailboxMessageMarkReadResponse.response200() =>
      MailboxMessageMarkReadResponse200.response200();

  R map<R>({
    required ResponseMap<MailboxMessageMarkReadResponse200, R> on200,
    ResponseMap<MailboxMessageMarkReadResponse, R>? onElse,
  }) {
    if (this is MailboxMessageMarkReadResponse200) {
      return on200((this as MailboxMessageMarkReadResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully marked as read.
  @override
  void requireSuccess() {
    if (this is MailboxMessageMarkReadResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class MailboxMessageMarkUnReadResponse200
    extends MailboxMessageMarkUnReadResponse {
  /// Successfully marked as unread.
  MailboxMessageMarkUnReadResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class MailboxMessageMarkUnReadResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  MailboxMessageMarkUnReadResponse();

  /// Successfully marked as unread.
  factory MailboxMessageMarkUnReadResponse.response200() =>
      MailboxMessageMarkUnReadResponse200.response200();

  R map<R>({
    required ResponseMap<MailboxMessageMarkUnReadResponse200, R> on200,
    ResponseMap<MailboxMessageMarkUnReadResponse, R>? onElse,
  }) {
    if (this is MailboxMessageMarkUnReadResponse200) {
      return on200((this as MailboxMessageMarkUnReadResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully marked as unread.
  @override
  void requireSuccess() {
    if (this is MailboxMessageMarkUnReadResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class EmailReceivePostResponse200 extends EmailReceivePostResponse {
  /// Received and delivered successfully.
  EmailReceivePostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

class EmailReceivePostResponse403 extends EmailReceivePostResponse
    implements OpenApiResponseBodyString {
  /// Delivery not accepted.
  EmailReceivePostResponse403.response403(this.body) : status = 403;

  @override
  final int status;

  @override
  final String body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse('text/plain');

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class EmailReceivePostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  EmailReceivePostResponse();

  /// Received and delivered successfully.
  factory EmailReceivePostResponse.response200() =>
      EmailReceivePostResponse200.response200();

  /// Delivery not accepted.
  factory EmailReceivePostResponse.response403(String body) =>
      EmailReceivePostResponse403.response403(body);

  R map<R>({
    required ResponseMap<EmailReceivePostResponse200, R> on200,
    required ResponseMap<EmailReceivePostResponse403, R> on403,
    ResponseMap<EmailReceivePostResponse, R>? onElse,
  }) {
    if (this is EmailReceivePostResponse200) {
      return on200((this as EmailReceivePostResponse200));
    } else if (this is EmailReceivePostResponse403) {
      return on403((this as EmailReceivePostResponse403));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Received and delivered successfully.
  @override
  void requireSuccess() {
    if (this is EmailReceivePostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudFileMetadataPostResponse200
    extends FilecloudFileMetadataPostResponse
    implements OpenApiResponseBodyJson {
  /// Successful retrieving file metadata.
  FilecloudFileMetadataPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FileInfo body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudFileMetadataPostResponse extends OpenApiResponse
    implements HasSuccessResponse<FileInfo> {
  FilecloudFileMetadataPostResponse();

  /// Successful retrieving file metadata.
  factory FilecloudFileMetadataPostResponse.response200(FileInfo body) =>
      FilecloudFileMetadataPostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudFileMetadataPostResponse200, R> on200,
    ResponseMap<FilecloudFileMetadataPostResponse, R>? onElse,
  }) {
    if (this is FilecloudFileMetadataPostResponse200) {
      return on200((this as FilecloudFileMetadataPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successful retrieving file metadata.
  @override
  FileInfo requireSuccess() {
    if (this is FilecloudFileMetadataPostResponse200) {
      return (this as FilecloudFileMetadataPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudFileRetrievePostResponse200
    extends FilecloudFileRetrievePostResponse
    implements OpenApiResponseBodyBinary {
  /// The requested file
  FilecloudFileRetrievePostResponse200.response200(this.body) : status = 200;

  @override
  final int status;

  @override
  final _i1.Uint8List body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/octet-set',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class FilecloudFileRetrievePostResponse extends OpenApiResponse
    implements HasSuccessResponse<_i1.Uint8List> {
  FilecloudFileRetrievePostResponse();

  /// The requested file
  factory FilecloudFileRetrievePostResponse.response200(_i1.Uint8List body) =>
      FilecloudFileRetrievePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudFileRetrievePostResponse200, R> on200,
    ResponseMap<FilecloudFileRetrievePostResponse, R>? onElse,
  }) {
    if (this is FilecloudFileRetrievePostResponse200) {
      return on200((this as FilecloudFileRetrievePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The requested file
  @override
  _i1.Uint8List requireSuccess() {
    if (this is FilecloudFileRetrievePostResponse200) {
      return (this as FilecloudFileRetrievePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudFileDeletePostResponse204
    extends FilecloudFileDeletePostResponse {
  /// Successfully deleted the file.
  FilecloudFileDeletePostResponse204.response204() : status = 204;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class FilecloudFileDeletePostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  FilecloudFileDeletePostResponse();

  /// Successfully deleted the file.
  factory FilecloudFileDeletePostResponse.response204() =>
      FilecloudFileDeletePostResponse204.response204();

  R map<R>({
    required ResponseMap<FilecloudFileDeletePostResponse204, R> on204,
    ResponseMap<FilecloudFileDeletePostResponse, R>? onElse,
  }) {
    if (this is FilecloudFileDeletePostResponse204) {
      return on204((this as FilecloudFileDeletePostResponse204));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 204:  Successfully deleted the file.
  @override
  void requireSuccess() {
    if (this is FilecloudFileDeletePostResponse204) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudFileTokenCreatePostResponse200
    extends FilecloudFileTokenCreatePostResponse
    implements OpenApiResponseBodyJson {
  /// Successfully created token.
  FilecloudFileTokenCreatePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FileId body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudFileTokenCreatePostResponse extends OpenApiResponse
    implements HasSuccessResponse<FileId> {
  FilecloudFileTokenCreatePostResponse();

  /// Successfully created token.
  factory FilecloudFileTokenCreatePostResponse.response200(FileId body) =>
      FilecloudFileTokenCreatePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudFileTokenCreatePostResponse200, R> on200,
    ResponseMap<FilecloudFileTokenCreatePostResponse, R>? onElse,
  }) {
    if (this is FilecloudFileTokenCreatePostResponse200) {
      return on200((this as FilecloudFileTokenCreatePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully created token.
  @override
  FileId requireSuccess() {
    if (this is FilecloudFileTokenCreatePostResponse200) {
      return (this as FilecloudFileTokenCreatePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudFileTokenCreatePostSchema implements OpenApiContent {
  const FilecloudFileTokenCreatePostSchema({
    required this.fileToken,
    required this.label,
    this.userEmail,
    this.readOnly = false,
  });

  factory FilecloudFileTokenCreatePostSchema.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudFileTokenCreatePostSchemaFromJson(jsonMap);

  /// The fileToken identifying the file to share
  @JsonKey(name: 'fileToken', includeIfNull: false)
  final String fileToken;

  /// Some label to help the user remember why they created the token.
  @JsonKey(name: 'label', includeIfNull: false)
  final String label;

  /// Email address for the user to create a token. If null, the token will not be bound to a specific user.
  @JsonKey(name: 'userEmail', includeIfNull: false)
  final String? userEmail;

  @JsonKey(name: 'readOnly', includeIfNull: false)
  final bool readOnly;

  Map<String, dynamic> toJson() =>
      _$FilecloudFileTokenCreatePostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudFileTokenListPostResponseBody200 implements OpenApiContent {
  const FilecloudFileTokenListPostResponseBody200({required this.tokens});

  factory FilecloudFileTokenListPostResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudFileTokenListPostResponseBody200FromJson(jsonMap);

  @JsonKey(name: 'tokens', includeIfNull: false)
  final List<FileTokenInfo> tokens;

  Map<String, dynamic> toJson() =>
      _$FilecloudFileTokenListPostResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudFileTokenListPostResponse200
    extends FilecloudFileTokenListPostResponse
    implements OpenApiResponseBodyJson {
  ///
  FilecloudFileTokenListPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FilecloudFileTokenListPostResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudFileTokenListPostResponse extends OpenApiResponse
    implements HasSuccessResponse<FilecloudFileTokenListPostResponseBody200> {
  FilecloudFileTokenListPostResponse();

  ///
  factory FilecloudFileTokenListPostResponse.response200(
    FilecloudFileTokenListPostResponseBody200 body,
  ) => FilecloudFileTokenListPostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudFileTokenListPostResponse200, R> on200,
    ResponseMap<FilecloudFileTokenListPostResponse, R>? onElse,
  }) {
    if (this is FilecloudFileTokenListPostResponse200) {
      return on200((this as FilecloudFileTokenListPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:
  @override
  FilecloudFileTokenListPostResponseBody200 requireSuccess() {
    if (this is FilecloudFileTokenListPostResponse200) {
      return (this as FilecloudFileTokenListPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudFileGetResponse200 extends FilecloudFileGetResponse
    implements OpenApiResponseBodyJson {
  /// List of files of the user
  FilecloudFileGetResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FileListResponse body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudFileGetResponse extends OpenApiResponse
    implements HasSuccessResponse<FileListResponse> {
  FilecloudFileGetResponse();

  /// List of files of the user
  factory FilecloudFileGetResponse.response200(FileListResponse body) =>
      FilecloudFileGetResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudFileGetResponse200, R> on200,
    ResponseMap<FilecloudFileGetResponse, R>? onElse,
  }) {
    if (this is FilecloudFileGetResponse200) {
      return on200((this as FilecloudFileGetResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  List of files of the user
  @override
  FileListResponse requireSuccess() {
    if (this is FilecloudFileGetResponse200) {
      return (this as FilecloudFileGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudFilePutResponseBody200 implements OpenApiContent {
  const FilecloudFilePutResponseBody200({required this.versionToken});

  factory FilecloudFilePutResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudFilePutResponseBody200FromJson(jsonMap);

  /// Token identifieing the version of this file. Must be used for updating the file.
  @JsonKey(name: 'versionToken', includeIfNull: false)
  final String versionToken;

  Map<String, dynamic> toJson() =>
      _$FilecloudFilePutResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudFilePutResponse200 extends FilecloudFilePutResponse
    implements OpenApiResponseBodyJson {
  /// Successful file update
  FilecloudFilePutResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FilecloudFilePutResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

class FilecloudFilePutResponse409 extends FilecloudFilePutResponse {
  /// conflict: versionToken was not the latest version.
  FilecloudFilePutResponse409.response409() : status = 409;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class FilecloudFilePutResponse extends OpenApiResponse
    implements HasSuccessResponse<FilecloudFilePutResponseBody200> {
  FilecloudFilePutResponse();

  /// Successful file update
  factory FilecloudFilePutResponse.response200(
    FilecloudFilePutResponseBody200 body,
  ) => FilecloudFilePutResponse200.response200(body);

  /// conflict: versionToken was not the latest version.
  factory FilecloudFilePutResponse.response409() =>
      FilecloudFilePutResponse409.response409();

  R map<R>({
    required ResponseMap<FilecloudFilePutResponse200, R> on200,
    required ResponseMap<FilecloudFilePutResponse409, R> on409,
    ResponseMap<FilecloudFilePutResponse, R>? onElse,
  }) {
    if (this is FilecloudFilePutResponse200) {
      return on200((this as FilecloudFilePutResponse200));
    } else if (this is FilecloudFilePutResponse409) {
      return on409((this as FilecloudFilePutResponse409));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successful file update
  @override
  FilecloudFilePutResponseBody200 requireSuccess() {
    if (this is FilecloudFilePutResponse200) {
      return (this as FilecloudFilePutResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudFilePostResponseBody200 implements OpenApiContent {
  const FilecloudFilePostResponseBody200({
    required this.fileToken,
    required this.versionToken,
  });

  factory FilecloudFilePostResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudFilePostResponseBody200FromJson(jsonMap);

  /// Unique token to reference the newly created file.
  @JsonKey(name: 'fileToken', includeIfNull: false)
  final String fileToken;

  /// Token identifieing the version of this file. Must be used for updating the file.
  @JsonKey(name: 'versionToken', includeIfNull: false)
  final String versionToken;

  Map<String, dynamic> toJson() =>
      _$FilecloudFilePostResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudFilePostResponse200 extends FilecloudFilePostResponse
    implements OpenApiResponseBodyJson {
  /// successful file creation.
  FilecloudFilePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FilecloudFilePostResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudFilePostResponse extends OpenApiResponse
    implements HasSuccessResponse<FilecloudFilePostResponseBody200> {
  FilecloudFilePostResponse();

  /// successful file creation.
  factory FilecloudFilePostResponse.response200(
    FilecloudFilePostResponseBody200 body,
  ) => FilecloudFilePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudFilePostResponse200, R> on200,
    ResponseMap<FilecloudFilePostResponse, R>? onElse,
  }) {
    if (this is FilecloudFilePostResponse200) {
      return on200((this as FilecloudFilePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  successful file creation.
  @override
  FilecloudFilePostResponseBody200 requireSuccess() {
    if (this is FilecloudFilePostResponse200) {
      return (this as FilecloudFilePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudAttachmentPostResponseBody200 implements OpenApiContent {
  const FilecloudAttachmentPostResponseBody200({required this.attachmentToken});

  factory FilecloudAttachmentPostResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudAttachmentPostResponseBody200FromJson(jsonMap);

  /// Unique token to reference the newly created file.
  @JsonKey(name: 'attachmentToken', includeIfNull: false)
  final String attachmentToken;

  Map<String, dynamic> toJson() =>
      _$FilecloudAttachmentPostResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudAttachmentPostResponse200 extends FilecloudAttachmentPostResponse
    implements OpenApiResponseBodyJson {
  /// successfully created attachment.
  FilecloudAttachmentPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FilecloudAttachmentPostResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentPostResponse extends OpenApiResponse
    implements HasSuccessResponse<FilecloudAttachmentPostResponseBody200> {
  FilecloudAttachmentPostResponse();

  /// successfully created attachment.
  factory FilecloudAttachmentPostResponse.response200(
    FilecloudAttachmentPostResponseBody200 body,
  ) => FilecloudAttachmentPostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudAttachmentPostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentPostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentPostResponse200) {
      return on200((this as FilecloudAttachmentPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  successfully created attachment.
  @override
  FilecloudAttachmentPostResponseBody200 requireSuccess() {
    if (this is FilecloudAttachmentPostResponse200) {
      return (this as FilecloudAttachmentPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudAttachmentTouchPostResponse200
    extends FilecloudAttachmentTouchPostResponse {
  /// Successfully touched all attachments.
  FilecloudAttachmentTouchPostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentTouchPostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  FilecloudAttachmentTouchPostResponse();

  /// Successfully touched all attachments.
  factory FilecloudAttachmentTouchPostResponse.response200() =>
      FilecloudAttachmentTouchPostResponse200.response200();

  R map<R>({
    required ResponseMap<FilecloudAttachmentTouchPostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentTouchPostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentTouchPostResponse200) {
      return on200((this as FilecloudAttachmentTouchPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully touched all attachments.
  @override
  void requireSuccess() {
    if (this is FilecloudAttachmentTouchPostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudAttachmentUnlinkPostResponse200
    extends FilecloudAttachmentUnlinkPostResponse {
  /// Successfully removed association.
  FilecloudAttachmentUnlinkPostResponse200.response200() : status = 200;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentUnlinkPostResponse extends OpenApiResponse
    implements HasSuccessResponse<void> {
  FilecloudAttachmentUnlinkPostResponse();

  /// Successfully removed association.
  factory FilecloudAttachmentUnlinkPostResponse.response200() =>
      FilecloudAttachmentUnlinkPostResponse200.response200();

  R map<R>({
    required ResponseMap<FilecloudAttachmentUnlinkPostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentUnlinkPostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentUnlinkPostResponse200) {
      return on200((this as FilecloudAttachmentUnlinkPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully removed association.
  @override
  void requireSuccess() {
    if (this is FilecloudAttachmentUnlinkPostResponse200) {
      return;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudAttachmentUsagePostResponseBody200 implements OpenApiContent {
  const FilecloudAttachmentUsagePostResponseBody200({
    required this.storedNames,
    required this.missingTokens,
  });

  factory FilecloudAttachmentUsagePostResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudAttachmentUsagePostResponseBody200FromJson(jsonMap);

  /// Other attachments the user has added to the file, if their names are still stored here. They are removed once a version of the file remembers them.
  @JsonKey(name: 'storedNames', includeIfNull: false)
  final List<AttachmentName> storedNames;

  /// The given attachments which do not exist.
  @JsonKey(name: 'missingTokens', includeIfNull: false)
  final List<String> missingTokens;

  Map<String, dynamic> toJson() =>
      _$FilecloudAttachmentUsagePostResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudAttachmentUsagePostResponse200
    extends FilecloudAttachmentUsagePostResponse
    implements OpenApiResponseBodyJson {
  /// Successfully stored.
  FilecloudAttachmentUsagePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FilecloudAttachmentUsagePostResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentUsagePostResponse extends OpenApiResponse
    implements HasSuccessResponse<FilecloudAttachmentUsagePostResponseBody200> {
  FilecloudAttachmentUsagePostResponse();

  /// Successfully stored.
  factory FilecloudAttachmentUsagePostResponse.response200(
    FilecloudAttachmentUsagePostResponseBody200 body,
  ) => FilecloudAttachmentUsagePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudAttachmentUsagePostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentUsagePostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentUsagePostResponse200) {
      return on200((this as FilecloudAttachmentUsagePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Successfully stored.
  @override
  FilecloudAttachmentUsagePostResponseBody200 requireSuccess() {
    if (this is FilecloudAttachmentUsagePostResponse200) {
      return (this as FilecloudAttachmentUsagePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudAttachmentListPostResponseBody200 implements OpenApiContent {
  const FilecloudAttachmentListPostResponseBody200({required this.attachments});

  factory FilecloudAttachmentListPostResponseBody200.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudAttachmentListPostResponseBody200FromJson(jsonMap);

  @JsonKey(name: 'attachments', includeIfNull: false)
  final List<AttachmentInfo> attachments;

  Map<String, dynamic> toJson() =>
      _$FilecloudAttachmentListPostResponseBody200ToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudAttachmentListPostResponse200
    extends FilecloudAttachmentListPostResponse
    implements OpenApiResponseBodyJson {
  /// All attachments
  FilecloudAttachmentListPostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final FilecloudAttachmentListPostResponseBody200 body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentListPostResponse extends OpenApiResponse
    implements HasSuccessResponse<FilecloudAttachmentListPostResponseBody200> {
  FilecloudAttachmentListPostResponse();

  /// All attachments
  factory FilecloudAttachmentListPostResponse.response200(
    FilecloudAttachmentListPostResponseBody200 body,
  ) => FilecloudAttachmentListPostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudAttachmentListPostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentListPostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentListPostResponse200) {
      return on200((this as FilecloudAttachmentListPostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  All attachments
  @override
  FilecloudAttachmentListPostResponseBody200 requireSuccess() {
    if (this is FilecloudAttachmentListPostResponse200) {
      return (this as FilecloudAttachmentListPostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

@JsonSerializable()
@ApiUuidJsonConverter()
class FilecloudAttachmentListPostSchema implements OpenApiContent {
  const FilecloudAttachmentListPostSchema({required this.fileTokens});

  factory FilecloudAttachmentListPostSchema.fromJson(
    Map<String, dynamic> jsonMap,
  ) => _$FilecloudAttachmentListPostSchemaFromJson(jsonMap);

  /// The files the user has access to, besides the own ones.
  @JsonKey(name: 'fileTokens', includeIfNull: false)
  final List<String> fileTokens;

  Map<String, dynamic> toJson() =>
      _$FilecloudAttachmentListPostSchemaToJson(this);

  @override
  String toString() => toJson().toString();
}

class FilecloudAttachmentDeletePostResponse200
    extends FilecloudAttachmentDeletePostResponse
    implements OpenApiResponseBodyJson {
  /// Those which are deleted.
  FilecloudAttachmentDeletePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final AttachmentTokens body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentDeletePostResponse extends OpenApiResponse
    implements HasSuccessResponse<AttachmentTokens> {
  FilecloudAttachmentDeletePostResponse();

  /// Those which are deleted.
  factory FilecloudAttachmentDeletePostResponse.response200(
    AttachmentTokens body,
  ) => FilecloudAttachmentDeletePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudAttachmentDeletePostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentDeletePostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentDeletePostResponse200) {
      return on200((this as FilecloudAttachmentDeletePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Those which are deleted.
  @override
  AttachmentTokens requireSuccess() {
    if (this is FilecloudAttachmentDeletePostResponse200) {
      return (this as FilecloudAttachmentDeletePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudAttachmentRestorePostResponse200
    extends FilecloudAttachmentRestorePostResponse
    implements OpenApiResponseBodyJson {
  /// Those which are not deleted any more.
  FilecloudAttachmentRestorePostResponse200.response200(this.body)
    : status = 200,
      bodyJson = body.toJson();

  @override
  final int status;

  final AttachmentTokens body;

  @override
  final Map<String, dynamic> bodyJson;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/json',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'bodyJson': bodyJson,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentRestorePostResponse extends OpenApiResponse
    implements HasSuccessResponse<AttachmentTokens> {
  FilecloudAttachmentRestorePostResponse();

  /// Those which are not deleted any more.
  factory FilecloudAttachmentRestorePostResponse.response200(
    AttachmentTokens body,
  ) => FilecloudAttachmentRestorePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudAttachmentRestorePostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentRestorePostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentRestorePostResponse200) {
      return on200((this as FilecloudAttachmentRestorePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Those which are not deleted any more.
  @override
  AttachmentTokens requireSuccess() {
    if (this is FilecloudAttachmentRestorePostResponse200) {
      return (this as FilecloudAttachmentRestorePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class FilecloudAttachmentRetrievePostResponse200
    extends FilecloudAttachmentRetrievePostResponse
    implements OpenApiResponseBodyBinary {
  /// The requested file
  FilecloudAttachmentRetrievePostResponse200.response200(this.body)
    : status = 200;

  @override
  final int status;

  @override
  final _i1.Uint8List body;

  @override
  final OpenApiContentType contentType = OpenApiContentType.parse(
    'application/octet-set',
  );

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

sealed class FilecloudAttachmentRetrievePostResponse extends OpenApiResponse
    implements HasSuccessResponse<_i1.Uint8List> {
  FilecloudAttachmentRetrievePostResponse();

  /// The requested file
  factory FilecloudAttachmentRetrievePostResponse.response200(
    _i1.Uint8List body,
  ) => FilecloudAttachmentRetrievePostResponse200.response200(body);

  R map<R>({
    required ResponseMap<FilecloudAttachmentRetrievePostResponse200, R> on200,
    ResponseMap<FilecloudAttachmentRetrievePostResponse, R>? onElse,
  }) {
    if (this is FilecloudAttachmentRetrievePostResponse200) {
      return on200((this as FilecloudAttachmentRetrievePostResponse200));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  The requested file
  @override
  _i1.Uint8List requireSuccess() {
    if (this is FilecloudAttachmentRetrievePostResponse200) {
      return (this as FilecloudAttachmentRetrievePostResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

class WebsiteImageGetResponse200 extends WebsiteImageGetResponse
    implements OpenApiResponseBodyBinary {
  /// Image
  WebsiteImageGetResponse200.response200(this.contentType, this.body)
    : status = 200;

  @override
  final int status;

  @override
  final _i1.Uint8List body;

  @override
  final OpenApiContentType contentType;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'body': body,
    'contentType': contentType,
  };
}

class WebsiteImageGetResponse404 extends WebsiteImageGetResponse {
  /// No image found for this url.
  WebsiteImageGetResponse404.response404() : status = 404;

  @override
  final int status;

  @override
  final OpenApiContentType? contentType = null;

  @override
  Map<String, Object?> propertiesToString() => {
    'status': status,
    'contentType': contentType,
  };
}

sealed class WebsiteImageGetResponse extends OpenApiResponse
    implements HasSuccessResponse<_i1.Uint8List> {
  WebsiteImageGetResponse();

  /// Image
  factory WebsiteImageGetResponse.response200(
    OpenApiContentType contentType,
    _i1.Uint8List body,
  ) => WebsiteImageGetResponse200.response200(contentType, body);

  /// No image found for this url.
  factory WebsiteImageGetResponse.response404() =>
      WebsiteImageGetResponse404.response404();

  R map<R>({
    required ResponseMap<WebsiteImageGetResponse200, R> on200,
    required ResponseMap<WebsiteImageGetResponse404, R> on404,
    ResponseMap<WebsiteImageGetResponse, R>? onElse,
  }) {
    if (this is WebsiteImageGetResponse200) {
      return on200((this as WebsiteImageGetResponse200));
    } else if (this is WebsiteImageGetResponse404) {
      return on404((this as WebsiteImageGetResponse404));
    } else if (onElse != null) {
      return onElse(this);
    } else {
      throw StateError('Invalid instance of type $this');
    }
  }

  /// status 200:  Image
  @override
  _i1.Uint8List requireSuccess() {
    if (this is WebsiteImageGetResponse200) {
      return (this as WebsiteImageGetResponse200).body;
    } else {
      throw StateError('Expected success response, but got $this');
    }
  }
}

abstract class AuthPassCloud implements ApiEndpoint {
  /// Health check.
  /// Health check of endpoint data
  /// get: /check
  Future<CheckGetResponse> checkGet();

  /// Status Check.
  /// post: /check/status
  Future<CheckStatusPostResponse> checkStatusPost({String? xSecret});

  /// Retrieve info about the currently logged in user and about the token.
  /// get: /user
  Future<UserGetResponse> userGet();

  /// Closes the account right away with a code from its address, or else after some days, unless somebody stops it. Closing signs out every device. Some days later everything is erased.
  /// post: /user/account/delete
  Future<UserAccountDeletePostResponse> userAccountDeletePost(
    AccountDeletionRequest body,
  );

  /// Keeps the account, if it was going to be closed. Every device of the account can do that.
  /// post: /user/account/delete/cancel
  Future<UserAccountDeleteCancelPostResponse> userAccountDeleteCancelPost();

  /// Asks whether to keep the account. The email about deleting it leads here.
  /// get: /user/account/delete/stop
  Future<UserAccountDeleteStopGetResponse> userAccountDeleteStopGet({
    required String token,
  });

  /// Confirm with the button of the page
  /// post: /user/account/delete/stop
  Future<UserAccountDeleteStopPostResponse> userAccountDeleteStopPost(
    UserAccountDeleteStopPostSchema body,
  );

  /// Takes back a deleted account. Only with the authToken which came with deletedAccount. That one works everywhere then.
  /// post: /user/account/restore
  Future<UserAccountRestorePostResponse> userAccountRestorePost();

  /// Erases a deleted account right away. Only with the authToken which came with deletedAccount.
  /// post: /user/account/erase
  Future<UserAccountErasePostResponse> userAccountErasePost();

  /// Sends a code to the address of the account, which confirms what somebody wants to do with it. Also sends it again.
  /// post: /user/code
  Future<UserCodePostResponse> userCodePost(AccountCodeRequest body);

  /// Sends a code to the new address, which has to prove itself before anything happens. Also sends it again.
  /// post: /user/email/change
  Future<UserEmailChangePostResponse> userEmailChangePost(
    EmailChangeRequest body,
  );

  /// Changes the address right away with the codes from both addresses. With only the one from the new address, it changes after some days, unless somebody stops it.
  /// post: /user/email/change/confirm
  Future<UserEmailChangeConfirmPostResponse> userEmailChangeConfirmPost(
    EmailChangeCodes body,
  );

  /// Keeps the address, if it was going to change. Every device of the account can do that.
  /// post: /user/email/change/cancel
  Future<UserEmailChangeCancelPostResponse> userEmailChangeCancelPost();

  /// Asks whether to keep the address. The email about the change leads here.
  /// get: /user/email/change/stop
  Future<UserEmailChangeStopGetResponse> userEmailChangeStopGet({
    required String token,
  });

  /// Confirm with the button of the page
  /// post: /user/email/change/stop
  Future<UserEmailChangeStopPostResponse> userEmailChangeStopPost(
    UserEmailChangeStopPostSchema body,
  );

  /// The devices which are signed in, the one used last first.
  /// get: /user/device
  Future<UserDeviceGetResponse> userDeviceGet();

  /// Signs out this device or others. Their auth tokens stop working.
  /// post: /user/device/signout
  Future<UserDeviceSignoutPostResponse> userDeviceSignoutPost(
    DeviceSignOutRequest body,
  );

  /// For a device whose auth token stopped working. Tells what it has to do then.
  /// get: /user/device/ended
  Future<UserDeviceEndedGetResponse> userDeviceEndedGet();

  /// Asks whether to sign out the device an email was about.
  /// get: /user/device/end
  Future<UserDeviceEndGetResponse> userDeviceEndGet({required String token});

  /// Confirm with the button of the page
  /// post: /user/device/end
  Future<UserDeviceEndPostResponse> userDeviceEndPost(
    UserDeviceEndPostSchema body,
  );

  /// Create new user, or login the user using confirmation email.
  /// post: /user/register
  Future<UserRegisterPostResponse> userRegisterPost(RegisterRequest body);

  /// Sends an email with a link and a code for signing in. Also sends it again.
  /// post: /user/signin
  Future<UserSigninPostResponse> userSigninPost(SignInRequest body);

  /// Signs in the device which asked, with the code from the email or its link.
  /// post: /user/signin/code
  Future<UserSigninCodePostResponse> userSigninCodePost(SignInCode body);

  /// Get the status of the current auth token (whether it was confirmed or not).
  /// get: /email/status
  Future<EmailStatusGetResponse> emailStatusGet();

  /// Confirm email address
  /// get: /email/confirm
  Future<EmailConfirmGetResponse> emailConfirmGet({required String token});

  /// Confirm with the button of the page
  /// post: /email/confirm
  Future<EmailConfirmPostResponse> emailConfirmPost(
    EmailConfirmPostSchema body,
  );

  /// Shows a form to enter email address to start deletion process.
  /// get: /user/delete
  Future<UserDeleteGetResponse> userDeleteGet();

  /// Request user deletion.
  /// post: /user/delete
  Future<UserDeletePostResponse> userDeletePost(UserDeletePostSchema body);

  /// Confirm deleting of user/email address.
  /// get: /user/delete/confirm
  Future<UserDeleteConfirmGetResponse> userDeleteConfirmGet({
    required String token,
  });

  /// Confirm with the button of the page
  /// post: /user/delete/confirm
  Future<UserDeleteConfirmPostResponse> userDeleteConfirmPost(
    UserDeleteConfirmPostSchema body,
  );

  /// Get status of the user account.
  /// get: /status
  Future<StatusGetResponse> statusGet();

  /// List of all mailboxes of the current user.
  /// get: /mailbox
  Future<MailboxGetResponse> mailboxGet();

  /// Creates a new (random) email address mailbox.
  /// post: /mailbox/create
  Future<MailboxCreatePostResponse> mailboxCreatePost(
    MailboxCreatePostSchema body,
  );

  /// List all emails in all mailboxes of the current user.
  ///
  /// get: /mailbox/list
  Future<MailboxListGetResponse> mailboxListGet({
    String? pageToken,
    String? sinceToken,
  });

  /// Apply the given update to all matching mails.
  /// post: /mail/massupdate
  Future<MailMassupdatePostResponse> mailMassupdatePost(
    MailMassupdatePostSchema body,
  );

  /// Update information about mailbox
  /// put: /mailbox/update/{mailboxAddress}
  Future<MailboxUpdateResponse> mailboxUpdate(
    MailboxUpdateSchema body, {
    required String mailboxAddress,
  });

  /// Fetch raw email message.
  /// get: /mailbox/message/{messageId}
  Future<MailboxMessageGetResponse> mailboxMessageGet({
    required ApiUuid messageId,
  });

  /// Delete the given message.
  /// delete: /mailbox/message/{messageId}
  Future<MailboxMessageDeleteResponse> mailboxMessageDelete({
    required ApiUuid messageId,
  });

  /// Forward email to users actual email address
  /// post: /mailbox/message/{messageId}/forward
  Future<MailboxMessageForwardResponse> mailboxMessageForward(
    MailboxMessageForwardSchema body, {
    required ApiUuid messageId,
  });

  /// Mark message as read
  /// put: /mailbox/message/{messageId}/read
  Future<MailboxMessageMarkReadResponse> mailboxMessageMarkRead({
    required ApiUuid messageId,
  });

  /// Mark message as unread (again)
  /// delete: /mailbox/message/{messageId}/read
  Future<MailboxMessageMarkUnReadResponse> mailboxMessageMarkUnRead({
    required ApiUuid messageId,
  });

  /// Receive emails throw smtp bridge.
  /// post: /email/receive
  /// [body]: Email content (header and body)
  Future<EmailReceivePostResponse> emailReceivePost(
    String body, {
    required String xAuthpassToken,
  });

  /// Retrieve file meta data.
  /// post: /filecloud/file/metadata
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileMetadataPostResponse> filecloudFileMetadataPost(
    FileId body,
  );

  /// Retrieve a previously created file.
  /// post: /filecloud/file/retrieve
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileRetrievePostResponse> filecloudFileRetrievePost(
    FileId body,
  );

  /// Deletes a file with the given fileToken
  /// post: /filecloud/file/delete
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileDeletePostResponse> filecloudFileDeletePost(FileId body);

  /// Create file tokens which can be used to share the file.
  /// post: /filecloud/file/token/create
  Future<FilecloudFileTokenCreatePostResponse> filecloudFileTokenCreatePost(
    FilecloudFileTokenCreatePostSchema body,
  );

  /// List all tokens for a given file. Only available for the owner of the file.
  /// post: /filecloud/file/token/list
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileTokenListPostResponse> filecloudFileTokenListPost(
    FileId body,
  );

  /// List available files for user
  /// get: /filecloud/file
  Future<FilecloudFileGetResponse> filecloudFileGet();

  /// Update file
  /// put: /filecloud/file
  Future<FilecloudFilePutResponse> filecloudFilePut(
    _i1.Uint8List body, {
    required String fileToken,
    required String versionToken,
  });

  /// Create new file
  /// post: /filecloud/file
  Future<FilecloudFilePostResponse> filecloudFilePost(
    _i1.Uint8List body, {
    required String fileName,
  });

  /// Create attachment
  /// post: /filecloud/attachment
  Future<FilecloudAttachmentPostResponse> filecloudAttachmentPost(
    _i1.Uint8List body, {
    bool? unsaved,
    required String fileToken,
  });

  /// Touches an attachment that it is still in use for the given file.
  /// post: /filecloud/attachment/touch
  Future<FilecloudAttachmentTouchPostResponse> filecloudAttachmentTouchPost(
    AttachmentTouch body,
  );

  /// Release a attachment - used when an attachment is removed from a file.
  /// post: /filecloud/attachment/unlink
  Future<FilecloudAttachmentUnlinkPostResponse> filecloudAttachmentUnlinkPost(
    AttachmentTouch body,
  );

  /// Tells which attachments a version of a file contains.
  /// Brings back deleted attachments which the current version uses. Only the first call for a version counts, as its content never changes. Also removes the names of the given attachments of the user if they are still stored here, as the current version has them.
  /// post: /filecloud/attachment/usage
  Future<FilecloudAttachmentUsagePostResponse> filecloudAttachmentUsagePost(
    AttachmentUsage body,
  );

  /// Lists the attachments of the user, no matter in whose files.
  /// post: /filecloud/attachment/list
  Future<FilecloudAttachmentListPostResponse> filecloudAttachmentListPost(
    FilecloudAttachmentListPostSchema body,
  );

  /// Deletes attachments of the user, unless a file still needs them.
  /// post: /filecloud/attachment/delete
  Future<FilecloudAttachmentDeletePostResponse> filecloudAttachmentDeletePost(
    AttachmentTokens body,
  );

  /// Brings back deleted attachments of the user.
  /// Also for vaults which are not in AuthPass Cloud, to say that they have these attachments.
  /// post: /filecloud/attachment/restore
  Future<FilecloudAttachmentRestorePostResponse> filecloudAttachmentRestorePost(
    AttachmentTokens body,
  );

  /// Retrieve an attachment.
  /// post: /filecloud/attachment/retrieve
  /// [body]: Object wrapping a [attachmentToken].
  Future<FilecloudAttachmentRetrievePostResponse>
  filecloudAttachmentRetrievePost(AttachmentId body);

  /// Load the best image for the given website.
  /// get: /website/image
  Future<WebsiteImageGetResponse> websiteImageGet({required String url});
}

abstract class AuthPassCloudClient implements OpenApiClient {
  factory AuthPassCloudClient(
    Uri baseUri,
    OpenApiRequestSender requestSender,
  ) => _AuthPassCloudClientImpl._(baseUri, requestSender);

  /// Health check.
  /// Health check of endpoint data
  /// get: /check
  ///
  Future<CheckGetResponse> checkGet();

  /// Status Check.
  /// post: /check/status
  ///
  Future<CheckStatusPostResponse> checkStatusPost({String? xSecret});

  /// Retrieve info about the currently logged in user and about the token.
  /// get: /user
  ///
  Future<UserGetResponse> userGet();

  /// Closes the account right away with a code from its address, or else after some days, unless somebody stops it. Closing signs out every device. Some days later everything is erased.
  /// post: /user/account/delete
  ///
  Future<UserAccountDeletePostResponse> userAccountDeletePost(
    AccountDeletionRequest body,
  );

  /// Keeps the account, if it was going to be closed. Every device of the account can do that.
  /// post: /user/account/delete/cancel
  ///
  Future<UserAccountDeleteCancelPostResponse> userAccountDeleteCancelPost();

  /// Asks whether to keep the account. The email about deleting it leads here.
  /// get: /user/account/delete/stop
  ///
  /// * [token]: Unique token which was sent to email address.
  Future<UserAccountDeleteStopGetResponse> userAccountDeleteStopGet({
    required String token,
  });

  /// Confirm with the button of the page
  /// post: /user/account/delete/stop
  ///
  Future<UserAccountDeleteStopPostResponse> userAccountDeleteStopPost(
    UserAccountDeleteStopPostSchema body,
  );

  /// Takes back a deleted account. Only with the authToken which came with deletedAccount. That one works everywhere then.
  /// post: /user/account/restore
  ///
  Future<UserAccountRestorePostResponse> userAccountRestorePost();

  /// Erases a deleted account right away. Only with the authToken which came with deletedAccount.
  /// post: /user/account/erase
  ///
  Future<UserAccountErasePostResponse> userAccountErasePost();

  /// Sends a code to the address of the account, which confirms what somebody wants to do with it. Also sends it again.
  /// post: /user/code
  ///
  Future<UserCodePostResponse> userCodePost(AccountCodeRequest body);

  /// Sends a code to the new address, which has to prove itself before anything happens. Also sends it again.
  /// post: /user/email/change
  ///
  Future<UserEmailChangePostResponse> userEmailChangePost(
    EmailChangeRequest body,
  );

  /// Changes the address right away with the codes from both addresses. With only the one from the new address, it changes after some days, unless somebody stops it.
  /// post: /user/email/change/confirm
  ///
  Future<UserEmailChangeConfirmPostResponse> userEmailChangeConfirmPost(
    EmailChangeCodes body,
  );

  /// Keeps the address, if it was going to change. Every device of the account can do that.
  /// post: /user/email/change/cancel
  ///
  Future<UserEmailChangeCancelPostResponse> userEmailChangeCancelPost();

  /// Asks whether to keep the address. The email about the change leads here.
  /// get: /user/email/change/stop
  ///
  /// * [token]: Unique token which was sent to email address.
  Future<UserEmailChangeStopGetResponse> userEmailChangeStopGet({
    required String token,
  });

  /// Confirm with the button of the page
  /// post: /user/email/change/stop
  ///
  Future<UserEmailChangeStopPostResponse> userEmailChangeStopPost(
    UserEmailChangeStopPostSchema body,
  );

  /// The devices which are signed in, the one used last first.
  /// get: /user/device
  ///
  Future<UserDeviceGetResponse> userDeviceGet();

  /// Signs out this device or others. Their auth tokens stop working.
  /// post: /user/device/signout
  ///
  Future<UserDeviceSignoutPostResponse> userDeviceSignoutPost(
    DeviceSignOutRequest body,
  );

  /// For a device whose auth token stopped working. Tells what it has to do then.
  /// get: /user/device/ended
  ///
  Future<UserDeviceEndedGetResponse> userDeviceEndedGet();

  /// Asks whether to sign out the device an email was about.
  /// get: /user/device/end
  ///
  /// * [token]: Unique token which was sent to email address.
  Future<UserDeviceEndGetResponse> userDeviceEndGet({required String token});

  /// Confirm with the button of the page
  /// post: /user/device/end
  ///
  Future<UserDeviceEndPostResponse> userDeviceEndPost(
    UserDeviceEndPostSchema body,
  );

  /// Create new user, or login the user using confirmation email.
  /// post: /user/register
  ///
  Future<UserRegisterPostResponse> userRegisterPost(RegisterRequest body);

  /// Sends an email with a link and a code for signing in. Also sends it again.
  /// post: /user/signin
  ///
  Future<UserSigninPostResponse> userSigninPost(SignInRequest body);

  /// Signs in the device which asked, with the code from the email or its link.
  /// post: /user/signin/code
  ///
  Future<UserSigninCodePostResponse> userSigninCodePost(SignInCode body);

  /// Get the status of the current auth token (whether it was confirmed or not).
  /// get: /email/status
  ///
  Future<EmailStatusGetResponse> emailStatusGet();

  /// Confirm email address
  /// get: /email/confirm
  ///
  /// * [token]: Unique token which was sent to email address.
  Future<EmailConfirmGetResponse> emailConfirmGet({required String token});

  /// Confirm with the button of the page
  /// post: /email/confirm
  ///
  Future<EmailConfirmPostResponse> emailConfirmPost(
    EmailConfirmPostSchema body,
  );

  /// Shows a form to enter email address to start deletion process.
  /// get: /user/delete
  ///
  Future<UserDeleteGetResponse> userDeleteGet();

  /// Request user deletion.
  /// post: /user/delete
  ///
  Future<UserDeletePostResponse> userDeletePost(UserDeletePostSchema body);

  /// Confirm deleting of user/email address.
  /// get: /user/delete/confirm
  ///
  /// * [token]: Unique token which was sent to email address.
  Future<UserDeleteConfirmGetResponse> userDeleteConfirmGet({
    required String token,
  });

  /// Confirm with the button of the page
  /// post: /user/delete/confirm
  ///
  Future<UserDeleteConfirmPostResponse> userDeleteConfirmPost(
    UserDeleteConfirmPostSchema body,
  );

  /// Get status of the user account.
  /// get: /status
  ///
  Future<StatusGetResponse> statusGet();

  /// List of all mailboxes of the current user.
  /// get: /mailbox
  ///
  Future<MailboxGetResponse> mailboxGet();

  /// Creates a new (random) email address mailbox.
  /// post: /mailbox/create
  ///
  Future<MailboxCreatePostResponse> mailboxCreatePost(
    MailboxCreatePostSchema body,
  );

  /// List all emails in all mailboxes of the current user.
  ///
  /// get: /mailbox/list
  ///
  /// * [pageToken]: Page token as returned by Page
  /// * [sinceToken]: As returned from a previous page object for a finished sync.
  Future<MailboxListGetResponse> mailboxListGet({
    String? pageToken,
    String? sinceToken,
  });

  /// Apply the given update to all matching mails.
  /// post: /mail/massupdate
  ///
  Future<MailMassupdatePostResponse> mailMassupdatePost(
    MailMassupdatePostSchema body,
  );

  /// Update information about mailbox
  /// put: /mailbox/update/{mailboxAddress}
  ///
  Future<MailboxUpdateResponse> mailboxUpdate(
    MailboxUpdateSchema body, {
    required String mailboxAddress,
  });

  /// Fetch raw email message.
  /// get: /mailbox/message/{messageId}
  ///
  Future<MailboxMessageGetResponse> mailboxMessageGet({
    required ApiUuid messageId,
  });

  /// Delete the given message.
  /// delete: /mailbox/message/{messageId}
  ///
  Future<MailboxMessageDeleteResponse> mailboxMessageDelete({
    required ApiUuid messageId,
  });

  /// Forward email to users actual email address
  /// post: /mailbox/message/{messageId}/forward
  ///
  Future<MailboxMessageForwardResponse> mailboxMessageForward(
    MailboxMessageForwardSchema body, {
    required ApiUuid messageId,
  });

  /// Mark message as read
  /// put: /mailbox/message/{messageId}/read
  ///
  Future<MailboxMessageMarkReadResponse> mailboxMessageMarkRead({
    required ApiUuid messageId,
  });

  /// Mark message as unread (again)
  /// delete: /mailbox/message/{messageId}/read
  ///
  Future<MailboxMessageMarkUnReadResponse> mailboxMessageMarkUnRead({
    required ApiUuid messageId,
  });

  /// Receive emails throw smtp bridge.
  /// post: /email/receive
  ///
  /// * [xAuthpassToken]: Security token to validate origin from trusted server
  /// [body]: Email content (header and body)
  Future<EmailReceivePostResponse> emailReceivePost(
    String body, {
    required String xAuthpassToken,
  });

  /// Retrieve file meta data.
  /// post: /filecloud/file/metadata
  ///
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileMetadataPostResponse> filecloudFileMetadataPost(
    FileId body,
  );

  /// Retrieve a previously created file.
  /// post: /filecloud/file/retrieve
  ///
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileRetrievePostResponse> filecloudFileRetrievePost(
    FileId body,
  );

  /// Deletes a file with the given fileToken
  /// post: /filecloud/file/delete
  ///
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileDeletePostResponse> filecloudFileDeletePost(FileId body);

  /// Create file tokens which can be used to share the file.
  /// post: /filecloud/file/token/create
  ///
  Future<FilecloudFileTokenCreatePostResponse> filecloudFileTokenCreatePost(
    FilecloudFileTokenCreatePostSchema body,
  );

  /// List all tokens for a given file. Only available for the owner of the file.
  /// post: /filecloud/file/token/list
  ///
  /// [body]: Object wrapping a [fileToken].
  Future<FilecloudFileTokenListPostResponse> filecloudFileTokenListPost(
    FileId body,
  );

  /// List available files for user
  /// get: /filecloud/file
  ///
  Future<FilecloudFileGetResponse> filecloudFileGet();

  /// Update file
  /// put: /filecloud/file
  ///
  Future<FilecloudFilePutResponse> filecloudFilePut(
    _i1.Uint8List body, {
    required String fileToken,
    required String versionToken,
  });

  /// Create new file
  /// post: /filecloud/file
  ///
  Future<FilecloudFilePostResponse> filecloudFilePost(
    _i1.Uint8List body, {
    required String fileName,
  });

  /// Create attachment
  /// post: /filecloud/attachment
  ///
  /// * [unsaved]: Whether the attachment is only kept if a saved version of a file contains it, which /filecloud/attachment/usage tells.
  Future<FilecloudAttachmentPostResponse> filecloudAttachmentPost(
    _i1.Uint8List body, {
    bool? unsaved,
    required String fileToken,
  });

  /// Touches an attachment that it is still in use for the given file.
  /// post: /filecloud/attachment/touch
  ///
  Future<FilecloudAttachmentTouchPostResponse> filecloudAttachmentTouchPost(
    AttachmentTouch body,
  );

  /// Release a attachment - used when an attachment is removed from a file.
  /// post: /filecloud/attachment/unlink
  ///
  Future<FilecloudAttachmentUnlinkPostResponse> filecloudAttachmentUnlinkPost(
    AttachmentTouch body,
  );

  /// Tells which attachments a version of a file contains.
  /// Brings back deleted attachments which the current version uses. Only the first call for a version counts, as its content never changes. Also removes the names of the given attachments of the user if they are still stored here, as the current version has them.
  /// post: /filecloud/attachment/usage
  ///
  Future<FilecloudAttachmentUsagePostResponse> filecloudAttachmentUsagePost(
    AttachmentUsage body,
  );

  /// Lists the attachments of the user, no matter in whose files.
  /// post: /filecloud/attachment/list
  ///
  Future<FilecloudAttachmentListPostResponse> filecloudAttachmentListPost(
    FilecloudAttachmentListPostSchema body,
  );

  /// Deletes attachments of the user, unless a file still needs them.
  /// post: /filecloud/attachment/delete
  ///
  Future<FilecloudAttachmentDeletePostResponse> filecloudAttachmentDeletePost(
    AttachmentTokens body,
  );

  /// Brings back deleted attachments of the user.
  /// Also for vaults which are not in AuthPass Cloud, to say that they have these attachments.
  /// post: /filecloud/attachment/restore
  ///
  Future<FilecloudAttachmentRestorePostResponse> filecloudAttachmentRestorePost(
    AttachmentTokens body,
  );

  /// Retrieve an attachment.
  /// post: /filecloud/attachment/retrieve
  ///
  /// [body]: Object wrapping a [attachmentToken].
  Future<FilecloudAttachmentRetrievePostResponse>
  filecloudAttachmentRetrievePost(AttachmentId body);

  /// Load the best image for the given website.
  /// get: /website/image
  ///
  Future<WebsiteImageGetResponse> websiteImageGet({required String url});
}

class _AuthPassCloudClientImpl extends OpenApiClientBase
    implements AuthPassCloudClient {
  _AuthPassCloudClientImpl._(this.baseUri, this.requestSender);

  @override
  final Uri baseUri;

  @override
  final OpenApiRequestSender requestSender;

  /// Health check.
  /// Health check of endpoint data
  /// get: /check
  ///
  @override
  Future<CheckGetResponse> checkGet() async {
    final request = OpenApiClientRequest('get', '/check', []);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          CheckGetResponse200.response200(),
    });
  }

  /// Status Check.
  /// post: /check/status
  ///
  @override
  Future<CheckStatusPostResponse> checkStatusPost({String? xSecret}) async {
    final request = OpenApiClientRequest('post', '/check/status', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addHeaderParameter('x-secret', encodeString(xSecret));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          CheckStatusPostResponse200.response200(
            SystemStatus.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Retrieve info about the currently logged in user and about the token.
  /// get: /user
  ///
  @override
  Future<UserGetResponse> userGet() async {
    final request = OpenApiClientRequest('get', '/user', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserGetResponse200.response200(
            UserInfo.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Closes the account right away with a code from its address, or else after some days, unless somebody stops it. Closing signs out every device. Some days later everything is erased.
  /// post: /user/account/delete
  ///
  @override
  Future<UserAccountDeletePostResponse> userAccountDeletePost(
    AccountDeletionRequest body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/account/delete', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserAccountDeletePostResponse200.response200(
            AccountDeletionStarted.fromJson(await response.responseBodyJson()),
          ),
      '403': (OpenApiClientResponse response) async =>
          UserAccountDeletePostResponse403.response403(
            AccountDeletionRefused.fromJson(await response.responseBodyJson()),
          ),
      '429': (OpenApiClientResponse response) async =>
          UserAccountDeletePostResponse429.response429(
            EmailLimitReached.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Keeps the account, if it was going to be closed. Every device of the account can do that.
  /// post: /user/account/delete/cancel
  ///
  @override
  Future<UserAccountDeleteCancelPostResponse>
  userAccountDeleteCancelPost() async {
    final request = OpenApiClientRequest(
      'post',
      '/user/account/delete/cancel',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserAccountDeleteCancelPostResponse200.response200(),
    });
  }

  /// Asks whether to keep the account. The email about deleting it leads here.
  /// get: /user/account/delete/stop
  ///
  /// * [token]: Unique token which was sent to email address.
  @override
  Future<UserAccountDeleteStopGetResponse> userAccountDeleteStopGet({
    required String token,
  }) async {
    final request = OpenApiClientRequest(
      'get',
      '/user/account/delete/stop',
      [],
    );
    request.addQueryParameter('token', encodeString(token));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserAccountDeleteStopGetResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserAccountDeleteStopGetResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Confirm with the button of the page
  /// post: /user/account/delete/stop
  ///
  @override
  Future<UserAccountDeleteStopPostResponse> userAccountDeleteStopPost(
    UserAccountDeleteStopPostSchema body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/user/account/delete/stop',
      [],
    );
    request.setHeader('content-type', 'application/x-www-form-urlencoded');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserAccountDeleteStopPostResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserAccountDeleteStopPostResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Takes back a deleted account. Only with the authToken which came with deletedAccount. That one works everywhere then.
  /// post: /user/account/restore
  ///
  @override
  Future<UserAccountRestorePostResponse> userAccountRestorePost() async {
    final request = OpenApiClientRequest('post', '/user/account/restore', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserAccountRestorePostResponse200.response200(),
      '401': (OpenApiClientResponse response) async =>
          UserAccountRestorePostResponse401.response401(),
    });
  }

  /// Erases a deleted account right away. Only with the authToken which came with deletedAccount.
  /// post: /user/account/erase
  ///
  @override
  Future<UserAccountErasePostResponse> userAccountErasePost() async {
    final request = OpenApiClientRequest('post', '/user/account/erase', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserAccountErasePostResponse200.response200(),
      '401': (OpenApiClientResponse response) async =>
          UserAccountErasePostResponse401.response401(),
    });
  }

  /// Sends a code to the address of the account, which confirms what somebody wants to do with it. Also sends it again.
  /// post: /user/code
  ///
  @override
  Future<UserCodePostResponse> userCodePost(AccountCodeRequest body) async {
    final request = OpenApiClientRequest('post', '/user/code', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserCodePostResponse200.response200(
            AccountCodeSent.fromJson(await response.responseBodyJson()),
          ),
      '429': (OpenApiClientResponse response) async =>
          UserCodePostResponse429.response429(
            EmailLimitReached.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Sends a code to the new address, which has to prove itself before anything happens. Also sends it again.
  /// post: /user/email/change
  ///
  @override
  Future<UserEmailChangePostResponse> userEmailChangePost(
    EmailChangeRequest body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/email/change', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserEmailChangePostResponse200.response200(
            AccountCodeSent.fromJson(await response.responseBodyJson()),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserEmailChangePostResponse400.response400(),
      '403': (OpenApiClientResponse response) async =>
          UserEmailChangePostResponse403.response403(
            EmailAddressRefused.fromJson(await response.responseBodyJson()),
          ),
      '429': (OpenApiClientResponse response) async =>
          UserEmailChangePostResponse429.response429(
            EmailLimitReached.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Changes the address right away with the codes from both addresses. With only the one from the new address, it changes after some days, unless somebody stops it.
  /// post: /user/email/change/confirm
  ///
  @override
  Future<UserEmailChangeConfirmPostResponse> userEmailChangeConfirmPost(
    EmailChangeCodes body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/email/change/confirm', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserEmailChangeConfirmPostResponse200.response200(
            UserInfo.fromJson(await response.responseBodyJson()),
          ),
      '403': (OpenApiClientResponse response) async =>
          UserEmailChangeConfirmPostResponse403.response403(
            EmailChangeRefused.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Keeps the address, if it was going to change. Every device of the account can do that.
  /// post: /user/email/change/cancel
  ///
  @override
  Future<UserEmailChangeCancelPostResponse> userEmailChangeCancelPost() async {
    final request = OpenApiClientRequest('post', '/user/email/change/cancel', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserEmailChangeCancelPostResponse200.response200(),
    });
  }

  /// Asks whether to keep the address. The email about the change leads here.
  /// get: /user/email/change/stop
  ///
  /// * [token]: Unique token which was sent to email address.
  @override
  Future<UserEmailChangeStopGetResponse> userEmailChangeStopGet({
    required String token,
  }) async {
    final request = OpenApiClientRequest('get', '/user/email/change/stop', []);
    request.addQueryParameter('token', encodeString(token));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserEmailChangeStopGetResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserEmailChangeStopGetResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Confirm with the button of the page
  /// post: /user/email/change/stop
  ///
  @override
  Future<UserEmailChangeStopPostResponse> userEmailChangeStopPost(
    UserEmailChangeStopPostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/email/change/stop', []);
    request.setHeader('content-type', 'application/x-www-form-urlencoded');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserEmailChangeStopPostResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserEmailChangeStopPostResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// The devices which are signed in, the one used last first.
  /// get: /user/device
  ///
  @override
  Future<UserDeviceGetResponse> userDeviceGet() async {
    final request = OpenApiClientRequest('get', '/user/device', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeviceGetResponse200.response200(
            UserDeviceList.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Signs out this device or others. Their auth tokens stop working.
  /// post: /user/device/signout
  ///
  @override
  Future<UserDeviceSignoutPostResponse> userDeviceSignoutPost(
    DeviceSignOutRequest body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/device/signout', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeviceSignoutPostResponse200.response200(),
      '403': (OpenApiClientResponse response) async =>
          UserDeviceSignoutPostResponse403.response403(),
    });
  }

  /// For a device whose auth token stopped working. Tells what it has to do then.
  /// get: /user/device/ended
  ///
  @override
  Future<UserDeviceEndedGetResponse> userDeviceEndedGet() async {
    final request = OpenApiClientRequest('get', '/user/device/ended', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeviceEndedGetResponse200.response200(
            DeviceEnded.fromJson(await response.responseBodyJson()),
          ),
      '401': (OpenApiClientResponse response) async =>
          UserDeviceEndedGetResponse401.response401(),
    });
  }

  /// Asks whether to sign out the device an email was about.
  /// get: /user/device/end
  ///
  /// * [token]: Unique token which was sent to email address.
  @override
  Future<UserDeviceEndGetResponse> userDeviceEndGet({
    required String token,
  }) async {
    final request = OpenApiClientRequest('get', '/user/device/end', []);
    request.addQueryParameter('token', encodeString(token));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeviceEndGetResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserDeviceEndGetResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Confirm with the button of the page
  /// post: /user/device/end
  ///
  @override
  Future<UserDeviceEndPostResponse> userDeviceEndPost(
    UserDeviceEndPostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/device/end', []);
    request.setHeader('content-type', 'application/x-www-form-urlencoded');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeviceEndPostResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserDeviceEndPostResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Create new user, or login the user using confirmation email.
  /// post: /user/register
  ///
  @override
  Future<UserRegisterPostResponse> userRegisterPost(
    RegisterRequest body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/register', []);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserRegisterPostResponse200.response200(
            RegisterResponse.fromJson(await response.responseBodyJson()),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserRegisterPostResponse400.response400(),
      '429': (OpenApiClientResponse response) async =>
          UserRegisterPostResponse429.response429(
            EmailLimitReached.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Sends an email with a link and a code for signing in. Also sends it again.
  /// post: /user/signin
  ///
  @override
  Future<UserSigninPostResponse> userSigninPost(SignInRequest body) async {
    final request = OpenApiClientRequest('post', '/user/signin', []);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserSigninPostResponse200.response200(
            SignInStarted.fromJson(await response.responseBodyJson()),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserSigninPostResponse400.response400(),
      '429': (OpenApiClientResponse response) async =>
          UserSigninPostResponse429.response429(
            EmailLimitReached.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Signs in the device which asked, with the code from the email or its link.
  /// post: /user/signin/code
  ///
  @override
  Future<UserSigninCodePostResponse> userSigninCodePost(SignInCode body) async {
    final request = OpenApiClientRequest('post', '/user/signin/code', []);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserSigninCodePostResponse200.response200(
            SignInDone.fromJson(await response.responseBodyJson()),
          ),
      '403': (OpenApiClientResponse response) async =>
          UserSigninCodePostResponse403.response403(
            SignInRefused.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Get the status of the current auth token (whether it was confirmed or not).
  /// get: /email/status
  ///
  @override
  Future<EmailStatusGetResponse> emailStatusGet() async {
    final request = OpenApiClientRequest('get', '/email/status', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          EmailStatusGetResponse200.response200(
            EmailStatusGetResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Confirm email address
  /// get: /email/confirm
  ///
  /// * [token]: Unique token which was sent to email address.
  @override
  Future<EmailConfirmGetResponse> emailConfirmGet({
    required String token,
  }) async {
    final request = OpenApiClientRequest('get', '/email/confirm', []);
    request.addQueryParameter('token', encodeString(token));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          EmailConfirmGetResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          EmailConfirmGetResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Confirm with the button of the page
  /// post: /email/confirm
  ///
  @override
  Future<EmailConfirmPostResponse> emailConfirmPost(
    EmailConfirmPostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/email/confirm', []);
    request.setHeader('content-type', 'application/x-www-form-urlencoded');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          EmailConfirmPostResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          EmailConfirmPostResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Shows a form to enter email address to start deletion process.
  /// get: /user/delete
  ///
  @override
  Future<UserDeleteGetResponse> userDeleteGet() async {
    final request = OpenApiClientRequest('get', '/user/delete', []);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeleteGetResponse200.response200(
            await response.responseBodyString(),
          ),
    });
  }

  /// Request user deletion.
  /// post: /user/delete
  ///
  @override
  Future<UserDeletePostResponse> userDeletePost(
    UserDeletePostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/delete', []);
    request.setHeader('content-type', 'application/x-www-form-urlencoded');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeletePostResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserDeletePostResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Confirm deleting of user/email address.
  /// get: /user/delete/confirm
  ///
  /// * [token]: Unique token which was sent to email address.
  @override
  Future<UserDeleteConfirmGetResponse> userDeleteConfirmGet({
    required String token,
  }) async {
    final request = OpenApiClientRequest('get', '/user/delete/confirm', []);
    request.addQueryParameter('token', encodeString(token));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeleteConfirmGetResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserDeleteConfirmGetResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Confirm with the button of the page
  /// post: /user/delete/confirm
  ///
  @override
  Future<UserDeleteConfirmPostResponse> userDeleteConfirmPost(
    UserDeleteConfirmPostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/user/delete/confirm', []);
    request.setHeader('content-type', 'application/x-www-form-urlencoded');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          UserDeleteConfirmPostResponse200.response200(
            await response.responseBodyString(),
          ),
      '400': (OpenApiClientResponse response) async =>
          UserDeleteConfirmPostResponse400.response400(
            await response.responseBodyString(),
          ),
    });
  }

  /// Get status of the user account.
  /// get: /status
  ///
  @override
  Future<StatusGetResponse> statusGet() async {
    final request = OpenApiClientRequest('get', '/status', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          StatusGetResponse200.response200(
            StatusGetResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// List of all mailboxes of the current user.
  /// get: /mailbox
  ///
  @override
  Future<MailboxGetResponse> mailboxGet() async {
    final request = OpenApiClientRequest('get', '/mailbox', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxGetResponse200.response200(
            MailboxGetResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Creates a new (random) email address mailbox.
  /// post: /mailbox/create
  ///
  @override
  Future<MailboxCreatePostResponse> mailboxCreatePost(
    MailboxCreatePostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/mailbox/create', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxCreatePostResponse200.response200(
            MailboxCreatePostResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// List all emails in all mailboxes of the current user.
  ///
  /// get: /mailbox/list
  ///
  /// * [pageToken]: Page token as returned by Page
  /// * [sinceToken]: As returned from a previous page object for a finished sync.
  @override
  Future<MailboxListGetResponse> mailboxListGet({
    String? pageToken,
    String? sinceToken,
  }) async {
    final request = OpenApiClientRequest('get', '/mailbox/list', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addQueryParameter('page_token', encodeString(pageToken));
    request.addQueryParameter('since_token', encodeString(sinceToken));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxListGetResponse200.response200(
            MailboxListGetResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Apply the given update to all matching mails.
  /// post: /mail/massupdate
  ///
  @override
  Future<MailMassupdatePostResponse> mailMassupdatePost(
    MailMassupdatePostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/mail/massupdate', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailMassupdatePostResponse200.response200(),
    });
  }

  /// Update information about mailbox
  /// put: /mailbox/update/{mailboxAddress}
  ///
  @override
  Future<MailboxUpdateResponse> mailboxUpdate(
    MailboxUpdateSchema body, {
    required String mailboxAddress,
  }) async {
    final request = OpenApiClientRequest(
      'put',
      '/mailbox/update/{mailboxAddress}',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter('mailboxAddress', encodeString(mailboxAddress));
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxUpdateResponse200.response200(),
    });
  }

  /// Fetch raw email message.
  /// get: /mailbox/message/{messageId}
  ///
  @override
  Future<MailboxMessageGetResponse> mailboxMessageGet({
    required ApiUuid messageId,
  }) async {
    final request = OpenApiClientRequest(
      'get',
      '/mailbox/message/{messageId}',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxMessageGetResponse200.response200(
            await response.responseBodyString(),
          ),
    });
  }

  /// Delete the given message.
  /// delete: /mailbox/message/{messageId}
  ///
  @override
  Future<MailboxMessageDeleteResponse> mailboxMessageDelete({
    required ApiUuid messageId,
  }) async {
    final request = OpenApiClientRequest(
      'delete',
      '/mailbox/message/{messageId}',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxMessageDeleteResponse200.response200(),
    });
  }

  /// Forward email to users actual email address
  /// post: /mailbox/message/{messageId}/forward
  ///
  @override
  Future<MailboxMessageForwardResponse> mailboxMessageForward(
    MailboxMessageForwardSchema body, {
    required ApiUuid messageId,
  }) async {
    final request = OpenApiClientRequest(
      'post',
      '/mailbox/message/{messageId}/forward',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxMessageForwardResponse200.response200(),
    });
  }

  /// Mark message as read
  /// put: /mailbox/message/{messageId}/read
  ///
  @override
  Future<MailboxMessageMarkReadResponse> mailboxMessageMarkRead({
    required ApiUuid messageId,
  }) async {
    final request = OpenApiClientRequest(
      'put',
      '/mailbox/message/{messageId}/read',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxMessageMarkReadResponse200.response200(),
    });
  }

  /// Mark message as unread (again)
  /// delete: /mailbox/message/{messageId}/read
  ///
  @override
  Future<MailboxMessageMarkUnReadResponse> mailboxMessageMarkUnRead({
    required ApiUuid messageId,
  }) async {
    final request = OpenApiClientRequest(
      'delete',
      '/mailbox/message/{messageId}/read',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          MailboxMessageMarkUnReadResponse200.response200(),
    });
  }

  /// Receive emails throw smtp bridge.
  /// post: /email/receive
  ///
  /// * [xAuthpassToken]: Security token to validate origin from trusted server
  /// [body]: Email content (header and body)
  @override
  Future<EmailReceivePostResponse> emailReceivePost(
    String body, {
    required String xAuthpassToken,
  }) async {
    final request = OpenApiClientRequest('post', '/email/receive', []);
    request.addHeaderParameter(
      'x-authpass-token',
      encodeString(xAuthpassToken),
    );
    request.setHeader('content-type', 'text/plain');
    request.setBody(OpenApiClientRequestBodyText(body));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          EmailReceivePostResponse200.response200(),
      '403': (OpenApiClientResponse response) async =>
          EmailReceivePostResponse403.response403(
            await response.responseBodyString(),
          ),
    });
  }

  /// Retrieve file meta data.
  /// post: /filecloud/file/metadata
  ///
  /// [body]: Object wrapping a [fileToken].
  @override
  Future<FilecloudFileMetadataPostResponse> filecloudFileMetadataPost(
    FileId body,
  ) async {
    final request = OpenApiClientRequest('post', '/filecloud/file/metadata', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFileMetadataPostResponse200.response200(
            FileInfo.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Retrieve a previously created file.
  /// post: /filecloud/file/retrieve
  ///
  /// [body]: Object wrapping a [fileToken].
  @override
  Future<FilecloudFileRetrievePostResponse> filecloudFileRetrievePost(
    FileId body,
  ) async {
    final request = OpenApiClientRequest('post', '/filecloud/file/retrieve', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFileRetrievePostResponse200.response200(
            await response.responseBodyBytes(),
          ),
    });
  }

  /// Deletes a file with the given fileToken
  /// post: /filecloud/file/delete
  ///
  /// [body]: Object wrapping a [fileToken].
  @override
  Future<FilecloudFileDeletePostResponse> filecloudFileDeletePost(
    FileId body,
  ) async {
    final request = OpenApiClientRequest('post', '/filecloud/file/delete', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '204': (OpenApiClientResponse response) async =>
          FilecloudFileDeletePostResponse204.response204(),
    });
  }

  /// Create file tokens which can be used to share the file.
  /// post: /filecloud/file/token/create
  ///
  @override
  Future<FilecloudFileTokenCreatePostResponse> filecloudFileTokenCreatePost(
    FilecloudFileTokenCreatePostSchema body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/file/token/create',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFileTokenCreatePostResponse200.response200(
            FileId.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// List all tokens for a given file. Only available for the owner of the file.
  /// post: /filecloud/file/token/list
  ///
  /// [body]: Object wrapping a [fileToken].
  @override
  Future<FilecloudFileTokenListPostResponse> filecloudFileTokenListPost(
    FileId body,
  ) async {
    final request = OpenApiClientRequest('post', '/filecloud/file/token/list', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFileTokenListPostResponse200.response200(
            FilecloudFileTokenListPostResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// List available files for user
  /// get: /filecloud/file
  ///
  @override
  Future<FilecloudFileGetResponse> filecloudFileGet() async {
    final request = OpenApiClientRequest('get', '/filecloud/file', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFileGetResponse200.response200(
            FileListResponse.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Update file
  /// put: /filecloud/file
  ///
  @override
  Future<FilecloudFilePutResponse> filecloudFilePut(
    _i1.Uint8List body, {
    required String fileToken,
    required String versionToken,
  }) async {
    final request = OpenApiClientRequest('put', '/filecloud/file', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addHeaderParameter('fileToken', encodeString(fileToken));
    request.addHeaderParameter('versionToken', encodeString(versionToken));
    request.setHeader('content-type', 'application/octet-stream');
    request.setBody(OpenApiClientRequestBodyBinary(body));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFilePutResponse200.response200(
            FilecloudFilePutResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
      '409': (OpenApiClientResponse response) async =>
          FilecloudFilePutResponse409.response409(),
    });
  }

  /// Create new file
  /// post: /filecloud/file
  ///
  @override
  Future<FilecloudFilePostResponse> filecloudFilePost(
    _i1.Uint8List body, {
    required String fileName,
  }) async {
    final request = OpenApiClientRequest('post', '/filecloud/file', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addHeaderParameter('fileName', encodeString(fileName));
    request.setHeader('content-type', 'application/octet-stream');
    request.setBody(OpenApiClientRequestBodyBinary(body));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudFilePostResponse200.response200(
            FilecloudFilePostResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Create attachment
  /// post: /filecloud/attachment
  ///
  /// * [unsaved]: Whether the attachment is only kept if a saved version of a file contains it, which /filecloud/attachment/usage tells.
  @override
  Future<FilecloudAttachmentPostResponse> filecloudAttachmentPost(
    _i1.Uint8List body, {
    bool? unsaved,
    required String fileToken,
  }) async {
    final request = OpenApiClientRequest('post', '/filecloud/attachment', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addQueryParameter('unsaved', encodeBool(unsaved));
    request.addHeaderParameter('fileToken', encodeString(fileToken));
    request.setHeader('content-type', 'application/octet-stream');
    request.setBody(OpenApiClientRequestBodyBinary(body));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentPostResponse200.response200(
            FilecloudAttachmentPostResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Touches an attachment that it is still in use for the given file.
  /// post: /filecloud/attachment/touch
  ///
  @override
  Future<FilecloudAttachmentTouchPostResponse> filecloudAttachmentTouchPost(
    AttachmentTouch body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/touch',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentTouchPostResponse200.response200(),
    });
  }

  /// Release a attachment - used when an attachment is removed from a file.
  /// post: /filecloud/attachment/unlink
  ///
  @override
  Future<FilecloudAttachmentUnlinkPostResponse> filecloudAttachmentUnlinkPost(
    AttachmentTouch body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/unlink',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentUnlinkPostResponse200.response200(),
    });
  }

  /// Tells which attachments a version of a file contains.
  /// Brings back deleted attachments which the current version uses. Only the first call for a version counts, as its content never changes. Also removes the names of the given attachments of the user if they are still stored here, as the current version has them.
  /// post: /filecloud/attachment/usage
  ///
  @override
  Future<FilecloudAttachmentUsagePostResponse> filecloudAttachmentUsagePost(
    AttachmentUsage body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/usage',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentUsagePostResponse200.response200(
            FilecloudAttachmentUsagePostResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Lists the attachments of the user, no matter in whose files.
  /// post: /filecloud/attachment/list
  ///
  @override
  Future<FilecloudAttachmentListPostResponse> filecloudAttachmentListPost(
    FilecloudAttachmentListPostSchema body,
  ) async {
    final request = OpenApiClientRequest('post', '/filecloud/attachment/list', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentListPostResponse200.response200(
            FilecloudAttachmentListPostResponseBody200.fromJson(
              await response.responseBodyJson(),
            ),
          ),
    });
  }

  /// Deletes attachments of the user, unless a file still needs them.
  /// post: /filecloud/attachment/delete
  ///
  @override
  Future<FilecloudAttachmentDeletePostResponse> filecloudAttachmentDeletePost(
    AttachmentTokens body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/delete',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentDeletePostResponse200.response200(
            AttachmentTokens.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Brings back deleted attachments of the user.
  /// Also for vaults which are not in AuthPass Cloud, to say that they have these attachments.
  /// post: /filecloud/attachment/restore
  ///
  @override
  Future<FilecloudAttachmentRestorePostResponse> filecloudAttachmentRestorePost(
    AttachmentTokens body,
  ) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/restore',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentRestorePostResponse200.response200(
            AttachmentTokens.fromJson(await response.responseBodyJson()),
          ),
    });
  }

  /// Retrieve an attachment.
  /// post: /filecloud/attachment/retrieve
  ///
  /// [body]: Object wrapping a [attachmentToken].
  @override
  Future<FilecloudAttachmentRetrievePostResponse>
  filecloudAttachmentRetrievePost(AttachmentId body) async {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/retrieve',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.setHeader('content-type', 'application/json');
    request.setBody(OpenApiClientRequestBodyJson(body.toJson()));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          FilecloudAttachmentRetrievePostResponse200.response200(
            await response.responseBodyBytes(),
          ),
    });
  }

  /// Load the best image for the given website.
  /// get: /website/image
  ///
  @override
  Future<WebsiteImageGetResponse> websiteImageGet({required String url}) async {
    final request = OpenApiClientRequest('get', '/website/image', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addQueryParameter('url', encodeString(url));
    return await sendRequest(request, {
      '200': (OpenApiClientResponse response) async =>
          WebsiteImageGetResponse200.response200(
            response.responseContentType()!,
            await response.responseBodyBytes(),
          ),
      '404': (OpenApiClientResponse response) async =>
          WebsiteImageGetResponse404.response404(),
    });
  }
}

class AuthPassCloudUrlResolve with OpenApiUrlEncodeMixin {
  /// Health check.
  /// Health check of endpoint data
  /// get: /check
  ///
  OpenApiClientRequest checkGet() {
    final request = OpenApiClientRequest('get', '/check', []);
    return request;
  }

  /// Status Check.
  /// post: /check/status
  ///
  OpenApiClientRequest checkStatusPost({String? xSecret}) {
    final request = OpenApiClientRequest('post', '/check/status', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addHeaderParameter('x-secret', encodeString(xSecret));
    return request;
  }

  /// Retrieve info about the currently logged in user and about the token.
  /// get: /user
  ///
  OpenApiClientRequest userGet() {
    final request = OpenApiClientRequest('get', '/user', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Closes the account right away with a code from its address, or else after some days, unless somebody stops it. Closing signs out every device. Some days later everything is erased.
  /// post: /user/account/delete
  ///
  OpenApiClientRequest userAccountDeletePost() {
    final request = OpenApiClientRequest('post', '/user/account/delete', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Keeps the account, if it was going to be closed. Every device of the account can do that.
  /// post: /user/account/delete/cancel
  ///
  OpenApiClientRequest userAccountDeleteCancelPost() {
    final request = OpenApiClientRequest(
      'post',
      '/user/account/delete/cancel',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Asks whether to keep the account. The email about deleting it leads here.
  /// get: /user/account/delete/stop
  ///
  /// * [token]: Unique token which was sent to email address.
  OpenApiClientRequest userAccountDeleteStopGet({required String token}) {
    final request = OpenApiClientRequest(
      'get',
      '/user/account/delete/stop',
      [],
    );
    request.addQueryParameter('token', encodeString(token));
    return request;
  }

  /// Confirm with the button of the page
  /// post: /user/account/delete/stop
  ///
  OpenApiClientRequest userAccountDeleteStopPost() {
    final request = OpenApiClientRequest(
      'post',
      '/user/account/delete/stop',
      [],
    );
    return request;
  }

  /// Takes back a deleted account. Only with the authToken which came with deletedAccount. That one works everywhere then.
  /// post: /user/account/restore
  ///
  OpenApiClientRequest userAccountRestorePost() {
    final request = OpenApiClientRequest('post', '/user/account/restore', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Erases a deleted account right away. Only with the authToken which came with deletedAccount.
  /// post: /user/account/erase
  ///
  OpenApiClientRequest userAccountErasePost() {
    final request = OpenApiClientRequest('post', '/user/account/erase', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Sends a code to the address of the account, which confirms what somebody wants to do with it. Also sends it again.
  /// post: /user/code
  ///
  OpenApiClientRequest userCodePost() {
    final request = OpenApiClientRequest('post', '/user/code', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Sends a code to the new address, which has to prove itself before anything happens. Also sends it again.
  /// post: /user/email/change
  ///
  OpenApiClientRequest userEmailChangePost() {
    final request = OpenApiClientRequest('post', '/user/email/change', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Changes the address right away with the codes from both addresses. With only the one from the new address, it changes after some days, unless somebody stops it.
  /// post: /user/email/change/confirm
  ///
  OpenApiClientRequest userEmailChangeConfirmPost() {
    final request = OpenApiClientRequest('post', '/user/email/change/confirm', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Keeps the address, if it was going to change. Every device of the account can do that.
  /// post: /user/email/change/cancel
  ///
  OpenApiClientRequest userEmailChangeCancelPost() {
    final request = OpenApiClientRequest('post', '/user/email/change/cancel', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Asks whether to keep the address. The email about the change leads here.
  /// get: /user/email/change/stop
  ///
  /// * [token]: Unique token which was sent to email address.
  OpenApiClientRequest userEmailChangeStopGet({required String token}) {
    final request = OpenApiClientRequest('get', '/user/email/change/stop', []);
    request.addQueryParameter('token', encodeString(token));
    return request;
  }

  /// Confirm with the button of the page
  /// post: /user/email/change/stop
  ///
  OpenApiClientRequest userEmailChangeStopPost() {
    final request = OpenApiClientRequest('post', '/user/email/change/stop', []);
    return request;
  }

  /// The devices which are signed in, the one used last first.
  /// get: /user/device
  ///
  OpenApiClientRequest userDeviceGet() {
    final request = OpenApiClientRequest('get', '/user/device', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Signs out this device or others. Their auth tokens stop working.
  /// post: /user/device/signout
  ///
  OpenApiClientRequest userDeviceSignoutPost() {
    final request = OpenApiClientRequest('post', '/user/device/signout', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// For a device whose auth token stopped working. Tells what it has to do then.
  /// get: /user/device/ended
  ///
  OpenApiClientRequest userDeviceEndedGet() {
    final request = OpenApiClientRequest('get', '/user/device/ended', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Asks whether to sign out the device an email was about.
  /// get: /user/device/end
  ///
  /// * [token]: Unique token which was sent to email address.
  OpenApiClientRequest userDeviceEndGet({required String token}) {
    final request = OpenApiClientRequest('get', '/user/device/end', []);
    request.addQueryParameter('token', encodeString(token));
    return request;
  }

  /// Confirm with the button of the page
  /// post: /user/device/end
  ///
  OpenApiClientRequest userDeviceEndPost() {
    final request = OpenApiClientRequest('post', '/user/device/end', []);
    return request;
  }

  /// Create new user, or login the user using confirmation email.
  /// post: /user/register
  ///
  OpenApiClientRequest userRegisterPost() {
    final request = OpenApiClientRequest('post', '/user/register', []);
    return request;
  }

  /// Sends an email with a link and a code for signing in. Also sends it again.
  /// post: /user/signin
  ///
  OpenApiClientRequest userSigninPost() {
    final request = OpenApiClientRequest('post', '/user/signin', []);
    return request;
  }

  /// Signs in the device which asked, with the code from the email or its link.
  /// post: /user/signin/code
  ///
  OpenApiClientRequest userSigninCodePost() {
    final request = OpenApiClientRequest('post', '/user/signin/code', []);
    return request;
  }

  /// Get the status of the current auth token (whether it was confirmed or not).
  /// get: /email/status
  ///
  OpenApiClientRequest emailStatusGet() {
    final request = OpenApiClientRequest('get', '/email/status', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Confirm email address
  /// get: /email/confirm
  ///
  /// * [token]: Unique token which was sent to email address.
  OpenApiClientRequest emailConfirmGet({required String token}) {
    final request = OpenApiClientRequest('get', '/email/confirm', []);
    request.addQueryParameter('token', encodeString(token));
    return request;
  }

  /// Confirm with the button of the page
  /// post: /email/confirm
  ///
  OpenApiClientRequest emailConfirmPost() {
    final request = OpenApiClientRequest('post', '/email/confirm', []);
    return request;
  }

  /// Shows a form to enter email address to start deletion process.
  /// get: /user/delete
  ///
  OpenApiClientRequest userDeleteGet() {
    final request = OpenApiClientRequest('get', '/user/delete', []);
    return request;
  }

  /// Request user deletion.
  /// post: /user/delete
  ///
  OpenApiClientRequest userDeletePost() {
    final request = OpenApiClientRequest('post', '/user/delete', []);
    return request;
  }

  /// Confirm deleting of user/email address.
  /// get: /user/delete/confirm
  ///
  /// * [token]: Unique token which was sent to email address.
  OpenApiClientRequest userDeleteConfirmGet({required String token}) {
    final request = OpenApiClientRequest('get', '/user/delete/confirm', []);
    request.addQueryParameter('token', encodeString(token));
    return request;
  }

  /// Confirm with the button of the page
  /// post: /user/delete/confirm
  ///
  OpenApiClientRequest userDeleteConfirmPost() {
    final request = OpenApiClientRequest('post', '/user/delete/confirm', []);
    return request;
  }

  /// Get status of the user account.
  /// get: /status
  ///
  OpenApiClientRequest statusGet() {
    final request = OpenApiClientRequest('get', '/status', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// List of all mailboxes of the current user.
  /// get: /mailbox
  ///
  OpenApiClientRequest mailboxGet() {
    final request = OpenApiClientRequest('get', '/mailbox', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Creates a new (random) email address mailbox.
  /// post: /mailbox/create
  ///
  OpenApiClientRequest mailboxCreatePost() {
    final request = OpenApiClientRequest('post', '/mailbox/create', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// List all emails in all mailboxes of the current user.
  ///
  /// get: /mailbox/list
  ///
  /// * [pageToken]: Page token as returned by Page
  /// * [sinceToken]: As returned from a previous page object for a finished sync.
  OpenApiClientRequest mailboxListGet({String? pageToken, String? sinceToken}) {
    final request = OpenApiClientRequest('get', '/mailbox/list', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addQueryParameter('page_token', encodeString(pageToken));
    request.addQueryParameter('since_token', encodeString(sinceToken));
    return request;
  }

  /// Apply the given update to all matching mails.
  /// post: /mail/massupdate
  ///
  OpenApiClientRequest mailMassupdatePost() {
    final request = OpenApiClientRequest('post', '/mail/massupdate', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Update information about mailbox
  /// put: /mailbox/update/{mailboxAddress}
  ///
  OpenApiClientRequest mailboxUpdate({required String mailboxAddress}) {
    final request = OpenApiClientRequest(
      'put',
      '/mailbox/update/{mailboxAddress}',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter('mailboxAddress', encodeString(mailboxAddress));
    return request;
  }

  /// Fetch raw email message.
  /// get: /mailbox/message/{messageId}
  ///
  OpenApiClientRequest mailboxMessageGet({required ApiUuid messageId}) {
    final request = OpenApiClientRequest(
      'get',
      '/mailbox/message/{messageId}',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return request;
  }

  /// Delete the given message.
  /// delete: /mailbox/message/{messageId}
  ///
  OpenApiClientRequest mailboxMessageDelete({required ApiUuid messageId}) {
    final request = OpenApiClientRequest(
      'delete',
      '/mailbox/message/{messageId}',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return request;
  }

  /// Forward email to users actual email address
  /// post: /mailbox/message/{messageId}/forward
  ///
  OpenApiClientRequest mailboxMessageForward({required ApiUuid messageId}) {
    final request = OpenApiClientRequest(
      'post',
      '/mailbox/message/{messageId}/forward',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return request;
  }

  /// Mark message as read
  /// put: /mailbox/message/{messageId}/read
  ///
  OpenApiClientRequest mailboxMessageMarkRead({required ApiUuid messageId}) {
    final request = OpenApiClientRequest(
      'put',
      '/mailbox/message/{messageId}/read',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return request;
  }

  /// Mark message as unread (again)
  /// delete: /mailbox/message/{messageId}/read
  ///
  OpenApiClientRequest mailboxMessageMarkUnRead({required ApiUuid messageId}) {
    final request = OpenApiClientRequest(
      'delete',
      '/mailbox/message/{messageId}/read',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    request.addPathParameter(
      'messageId',
      encodeString(messageId.encodeToString()),
    );
    return request;
  }

  /// Receive emails throw smtp bridge.
  /// post: /email/receive
  ///
  /// * [xAuthpassToken]: Security token to validate origin from trusted server
  OpenApiClientRequest emailReceivePost({required String xAuthpassToken}) {
    final request = OpenApiClientRequest('post', '/email/receive', []);
    request.addHeaderParameter(
      'x-authpass-token',
      encodeString(xAuthpassToken),
    );
    return request;
  }

  /// Retrieve file meta data.
  /// post: /filecloud/file/metadata
  ///
  OpenApiClientRequest filecloudFileMetadataPost() {
    final request = OpenApiClientRequest('post', '/filecloud/file/metadata', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Retrieve a previously created file.
  /// post: /filecloud/file/retrieve
  ///
  OpenApiClientRequest filecloudFileRetrievePost() {
    final request = OpenApiClientRequest('post', '/filecloud/file/retrieve', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Deletes a file with the given fileToken
  /// post: /filecloud/file/delete
  ///
  OpenApiClientRequest filecloudFileDeletePost() {
    final request = OpenApiClientRequest('post', '/filecloud/file/delete', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Create file tokens which can be used to share the file.
  /// post: /filecloud/file/token/create
  ///
  OpenApiClientRequest filecloudFileTokenCreatePost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/file/token/create',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// List all tokens for a given file. Only available for the owner of the file.
  /// post: /filecloud/file/token/list
  ///
  OpenApiClientRequest filecloudFileTokenListPost() {
    final request = OpenApiClientRequest('post', '/filecloud/file/token/list', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// List available files for user
  /// get: /filecloud/file
  ///
  OpenApiClientRequest filecloudFileGet() {
    final request = OpenApiClientRequest('get', '/filecloud/file', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Update file
  /// put: /filecloud/file
  ///
  OpenApiClientRequest filecloudFilePut({
    required String fileToken,
    required String versionToken,
  }) {
    final request = OpenApiClientRequest('put', '/filecloud/file', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addHeaderParameter('fileToken', encodeString(fileToken));
    request.addHeaderParameter('versionToken', encodeString(versionToken));
    return request;
  }

  /// Create new file
  /// post: /filecloud/file
  ///
  OpenApiClientRequest filecloudFilePost({required String fileName}) {
    final request = OpenApiClientRequest('post', '/filecloud/file', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addHeaderParameter('fileName', encodeString(fileName));
    return request;
  }

  /// Create attachment
  /// post: /filecloud/attachment
  ///
  /// * [unsaved]: Whether the attachment is only kept if a saved version of a file contains it, which /filecloud/attachment/usage tells.
  OpenApiClientRequest filecloudAttachmentPost({
    bool? unsaved,
    required String fileToken,
  }) {
    final request = OpenApiClientRequest('post', '/filecloud/attachment', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addQueryParameter('unsaved', encodeBool(unsaved));
    request.addHeaderParameter('fileToken', encodeString(fileToken));
    return request;
  }

  /// Touches an attachment that it is still in use for the given file.
  /// post: /filecloud/attachment/touch
  ///
  OpenApiClientRequest filecloudAttachmentTouchPost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/touch',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Release a attachment - used when an attachment is removed from a file.
  /// post: /filecloud/attachment/unlink
  ///
  OpenApiClientRequest filecloudAttachmentUnlinkPost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/unlink',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Tells which attachments a version of a file contains.
  /// Brings back deleted attachments which the current version uses. Only the first call for a version counts, as its content never changes. Also removes the names of the given attachments of the user if they are still stored here, as the current version has them.
  /// post: /filecloud/attachment/usage
  ///
  OpenApiClientRequest filecloudAttachmentUsagePost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/usage',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Lists the attachments of the user, no matter in whose files.
  /// post: /filecloud/attachment/list
  ///
  OpenApiClientRequest filecloudAttachmentListPost() {
    final request = OpenApiClientRequest('post', '/filecloud/attachment/list', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    return request;
  }

  /// Deletes attachments of the user, unless a file still needs them.
  /// post: /filecloud/attachment/delete
  ///
  OpenApiClientRequest filecloudAttachmentDeletePost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/delete',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Brings back deleted attachments of the user.
  /// Also for vaults which are not in AuthPass Cloud, to say that they have these attachments.
  /// post: /filecloud/attachment/restore
  ///
  OpenApiClientRequest filecloudAttachmentRestorePost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/restore',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Retrieve an attachment.
  /// post: /filecloud/attachment/retrieve
  ///
  OpenApiClientRequest filecloudAttachmentRetrievePost() {
    final request = OpenApiClientRequest(
      'post',
      '/filecloud/attachment/retrieve',
      [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    return request;
  }

  /// Load the best image for the given website.
  /// get: /website/image
  ///
  OpenApiClientRequest websiteImageGet({required String url}) {
    final request = OpenApiClientRequest('get', '/website/image', [
      SecurityRequirement(
        schemes: [
          SecurityRequirementScheme(
            scheme: SecuritySchemes.authToken,
            scopes: [],
          ),
        ],
      ),
    ]);
    request.addQueryParameter('url', encodeString(url));
    return request;
  }
}

class AuthPassCloudRouter extends OpenApiServerRouterBase {
  AuthPassCloudRouter(this.impl);

  final ApiEndpointProvider<AuthPassCloud> impl;

  @override
  void configure() {
    addRoute('/check', 'get', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.checkGet(),
      );
    }, security: []);
    addRoute(
      '/check/status',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.checkStatusPost(
            xSecret: paramOpt(
              name: 'x-secret',
              value: request.headerParameter('x-secret'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/account/delete',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userAccountDeletePost(
            AccountDeletionRequest.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/account/delete/cancel',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userAccountDeleteCancelPost(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute('/user/account/delete/stop', 'get', (
      OpenApiRequest request,
    ) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userAccountDeleteStopGet(
          token: paramRequired(
            name: 'token',
            value: request.queryParameter('token'),
            decode: (value) => paramToString(value),
          ),
        ),
      );
    }, security: []);
    addRoute('/user/account/delete/stop', 'post', (
      OpenApiRequest request,
    ) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userAccountDeleteStopPost(
          UserAccountDeleteStopPostSchema.fromJson(
            await request.readUrlEncodedBodyFlat(),
          ),
        ),
      );
    }, security: []);
    addRoute(
      '/user/account/restore',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userAccountRestorePost(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/account/erase',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userAccountErasePost(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/code',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userCodePost(
            AccountCodeRequest.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/email/change',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userEmailChangePost(
            EmailChangeRequest.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/email/change/confirm',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userEmailChangeConfirmPost(
            EmailChangeCodes.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/email/change/cancel',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userEmailChangeCancelPost(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute('/user/email/change/stop', 'get', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userEmailChangeStopGet(
          token: paramRequired(
            name: 'token',
            value: request.queryParameter('token'),
            decode: (value) => paramToString(value),
          ),
        ),
      );
    }, security: []);
    addRoute('/user/email/change/stop', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userEmailChangeStopPost(
          UserEmailChangeStopPostSchema.fromJson(
            await request.readUrlEncodedBodyFlat(),
          ),
        ),
      );
    }, security: []);
    addRoute(
      '/user/device',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userDeviceGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/device/signout',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userDeviceSignoutPost(
            DeviceSignOutRequest.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/user/device/ended',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.userDeviceEndedGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute('/user/device/end', 'get', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userDeviceEndGet(
          token: paramRequired(
            name: 'token',
            value: request.queryParameter('token'),
            decode: (value) => paramToString(value),
          ),
        ),
      );
    }, security: []);
    addRoute('/user/device/end', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userDeviceEndPost(
          UserDeviceEndPostSchema.fromJson(
            await request.readUrlEncodedBodyFlat(),
          ),
        ),
      );
    }, security: []);
    addRoute('/user/register', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userRegisterPost(
          RegisterRequest.fromJson(await request.readJsonBody()),
        ),
      );
    }, security: []);
    addRoute('/user/signin', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userSigninPost(
          SignInRequest.fromJson(await request.readJsonBody()),
        ),
      );
    }, security: []);
    addRoute('/user/signin/code', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userSigninCodePost(
          SignInCode.fromJson(await request.readJsonBody()),
        ),
      );
    }, security: []);
    addRoute(
      '/email/status',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.emailStatusGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute('/email/confirm', 'get', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.emailConfirmGet(
          token: paramRequired(
            name: 'token',
            value: request.queryParameter('token'),
            decode: (value) => paramToString(value),
          ),
        ),
      );
    }, security: []);
    addRoute('/email/confirm', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.emailConfirmPost(
          EmailConfirmPostSchema.fromJson(
            await request.readUrlEncodedBodyFlat(),
          ),
        ),
      );
    }, security: []);
    addRoute('/user/delete', 'get', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userDeleteGet(),
      );
    }, security: []);
    addRoute('/user/delete', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userDeletePost(
          UserDeletePostSchema.fromJson(await request.readUrlEncodedBodyFlat()),
        ),
      );
    }, security: []);
    addRoute('/user/delete/confirm', 'get', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userDeleteConfirmGet(
          token: paramRequired(
            name: 'token',
            value: request.queryParameter('token'),
            decode: (value) => paramToString(value),
          ),
        ),
      );
    }, security: []);
    addRoute('/user/delete/confirm', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.userDeleteConfirmPost(
          UserDeleteConfirmPostSchema.fromJson(
            await request.readUrlEncodedBodyFlat(),
          ),
        ),
      );
    }, security: []);
    addRoute(
      '/status',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.statusGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/create',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxCreatePost(
            MailboxCreatePostSchema.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/list',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxListGet(
            pageToken: paramOpt(
              name: 'page_token',
              value: request.queryParameter('page_token'),
              decode: (value) => paramToString(value),
            ),
            sinceToken: paramOpt(
              name: 'since_token',
              value: request.queryParameter('since_token'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mail/massupdate',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailMassupdatePost(
            MailMassupdatePostSchema.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/update/{mailboxAddress}',
      'put',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxUpdate(
            MailboxUpdateSchema.fromJson(await request.readJsonBody()),
            mailboxAddress: paramRequired(
              name: 'mailboxAddress',
              value: request.pathParameter('mailboxAddress'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/message/{messageId}',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxMessageGet(
            messageId: paramRequired(
              name: 'messageId',
              value: request.pathParameter('messageId'),
              decode: (value) => ApiUuid.parse(paramToString(value)),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/message/{messageId}',
      'delete',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxMessageDelete(
            messageId: paramRequired(
              name: 'messageId',
              value: request.pathParameter('messageId'),
              decode: (value) => ApiUuid.parse(paramToString(value)),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/message/{messageId}/forward',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxMessageForward(
            MailboxMessageForwardSchema.fromJson(await request.readJsonBody()),
            messageId: paramRequired(
              name: 'messageId',
              value: request.pathParameter('messageId'),
              decode: (value) => ApiUuid.parse(paramToString(value)),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/message/{messageId}/read',
      'put',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxMessageMarkRead(
            messageId: paramRequired(
              name: 'messageId',
              value: request.pathParameter('messageId'),
              decode: (value) => ApiUuid.parse(paramToString(value)),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/mailbox/message/{messageId}/read',
      'delete',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.mailboxMessageMarkUnRead(
            messageId: paramRequired(
              name: 'messageId',
              value: request.pathParameter('messageId'),
              decode: (value) => ApiUuid.parse(paramToString(value)),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute('/email/receive', 'post', (OpenApiRequest request) async {
      return await impl.invoke(
        request,
        (AuthPassCloud impl) async => impl.emailReceivePost(
          await request.readBodyString(),
          xAuthpassToken: paramRequired(
            name: 'x-authpass-token',
            value: request.headerParameter('x-authpass-token'),
            decode: (value) => paramToString(value),
          ),
        ),
      );
    }, security: []);
    addRoute(
      '/filecloud/file/metadata',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFileMetadataPost(
            FileId.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file/retrieve',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFileRetrievePost(
            FileId.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file/delete',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFileDeletePost(
            FileId.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file/token/create',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFileTokenCreatePost(
            FilecloudFileTokenCreatePostSchema.fromJson(
              await request.readJsonBody(),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file/token/list',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFileTokenListPost(
            FileId.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFileGet(),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file',
      'put',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFilePut(
            await request.readBodyBytes(),
            fileToken: paramRequired(
              name: 'fileToken',
              value: request.headerParameter('fileToken'),
              decode: (value) => paramToString(value),
            ),
            versionToken: paramRequired(
              name: 'versionToken',
              value: request.headerParameter('versionToken'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/file',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudFilePost(
            await request.readBodyBytes(),
            fileName: paramRequired(
              name: 'fileName',
              value: request.headerParameter('fileName'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentPost(
            await request.readBodyBytes(),
            unsaved: paramOpt(
              name: 'unsaved',
              value: request.queryParameter('unsaved'),
              decode: (value) => paramToBool(value),
            ),
            fileToken: paramRequired(
              name: 'fileToken',
              value: request.headerParameter('fileToken'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/touch',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentTouchPost(
            AttachmentTouch.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/unlink',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentUnlinkPost(
            AttachmentTouch.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/usage',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentUsagePost(
            AttachmentUsage.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/list',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentListPost(
            FilecloudAttachmentListPostSchema.fromJson(
              await request.readJsonBody(),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/delete',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentDeletePost(
            AttachmentTokens.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/restore',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentRestorePost(
            AttachmentTokens.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/filecloud/attachment/retrieve',
      'post',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.filecloudAttachmentRetrievePost(
            AttachmentId.fromJson(await request.readJsonBody()),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
    addRoute(
      '/website/image',
      'get',
      (OpenApiRequest request) async {
        return await impl.invoke(
          request,
          (AuthPassCloud impl) async => impl.websiteImageGet(
            url: paramRequired(
              name: 'url',
              value: request.queryParameter('url'),
              decode: (value) => paramToString(value),
            ),
          ),
        );
      },
      security: [
        SecurityRequirement(
          schemes: [
            SecurityRequirementScheme(
              scheme: SecuritySchemes.authToken,
              scopes: [],
            ),
          ],
        ),
      ],
    );
  }
}

class SecuritySchemes {
  static final authToken = SecuritySchemeHttp(
    scheme: SecuritySchemeHttpScheme.bearer,
  );
}

T _throwStateError<T>(String message) => throw StateError(message);
