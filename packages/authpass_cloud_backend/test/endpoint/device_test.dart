import 'dart:async';

import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:test/test.dart';

import '../server_utils.dart';
import '../test_utils.dart';

const _address = 'somebody@example.com';
const _android = 'AuthPass/2.0.0+1 (android) [app.example]';
const _mac = 'AuthPass/1.10.0+1 (macos) [app.example]';

extension on TestServer {
  /// Signs in the way apps do it. Returns the key.
  Future<String> signIn({
    String userAgent = _android,
    String address = _address,
  }) async {
    final response = await postJson(
      '/user/register',
      {'email': address},
      headers: {'user-agent': userAgent},
    );
    final token = emails.sent.last.token;
    expect((await postForm('/email/confirm', {'token': token})).status, 200);
    await background();
    return response.jsonBody['authToken']! as String;
  }

  /// Uses the key, and waits until that is on record.
  Future<TestResponse> use(String authToken, {String? userAgent}) async {
    final response = await get(
      '/user',
      authToken: authToken,
      headers: {'user-agent': ?userAgent},
    );
    await background();
    return response;
  }

  Future<List<UserDevice>> devices(String authToken) async {
    final response = await get('/user/device', authToken: authToken);
    expect(response.status, 200);
    await background();
    return UserDeviceList.fromJson(response.jsonBody).devices;
  }

  Future<int> signOut(String authToken, {List<UserDevice>? devices}) async =>
      (await postJson('/user/device/signout', {
        if (devices != null) ...{
          'deviceIds': [
            for (final device in devices) ...[device.id.encodeToString()],
          ],
        },
      }, authToken: authToken)).status;

  Future<void> letTimePass(Duration duration) => db.run(
    (db) => db.execute('''
      UPDATE auth_token SET
        last_used_at = last_used_at - INTERVAL '${duration.inSeconds} seconds';
      UPDATE user_email_confirm SET
        created_at = created_at - INTERVAL '${duration.inSeconds} seconds';
      '''),
  );
}

void main() {
  serverTest('lists the devices which are signed in', (server) async {
    final phone = await server.signIn();
    final mac = await server.signIn(userAgent: _mac);
    // Never confirmed.
    await server.postJson('/user/register', {'email': _address});
    await server.signIn(address: 'other@example.com');

    final devices = await server.devices(phone);
    expect(devices.map((device) => (device.system, device.isCurrent)), [
      (UserDeviceSystem.macos, false),
      (UserDeviceSystem.android, true),
    ]);
    expect(devices.map((device) => device.appVersion), ['1.10.0', '2.0.0']);
    final now = DateTime.now();
    for (final device in devices) {
      expect(now.difference(device.signedInAt).inMinutes.abs(), 0);
      expect(device.lastUsedAt, isNull);
    }

    await server.use(mac, userAgent: _mac);
    final used = (await server.devices(mac)).first;
    expect(used.isCurrent, isTrue);
    expect(now.difference(used.lastUsedAt!).inMinutes.abs(), 0);
  });

  serverTest('notes the last use at most once an hour', (server) async {
    final phone = await server.signIn();
    await server.use(phone, userAgent: _android);
    final first = (await server.devices(phone)).single.lastUsedAt!;
    await server.use(phone, userAgent: _android);
    expect((await server.devices(phone)).single.lastUsedAt, first);

    await server.letTimePass(const Duration(hours: 2));
    await server.use(phone, userAgent: 'AuthPass/2.1.0+1 (android) [x]');
    final device = (await server.devices(phone)).single;
    expect(device.lastUsedAt!.isAfter(first), isTrue);
    expect(device.appVersion, '2.1.0');

    // Whoever has the key can't make it look like another device.
    await server.letTimePass(const Duration(hours: 2));
    await server.use(phone, userAgent: _mac);
    final same = (await server.devices(phone)).single;
    expect(same.system, UserDeviceSystem.android);
    expect(same.appVersion, '2.1.0');
    expect(same.lastUsedAt!.isAfter(device.lastUsedAt!), isTrue);
  });

  group('a device which is not used is signed out', () {
    /// All sign-ins are [signedIn] ago, and those which were used, [used].
    Future<void> setAge(
      TestServer server, {
      required Duration signedIn,
      required Duration used,
    }) => server.db.run(
      (db) => db.execute('''
        UPDATE auth_token SET
          created_at = created_at - INTERVAL '${signedIn.inMinutes} minutes',
          last_used_at = last_used_at - INTERVAL '${used.inMinutes} minutes'
        '''),
    );

    Future<int> endUnused(
      TestServer server, {
      Duration recordedFor = const Duration(days: 1000),
    }) => server.db.run(
      (db) => db.tables.user.endUnusedAuthTokens(
        db,
        countFrom: DateTime.now().toUtc().subtract(recordedFor),
      ),
    );

    const almost = Duration(days: 179);
    const over = Duration(days: 180, hours: 1);

    serverTest('180 days after its last use', (server) async {
      final phone = await server.signIn();
      await server.use(phone);
      await setAge(server, signedIn: over * 2, used: almost);
      expect(await endUnused(server), 0);
      await setAge(server, signedIn: Duration.zero, used: over - almost);
      expect(await endUnused(server), 1);
      expect(await endUnused(server), 0);
      expect((await server.use(phone)).status, 401);
    });

    serverTest('180 days after signing in, if it was never used', (
      server,
    ) async {
      final phone = await server.signIn();
      await setAge(server, signedIn: almost, used: Duration.zero);
      expect(await endUnused(server), 0);
      await setAge(server, signedIn: over - almost, used: Duration.zero);
      expect(await endUnused(server), 1);
      expect((await server.use(phone)).status, 401);
    });

    serverTest('not before uses were recorded for 180 days', (server) async {
      final phone = await server.signIn();
      await setAge(server, signedIn: over * 4, used: Duration.zero);
      expect(await endUnused(server, recordedFor: almost), 0);
      expect(await endUnused(server, recordedFor: over), 1);
      expect((await server.use(phone)).status, 401);
    });

    serverTest('and no other one', (server) async {
      final phone = await server.signIn();
      final waiting = await server.postJson('/user/register', {
        'email': _address,
      });
      final link = server.emails.sent.last.token;
      await setAge(server, signedIn: over, used: Duration.zero);
      final mac = await server.signIn(userAgent: _mac);
      expect(await endUnused(server), 1);
      expect((await server.use(phone)).status, 401);
      expect((await server.use(mac)).status, 200);
      // Its link decides whether that one can still sign in.
      await server.postForm('/email/confirm', {'token': link});
      final key = waiting.jsonBody['authToken']! as String;
      expect((await server.use(key)).status, 200);
    });

    serverTest('without waiting for a device which is just used', (
      server,
    ) async {
      final phone = await server.signIn();
      await setAge(server, signedIn: over, used: Duration.zero);
      await server.db.run((db) async {
        final id = (await db.query('SELECT id::text FROM auth_token'))
            .single[0];
        await db.tables.user.touchAuthToken(db, id! as String, userAgent: null);
        // On another connection.
        final other = TestUtils.createDatabaseAccess(server.db.config);
        try {
          expect(
            await other
                .run(
                  (db) => db.tables.user.endUnusedAuthTokens(
                    db,
                    countFrom: DateTime.utc(2020),
                  ),
                )
                .timeout(const Duration(seconds: 10)),
            0,
          );
        } finally {
          await other.dispose();
        }
      });
      expect(await endUnused(server), 0);
      expect((await server.use(phone)).status, 200);
    });
  });

  serverTest('has times with a time zone', (server) async {
    final phone = await server.signIn();
    await server.use(phone);
    final response = await server.get('/user/device', authToken: phone);
    final device = (response.jsonBody['devices']! as List).single as Map;
    expect(device['signedInAt'], endsWith('Z'));
    expect(device['lastUsedAt'], endsWith('Z'));
  });

  serverTest('signs out the device which asks', (server) async {
    final phone = await server.signIn();
    final mac = await server.signIn(userAgent: _mac);

    expect(await server.signOut(phone), 200);
    expect((await server.use(phone)).status, 401);
    expect((await server.get('/email/status', authToken: phone)).status, 401);
    expect(await server.signOut(phone), 401);
    expect((await server.devices(mac)).single.isCurrent, isTrue);
  });

  serverTest('signs out other devices', (server) async {
    final phone = await server.signIn();
    final mac = await server.signIn(userAgent: _mac);
    final tablet = await server.signIn();
    final others = [
      for (final device in await server.devices(phone)) ...[
        if (!device.isCurrent) ...[device],
      ],
    ];

    expect(await server.signOut(phone, devices: others), 200);
    expect((await server.use(mac)).status, 401);
    expect((await server.use(tablet)).status, 401);
    expect((await server.use(phone)).status, 200);
    // Again, and none at all.
    expect(await server.signOut(phone, devices: others), 200);
    expect(await server.signOut(phone, devices: []), 200);
    expect(await server.devices(phone), hasLength(1));
  });

  serverTest('signs out the same devices from two others', (server) async {
    final phone = await server.signIn();
    final mac = await server.signIn(userAgent: _mac);
    final ended = [
      for (var i = 0; i < 4; i++) ...[await server.signIn()],
    ];
    final others = [
      for (final device in await server.devices(phone)) ...[
        if (!device.isCurrent && device.system != UserDeviceSystem.macos) ...[
          device,
        ],
      ],
    ];
    expect(others, hasLength(4));
    final results = await Future.wait([
      for (var i = 0; i < 3; i++) ...[
        server.signOut(phone, devices: others),
        server.signOut(mac, devices: others.reversed.toList()),
      ],
    ]);
    expect(results, everyElement(200));
    for (final key in ended) {
      expect((await server.use(key)).status, 401);
    }
  });

  serverTest('only one of two devices can sign out the other', (server) async {
    for (var i = 0; i < 5; i++) {
      final keys = [
        await server.signIn(),
        await server.signIn(userAgent: _mac),
      ];
      final devices = [
        for (final key in keys) ...[
          (await server.devices(key)).firstWhere((device) => device.isCurrent),
        ],
      ];
      expect(
        await Future.wait([
          server.signOut(keys.first, devices: [devices.last]),
          server.signOut(keys.last, devices: [devices.first]),
        ]),
        unorderedEquals([200, 401]),
      );
      expect([
        for (final key in keys) ...[(await server.use(key)).status],
      ], unorderedEquals([200, 401]));
    }
  }, limits: EmailLimitConfig(perAddress: 100));

  serverTest('nothing waits for an email which takes long', (server) async {
    final phone = await server.signIn();
    final mac = await server.postJson('/user/register', {'email': _address});
    final link = server.emails.sent.last.token;

    final gate = Completer<void>();
    server.emails.delay = gate.future;
    final again = server.postJson('/user/register', {'email': _address});
    try {
      // Until it is the turn of the email.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      const soon = Duration(seconds: 10);
      final confirmed = await server
          .postForm('/email/confirm', {'token': link})
          .timeout(soon);
      expect(confirmed.status, 200);
      expect(await server.signOut(phone).timeout(soon), 200);
    } finally {
      gate.complete();
    }
    expect((await again).status, 200);
    await server.background();
    expect(
      (await server.use(mac.jsonBody['authToken']! as String)).status,
      200,
    );
    expect((await server.use(phone)).status, 401);
  });

  serverTest('refuses what is no id', (server) async {
    final phone = await server.signIn();
    final response = await server.postJson('/user/device/signout', {
      'deviceIds': ['nothing'],
    }, authToken: phone);
    // Like any other body which doesn't fit the API.
    expect(response.status, 500);
    expect((await server.use(phone)).status, 200);
  });

  serverTest('leaves the devices of others alone', (server) async {
    final phone = await server.signIn();
    final other = await server.signIn(address: 'other@example.com');
    final devices = await server.devices(phone);

    expect(await server.signOut(other, devices: devices), 200);
    expect((await server.use(phone)).status, 200);
    expect((await server.use(other)).status, 200);
  });

  serverTest('needs a device which is signed in', (server) async {
    final response = await server.postJson('/user/register', {
      'email': _address,
    });
    final unconfirmed = response.jsonBody['authToken']! as String;
    for (final key in [unconfirmed, 'unknown', null]) {
      final list = await server.get('/user/device', authToken: key);
      expect(list.status, 401);
      final signOut = await server.postJson(
        '/user/device/signout',
        {},
        authToken: key,
      );
      expect(signOut.status, 401);
    }
  });

  group('a key', () {
    Future<List<String>> stored(TestServer server) => server.db.run((db) async {
      final rows = await db.query(
        'SELECT token FROM auth_token ORDER BY token',
      );
      return [
        for (final row in rows) ...[row[0] as String],
      ];
    });
    // Like the version before this one.
    Future<void> store(TestServer server, String key) => server.db.run(
      (db) => db.execute(
        'UPDATE auth_token SET token = @key WHERE token = @hash',
        values: {'key': key, 'hash': UserTable.hashOfAuthToken(key)},
        expectedResultCount: 1,
      ),
    );

    serverTest('is only stored as a hash, which is no key', (server) async {
      final phone = await server.signIn();
      final hash = UserTable.hashOfAuthToken(phone);
      expect(await stored(server), [hash]);
      expect((await server.use(phone)).status, 200);
      expect((await server.use(hash)).status, 401);
    });

    serverTest('from before an update still works after it', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn();
      final hashes = await stored(server);
      await store(server, phone);
      expect(await stored(server), contains(phone));

      // Twice, as one can already be a hash.
      for (var i = 0; i < 2; i++) {
        await server.db.run((db) => db.tables.user.migrate24(db));
        expect(await stored(server), hashes);
      }
      expect((await server.use(phone)).status, 200);
      expect((await server.use(mac)).status, 200);
    });

    serverTest('added during an update works, and is a hash later', (
      server,
    ) async {
      final phone = await server.signIn();
      final hashes = await stored(server);
      await store(server, phone);
      expect((await server.use(phone)).status, 200);
      // Every hour, see [Server.runCleanup].
      await server.db.run((db) => db.tables.user.hashStoredTokens(db));
      expect(await stored(server), hashes);
      expect((await server.use(phone)).status, 200);
    });
  });

  serverTest('an ended key can’t be confirmed again', (server) async {
    final phone = await server.signIn();
    await server.db.run(
      (db) => db.execute('''
        INSERT INTO user_email_confirm (email_id, token, auth_token_id)
          SELECT email_id, 'second', auth_token_id FROM user_email_confirm
          LIMIT 1
        '''),
    );
    expect(await server.signOut(phone), 200);
    await server.postForm('/email/confirm', {'token': 'second'});
    await server.background();
    expect((await server.use(phone)).status, 401);
    // Nothing to report.
    expect(server.emails.sent, hasLength(1));
  });

  serverTest('tells the account apart from others', (server) async {
    Future<Object?> id(String key) async =>
        (await server.use(key)).jsonBody['id'];
    final phone = await id(await server.signIn());
    expect(phone, isNotNull);
    expect(await id(await server.signIn(userAgent: _mac)), phone);
    final other = await server.signIn(address: 'other@example.com');
    expect(await id(other), isNot(phone));
  });

  group('the email about a new device', () {
    serverTest('is not sent for the first one', (server) async {
      await server.signIn();
      expect(server.emails.sent, hasLength(1));
    });

    serverTest('ends its sign-in with a button', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      expect(server.emails.sent, hasLength(3));
      final email = server.emails.sent.last;
      expect(email.recipient, _address);
      expect(
        email.email.text,
        contains('A Mac is signed in to your AuthPass Cloud account now.'),
      );

      final page = await server.get('${email.link.path}?${email.link.query}');
      expect(page.status, 200);
      expect(page.body, contains('A Mac is signed in'));
      expect((await server.use(mac)).status, 200);

      final end = await server.postForm('/user/device/end', {
        'token': email.token,
      });
      expect(end.status, 200);
      expect((await server.use(mac)).status, 401);
      expect((await server.use(phone)).status, 200);

      for (final response in [
        await server.get('/user/device/end?token=${email.token}'),
        await server.postForm('/user/device/end', {'token': email.token}),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('signed out already'));
      }
    });

    serverTest('knows if the device was signed out in AuthPass', (
      server,
    ) async {
      await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final token = server.emails.sent.last.token;
      expect(await server.signOut(mac), 200);
      final page = await server.get('/user/device/end?token=$token');
      expect(page.status, 400);
      expect(page.body, contains('signed out already'));
    });

    serverTest('is gone with the account', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final token = server.emails.sent.last.token;
      expect(await server.signOut(mac), 200);
      await server.postForm('/user/delete', {'email': _address});
      await server.background();
      final deleted = await server.postForm('/user/delete/confirm', {
        'token': server.emails.sent.last.token,
      });
      expect(deleted.status, 200);

      expect((await server.use(phone)).status, 401);
      for (final response in [
        await server.get('/user/device/end?token=$token'),
        await server.postForm('/user/device/end', {'token': token}),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('This link does not work'));
      }
    });

    serverTest('and deleting the account at the same time', (server) async {
      await server.signIn();
      await server.postForm('/user/delete', {'email': _address});
      await server.background();
      final deleteToken = server.emails.sent.last.token;
      await server.postJson('/user/register', {'email': _address});
      final signInToken = server.emails.sent.last.token;
      final responses = await Future.wait([
        server.postForm('/email/confirm', {'token': signInToken}),
        server.postForm('/user/delete/confirm', {'token': deleteToken}),
      ]);
      await server.background();
      expect(responses.first.status, anyOf(200, 400));
      expect(responses.last.status, 200);
      final left = await server.db.run(
        (db) async => (await db.query(
          "SELECT COUNT(*) FROM auth_token WHERE status <> 'disabled'",
        )).single[0],
      );
      expect(left, 0);
    });

    serverTest('has a link which works for three days', (server) async {
      await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final token = server.emails.sent.last.token;
      await server.letTimePass(const Duration(days: 2, hours: 23));
      final path = '/user/device/end?token=$token';
      expect((await server.get(path)).status, 200);

      await server.letTimePass(const Duration(hours: 2));
      for (final response in [
        await server.get(path),
        await server.postForm('/user/device/end', {'token': token}),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('three days'));
      }
      expect((await server.use(mac)).status, 200);
    });

    serverTest('has a link which does nothing else', (server) async {
      await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final token = server.emails.sent.last.token;
      for (final path in ['/email/confirm', '/user/delete/confirm']) {
        expect((await server.postForm(path, {'token': token})).status, 400);
      }
      expect((await server.use(mac)).status, 200);
    });

    serverTest('doesn’t keep the device from signing in', (server) async {
      await server.signIn();
      await server.postJson('/user/register', {'email': _address});
      final token = server.emails.sent.last.token;
      server.emails.failure = StateError('no connection');
      final response = await server.postForm('/email/confirm', {
        'token': token,
      });
      expect(response.status, 200);
    });

    serverTest(
      'goes out however many there were',
      limits: EmailLimitConfig(perAddress: 2, inTotal: 2),
      (server) async {
        await server.signIn();
        await server.signIn();
        expect(server.emails.sent, hasLength(3));
        final response = await server.postJson('/user/register', {
          'email': _address,
        });
        expect(response.status, 429);
      },
    );
  });
}
