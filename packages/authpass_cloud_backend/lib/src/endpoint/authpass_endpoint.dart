import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/dao/account_deletion_repository.dart';
import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/email_change_repository.dart';
import 'package:authpass_cloud_backend/src/dao/email_repository.dart';
import 'package:authpass_cloud_backend/src/dao/filecloud_repository.dart';
import 'package:authpass_cloud_backend/src/dao/system_dao.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sign_in_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/dao/user_repository.dart';
import 'package:authpass_cloud_backend/src/dao/website_repository.dart';
import 'package:authpass_cloud_backend/src/endpoint/email_confirmation.dart';
import 'package:authpass_cloud_backend/src/endpoint/sign_in_link.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/service/service_provider.dart';
import 'package:authpass_cloud_backend/src/util/device_name.dart';
import 'package:authpass_cloud_backend/src/util/email_address.dart';
import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:authpass_cloud_backend/src/util/sender_address.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:openapi_base/openapi_base.dart';
import 'package:smtpd/smtpd.dart';

final _logger = Logger('authpass.endpoint');

abstract class RepositoryProvider {
  AccountDeletionRepository get accountDeletion;
  EmailChangeRepository get emailChange;
  UserRepository get user;
  EmailRepository get email;
  WebsiteRepository get website;
  FileCloudRepository get fileCloud;
}

class AuthPassCloudImpl(
  final ServiceProvider serviceProvider,
  final OpenApiRequest request,
  final DatabaseTransaction db,

  @visibleForTesting final RepositoryProvider repository,
) extends AuthPassCloud {
  Env get _env => serviceProvider.env;

  @override
  Future<CheckGetResponse> checkGet() async {
    // just make sure we still have a DB connection.
    await db.tables.migration.queryLastVersion(db);
    return CheckGetResponse.response200();
  }

  @override
  Future<UserGetResponse> userGet() async {
    final authToken = await _requireAuthToken();
    return UserGetResponse.response200(
      await repository.user.findUserInfo(authToken: authToken),
    );
  }

  @override
  Future<UserRegisterPostResponse> userRegisterPost(
    RegisterRequest body,
  ) async {
    final email = body.email.trim();
    if (!isEmailAddress(email)) {
      return UserRegisterPostResponse.response400();
    }
    final userAgent = request
        .headerParameter(HttpHeaders.userAgentHeader)
        .single;
    final senderHash = _senderHash();
    final nextAt = await serviceProvider.inOwnTransaction(
      (db) => _countEmail(db, _env, email, senderHash),
    );
    if (nextAt != null) {
      return UserRegisterPostResponse.response429(
        EmailLimitReached(nextAt: nextAt),
      );
    }
    final emailConfirm = await repository.user.createUserOrConfirmEmail(
      email,
      userAgent,
    );
    final authToken = ArgumentError.checkNotNull(emailConfirm.authToken);
    final urlResolve = AuthPassCloudUrlResolve();
    final url = urlResolve
        .emailConfirmGet(token: emailConfirm.token)
        .resolveUri(serviceProvider.env.baseUri);
    await serviceProvider.emailService.sendEmailConfirmationToken(
      emailConfirm.email.emailAddress,
      url.toString(),
      device: deviceName(userAgent),
      isNew: emailConfirm.email.confirmedAt == null,
    );
    _logger.fine('Registration confirmation requested.');
    return UserRegisterPostResponse.response200(
      RegisterResponse(
        userUuid: emailConfirm.email.user.id,
        authToken: ArgumentError.checkNotNull(authToken.token),
        status: RegisterResponseStatus.created,
      ),
    );
  }

  @override
  Future<UserSigninPostResponse> userSigninPost(SignInRequest body) async {
    // The code has to go to exactly the address whose account it opens.
    final email = body.email.trim().toLowerCase();
    if (!isEmailAddress(email)) {
      return UserSigninPostResponse.response400();
    }
    final senderHash = _senderHash();
    final nextAt = await serviceProvider.inOwnTransaction(
      (db) => _countEmail(db, _env, email, senderHash),
    );
    if (nextAt != null) {
      return UserSigninPostResponse.response429(
        EmailLimitReached(nextAt: nextAt),
      );
    }
    final signIn = await repository.user.startSignIn(
      email,
      secret: body.secret,
    );
    final hasAccount = await repository.user.hasAccount(email);
    Future<void> send() => serviceProvider.emailService.sendSignInCode(
      email,
      SignInLink.resolve(
        _env.signInUri,
        id: signIn.linkId,
        code: signIn.code,
      ).toString(),
      code: signIn.code,
      device: deviceName(_userAgent, _language),
      isNew: !hasAccount,
      language: _language,
    );
    if (!_isOwnAddress(email)) {
      await send();
    } else if (hasAccount) {
      // Not even the time it takes may tell whether there is one.
      serviceProvider.background.run('Email for signing in', send);
    }
    _logger.fine('Code for signing in requested.');
    return UserSigninPostResponse.response200(
      SignInStarted(
        secret: signIn.secret,
        linkId: signIn.linkId,
        codeLength: signIn.code.length,
        expiresInSeconds: SignInTable.lifetime.inSeconds,
      ),
    );
  }

  /// Mail to these arrives in AuthPass itself. Whoever isn't signed in yet can't
  /// read it, so nobody can create an account for one with a code.
  bool _isOwnAddress(String email) => email.toLowerCase().endsWith(
    '@${_env.config.mailbox.defaultHost.toLowerCase()}',
  );

  Language get _language => Language.of(
    request.headerParameter(HttpHeaders.acceptLanguageHeader).join(','),
  );

  String get _userAgent =>
      request.headerParameter(HttpHeaders.userAgentHeader).firstOrNull ??
      'unknown';

  /// Emails show a code in groups.
  static String _withoutSpaces(String code) =>
      code.replaceAll(RegExp(r'\s'), '');

  @override
  Future<UserSigninCodePostResponse> userSigninCodePost(SignInCode body) async {
    final code = _withoutSpaces(body.code);
    // Refusing it must not undo the count.
    final (:state, :triesLeft) = await serviceProvider.inOwnTransaction(
      (db) => db.tables.signIn.check(db, secret: body.secret, code: code),
    );
    final signedIn = state != SignInState.right
        ? null
        : await repository.user.signInWithCode(
            secret: body.secret,
            code: code,
            userAgent: _userAgent,
            asksAboutDeleted: body.asksAboutDeleted ?? false,
            mayCreateAccount: (email) => !_isOwnAddress(email),
          );
    if (signedIn == null) {
      final reason = switch (state) {
        SignInState.wrongCode => SignInRefusedReason.wrongCode,
        SignInState.expired => SignInRefusedReason.expired,
        // It was right, but another request was faster, or the account is gone.
        SignInState.right || SignInState.ended => SignInRefusedReason.ended,
      };
      _logger.warning('Code refused (${reason.name}).');
      return UserSigninCodePostResponse.response403(
        SignInRefused(
          reason: reason,
          triesLeft: reason == SignInRefusedReason.wrongCode ? triesLeft : 0,
        ),
      );
    }
    if (signedIn.endToken case final endToken?) {
      _reportNewDevice(endToken, userAgent: _userAgent, language: _language);
    }
    return UserSigninCodePostResponse.response200(
      SignInDone(
        authToken: ArgumentError.checkNotNull(signedIn.authToken.token),
        isNewAccount: signedIn.endToken == null && signedIn.deleted == null,
        deletedAccount: signedIn.deleted,
      ),
    );
  }

  @override
  Future<EmailConfirmGetResponse> emailConfirmGet({
    required String token,
  }) async {
    final state = await repository.user.findEmailTokenState(
      token,
      EmailTokenPurpose.signIn,
    );
    if (state != EmailTokenState.valid) {
      return EmailConfirmGetResponse.response400(
        emailTokenError(_env, state, EmailTokenPurpose.signIn),
      );
    }
    final userAgent = await repository.user.findUserAgentOfEmailToken(token);
    final device = deviceName(userAgent ?? '');
    final deleted = await repository.user.findDeletedAccountOfEmailToken(token);
    return EmailConfirmGetResponse.response200(
      deleted == null
          ? emailConfirmationPage(token, device: device)
          : takeBackPage(token, device: device, account: deleted),
    );
  }

  @override
  Future<EmailConfirmPostResponse> emailConfirmPost(
    EmailConfirmPostSchema body,
  ) async {
    final userAgent = await repository.user.findUserAgentOfEmailToken(
      body.token,
    );
    final (state, endToken) = await repository.user.confirmEmailAddress(
      body.token,
    );
    if (state != EmailTokenState.valid) {
      return EmailConfirmPostResponse.response400(
        emailTokenError(_env, state, EmailTokenPurpose.signIn),
      );
    }
    if (endToken != null) {
      // Like the email with the link, whatever the browser prefers.
      _reportNewDevice(
        endToken,
        userAgent: userAgent ?? '',
        language: Language.en,
      );
    }
    return EmailConfirmPostResponse.response200(emailConfirmationSuccess());
  }

  /// Always goes out, whatever the limits say.
  void _reportNewDevice(
    EmailConfirmEntity endToken, {
    required String userAgent,
    required Language language,
  }) {
    final url = AuthPassCloudUrlResolve()
        .userDeviceEndGet(token: endToken.token)
        .resolveUri(_env.baseUri);
    serviceProvider.background.run(
      'Email about a new device',
      () => serviceProvider.emailService.sendNewDevice(
        endToken.email.emailAddress,
        url.toString(),
        device: deviceName(userAgent, language),
        language: language,
      ),
    );
  }

  @override
  Future<UserCodePostResponse> userCodePost(AccountCodeRequest body) async {
    final token = await _requireAuthToken();
    final email = await repository.user.findAddress(token.user);
    final nextAt = await serviceProvider.inOwnTransaction(
      (db) => _countEmail(db, _env, email, _senderHash()),
    );
    if (nextAt != null) {
      return UserCodePostResponse.response429(
        EmailLimitReached(nextAt: nextAt),
      );
    }
    final request = await repository.emailChange.startCurrentAddress(
      token.user,
      email,
      purpose: switch (body.purpose) {
        AccountCodeRequestPurpose.changeEmail => CodePurpose.changeAddress,
        AccountCodeRequestPurpose.deleteAccount => CodePurpose.deleteAccount,
      },
      secret: body.secret,
    );
    final emailService = serviceProvider.emailService;
    final send = switch (body.purpose) {
      AccountCodeRequestPurpose.changeEmail =>
        emailService.sendChangeAddressCode,
      AccountCodeRequestPurpose.deleteAccount =>
        emailService.sendDeleteAccountCode,
    };
    await send(
      email,
      code: request.code,
      device: deviceName(token.userAgent, _language),
      language: _language,
    );
    return UserCodePostResponse.response200(_codeSent(request));
  }

  static AccountCodeSent _codeSent(SignInRequestEntity request) =>
      AccountCodeSent(
        secret: request.secret,
        codeLength: request.code.length,
        expiresInSeconds: SignInTable.lifetime.inSeconds,
      );

  @override
  Future<UserEmailChangePostResponse> userEmailChangePost(
    EmailChangeRequest body,
  ) async {
    final token = await _requireAuthToken();
    final email = body.email.trim().toLowerCase();
    if (!isEmailAddress(email)) {
      return UserEmailChangePostResponse.response400();
    }
    final refused = _isOwnAddress(email)
        ? EmailAddressRefusedReason.ownAddress
        : email == await repository.user.findAddress(token.user)
        ? EmailAddressRefusedReason.currentAddress
        : null;
    if (refused != null) {
      return UserEmailChangePostResponse.response403(
        EmailAddressRefused(reason: refused),
      );
    }
    final nextAt = await serviceProvider.inOwnTransaction(
      (db) => _countEmail(db, _env, email, _senderHash()),
    );
    if (nextAt != null) {
      return UserEmailChangePostResponse.response429(
        EmailLimitReached(nextAt: nextAt),
      );
    }
    final started = await repository.emailChange.startNewAddress(
      token.user,
      email,
      secret: body.secret,
    );
    final request = started.request;
    if (request == null) {
      return UserEmailChangePostResponse.response429(
        EmailLimitReached(nextAt: _nextFullHour(started.nextAt!)),
      );
    }
    // Whether it has an account already is told only after its code.
    await serviceProvider.emailService.sendNewAddressCode(
      email,
      code: request.code,
      device: deviceName(token.userAgent, _language),
      language: _language,
    );
    return UserEmailChangePostResponse.response200(_codeSent(request));
  }

  @override
  Future<UserEmailChangeConfirmPostResponse> userEmailChangeConfirmPost(
    EmailChangeCodes body,
  ) async {
    final token = await _requireAuthToken();
    UserEmailChangeConfirmPostResponse refuse(
      EmailChangeRefusedReason reason, {
      bool isCurrentAddress = false,
      int triesLeft = 0,
    }) {
      _logger.warning('New address refused (${reason.name}).');
      return UserEmailChangeConfirmPostResponse.response403(
        EmailChangeRefused(
          reason: reason,
          isCurrentAddress: isCurrentAddress,
          triesLeft: triesLeft,
        ),
      );
    }

    final newCode = (secret: body.secret, code: _withoutSpaces(body.code));
    final currentCode = switch ((body.currentSecret, body.currentCode)) {
      (final secret?, final code?) => (
        secret: secret,
        code: _withoutSpaces(code),
      ),
      _ => null,
    };
    if (currentCode == null && !token.withCode) {
      return refuse(EmailChangeRefusedReason.deviceWithoutCode);
    }
    for (final (code, purpose) in [
      (newCode, CodePurpose.newAddress),
      if (currentCode != null) ...[(currentCode, CodePurpose.changeAddress)],
    ]) {
      // Refusing it must not undo the count.
      final (:state, :triesLeft) = await serviceProvider.inOwnTransaction(
        (db) => db.tables.signIn.check(
          db,
          secret: code.secret,
          code: code.code,
          purpose: purpose,
          user: token.user,
        ),
      );
      if (state != SignInState.right) {
        return refuse(
          switch (state) {
            SignInState.wrongCode => EmailChangeRefusedReason.wrongCode,
            SignInState.expired => EmailChangeRefusedReason.expired,
            SignInState.ended ||
            SignInState.right => EmailChangeRefusedReason.ended,
          },
          isCurrentAddress: purpose == CodePurpose.changeAddress,
          triesLeft: triesLeft,
        );
      }
    }
    switch (await repository.emailChange.confirm(
      token,
      newCode: newCode,
      currentCode: currentCode,
    )) {
      case EmailChangeOutdated(:final isCurrentAddress):
        return refuse(
          EmailChangeRefusedReason.ended,
          isCurrentAddress: isCurrentAddress,
        );
      case EmailAddressInUse():
        return refuse(EmailChangeRefusedReason.addressInUse);
      case EmailChangeWaits(:final change, :final stopToken):
        // If this fails, nothing waits. The same codes still work then.
        await serviceProvider.emailService.sendEmailChangeWaits(
          stopToken.email.emailAddress,
          AuthPassCloudUrlResolve()
              .userEmailChangeStopGet(token: stopToken.token)
              .resolveUri(_env.baseUri)
              .toString(),
          newAddress: shortenAddress(change.address),
          changesAt: change.changesAt,
          device: deviceName(change.userAgent, _language),
          language: _language,
        );
      case EmailChanged():
        break;
    }
    return UserEmailChangeConfirmPostResponse.response200(
      await repository.user.findUserInfo(authToken: token),
    );
  }

  @override
  Future<UserEmailChangeCancelPostResponse> userEmailChangeCancelPost() async {
    final token = await _requireAuthToken();
    await repository.emailChange.stop(token.user);
    return UserEmailChangeCancelPostResponse.response200();
  }

  @override
  Future<UserEmailChangeStopGetResponse> userEmailChangeStopGet({
    required String token,
  }) async {
    final state = await repository.user.findEmailTokenState(
      token,
      EmailTokenPurpose.stopEmailChange,
    );
    if (state != EmailTokenState.valid) {
      return UserEmailChangeStopGetResponse.response400(
        stopEmailChangeError(state, _language),
      );
    }
    return UserEmailChangeStopGetResponse.response200(
      stopEmailChangePage(token, language: _language),
    );
  }

  @override
  Future<UserEmailChangeStopPostResponse> userEmailChangeStopPost(
    UserEmailChangeStopPostSchema body,
  ) async {
    final state = await repository.user.stopEmailChangeForEmailToken(
      body.token,
    );
    if (state != EmailTokenState.valid) {
      return UserEmailChangeStopPostResponse.response400(
        stopEmailChangeError(state, _language),
      );
    }
    return UserEmailChangeStopPostResponse.response200(
      stopEmailChangeSuccessPage(_language),
    );
  }

  @override
  Future<UserAccountDeletePostResponse> userAccountDeletePost(
    AccountDeletionRequest body,
  ) async {
    final token = await _requireAuthToken();
    UserAccountDeletePostResponse refuse(
      AccountDeletionRefusedReason reason, {
      int triesLeft = 0,
    }) {
      _logger.warning('Deletion refused (${reason.name}).');
      return UserAccountDeletePostResponse.response403(
        AccountDeletionRefused(reason: reason, triesLeft: triesLeft),
      );
    }

    final code = switch ((body.secret, body.code)) {
      (null, null) => null,
      (final secret, final code) => (
        secret: secret ?? '',
        code: _withoutSpaces(code ?? ''),
      ),
    };
    if (code == null && !token.withCode) {
      return refuse(AccountDeletionRefusedReason.deviceWithoutCode);
    }
    if (code != null) {
      // Refusing it must not undo the count.
      final (:state, :triesLeft) = await serviceProvider.inOwnTransaction(
        (db) => db.tables.signIn.check(
          db,
          secret: code.secret,
          code: code.code,
          purpose: CodePurpose.deleteAccount,
          user: token.user,
        ),
      );
      if (state != SignInState.right) {
        return refuse(switch (state) {
          SignInState.wrongCode => AccountDeletionRefusedReason.wrongCode,
          SignInState.expired => AccountDeletionRefusedReason.expired,
          SignInState.ended ||
          SignInState.right => AccountDeletionRefusedReason.ended,
        }, triesLeft: triesLeft);
      }
    }
    if (code == null &&
        !await repository.accountDeletion.isPlanned(token.user)) {
      final email = await repository.user.findAddress(token.user);
      final nextAt = await serviceProvider.inOwnTransaction(
        (db) => _countEmail(db, _env, email, _senderHash()),
      );
      if (nextAt != null) {
        return UserAccountDeletePostResponse.response429(
          EmailLimitReached(nextAt: nextAt),
        );
      }
    }
    final started = await repository.accountDeletion.start(
      token,
      code: code,
      language: _language,
    );
    if (started == null) {
      return refuse(AccountDeletionRefusedReason.ended);
    }
    final deletion = started.deletion;
    if (started.stopToken case final stopToken?) {
      // If this fails, nothing waits.
      await serviceProvider.emailService.sendDeletionWaits(
        stopToken.email.emailAddress,
        AuthPassCloudUrlResolve()
            .userAccountDeleteStopGet(token: stopToken.token)
            .resolveUri(_env.baseUri)
            .toString(),
        closesAt: deletion.closesAt,
        device: deviceName(token.userAgent, _language),
        language: _language,
      );
    }
    return UserAccountDeletePostResponse.response200(
      AccountDeletionStarted(
        isClosed: deletion.isClosed,
        closesAt: deletion.closesAt,
        erasedAt: deletion.erasesAt,
      ),
    );
  }

  @override
  Future<UserAccountDeleteCancelPostResponse>
  userAccountDeleteCancelPost() async {
    final token = await _requireAuthToken();
    if (!await repository.accountDeletion.stop(token.user)) {
      // It closed meanwhile, and with it this sign-in.
      throw UnauthorizedException('The account is closed.');
    }
    return UserAccountDeleteCancelPostResponse.response200();
  }

  @override
  Future<UserAccountDeleteStopGetResponse> userAccountDeleteStopGet({
    required String token,
  }) async {
    final state = await repository.user.findEmailTokenState(
      token,
      EmailTokenPurpose.stopDeletion,
    );
    if (state != EmailTokenState.valid) {
      return UserAccountDeleteStopGetResponse.response400(
        stopDeletionError(state, _language),
      );
    }
    return UserAccountDeleteStopGetResponse.response200(
      stopDeletionPage(token, language: _language),
    );
  }

  @override
  Future<UserAccountDeleteStopPostResponse> userAccountDeleteStopPost(
    UserAccountDeleteStopPostSchema body,
  ) async {
    final state = await repository.user.stopDeletionForEmailToken(body.token);
    if (state != EmailTokenState.valid) {
      return UserAccountDeleteStopPostResponse.response400(
        stopDeletionError(state, _language),
      );
    }
    return UserAccountDeleteStopPostResponse.response200(
      stopDeletionSuccessPage(_language),
    );
  }

  /// The key of a device which signed in to a closed account.
  Future<AuthTokenEntity?> _authTokenForClosedAccount() async {
    final bearerToken = _authTokenString();
    return bearerToken == null
        ? null
        : await repository.user.findAuthTokenForClosedAccount(bearerToken);
  }

  @override
  Future<UserAccountRestorePostResponse> userAccountRestorePost() async {
    final token = await _authTokenForClosedAccount();
    final endToken = token == null
        ? null
        : await repository.accountDeletion.restore(token);
    if (endToken == null) {
      return UserAccountRestorePostResponse.response401();
    }
    _reportNewDevice(endToken, userAgent: _userAgent, language: _language);
    return UserAccountRestorePostResponse.response200();
  }

  @override
  Future<UserAccountErasePostResponse> userAccountErasePost() async {
    final token = await _authTokenForClosedAccount();
    if (token == null || !await repository.accountDeletion.erase(token)) {
      return UserAccountErasePostResponse.response401();
    }
    return UserAccountErasePostResponse.response200();
  }

  @override
  Future<UserDeviceGetResponse> userDeviceGet() async {
    final token = await _requireAuthToken();
    return UserDeviceGetResponse.response200(
      UserDeviceList(devices: await repository.user.findDevices(token)),
    );
  }

  @override
  Future<UserDeviceSignoutPostResponse> userDeviceSignoutPost(
    DeviceSignOutRequest body,
  ) async {
    final token = await _requireAuthToken();
    final isLost = body.isLost ?? false;
    if (isLost && !token.withCode) {
      return UserDeviceSignoutPostResponse.response403();
    }
    final isSignedIn = await repository.user.endDevices(token, {
      if (body.deviceIds case final deviceIds?) ...[
        for (final id in deviceIds) ...[id.encodeToString().toLowerCase()],
      ] else ...[
        token.id,
      ],
    }, isLost: isLost);
    if (!isSignedIn) {
      throw UnauthorizedException('No valid auth token.');
    }
    return UserDeviceSignoutPostResponse.response200();
  }

  @override
  Future<UserDeviceEndedGetResponse> userDeviceEndedGet() async {
    final bearerToken = _authTokenString();
    final ended = bearerToken == null
        ? null
        : await repository.user.findEndedAuthToken(bearerToken);
    if (ended == null) {
      return UserDeviceEndedGetResponse.response401();
    }
    return UserDeviceEndedGetResponse.response200(
      DeviceEnded(isLost: ended.isLost),
    );
  }

  @override
  Future<UserDeviceEndGetResponse> userDeviceEndGet({
    required String token,
  }) async {
    final state = await repository.user.findEmailTokenState(
      token,
      EmailTokenPurpose.endDevice,
    );
    if (state != EmailTokenState.valid) {
      return UserDeviceEndGetResponse.response400(
        endDeviceError(state, _language),
      );
    }
    final userAgent = await repository.user.findUserAgentOfEmailToken(token);
    return UserDeviceEndGetResponse.response200(
      endDevicePage(
        token,
        device: deviceName(userAgent ?? '', _language),
        language: _language,
      ),
    );
  }

  @override
  Future<UserDeviceEndPostResponse> userDeviceEndPost(
    UserDeviceEndPostSchema body,
  ) async {
    final state = await repository.user.endDeviceForEmailToken(body.token);
    if (state != EmailTokenState.valid) {
      return UserDeviceEndPostResponse.response400(
        endDeviceError(state, _language),
      );
    }
    return UserDeviceEndPostResponse.response200(
      endDeviceSuccessPage(_language),
    );
  }

  @override
  Future<EmailStatusGetResponse> emailStatusGet() async {
    final token = await _requireAuthToken(acceptUnconfirmed: true);

    final status = token.status == AuthTokenStatus.created
        ? EmailStatusGetResponseBody200Status.created
        : EmailStatusGetResponseBody200Status.confirmed;
    return EmailStatusGetResponse.response200(
      EmailStatusGetResponseBody200(status: status),
    );
  }

  String? _authTokenString() {
    final data = SecuritySchemes.authToken.fromRequest(request);
    return switch (data?.bearerToken) {
      null || '' => null,
      final bearerToken => bearerToken,
    };
  }

  Future<AuthTokenEntity?> _optionalAuthToken({
    bool acceptUnconfirmed = false,
  }) async {
    final bearerToken = _authTokenString();
    if (bearerToken == null) {
      return null;
    }
    final validToken = await repository.user.findValidAuthToken(
      bearerToken,
      acceptUnconfirmed: acceptUnconfirmed,
    );
    if (validToken != null) {
      _noteUse(validToken);
    }
    return validToken;
  }

  /// For the list of devices. The request doesn't wait for it.
  void _noteUse(AuthTokenEntity token) {
    if (token.status != AuthTokenStatus.active || !token.isUseDue) {
      return;
    }
    final userAgent = request
        .headerParameter(HttpHeaders.userAgentHeader)
        .firstOrNull;
    // An update changes the version, but a phone never becomes a computer.
    final system = deviceSystem(token.userAgent);
    final isSameSystem =
        userAgent != null &&
        (system == UserDeviceSystem.unknown ||
            system == deviceSystem(userAgent));
    serviceProvider.background.run(
      'Noting the use of a device',
      () => serviceProvider.inOwnTransaction(
        (db) => db.tables.user.touchAuthToken(
          db,
          token.id,
          userAgent: isSameSystem ? userAgent : null,
        ),
      ),
      key: token.id,
    );
  }

  Future<AuthTokenEntity> _requireAuthToken({
    bool acceptUnconfirmed = false,
  }) async {
    if (_authTokenString() == null) {
      throw UnauthorizedException('Missing auth token.');
    }
    final validToken = await _optionalAuthToken(
      acceptUnconfirmed: acceptUnconfirmed,
    );

    if (validToken == null) {
      throw UnauthorizedException('No valid auth token.');
    }

    return validToken;
  }

  @override
  Future<EmailReceivePostResponse> emailReceivePost(
    String body, {
    String? xAuthpassToken,
  }) async {
    if (xAuthpassToken != _env.config.secrets.emailReceiveToken) {
      return EmailReceivePostResponse.response403(
        MailSystemStatusCodes.errorNotAcceptingNetworkMessages.toString(
          message: 'Permission denied.',
        ),
      );
    }
    final status = await serviceProvider.emailDeliveryService.deliverEmail(
      db,
      body,
    );
    if (status.isSuccess) {
      return EmailReceivePostResponse.response200();
    } else {
      return EmailReceivePostResponse.response403(status.toString());
    }
  }

  @override
  Future<MailboxCreatePostResponse> mailboxCreatePost(
    MailboxCreatePostSchema body,
  ) async {
    final token = await _requireAuthToken();
    final address = await repository.email.createAddress(
      token.user,
      label: body.label,
      clientEntryUuid: body.entryUuid,
    );
    return MailboxCreatePostResponse.response200(
      MailboxCreatePostResponseBody200(address: address),
    );
  }

  @override
  Future<MailboxListGetResponse> mailboxListGet({
    String? pageToken,
    String? sinceToken,
  }) async {
    final token = await _requireAuthToken();
    final page = pageToken != null
        ? PageToken.decode(pageToken)
        : PageToken(
            0,
            clock.now().toUtc(),
            sinceToken != null
                ? DateTime.parse(sinceToken).toUtc()
                : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
          );

    const limit = 50;

    final emails = await repository.email.findEmailsForUser(
      token.user,
      offset: page.offset,
      limit: limit,
      until: page.until,
      since: page.since,
    );
    return MailboxListGetResponse.response200(
      MailboxListGetResponseBody200(
        page: Page(
          nextPageToken: emails.length < limit
              ? null
              : page.nextPage(limit).encode(),
          sinceToken: page.until.toIso8601String(),
        ),
        data: emails.map((e) => e.toEmailMessage()).toList(),
      ),
    );
  }

  @override
  Future<MailboxMessageGetResponse> mailboxMessageGet({
    required ApiUuid messageId,
  }) async {
    final token = await _requireAuthToken();
    final body = await repository.email.findEmailMessageBody(
      token.user,
      messageId: messageId.encodeToString(),
    );
    if (body == null) {
      throw NotFoundException('Message not found.');
    }
    return MailboxMessageGetResponse.response200(body);
  }

  @override
  Future<MailboxGetResponse> mailboxGet() async {
    final token = await _requireAuthToken();
    final mailboxList = await repository.email.findMailboxAll(token.user);
    return MailboxGetResponse.response200(
      MailboxGetResponseBody200(data: mailboxList),
    );
  }

  @override
  Future<MailboxMessageMarkReadResponse> mailboxMessageMarkRead({
    required ApiUuid messageId,
  }) async {
    final token = await _requireAuthToken();
    if (!await repository.email.markAsRead(
      token.user,
      messageId: messageId.encodeToString(),
      isRead: true,
    )) {
      throw NotFoundException('Message not found.');
    }
    return MailboxMessageMarkReadResponse.response200();
  }

  @override
  Future<MailMassupdatePostResponse> mailMassupdatePost(
    MailMassupdatePostSchema body,
  ) async {
    final token = await _requireAuthToken();
    final updated = await repository.email.messageMassUpdate(
      token.user,
      body.filter,
      messageIds: body.messageIds,
      isRead: body.isRead,
    );
    _logger.fine('Updated $updated messages.');
    return MailMassupdatePostResponse.response200();
  }

  @override
  Future<MailboxMessageMarkUnReadResponse> mailboxMessageMarkUnRead({
    required ApiUuid messageId,
  }) async {
    final token = await _requireAuthToken();
    if (!await repository.email.markAsRead(
      token.user,
      messageId: messageId.encodeToString(),
      isRead: false,
    )) {
      throw NotFoundException('Message not found.');
    }
    return MailboxMessageMarkUnReadResponse.response200();
  }

  @override
  Future<MailboxMessageForwardResponse> mailboxMessageForward(
    MailboxMessageForwardSchema body, {
    required ApiUuid messageId,
  }) async {
    final token = await _requireAuthToken();
    final body = await repository.email.findEmailMessageBody(
      token.user,
      messageId: messageId.encodeToString(),
    );
    final userInfo = await repository.user.findUserInfo(authToken: token);

    if (body == null) {
      throw NotFoundException('Message not found.');
    }

    await serviceProvider.emailService.forwardMimeMessage(
      body,
      userInfo.emails.first.address,
    );
    return MailboxMessageForwardResponse.response200();
  }

  @override
  Future<MailboxMessageDeleteResponse> mailboxMessageDelete({
    required ApiUuid messageId,
  }) async {
    final token = await _requireAuthToken();
    if (!await repository.email.deleteMessage(
      token.user,
      messageId: messageId.encodeToString(),
    )) {
      throw NotFoundException('Message not found.');
    }
    return MailboxMessageDeleteResponse.response200();
  }

  @override
  Future<MailboxUpdateResponse> mailboxUpdate(
    MailboxUpdateSchema body, {
    required String mailboxAddress,
  }) async {
    final token = await _requireAuthToken();
    if (await repository.email.updateMailbox(
      token.user,
      mailboxAddress: mailboxAddress,
      label: body.label,
      entryUuid: body.entryUuid,
      isDeleted: body.isDeleted,
      isDisabled: body.isDisabled,
    )) {
      return MailboxUpdateResponse.response200();
    }
    throw NotFoundException('Invalid mailbox address.');
  }

  @override
  Future<StatusGetResponse> statusGet() async {
    final token = await _requireAuthToken();
    final status = await repository.email.generateUserStatus(token.user);
    return StatusGetResponse.response200(
      StatusGetResponseBody200(
        mail: StatusGetResponseBody200Mail(
          messagesUnread: status.messagesUnread,
        ),
      ),
    );
  }

  @override
  Future<WebsiteImageGetResponse> websiteImageGet({required String url}) async {
    final uri = Uri.parse(url);
    final image = await repository.website.findBestImage(uri);
    const maxAge = Duration(days: 7);
    if (image == null) {
      return WebsiteImageGetResponse.response404()
        ..headers.addAll({
          'cache-control': ['public, max-age=${maxAge.inSeconds}'],
        });
      // throw NotFoundException('Unable to find image for $uri ($url)');
    }
    return WebsiteImageGetResponse.response200(
        OpenApiContentType.parse(image.mimeType),
        image.bytes,
      )
      ..headers.addAll({
        'x-brightness': [image.brightness.toString()],
        'x-size': ['${image.width}x${image.height}'],
        'x-original-url': [image.uri],
        'cache-control': ['public, max-age=${maxAge.inSeconds}'],
      });
  }

  @override
  Future<CheckStatusPostResponse> checkStatusPost({String? xSecret}) async {
    if (xSecret != _env.config.secrets.systemStatusSecret) {
      _logger.severe('System status request rejected. Invalid secret.');
      throw NotFoundException('Invalid.');
    }
    return CheckStatusPostResponse.response200(
      await SystemDao(db, _env.config).getStats(),
    );
  }

  @override
  Future<FilecloudFilePostResponse> filecloudFilePost(
    Uint8List body, {
    required String fileName,
  }) async {
    final token = await _requireAuthToken();
    final response = await repository.fileCloud.createFile(
      token.user,
      fileName,
      body,
    );
    return FilecloudFilePostResponse.response200(
      FilecloudFilePostResponseBody200(
        fileToken: response.fileToken,
        versionToken: response.versionToken,
      ),
    );
  }

  @override
  Future<FilecloudFilePutResponse> filecloudFilePut(
    Uint8List body, {
    required String fileToken,
    required String versionToken,
  }) async {
    final token = await _requireAuthToken();
    final version = await repository.fileCloud.updateFile(
      token.user,
      fileToken: fileToken,
      versionToken: versionToken,
      bytes: body,
    );
    return FilecloudFilePutResponse.response200(
      FilecloudFilePutResponseBody200(versionToken: version.versionToken),
    );
  }

  @override
  Future<FilecloudFileRetrievePostResponse> filecloudFileRetrievePost(
    FileId body,
  ) async {
    final token = await _optionalAuthToken();
    final fc = await repository.fileCloud.retrieveFileContent(
      user: token?.user,
      fileToken: body.fileToken,
    );
    return FilecloudFileRetrievePostResponse.response200(fc.body)
      ..headers.addAll({
        'etag': [fc.versionToken],
      });
    // throw UnimplementedError();
  }

  @override
  Future<FilecloudFileGetResponse> filecloudFileGet() async {
    final token = await _requireAuthToken();
    final list = await repository.fileCloud.listAllFiles(token.user);
    return FilecloudFileGetResponse.response200(FileListResponse(files: list));
  }

  @override
  Future<FilecloudFileDeletePostResponse> filecloudFileDeletePost(
    FileId body,
  ) async {
    final token = await _requireAuthToken();
    if (await repository.fileCloud.deleteFile(
      token.user,
      fileToken: body.fileToken,
    )) {
      return FilecloudFileDeletePostResponse.response204();
    } else {
      throw NotFoundException('File not found.');
    }
  }

  @override
  Future<FilecloudFileTokenCreatePostResponse> filecloudFileTokenCreatePost(
    FilecloudFileTokenCreatePostSchema body,
  ) async {
    final token = await _requireAuthToken();
    if (body.userEmail != null) {
      throw UnimplementedError();
    }
    final newFileToken = await repository.fileCloud.createToken(
      token.user,
      fileToken: body.fileToken,
      readOnly: body.readOnly,
      label: body.label,
    );
    return FilecloudFileTokenCreatePostResponse.response200(
      FileId(fileToken: newFileToken),
    );
  }

  @override
  Future<FilecloudFileTokenListPostResponse> filecloudFileTokenListPost(
    FileId body,
  ) async {
    final token = await _requireAuthToken();
    final tokens = await repository.fileCloud.listFileTokens(
      token.user,
      fileToken: body.fileToken,
    );
    return FilecloudFileTokenListPostResponse.response200(
      FilecloudFileTokenListPostResponseBody200(tokens: tokens),
    );
  }

  @override
  Future<FilecloudFileMetadataPostResponse> filecloudFileMetadataPost(
    FileId body,
  ) async {
    final token = await _optionalAuthToken();
    final details = await repository.fileCloud.getFileDetails(
      token?.user,
      fileToken: body.fileToken,
    );
    return FilecloudFileMetadataPostResponse.response200(details);
  }

  @override
  Future<FilecloudAttachmentPostResponse> filecloudAttachmentPost(
    Uint8List body, {
    bool? unsaved,
    required String fileToken,
  }) async {
    final token = await _requireAuthToken();
    final attachment = await repository.fileCloud.createAttachment(
      token.user,
      bytes: body,
      fileToken: fileToken,
      unsaved: unsaved ?? false,
    );
    return FilecloudAttachmentPostResponse.response200(
      FilecloudAttachmentPostResponseBody200(attachmentToken: attachment),
    );
  }

  @override
  Future<FilecloudAttachmentRetrievePostResponse>
  filecloudAttachmentRetrievePost(AttachmentId body) async {
    // ignore: unused_local_variable
    final token = await _requireAuthToken();
    final bytes = await repository.fileCloud.retrieveAttachmentContent(
      body.attachmentToken,
    );
    return FilecloudAttachmentRetrievePostResponse.response200(bytes);
  }

  @override
  Future<FilecloudAttachmentTouchPostResponse> filecloudAttachmentTouchPost(
    AttachmentTouch body,
  ) async {
    final token = await _requireAuthToken();
    await repository.fileCloud.touchAttachment(
      token.user,
      fileToken: body.file.fileToken,
      attachmentIds: body.attachmentTokens,
    );
    return FilecloudAttachmentTouchPostResponse.response200();
  }

  @override
  Future<FilecloudAttachmentUnlinkPostResponse> filecloudAttachmentUnlinkPost(
    AttachmentTouch body,
  ) async {
    final token = await _requireAuthToken();
    await repository.fileCloud.unlinkAttachment(
      token.user,
      fileToken: body.file.fileToken,
      attachmentIds: body.attachmentTokens,
    );
    return FilecloudAttachmentUnlinkPostResponse.response200();
  }

  @override
  Future<FilecloudAttachmentUsagePostResponse> filecloudAttachmentUsagePost(
    AttachmentUsage body,
  ) async {
    final token = await _requireAuthToken();
    final report = await repository.fileCloud.reportAttachmentUsage(
      token.user,
      body,
    );
    return FilecloudAttachmentUsagePostResponse.response200(
      FilecloudAttachmentUsagePostResponseBody200(
        missingTokens: report.missing,
        storedNames: report.names,
      ),
    );
  }

  @override
  Future<FilecloudAttachmentListPostResponse> filecloudAttachmentListPost(
    FilecloudAttachmentListPostSchema body,
  ) async {
    final token = await _requireAuthToken();
    return FilecloudAttachmentListPostResponse.response200(
      FilecloudAttachmentListPostResponseBody200(
        attachments: await repository.fileCloud.listAttachments(
          token.user,
          fileTokens: body.fileTokens,
        ),
      ),
    );
  }

  @override
  Future<FilecloudAttachmentDeletePostResponse> filecloudAttachmentDeletePost(
    AttachmentTokens body,
  ) async {
    final token = await _requireAuthToken();
    return FilecloudAttachmentDeletePostResponse.response200(
      AttachmentTokens(
        attachmentTokens: await repository.fileCloud.deleteAttachments(
          token.user,
          body.attachmentTokens,
        ),
      ),
    );
  }

  @override
  Future<FilecloudAttachmentRestorePostResponse> filecloudAttachmentRestorePost(
    AttachmentTokens body,
  ) async {
    final token = await _requireAuthToken();
    return FilecloudAttachmentRestorePostResponse.response200(
      AttachmentTokens(
        attachmentTokens: await repository.fileCloud.restoreAttachments(
          token.user,
          body.attachmentTokens,
        ),
      ),
    );
  }

  @override
  Future<UserDeleteGetResponse> userDeleteGet() async {
    return UserDeleteGetResponse.response200(deleteUserByEmailFormInput());
  }

  @override
  Future<UserDeleteConfirmGetResponse> userDeleteConfirmGet({
    required String token,
  }) async {
    final state = await repository.user.findEmailTokenState(
      token,
      EmailTokenPurpose.deleteAccount,
    );
    if (state != EmailTokenState.valid) {
      return UserDeleteConfirmGetResponse.response400(
        emailTokenError(_env, state, EmailTokenPurpose.deleteAccount),
      );
    }
    return UserDeleteConfirmGetResponse.response200(
      deleteUserEmailConfirmationPage(token),
    );
  }

  @override
  Future<UserDeleteConfirmPostResponse> userDeleteConfirmPost(
    UserDeleteConfirmPostSchema body,
  ) async {
    final (state, erasedAt) = await repository.user.deleteAccountForEmailToken(
      body.token,
    );
    if (state != EmailTokenState.valid) {
      return UserDeleteConfirmPostResponse.response400(
        emailTokenError(_env, state, EmailTokenPurpose.deleteAccount),
      );
    }
    return UserDeleteConfirmPostResponse.response200(
      deleteUserSuccessPage(erasedAt),
    );
  }

  @override
  Future<UserDeletePostResponse> userDeletePost(
    UserDeletePostSchema body,
  ) async {
    final email = body.email.trim();
    if (!isEmailAddress(email)) {
      return UserDeletePostResponse.response400(noEmailAddressError());
    }
    final senderHash = _senderHash();
    // The answer is the same for every address and doesn't wait for this.
    serviceProvider.background.run(
      'Email for deleting an account',
      () => _sendDeleteEmail(serviceProvider, email, senderHash),
    );
    return UserDeletePostResponse.response200(
      deleteUserEmailVerificationSent(),
    );
  }

  /// Who sent the request, or null if that isn't known.
  String? _senderHash() => switch (_env.config.http.senderHeader) {
    null => null,
    final header => hashOfSender(
      request.headerParameter(header),
      secret: _env.config.secrets.emailReceiveToken,
    ),
  };

  /// Returns null if an email to [address] can be sent now, or the full hour
  /// from which on that is possible again. Counts it, so call this once for each
  /// request.
  static Future<DateTime?> _countEmail(
    DatabaseTransaction db,
    Env env,
    String address,
    String? senderHash,
  ) async {
    final nextAt = await db.tables.sentEmail.add(
      db,
      address,
      senderHash: senderHash,
      limits: env.config.email.limits,
    );
    if (nextAt == null) {
      return null;
    }
    _logger.warning('Email not sent, as there were too many.');
    return _nextFullHour(nextAt);
  }

  static DateTime _nextFullHour(DateTime time) {
    final utc = time.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day, utc.hour + 1);
  }

  static Future<void> _sendDeleteEmail(
    ServiceProvider serviceProvider,
    String email,
    String? senderHash,
  ) async {
    // The connection of the request is closed by now. Every address counts in
    // the same way.
    final nextAt = await serviceProvider.inOwnTransaction(
      (db) => _countEmail(db, serviceProvider.env, email, senderHash),
    );
    if (nextAt != null) {
      return;
    }
    final emailConfirm = await serviceProvider
        .inOwnTransaction<EmailConfirmEntity?>(
          (db) async => await db.tables.user.findUserByEmail(db, email) == null
              ? null
              : await UserRepository(db).createDeleteToken(email),
        );
    if (emailConfirm == null) {
      return;
    }
    final url = AuthPassCloudUrlResolve()
        .userDeleteConfirmGet(token: emailConfirm.token)
        .resolveUri(serviceProvider.env.baseUri);
    await serviceProvider.emailService.sendEmailConfirmationForUserDeleteToken(
      emailConfirm.email.emailAddress,
      url.toString(),
    );
    _logger.fine('Account deletion confirmation requested.');
  }
}

class PageToken(final int offset, final DateTime until, final DateTime since) {
  factory decode(String pageToken) {
    final split = utf8.decode(base64.decode(pageToken)).split(';');
    return PageToken(int.parse(split[0]), _dec(split[1]), _dec(split[2]));
  }

  static int _enc(DateTime dateTime) => dateTime.toUtc().millisecondsSinceEpoch;
  static DateTime _dec(String value) =>
      DateTime.fromMillisecondsSinceEpoch(int.parse(value), isUtc: true);

  String encode() =>
      base64.encode(utf8.encode('$offset;${_enc(until)};${_enc(since)}'));

  PageToken nextPage(int skip) => PageToken(offset + skip, until, since);
}
