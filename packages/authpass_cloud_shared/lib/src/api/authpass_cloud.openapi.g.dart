// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authpass_cloud.openapi.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SystemStatusUser _$SystemStatusUserFromJson(Map<String, dynamic> json) =>
    SystemStatusUser(
      emailConfirmed: (json['emailConfirmed'] as num).toInt(),
      userConfirmed: (json['userConfirmed'] as num).toInt(),
      emailUnconfirmed: (json['emailUnconfirmed'] as num).toInt(),
    );

Map<String, dynamic> _$SystemStatusUserToJson(SystemStatusUser instance) =>
    <String, dynamic>{
      'emailConfirmed': instance.emailConfirmed,
      'userConfirmed': instance.userConfirmed,
      'emailUnconfirmed': instance.emailUnconfirmed,
    };

SystemStatusWebsite _$SystemStatusWebsiteFromJson(Map<String, dynamic> json) =>
    SystemStatusWebsite(
      websiteCount: (json['websiteCount'] as num).toInt(),
      urlCanonicalCount: (json['urlCanonicalCount'] as num).toInt(),
    );

Map<String, dynamic> _$SystemStatusWebsiteToJson(
  SystemStatusWebsite instance,
) => <String, dynamic>{
  'websiteCount': instance.websiteCount,
  'urlCanonicalCount': instance.urlCanonicalCount,
};

SystemStatusMailbox _$SystemStatusMailboxFromJson(Map<String, dynamic> json) =>
    SystemStatusMailbox(
      mailboxCount: (json['mailboxCount'] as num).toInt(),
      messageCount: (json['messageCount'] as num).toInt(),
      messageReadCount: (json['messageReadCount'] as num).toInt(),
    );

Map<String, dynamic> _$SystemStatusMailboxToJson(
  SystemStatusMailbox instance,
) => <String, dynamic>{
  'mailboxCount': instance.mailboxCount,
  'messageCount': instance.messageCount,
  'messageReadCount': instance.messageReadCount,
};

SystemStatusFileCloud _$SystemStatusFileCloudFromJson(
  Map<String, dynamic> json,
) => SystemStatusFileCloud(
  fileCount: (json['fileCount'] as num).toInt(),
  fileTotalLength: (json['fileTotalLength'] as num).toInt(),
  fileContentCount: (json['fileContentCount'] as num).toInt(),
  attachmentLength: (json['attachmentLength'] as num).toInt(),
  attachmentCount: (json['attachmentCount'] as num).toInt(),
  attachmentUntouchedMonth: (json['attachmentUntouchedMonth'] as num).toInt(),
  countRecentlyAccessed: (json['countRecentlyAccessed'] as num).toInt(),
  countWeekAccessed: (json['countWeekAccessed'] as num).toInt(),
);

Map<String, dynamic> _$SystemStatusFileCloudToJson(
  SystemStatusFileCloud instance,
) => <String, dynamic>{
  'fileCount': instance.fileCount,
  'fileTotalLength': instance.fileTotalLength,
  'fileContentCount': instance.fileContentCount,
  'attachmentLength': instance.attachmentLength,
  'attachmentCount': instance.attachmentCount,
  'attachmentUntouchedMonth': instance.attachmentUntouchedMonth,
  'countRecentlyAccessed': instance.countRecentlyAccessed,
  'countWeekAccessed': instance.countWeekAccessed,
};

SystemStatusSentEmail _$SystemStatusSentEmailFromJson(
  Map<String, dynamic> json,
) => SystemStatusSentEmail(
  count: (json['count'] as num).toInt(),
  limit: (json['limit'] as num).toInt(),
  isLimitNear: json['isLimitNear'] as bool,
  withoutSender: (json['withoutSender'] as num).toInt(),
);

Map<String, dynamic> _$SystemStatusSentEmailToJson(
  SystemStatusSentEmail instance,
) => <String, dynamic>{
  'count': instance.count,
  'limit': instance.limit,
  'isLimitNear': instance.isLimitNear,
  'withoutSender': instance.withoutSender,
};

SystemStatusSignIn _$SystemStatusSignInFromJson(Map<String, dynamic> json) =>
    SystemStatusSignIn(
      wrongTries: (json['wrongTries'] as num).toInt(),
      addressesWithWrongTries: (json['addressesWithWrongTries'] as num).toInt(),
      isUnusual: json['isUnusual'] as bool,
    );

Map<String, dynamic> _$SystemStatusSignInToJson(SystemStatusSignIn instance) =>
    <String, dynamic>{
      'wrongTries': instance.wrongTries,
      'addressesWithWrongTries': instance.addressesWithWrongTries,
      'isUnusual': instance.isUnusual,
    };

SystemStatus _$SystemStatusFromJson(Map<String, dynamic> json) => SystemStatus(
  user: SystemStatusUser.fromJson(json['user'] as Map<String, dynamic>),
  website: SystemStatusWebsite.fromJson(
    json['website'] as Map<String, dynamic>,
  ),
  mailbox: SystemStatusMailbox.fromJson(
    json['mailbox'] as Map<String, dynamic>,
  ),
  fileCloud: SystemStatusFileCloud.fromJson(
    json['fileCloud'] as Map<String, dynamic>,
  ),
  sentEmail: SystemStatusSentEmail.fromJson(
    json['sentEmail'] as Map<String, dynamic>,
  ),
  signIn: SystemStatusSignIn.fromJson(json['signIn'] as Map<String, dynamic>),
  queryTime: (json['queryTime'] as num).toInt(),
);

Map<String, dynamic> _$SystemStatusToJson(SystemStatus instance) =>
    <String, dynamic>{
      'user': instance.user,
      'website': instance.website,
      'mailbox': instance.mailbox,
      'fileCloud': instance.fileCloud,
      'sentEmail': instance.sentEmail,
      'signIn': instance.signIn,
      'queryTime': instance.queryTime,
    };

SignInRequest _$SignInRequestFromJson(Map<String, dynamic> json) =>
    SignInRequest(
      email: json['email'] as String,
      secret: json['secret'] as String?,
    );

Map<String, dynamic> _$SignInRequestToJson(SignInRequest instance) =>
    <String, dynamic>{'email': instance.email, 'secret': ?instance.secret};

SignInStarted _$SignInStartedFromJson(Map<String, dynamic> json) =>
    SignInStarted(
      secret: json['secret'] as String,
      linkId: json['linkId'] as String,
      codeLength: (json['codeLength'] as num).toInt(),
      expiresInSeconds: (json['expiresInSeconds'] as num).toInt(),
    );

Map<String, dynamic> _$SignInStartedToJson(SignInStarted instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'linkId': instance.linkId,
      'codeLength': instance.codeLength,
      'expiresInSeconds': instance.expiresInSeconds,
    };

SignInCode _$SignInCodeFromJson(Map<String, dynamic> json) => SignInCode(
  secret: json['secret'] as String,
  code: json['code'] as String,
  asksAboutDeleted: json['asksAboutDeleted'] as bool?,
);

Map<String, dynamic> _$SignInCodeToJson(SignInCode instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'code': instance.code,
      'asksAboutDeleted': ?instance.asksAboutDeleted,
    };

DeletedAccount _$DeletedAccountFromJson(Map<String, dynamic> json) =>
    DeletedAccount(
      deletedAt: DateTime.parse(json['deletedAt'] as String),
      erasedAt: DateTime.parse(json['erasedAt'] as String),
      vaultCount: (json['vaultCount'] as num).toInt(),
      mailboxCount: (json['mailboxCount'] as num).toInt(),
    );

Map<String, dynamic> _$DeletedAccountToJson(DeletedAccount instance) =>
    <String, dynamic>{
      'deletedAt': instance.deletedAt.toIso8601String(),
      'erasedAt': instance.erasedAt.toIso8601String(),
      'vaultCount': instance.vaultCount,
      'mailboxCount': instance.mailboxCount,
    };

SignInDone _$SignInDoneFromJson(Map<String, dynamic> json) => SignInDone(
  authToken: json['authToken'] as String,
  isNewAccount: json['isNewAccount'] as bool,
  deletedAccount: json['deletedAccount'] == null
      ? null
      : DeletedAccount.fromJson(json['deletedAccount'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SignInDoneToJson(SignInDone instance) =>
    <String, dynamic>{
      'authToken': instance.authToken,
      'isNewAccount': instance.isNewAccount,
      'deletedAccount': ?instance.deletedAccount,
    };

SignInRefused _$SignInRefusedFromJson(Map<String, dynamic> json) =>
    SignInRefused(
      reason: $enumDecode(_$SignInRefusedReasonEnumMap, json['reason']),
      triesLeft: (json['triesLeft'] as num).toInt(),
    );

Map<String, dynamic> _$SignInRefusedToJson(SignInRefused instance) =>
    <String, dynamic>{
      'reason': _$SignInRefusedReasonEnumMap[instance.reason]!,
      'triesLeft': instance.triesLeft,
    };

const _$SignInRefusedReasonEnumMap = {
  SignInRefusedReason.wrongCode: 'wrongCode',
  SignInRefusedReason.expired: 'expired',
  SignInRefusedReason.ended: 'ended',
};

UserEmail _$UserEmailFromJson(Map<String, dynamic> json) => UserEmail(
  address: json['address'] as String,
  confirmedAt: DateTime.parse(json['confirmedAt'] as String),
);

Map<String, dynamic> _$UserEmailToJson(UserEmail instance) => <String, dynamic>{
  'address': instance.address,
  'confirmedAt': instance.confirmedAt.toIso8601String(),
};

EmailChange _$EmailChangeFromJson(Map<String, dynamic> json) => EmailChange(
  address: json['address'] as String,
  requestedAt: DateTime.parse(json['requestedAt'] as String),
  changesAt: DateTime.parse(json['changesAt'] as String),
  system: $enumDecode(_$EmailChangeSystemEnumMap, json['system']),
  isCurrentDevice: json['isCurrentDevice'] as bool,
);

Map<String, dynamic> _$EmailChangeToJson(EmailChange instance) =>
    <String, dynamic>{
      'address': instance.address,
      'requestedAt': instance.requestedAt.toIso8601String(),
      'changesAt': instance.changesAt.toIso8601String(),
      'system': _$EmailChangeSystemEnumMap[instance.system]!,
      'isCurrentDevice': instance.isCurrentDevice,
    };

const _$EmailChangeSystemEnumMap = {
  EmailChangeSystem.android: 'android',
  EmailChangeSystem.ios: 'ios',
  EmailChangeSystem.macos: 'macos',
  EmailChangeSystem.windows: 'windows',
  EmailChangeSystem.linux: 'linux',
  EmailChangeSystem.web: 'web',
  EmailChangeSystem.unknown: 'unknown',
};

AccountDeletion _$AccountDeletionFromJson(Map<String, dynamic> json) =>
    AccountDeletion(
      requestedAt: DateTime.parse(json['requestedAt'] as String),
      closesAt: DateTime.parse(json['closesAt'] as String),
      system: $enumDecode(_$AccountDeletionSystemEnumMap, json['system']),
      isCurrentDevice: json['isCurrentDevice'] as bool,
    );

Map<String, dynamic> _$AccountDeletionToJson(AccountDeletion instance) =>
    <String, dynamic>{
      'requestedAt': instance.requestedAt.toIso8601String(),
      'closesAt': instance.closesAt.toIso8601String(),
      'system': _$AccountDeletionSystemEnumMap[instance.system]!,
      'isCurrentDevice': instance.isCurrentDevice,
    };

const _$AccountDeletionSystemEnumMap = {
  AccountDeletionSystem.android: 'android',
  AccountDeletionSystem.ios: 'ios',
  AccountDeletionSystem.macos: 'macos',
  AccountDeletionSystem.windows: 'windows',
  AccountDeletionSystem.linux: 'linux',
  AccountDeletionSystem.web: 'web',
  AccountDeletionSystem.unknown: 'unknown',
};

UserInfo _$UserInfoFromJson(Map<String, dynamic> json) => UserInfo(
  id: _$JsonConverterFromJson<String, ApiUuid>(
    json['id'],
    const ApiUuidJsonConverter().fromJson,
  ),
  emails: (json['emails'] as List<dynamic>)
      .map((e) => UserEmail.fromJson(e as Map<String, dynamic>))
      .toList(),
  emailChange: json['emailChange'] == null
      ? null
      : EmailChange.fromJson(json['emailChange'] as Map<String, dynamic>),
  deletion: json['deletion'] == null
      ? null
      : AccountDeletion.fromJson(json['deletion'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserInfoToJson(UserInfo instance) => <String, dynamic>{
  'id': ?_$JsonConverterToJson<String, ApiUuid>(
    instance.id,
    const ApiUuidJsonConverter().toJson,
  ),
  'emails': instance.emails,
  'emailChange': ?instance.emailChange,
  'deletion': ?instance.deletion,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

AccountDeletionRequest _$AccountDeletionRequestFromJson(
  Map<String, dynamic> json,
) => AccountDeletionRequest(
  secret: json['secret'] as String?,
  code: json['code'] as String?,
);

Map<String, dynamic> _$AccountDeletionRequestToJson(
  AccountDeletionRequest instance,
) => <String, dynamic>{'secret': ?instance.secret, 'code': ?instance.code};

AccountDeletionStarted _$AccountDeletionStartedFromJson(
  Map<String, dynamic> json,
) => AccountDeletionStarted(
  isClosed: json['isClosed'] as bool,
  closesAt: DateTime.parse(json['closesAt'] as String),
  erasedAt: DateTime.parse(json['erasedAt'] as String),
);

Map<String, dynamic> _$AccountDeletionStartedToJson(
  AccountDeletionStarted instance,
) => <String, dynamic>{
  'isClosed': instance.isClosed,
  'closesAt': instance.closesAt.toIso8601String(),
  'erasedAt': instance.erasedAt.toIso8601String(),
};

AccountDeletionRefused _$AccountDeletionRefusedFromJson(
  Map<String, dynamic> json,
) => AccountDeletionRefused(
  reason: $enumDecode(_$AccountDeletionRefusedReasonEnumMap, json['reason']),
  triesLeft: (json['triesLeft'] as num).toInt(),
);

Map<String, dynamic> _$AccountDeletionRefusedToJson(
  AccountDeletionRefused instance,
) => <String, dynamic>{
  'reason': _$AccountDeletionRefusedReasonEnumMap[instance.reason]!,
  'triesLeft': instance.triesLeft,
};

const _$AccountDeletionRefusedReasonEnumMap = {
  AccountDeletionRefusedReason.wrongCode: 'wrongCode',
  AccountDeletionRefusedReason.expired: 'expired',
  AccountDeletionRefusedReason.ended: 'ended',
  AccountDeletionRefusedReason.deviceWithoutCode: 'deviceWithoutCode',
};

AccountCodeRequest _$AccountCodeRequestFromJson(Map<String, dynamic> json) =>
    AccountCodeRequest(
      purpose: $enumDecode(_$AccountCodeRequestPurposeEnumMap, json['purpose']),
      secret: json['secret'] as String?,
    );

Map<String, dynamic> _$AccountCodeRequestToJson(AccountCodeRequest instance) =>
    <String, dynamic>{
      'purpose': _$AccountCodeRequestPurposeEnumMap[instance.purpose]!,
      'secret': ?instance.secret,
    };

const _$AccountCodeRequestPurposeEnumMap = {
  AccountCodeRequestPurpose.changeEmail: 'changeEmail',
  AccountCodeRequestPurpose.deleteAccount: 'deleteAccount',
};

AccountCodeSent _$AccountCodeSentFromJson(Map<String, dynamic> json) =>
    AccountCodeSent(
      secret: json['secret'] as String,
      codeLength: (json['codeLength'] as num).toInt(),
      expiresInSeconds: (json['expiresInSeconds'] as num).toInt(),
    );

Map<String, dynamic> _$AccountCodeSentToJson(AccountCodeSent instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'codeLength': instance.codeLength,
      'expiresInSeconds': instance.expiresInSeconds,
    };

EmailChangeRequest _$EmailChangeRequestFromJson(Map<String, dynamic> json) =>
    EmailChangeRequest(
      email: json['email'] as String,
      secret: json['secret'] as String?,
    );

Map<String, dynamic> _$EmailChangeRequestToJson(EmailChangeRequest instance) =>
    <String, dynamic>{'email': instance.email, 'secret': ?instance.secret};

EmailAddressRefused _$EmailAddressRefusedFromJson(Map<String, dynamic> json) =>
    EmailAddressRefused(
      reason: $enumDecode(_$EmailAddressRefusedReasonEnumMap, json['reason']),
    );

Map<String, dynamic> _$EmailAddressRefusedToJson(
  EmailAddressRefused instance,
) => <String, dynamic>{
  'reason': _$EmailAddressRefusedReasonEnumMap[instance.reason]!,
};

const _$EmailAddressRefusedReasonEnumMap = {
  EmailAddressRefusedReason.ownAddress: 'ownAddress',
  EmailAddressRefusedReason.currentAddress: 'currentAddress',
};

EmailChangeCodes _$EmailChangeCodesFromJson(Map<String, dynamic> json) =>
    EmailChangeCodes(
      secret: json['secret'] as String,
      code: json['code'] as String,
      currentSecret: json['currentSecret'] as String?,
      currentCode: json['currentCode'] as String?,
    );

Map<String, dynamic> _$EmailChangeCodesToJson(EmailChangeCodes instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'code': instance.code,
      'currentSecret': ?instance.currentSecret,
      'currentCode': ?instance.currentCode,
    };

EmailChangeRefused _$EmailChangeRefusedFromJson(Map<String, dynamic> json) =>
    EmailChangeRefused(
      reason: $enumDecode(_$EmailChangeRefusedReasonEnumMap, json['reason']),
      isCurrentAddress: json['isCurrentAddress'] as bool,
      triesLeft: (json['triesLeft'] as num).toInt(),
    );

Map<String, dynamic> _$EmailChangeRefusedToJson(EmailChangeRefused instance) =>
    <String, dynamic>{
      'reason': _$EmailChangeRefusedReasonEnumMap[instance.reason]!,
      'isCurrentAddress': instance.isCurrentAddress,
      'triesLeft': instance.triesLeft,
    };

const _$EmailChangeRefusedReasonEnumMap = {
  EmailChangeRefusedReason.wrongCode: 'wrongCode',
  EmailChangeRefusedReason.expired: 'expired',
  EmailChangeRefusedReason.ended: 'ended',
  EmailChangeRefusedReason.deviceWithoutCode: 'deviceWithoutCode',
  EmailChangeRefusedReason.addressInUse: 'addressInUse',
};

UserDevice _$UserDeviceFromJson(Map<String, dynamic> json) => UserDevice(
  id: const ApiUuidJsonConverter().fromJson(json['id'] as String),
  system: $enumDecode(_$UserDeviceSystemEnumMap, json['system']),
  appVersion: json['appVersion'] as String?,
  signedInAt: DateTime.parse(json['signedInAt'] as String),
  lastUsedAt: json['lastUsedAt'] == null
      ? null
      : DateTime.parse(json['lastUsedAt'] as String),
  isCurrent: json['isCurrent'] as bool,
  withCode: json['withCode'] as bool,
);

Map<String, dynamic> _$UserDeviceToJson(UserDevice instance) =>
    <String, dynamic>{
      'id': const ApiUuidJsonConverter().toJson(instance.id),
      'system': _$UserDeviceSystemEnumMap[instance.system]!,
      'appVersion': ?instance.appVersion,
      'signedInAt': instance.signedInAt.toIso8601String(),
      'lastUsedAt': ?instance.lastUsedAt?.toIso8601String(),
      'isCurrent': instance.isCurrent,
      'withCode': instance.withCode,
    };

const _$UserDeviceSystemEnumMap = {
  UserDeviceSystem.android: 'android',
  UserDeviceSystem.ios: 'ios',
  UserDeviceSystem.macos: 'macos',
  UserDeviceSystem.windows: 'windows',
  UserDeviceSystem.linux: 'linux',
  UserDeviceSystem.web: 'web',
  UserDeviceSystem.unknown: 'unknown',
};

UserDeviceList _$UserDeviceListFromJson(Map<String, dynamic> json) =>
    UserDeviceList(
      devices: (json['devices'] as List<dynamic>)
          .map((e) => UserDevice.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$UserDeviceListToJson(UserDeviceList instance) =>
    <String, dynamic>{'devices': instance.devices};

DeviceSignOutRequest _$DeviceSignOutRequestFromJson(
  Map<String, dynamic> json,
) => DeviceSignOutRequest(
  deviceIds: (json['deviceIds'] as List<dynamic>?)
      ?.map((e) => const ApiUuidJsonConverter().fromJson(e as String))
      .toList(),
  isLost: json['isLost'] as bool?,
);

Map<String, dynamic> _$DeviceSignOutRequestToJson(
  DeviceSignOutRequest instance,
) => <String, dynamic>{
  'deviceIds': ?instance.deviceIds
      ?.map(const ApiUuidJsonConverter().toJson)
      .toList(),
  'isLost': ?instance.isLost,
};

DeviceEnded _$DeviceEndedFromJson(Map<String, dynamic> json) =>
    DeviceEnded(isLost: json['isLost'] as bool);

Map<String, dynamic> _$DeviceEndedToJson(DeviceEnded instance) =>
    <String, dynamic>{'isLost': instance.isLost};

RegisterRequest _$RegisterRequestFromJson(Map<String, dynamic> json) =>
    RegisterRequest(email: json['email'] as String);

Map<String, dynamic> _$RegisterRequestToJson(RegisterRequest instance) =>
    <String, dynamic>{'email': instance.email};

EmailLimitReached _$EmailLimitReachedFromJson(Map<String, dynamic> json) =>
    EmailLimitReached(nextAt: DateTime.parse(json['nextAt'] as String));

Map<String, dynamic> _$EmailLimitReachedToJson(EmailLimitReached instance) =>
    <String, dynamic>{'nextAt': instance.nextAt.toIso8601String()};

RegisterResponse _$RegisterResponseFromJson(Map<String, dynamic> json) =>
    RegisterResponse(
      userUuid: json['userUuid'] as String,
      authToken: json['authToken'] as String,
      status: $enumDecode(_$RegisterResponseStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$RegisterResponseToJson(RegisterResponse instance) =>
    <String, dynamic>{
      'userUuid': instance.userUuid,
      'authToken': instance.authToken,
      'status': _$RegisterResponseStatusEnumMap[instance.status]!,
    };

const _$RegisterResponseStatusEnumMap = {
  RegisterResponseStatus.created: 'created',
  RegisterResponseStatus.confirmed: 'confirmed',
};

Page _$PageFromJson(Map<String, dynamic> json) => Page(
  nextPageToken: json['nextPageToken'] as String?,
  sinceToken: json['sinceToken'] as String?,
);

Map<String, dynamic> _$PageToJson(Page instance) => <String, dynamic>{
  'nextPageToken': ?instance.nextPageToken,
  'sinceToken': ?instance.sinceToken,
};

EmailMessage _$EmailMessageFromJson(Map<String, dynamic> json) => EmailMessage(
  id: const ApiUuidJsonConverter().fromJson(json['id'] as String),
  subject: json['subject'] as String,
  sender: json['sender'] as String,
  mailboxEntryUuid: const ApiUuidJsonConverter().fromJson(
    json['mailboxEntryUuid'] as String,
  ),
  createdAt: DateTime.parse(json['createdAt'] as String),
  size: (json['size'] as num).toInt(),
  isRead: json['isRead'] as bool,
);

Map<String, dynamic> _$EmailMessageToJson(EmailMessage instance) =>
    <String, dynamic>{
      'id': const ApiUuidJsonConverter().toJson(instance.id),
      'subject': instance.subject,
      'sender': instance.sender,
      'mailboxEntryUuid': const ApiUuidJsonConverter().toJson(
        instance.mailboxEntryUuid,
      ),
      'createdAt': instance.createdAt.toIso8601String(),
      'size': instance.size,
      'isRead': instance.isRead,
    };

Mailbox _$MailboxFromJson(Map<String, dynamic> json) => Mailbox(
  id: const ApiUuidJsonConverter().fromJson(json['id'] as String),
  address: json['address'] as String,
  label: json['label'] as String,
  entryUuid: json['entryUuid'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  isDisabled: json['isDisabled'] as bool,
);

Map<String, dynamic> _$MailboxToJson(Mailbox instance) => <String, dynamic>{
  'id': const ApiUuidJsonConverter().toJson(instance.id),
  'address': instance.address,
  'label': instance.label,
  'entryUuid': instance.entryUuid,
  'createdAt': instance.createdAt.toIso8601String(),
  'isDisabled': instance.isDisabled,
};

FileInfo _$FileInfoFromJson(Map<String, dynamic> json) => FileInfo(
  fileToken: json['fileToken'] as String,
  versionToken: json['versionToken'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  readOnly: json['readOnly'] as bool,
  size: (json['size'] as num).toInt(),
);

Map<String, dynamic> _$FileInfoToJson(FileInfo instance) => <String, dynamic>{
  'fileToken': instance.fileToken,
  'versionToken': instance.versionToken,
  'name': instance.name,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'readOnly': instance.readOnly,
  'size': instance.size,
};

FileListResponse _$FileListResponseFromJson(Map<String, dynamic> json) =>
    FileListResponse(
      files: (json['files'] as List<dynamic>)
          .map((e) => FileInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FileListResponseToJson(FileListResponse instance) =>
    <String, dynamic>{'files': instance.files};

AttachmentId _$AttachmentIdFromJson(Map<String, dynamic> json) =>
    AttachmentId(attachmentToken: json['attachmentToken'] as String);

Map<String, dynamic> _$AttachmentIdToJson(AttachmentId instance) =>
    <String, dynamic>{'attachmentToken': instance.attachmentToken};

FileId _$FileIdFromJson(Map<String, dynamic> json) =>
    FileId(fileToken: json['fileToken'] as String);

Map<String, dynamic> _$FileIdToJson(FileId instance) => <String, dynamic>{
  'fileToken': instance.fileToken,
};

AttachmentTouch _$AttachmentTouchFromJson(Map<String, dynamic> json) =>
    AttachmentTouch(
      file: FileId.fromJson(json['file'] as Map<String, dynamic>),
      attachmentTokens: (json['attachmentTokens'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$AttachmentTouchToJson(AttachmentTouch instance) =>
    <String, dynamic>{
      'file': instance.file,
      'attachmentTokens': instance.attachmentTokens,
    };

AttachmentTokens _$AttachmentTokensFromJson(Map<String, dynamic> json) =>
    AttachmentTokens(
      attachmentTokens: (json['attachmentTokens'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$AttachmentTokensToJson(AttachmentTokens instance) =>
    <String, dynamic>{'attachmentTokens': instance.attachmentTokens};

AttachmentUsage _$AttachmentUsageFromJson(Map<String, dynamic> json) =>
    AttachmentUsage(
      file: FileId.fromJson(json['file'] as Map<String, dynamic>),
      versionToken: json['versionToken'] as String,
      inUse: (json['inUse'] as List<dynamic>).map((e) => e as String).toList(),
      earlierVersions: (json['earlierVersions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      remembered: (json['remembered'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$AttachmentUsageToJson(AttachmentUsage instance) =>
    <String, dynamic>{
      'file': instance.file,
      'versionToken': instance.versionToken,
      'inUse': instance.inUse,
      'earlierVersions': instance.earlierVersions,
      'remembered': instance.remembered,
    };

AttachmentName _$AttachmentNameFromJson(Map<String, dynamic> json) =>
    AttachmentName(
      attachmentToken: json['attachmentToken'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$AttachmentNameToJson(AttachmentName instance) =>
    <String, dynamic>{
      'attachmentToken': instance.attachmentToken,
      'name': instance.name,
    };

AttachmentFile _$AttachmentFileFromJson(Map<String, dynamic> json) =>
    AttachmentFile(
      fileToken: json['fileToken'] as String?,
      name: json['name'] as String?,
      usage: $enumDecode(_$AttachmentFileUsageEnumMap, json['usage']),
    );

Map<String, dynamic> _$AttachmentFileToJson(AttachmentFile instance) =>
    <String, dynamic>{
      'fileToken': ?instance.fileToken,
      'name': ?instance.name,
      'usage': _$AttachmentFileUsageEnumMap[instance.usage]!,
    };

const _$AttachmentFileUsageEnumMap = {
  AttachmentFileUsage.inUse: 'inUse',
  AttachmentFileUsage.earlierVersion: 'earlierVersion',
  AttachmentFileUsage.savedState: 'savedState',
  AttachmentFileUsage.unknown: 'unknown',
};

AttachmentInfo _$AttachmentInfoFromJson(Map<String, dynamic> json) =>
    AttachmentInfo(
      attachmentToken: json['attachmentToken'] as String,
      name: json['name'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      size: (json['size'] as num).toInt(),
      seenAt: json['seenAt'] == null
          ? null
          : DateTime.parse(json['seenAt'] as String),
      deletedUntil: json['deletedUntil'] == null
          ? null
          : DateTime.parse(json['deletedUntil'] as String),
      deletable: json['deletable'] as bool,
      files: (json['files'] as List<dynamic>)
          .map((e) => AttachmentFile.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AttachmentInfoToJson(AttachmentInfo instance) =>
    <String, dynamic>{
      'attachmentToken': instance.attachmentToken,
      'name': ?instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
      'size': instance.size,
      'seenAt': ?instance.seenAt?.toIso8601String(),
      'deletedUntil': ?instance.deletedUntil?.toIso8601String(),
      'deletable': instance.deletable,
      'files': instance.files,
    };

FileTokenInfo _$FileTokenInfoFromJson(Map<String, dynamic> json) =>
    FileTokenInfo(
      fileToken: json['fileToken'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      label: json['label'] as String,
      readOnly: json['readOnly'] as bool,
    );

Map<String, dynamic> _$FileTokenInfoToJson(FileTokenInfo instance) =>
    <String, dynamic>{
      'fileToken': instance.fileToken,
      'createdAt': instance.createdAt.toIso8601String(),
      'label': instance.label,
      'readOnly': instance.readOnly,
    };

UserAccountDeleteStopPostSchema _$UserAccountDeleteStopPostSchemaFromJson(
  Map<String, dynamic> json,
) => UserAccountDeleteStopPostSchema(token: json['token'] as String);

Map<String, dynamic> _$UserAccountDeleteStopPostSchemaToJson(
  UserAccountDeleteStopPostSchema instance,
) => <String, dynamic>{'token': instance.token};

UserEmailChangeStopPostSchema _$UserEmailChangeStopPostSchemaFromJson(
  Map<String, dynamic> json,
) => UserEmailChangeStopPostSchema(token: json['token'] as String);

Map<String, dynamic> _$UserEmailChangeStopPostSchemaToJson(
  UserEmailChangeStopPostSchema instance,
) => <String, dynamic>{'token': instance.token};

UserDeviceEndPostSchema _$UserDeviceEndPostSchemaFromJson(
  Map<String, dynamic> json,
) => UserDeviceEndPostSchema(token: json['token'] as String);

Map<String, dynamic> _$UserDeviceEndPostSchemaToJson(
  UserDeviceEndPostSchema instance,
) => <String, dynamic>{'token': instance.token};

EmailStatusGetResponseBody200 _$EmailStatusGetResponseBody200FromJson(
  Map<String, dynamic> json,
) => EmailStatusGetResponseBody200(
  status: $enumDecodeNullable(
    _$EmailStatusGetResponseBody200StatusEnumMap,
    json['status'],
  ),
);

Map<String, dynamic> _$EmailStatusGetResponseBody200ToJson(
  EmailStatusGetResponseBody200 instance,
) => <String, dynamic>{
  'status': ?_$EmailStatusGetResponseBody200StatusEnumMap[instance.status],
};

const _$EmailStatusGetResponseBody200StatusEnumMap = {
  EmailStatusGetResponseBody200Status.created: 'created',
  EmailStatusGetResponseBody200Status.confirmed: 'confirmed',
};

EmailConfirmPostSchema _$EmailConfirmPostSchemaFromJson(
  Map<String, dynamic> json,
) => EmailConfirmPostSchema(token: json['token'] as String);

Map<String, dynamic> _$EmailConfirmPostSchemaToJson(
  EmailConfirmPostSchema instance,
) => <String, dynamic>{'token': instance.token};

UserDeletePostSchema _$UserDeletePostSchemaFromJson(
  Map<String, dynamic> json,
) => UserDeletePostSchema(email: json['email'] as String);

Map<String, dynamic> _$UserDeletePostSchemaToJson(
  UserDeletePostSchema instance,
) => <String, dynamic>{'email': instance.email};

UserDeleteConfirmPostSchema _$UserDeleteConfirmPostSchemaFromJson(
  Map<String, dynamic> json,
) => UserDeleteConfirmPostSchema(token: json['token'] as String);

Map<String, dynamic> _$UserDeleteConfirmPostSchemaToJson(
  UserDeleteConfirmPostSchema instance,
) => <String, dynamic>{'token': instance.token};

StatusGetResponseBody200Mail _$StatusGetResponseBody200MailFromJson(
  Map<String, dynamic> json,
) => StatusGetResponseBody200Mail(
  messagesUnread: (json['messagesUnread'] as num).toInt(),
);

Map<String, dynamic> _$StatusGetResponseBody200MailToJson(
  StatusGetResponseBody200Mail instance,
) => <String, dynamic>{'messagesUnread': instance.messagesUnread};

StatusGetResponseBody200 _$StatusGetResponseBody200FromJson(
  Map<String, dynamic> json,
) => StatusGetResponseBody200(
  mail: StatusGetResponseBody200Mail.fromJson(
    json['mail'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$StatusGetResponseBody200ToJson(
  StatusGetResponseBody200 instance,
) => <String, dynamic>{'mail': instance.mail};

MailboxGetResponseBody200 _$MailboxGetResponseBody200FromJson(
  Map<String, dynamic> json,
) => MailboxGetResponseBody200(
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => Mailbox.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$MailboxGetResponseBody200ToJson(
  MailboxGetResponseBody200 instance,
) => <String, dynamic>{'data': ?instance.data};

MailboxCreatePostResponseBody200 _$MailboxCreatePostResponseBody200FromJson(
  Map<String, dynamic> json,
) => MailboxCreatePostResponseBody200(address: json['address'] as String?);

Map<String, dynamic> _$MailboxCreatePostResponseBody200ToJson(
  MailboxCreatePostResponseBody200 instance,
) => <String, dynamic>{'address': ?instance.address};

MailboxCreatePostSchema _$MailboxCreatePostSchemaFromJson(
  Map<String, dynamic> json,
) => MailboxCreatePostSchema(
  label: json['label'] as String,
  entryUuid: json['entryUuid'] as String,
);

Map<String, dynamic> _$MailboxCreatePostSchemaToJson(
  MailboxCreatePostSchema instance,
) => <String, dynamic>{
  'label': instance.label,
  'entryUuid': instance.entryUuid,
};

MailboxListGetResponseBody200 _$MailboxListGetResponseBody200FromJson(
  Map<String, dynamic> json,
) => MailboxListGetResponseBody200(
  page: Page.fromJson(json['page'] as Map<String, dynamic>),
  data: (json['data'] as List<dynamic>)
      .map((e) => EmailMessage.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$MailboxListGetResponseBody200ToJson(
  MailboxListGetResponseBody200 instance,
) => <String, dynamic>{'page': instance.page, 'data': instance.data};

MailMassupdatePostSchema _$MailMassupdatePostSchemaFromJson(
  Map<String, dynamic> json,
) => MailMassupdatePostSchema(
  filter: $enumDecode(_$MailMassupdatePostSchemaFilterEnumMap, json['filter']),
  messageIds: (json['messageIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  isRead: json['isRead'] as bool?,
);

Map<String, dynamic> _$MailMassupdatePostSchemaToJson(
  MailMassupdatePostSchema instance,
) => <String, dynamic>{
  'filter': _$MailMassupdatePostSchemaFilterEnumMap[instance.filter]!,
  'messageIds': ?instance.messageIds,
  'isRead': ?instance.isRead,
};

const _$MailMassupdatePostSchemaFilterEnumMap = {
  MailMassupdatePostSchemaFilter.messageIds: 'messageIds',
  MailMassupdatePostSchemaFilter.all: 'all',
};

MailboxUpdateSchema _$MailboxUpdateSchemaFromJson(Map<String, dynamic> json) =>
    MailboxUpdateSchema(
      label: json['label'] as String?,
      entryUuid: json['entryUuid'] as String?,
      isDeleted: json['isDeleted'] as bool?,
      isDisabled: json['isDisabled'] as bool?,
      isHidden: json['isHidden'] as bool?,
    );

Map<String, dynamic> _$MailboxUpdateSchemaToJson(
  MailboxUpdateSchema instance,
) => <String, dynamic>{
  'label': ?instance.label,
  'entryUuid': ?instance.entryUuid,
  'isDeleted': ?instance.isDeleted,
  'isDisabled': ?instance.isDisabled,
  'isHidden': ?instance.isHidden,
};

MailboxMessageForwardSchema _$MailboxMessageForwardSchemaFromJson(
  Map<String, dynamic> json,
) => MailboxMessageForwardSchema(email: json['email'] as String?);

Map<String, dynamic> _$MailboxMessageForwardSchemaToJson(
  MailboxMessageForwardSchema instance,
) => <String, dynamic>{'email': ?instance.email};

FilecloudFileTokenCreatePostSchema _$FilecloudFileTokenCreatePostSchemaFromJson(
  Map<String, dynamic> json,
) => FilecloudFileTokenCreatePostSchema(
  fileToken: json['fileToken'] as String,
  label: json['label'] as String,
  userEmail: json['userEmail'] as String?,
  readOnly: json['readOnly'] as bool? ?? false,
);

Map<String, dynamic> _$FilecloudFileTokenCreatePostSchemaToJson(
  FilecloudFileTokenCreatePostSchema instance,
) => <String, dynamic>{
  'fileToken': instance.fileToken,
  'label': instance.label,
  'userEmail': ?instance.userEmail,
  'readOnly': instance.readOnly,
};

FilecloudFileTokenListPostResponseBody200
_$FilecloudFileTokenListPostResponseBody200FromJson(
  Map<String, dynamic> json,
) => FilecloudFileTokenListPostResponseBody200(
  tokens: (json['tokens'] as List<dynamic>)
      .map((e) => FileTokenInfo.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FilecloudFileTokenListPostResponseBody200ToJson(
  FilecloudFileTokenListPostResponseBody200 instance,
) => <String, dynamic>{'tokens': instance.tokens};

FilecloudFilePutResponseBody200 _$FilecloudFilePutResponseBody200FromJson(
  Map<String, dynamic> json,
) => FilecloudFilePutResponseBody200(
  versionToken: json['versionToken'] as String,
);

Map<String, dynamic> _$FilecloudFilePutResponseBody200ToJson(
  FilecloudFilePutResponseBody200 instance,
) => <String, dynamic>{'versionToken': instance.versionToken};

FilecloudFilePostResponseBody200 _$FilecloudFilePostResponseBody200FromJson(
  Map<String, dynamic> json,
) => FilecloudFilePostResponseBody200(
  fileToken: json['fileToken'] as String,
  versionToken: json['versionToken'] as String,
);

Map<String, dynamic> _$FilecloudFilePostResponseBody200ToJson(
  FilecloudFilePostResponseBody200 instance,
) => <String, dynamic>{
  'fileToken': instance.fileToken,
  'versionToken': instance.versionToken,
};

FilecloudAttachmentPostResponseBody200
_$FilecloudAttachmentPostResponseBody200FromJson(Map<String, dynamic> json) =>
    FilecloudAttachmentPostResponseBody200(
      attachmentToken: json['attachmentToken'] as String,
    );

Map<String, dynamic> _$FilecloudAttachmentPostResponseBody200ToJson(
  FilecloudAttachmentPostResponseBody200 instance,
) => <String, dynamic>{'attachmentToken': instance.attachmentToken};

FilecloudAttachmentUsagePostResponseBody200
_$FilecloudAttachmentUsagePostResponseBody200FromJson(
  Map<String, dynamic> json,
) => FilecloudAttachmentUsagePostResponseBody200(
  storedNames: (json['storedNames'] as List<dynamic>)
      .map((e) => AttachmentName.fromJson(e as Map<String, dynamic>))
      .toList(),
  missingTokens: (json['missingTokens'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$FilecloudAttachmentUsagePostResponseBody200ToJson(
  FilecloudAttachmentUsagePostResponseBody200 instance,
) => <String, dynamic>{
  'storedNames': instance.storedNames,
  'missingTokens': instance.missingTokens,
};

FilecloudAttachmentListPostResponseBody200
_$FilecloudAttachmentListPostResponseBody200FromJson(
  Map<String, dynamic> json,
) => FilecloudAttachmentListPostResponseBody200(
  attachments: (json['attachments'] as List<dynamic>)
      .map((e) => AttachmentInfo.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FilecloudAttachmentListPostResponseBody200ToJson(
  FilecloudAttachmentListPostResponseBody200 instance,
) => <String, dynamic>{'attachments': instance.attachments};

FilecloudAttachmentListPostSchema _$FilecloudAttachmentListPostSchemaFromJson(
  Map<String, dynamic> json,
) => FilecloudAttachmentListPostSchema(
  fileTokens: (json['fileTokens'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$FilecloudAttachmentListPostSchemaToJson(
  FilecloudAttachmentListPostSchema instance,
) => <String, dynamic>{'fileTokens': instance.fileTokens};
