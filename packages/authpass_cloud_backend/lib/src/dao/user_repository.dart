import 'package:authpass_cloud_backend/src/dao/account_deletion_repository.dart';
import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/db_update_util.dart';
import 'package:authpass_cloud_backend/src/dao/email_change_repository.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sign_in_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/util/device_name.dart';
import 'package:authpass_cloud_backend/src/util/email_address.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';

import 'package:logging/logging.dart';
import 'package:openapi_base/openapi_base.dart';

final _logger = Logger('authpass.user_repository');

class UserRepository(final DatabaseTransaction db) {
  /// Creates a new user with the given email address.
  /// If the email address is already known, just creates a new
  /// email confirmation token.
  Future<EmailConfirmEntity> createUserOrConfirmEmail(
    String email,
    String userAgent,
  ) async {
    await EmailChangeRepository(db).finishDue(address: email);
    final userEmail = await db.tables.user.findOrInsertUser(db, email);
    final authToken = await db.tables.user.insertAuthToken(
      db,
      userEmail.user,
      userAgent,
    );
    return await db.tables.user.insertEmailConfirmToken(
      db,
      userEmail,
      purpose: EmailTokenPurpose.signIn,
      authToken: authToken,
    );
  }

  /// Creates the link for deleting the account of [email]. Returns null if there
  /// is no account.
  Future<EmailConfirmEntity?> createDeleteToken(String email) async {
    final userEmail = await db.tables.user.findUserByEmail(db, email);
    if (userEmail == null) {
      return null;
    }
    return await db.tables.user.insertEmailConfirmToken(
      db,
      userEmail,
      purpose: EmailTokenPurpose.deleteAccount,
    );
  }

  Future<EmailTokenState> findEmailTokenState(
    String token,
    EmailTokenPurpose purpose,
  ) async {
    final state = await db.tables.user.findEmailTokenState(db, token, purpose);
    if (state == EmailTokenState.valid &&
        purpose == EmailTokenPurpose.endDevice) {
      // Somebody can have signed it out in AuthPass.
      final emailConfirm = await db.tables.user.findEmailConfirmToken(
        db,
        token,
      );
      if (emailConfirm?.authToken?.status != AuthTokenStatus.active) {
        return EmailTokenState.used;
      }
    }
    if (state == EmailTokenState.valid &&
        purpose == EmailTokenPurpose.stopEmailChange) {
      // Somebody can have stopped it in AuthPass.
      final emailConfirm = await db.tables.user.findEmailConfirmToken(
        db,
        token,
      );
      if (await db.tables.emailChange.find(db, emailConfirm!.email.user) ==
          null) {
        return EmailTokenState.used;
      }
    }
    if (state == EmailTokenState.valid &&
        purpose == EmailTokenPurpose.stopDeletion) {
      final emailConfirm = await db.tables.user.findEmailConfirmToken(
        db,
        token,
      );
      final deletion = await db.tables.accountDeletion.find(
        db,
        emailConfirm!.email.user,
      );
      if (deletion == null || deletion.isClosed) {
        return EmailTokenState.used;
      }
    }
    return state;
  }

  /// What somebody takes back who uses the link [token] for signing in. Null if
  /// the account isn't closed.
  Future<DeletedAccount?> findDeletedAccountOfEmailToken(String token) async {
    final emailConfirm = await db.tables.user.findEmailConfirmToken(db, token);
    return emailConfirm == null
        ? null
        : await AccountDeletionRepository(db)
              .findDeleted(emailConfirm.email.user);
  }

  Future<String?> findUserAgentOfEmailToken(String token) =>
      db.tables.user.findUserAgentOfEmailToken(db, token);

  /// Signs in the device which asked for the link, if the [token] is valid. If
  /// the account isn't new, also returns a link to end that again. Takes back a
  /// closed account, so ask before.
  Future<(EmailTokenState, EmailConfirmEntity?)> confirmEmailAddress(
    String token,
  ) async {
    final (state, emailConfirm) = await _useToken(
      token,
      EmailTokenPurpose.signIn,
    );
    if (emailConfirm == null) {
      return (state, null);
    }
    await db.tables.user.confirmEmail(
      db,
      emailConfirm.email,
      clock.now().toUtc(),
    );
    final authToken = emailConfirm.authToken;
    if (authToken == null || authToken.status != AuthTokenStatus.created) {
      return (state, null);
    }
    await _reopenIfClosed(emailConfirm.email.user);
    await db.tables.user.activateAuthToken(db, authToken.id);
    await db.tables.signIn.forgetWrongTries(
      db,
      emailConfirm.email.emailAddress,
    );
    return (state, await _createEndToken(emailConfirm.email, authToken));
  }

  /// Lock the [user] before.
  Future<void> _reopenIfClosed(UserEntity user) async {
    final deletion = await db.tables.accountDeletion.find(db, user);
    if (deletion != null && deletion.isClosed) {
      await AccountDeletionRepository(db).reopen(user);
    }
  }

  /// Creates the link to sign out [authToken] again, for the email about a new
  /// device. Returns null if the [email] was new until now.
  Future<EmailConfirmEntity?> _createEndToken(
    EmailEntity email,
    AuthTokenEntity authToken,
  ) async => email.confirmedAt == null
      ? null
      : await db.tables.user.insertEmailConfirmToken(
          db,
          email,
          purpose: EmailTokenPurpose.endDevice,
          authToken: authToken,
        );

  /// Whether somebody proved already that they can read the mail of [email].
  Future<bool> hasAccount(String email) async =>
      (await db.tables.user.findUserByEmail(db, email))?.confirmedAt != null;

  /// Starts to wait for a code. With the [secret] of a request to the same
  /// address which still waits, that one goes on with its code. Any other one is
  /// over then.
  Future<SignInRequestEntity> startSignIn(
    String email, {
    required String? secret,
  }) async {
    final renewed = secret == null
        ? null
        : await db.tables.signIn.renewOrEnd(db, secret, email);
    final request = renewed ?? await db.tables.signIn.insert(db, email);
    await EmailChangeRepository(db).finishDue(address: email);
    return request;
  }

  /// Signs in a device with the [code], which has to be checked before. Creates
  /// the account if there is none. If the account isn't new, also returns a link
  /// to end that again. Returns null if the code was used meanwhile, or if there
  /// is no account and none can be created.
  ///
  /// If the account is closed and the device [asksAboutDeleted], also returns
  /// what is left. The device then gets a key which can only take that back or
  /// erase it. Any other device takes it back right away.
  Future<
    ({
      AuthTokenEntity authToken,
      EmailConfirmEntity? endToken,
      DeletedAccount? deleted,
    })?
  >
  signInWithCode({
    required String secret,
    required String code,
    required String userAgent,
    required bool asksAboutDeleted,
    required bool Function(String email) mayCreateAccount,
  }) async {
    final address = await db.tables.signIn.use(db, secret: secret, code: code);
    if (address == null) {
      return null;
    }
    await db.tables.signIn.lockEmail(db, address);
    await EmailChangeRepository(db).finishDue(address: address);
    final found = await db.tables.user.findUserByEmail(db, address);
    if (found != null) {
      // Somebody can delete the account at the same time.
      await db.tables.user.lockUser(db, found.user);
    }
    final email = mayCreateAccount(address)
        ? await db.tables.user.findOrInsertUser(db, address)
        : await db.tables.user.findUserByEmail(db, address);
    if (email == null) {
      return null;
    }
    final deleted = asksAboutDeleted
        ? await AccountDeletionRepository(db).findDeleted(email.user)
        : null;
    if (deleted == null) {
      await _reopenIfClosed(email.user);
    }
    await db.tables.user.confirmEmail(db, email, clock.now().toUtc());
    final authToken = await db.tables.user.insertAuthToken(
      db,
      email.user,
      userAgent,
      withCode: true,
      isAccountClosed: deleted != null,
    );
    await db.tables.signIn.forgetWrongTries(db, address);
    return (
      authToken: authToken,
      endToken: deleted != null
          ? null
          : await _createEndToken(email, authToken),
      deleted: deleted,
    );
  }

  /// Signs out the device which an email was about, if the [token] is valid.
  Future<EmailTokenState> endDeviceForEmailToken(String token) async {
    final (state, emailConfirm) = await _useToken(
      token,
      EmailTokenPurpose.endDevice,
    );
    if (emailConfirm?.authToken case final authToken?) {
      await db.tables.user.endAuthToken(db, authToken.id);
      await _stopWhatDevicesAsked(authToken.user, {authToken.id});
    }
    return state;
  }

  /// Keeps the address of the account whose address got the link, if the [token]
  /// is valid.
  Future<EmailTokenState> stopEmailChangeForEmailToken(String token) async {
    final (state, emailConfirm) = await _useToken(
      token,
      EmailTokenPurpose.stopEmailChange,
    );
    if (emailConfirm == null) {
      return state;
    }
    final isStopped = await db.tables.emailChange.stop(
      db,
      emailConfirm.email.user,
    );
    return isStopped ? state : EmailTokenState.used;
  }

  /// Keeps the account whose address got the link, if the [token] is valid.
  Future<EmailTokenState> stopDeletionForEmailToken(String token) async {
    final (state, emailConfirm) = await _useToken(
      token,
      EmailTokenPurpose.stopDeletion,
    );
    if (emailConfirm == null) {
      return state;
    }
    final isStopped = await db.tables.accountDeletion.stop(
      db,
      emailConfirm.email.user,
    );
    return isStopped ? state : EmailTokenState.used;
  }

  /// Whoever signs out a device doesn't want what it asked for.
  Future<void> _stopWhatDevicesAsked(UserEntity user, Set<String> ids) async {
    await db.tables.emailChange.stop(db, user, deviceIds: ids);
    await db.tables.accountDeletion.stop(db, user, deviceIds: ids);
  }

  Future<List<UserDevice>> findDevices(AuthTokenEntity current) async {
    final devices = await db.tables.user.findDevices(db, current.user);
    return [
      for (final device in devices) ...[
        UserDevice(
          id: ApiUuid.parse(device.id),
          system: deviceSystem(device.userAgent),
          appVersion: appVersionOf(device.userAgent),
          signedInAt: device.signedInAt,
          lastUsedAt: device.lastUsedAt,
          isCurrent: device.id == current.id,
          withCode: device.withCode,
        ),
      ],
    ];
  }

  /// Signs out those [ids] which are devices of the same account as [current].
  /// Returns false if [current] itself was signed out meanwhile.
  Future<bool> endDevices(
    AuthTokenEntity current,
    Set<String> ids, {
    required bool isLost,
  }) async {
    // Two devices can sign out each other at the same time.
    await db.tables.user.lockUser(db, current.user);
    final now = await db.tables.user.findAuthToken(db, tokenId: current.id);
    if (now?.status != AuthTokenStatus.active) {
      return false;
    }
    for (final device in await db.tables.user.findDevices(db, current.user)) {
      if (ids.contains(device.id)) {
        await db.tables.user.endAuthToken(db, device.id, isLost: isLost);
      }
    }
    if (isLost) {
      // Also those which somebody signed out before.
      await db.tables.user.markLost(db, current.user, ids);
    }
    // A device which signs itself out can still want it.
    await _stopWhatDevicesAsked(current.user, {...ids}..remove(current.id));
    return true;
  }

  /// Closes the account whose address got the link, if the [token] is valid.
  /// Returns until when somebody can take it back. That is null if nobody ever
  /// signed in to it, as nothing is left of such an account.
  Future<(EmailTokenState, DateTime?)> deleteAccountForEmailToken(
    String token,
  ) async {
    final (state, emailConfirm) = await _useToken(
      token,
      EmailTokenPurpose.deleteAccount,
    );
    if (emailConfirm == null) {
      return (state, null);
    }
    if (emailConfirm.email.confirmedAt == null) {
      await deleteAccount(emailConfirm.email);
      return (state, null);
    }
    final deletion = await AccountDeletionRepository(db)
        .close(emailConfirm.email);
    return (state, deletion.erasesAt);
  }

  /// Erases the account of [email] with everything in it. Lock it before.
  Future<void> deleteAccount(EmailEntity email) async {
    _logger.info('Deleting account.');
    await db.tables.accountDeletion.remove(db, email.user);
    await db.tables.emailChange.stop(db, email.user);
    await db.tables.signIn.deleteAllForUser(db, email.user);
    final ret = DbUpdateTracker.merge([
      await db.tables.fileCloud.deleteAllForUser(db, email.user),
      await db.tables.email.deleteAllForUser(db, email.user),
      await db.tables.user.deleteUserAndAllReferences(db, email),
    ]);
    final rows = ret.results.values.fold<int>(
      0,
      (total, result) => total + result.affectedRowCount,
    );
    _logger.info('Account deleted ($rows rows affected).');
  }

  /// Returns what the [token] belongs to only if it was valid until now.
  Future<(EmailTokenState, EmailConfirmEntity?)> _useToken(
    String token,
    EmailTokenPurpose purpose,
  ) async {
    // Another link can delete the account at the same time.
    await db.tables.user.lockUserOfEmailToken(
      db,
      token,
      forDeleting: purpose == EmailTokenPurpose.deleteAccount,
    );
    final state = await db.tables.user.useEmailToken(db, token, purpose);
    if (state != EmailTokenState.valid) {
      _logger.warning('Link refused (${state.name}).');
      return (state, null);
    }
    final emailConfirm = await db.tables.user.findEmailConfirmToken(db, token);
    return (state, emailConfirm!);
  }

  /// The address of the account. Only accounts with one have devices which are
  /// signed in.
  Future<String> findAddress(UserEntity user) async =>
      (await db.tables.user.findEmailOfUser(db, user))!.emailAddress;

  /// Finds the key of a device which was signed out.
  Future<AuthTokenEntity?> findEndedAuthToken(String authToken) async {
    final token = await db.tables.user.findAuthToken(db, authToken: authToken);
    return token?.status == AuthTokenStatus.disabled ? token : null;
  }

  Future<AuthTokenEntity?> findValidAuthToken(
    String authToken, {
    bool acceptUnconfirmed = false,
  }) async {
    final token = await db.tables.user.findAuthToken(db, authToken: authToken);
    if (token == null) {
      return null;
    }
    if (acceptUnconfirmed && token.status == AuthTokenStatus.created) {
      return token;
    }

    if (token.status == AuthTokenStatus.active) {
      return token;
    }

    _logger.warning(
      'Trying to find valid auth token, but status was ${token.status}',
    );
    return null;
  }

  /// Finds the key of a device which has to say first what happens to a closed
  /// account.
  Future<AuthTokenEntity?> findAuthTokenForClosedAccount(
    String authToken,
  ) async {
    final token = await db.tables.user.findAuthToken(db, authToken: authToken);
    return token != null && token.waitsForClosedAccount ? token : null;
  }

  Future<UserInfo> findUserInfo({required AuthTokenEntity authToken}) async {
    final deletion = await db.tables.accountDeletion.find(db, authToken.user);
    final change = await db.tables.emailChange.find(db, authToken.user);
    final isCurrentDevice = change?.authTokenId == authToken.id;
    return UserInfo(
      id: ApiUuid.parse(authToken.user.id),
      emails: await db.tables.user.findEmailsByUser(db, authToken.user),
      emailChange: change == null
          ? null
          : EmailChange(
              address: isCurrentDevice
                  ? change.address
                  : shortenAddress(change.address),
              requestedAt: change.requestedAt,
              changesAt: change.changesAt,
              system: EmailChangeSystem.values.byName(
                deviceSystem(change.userAgent).name,
              ),
              isCurrentDevice: isCurrentDevice,
            ),
      deletion: deletion == null
          ? null
          : AccountDeletion(
              requestedAt: deletion.requestedAt,
              closesAt: deletion.closesAt,
              system: AccountDeletionSystem.values.byName(
                deviceSystem(deletion.userAgent ?? '').name,
              ),
              isCurrentDevice: deletion.authTokenId == authToken.id,
            ),
    );
  }
}
