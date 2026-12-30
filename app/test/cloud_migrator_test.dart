import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/types.dart';

import 'helpers.dart';

const _uid = 'uid_1';

const _tipJar = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/x',
  currency: 'eur',
  displayName: 'Alpha',
  livemode: true,
);

const _relayJar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'Beta',
  currency: 'eur',
  revolutUsername: 'beta',
  createdAtMs: 1751500000000,
);

LiveSession _session() => LiveSession(
      id: 'sess_1',
      startedAt: DateTime.fromMillisecondsSinceEpoch(1751500000000),
      endedAt: DateTime.fromMillisecondsSinceEpoch(1751500003600),
      currency: 'eur',
      goalMinor: 10000,
      tips: [
        Tip(
          id: 'cs_live_1',
          amountMinor: 500,
          currency: 'eur',
          createdAt: DateTime.fromMillisecondsSinceEpoch(1751500001000),
        ),
      ],
    );

Tip _relayTip() => Tip.relayTip(
      amountMinor: 700,
      currency: 'eur',
      method: TipMethod.revolut,
      ts: 1751500002000,
      serial: 0,
      relayId: 'r1',
    );

/// The classic pre-sign-in device: two local bands, one Stripe-flavored,
/// one relay-flavored, each with a secret in the keychain.
Future<(LocalStore, FakeSecureStore)> _seedTwoBands() async {
  SharedPreferences.setMockInitialValues({});
  final local = LocalStore(await SharedPreferences.getInstance());
  await local.saveAccountsRegistry(const AccountsRegistry(
    accounts: [
      BandAccount(id: 'acc_a', name: 'Alpha', createdAtMs: 1),
      BandAccount(id: 'acc_b', name: 'Beta', createdAtMs: 2),
    ],
    activeId: 'acc_a',
  ));
  await local.saveTipJar('acc_a', _tipJar);
  await local.saveBandSettings('acc_a', const BandSettings(lastGoalMinor: 7500));
  await local.appendSessionToHistory('acc_a', _session());
  await local.saveRelayJar('acc_b', _relayJar);
  await local.appendRelayHistory('acc_b', [_relayTip()]);
  final secure = FakeSecureStore();
  await secure.writeApiKey('acc_a', 'rk_live_1');
  await secure.writeRelaySecret('acc_b', 'jar_secret_1');
  return (local, secure);
}

/// The gap that let #30 through: [FakeFirebaseFirestore] accepts every write,
/// so no test had ever seen the migrator FAIL. These two make it fail the two
/// ways it can — the only two the artist has to be told apart.
///
/// A Firestore that rejects the writes of anybody but the owning uid — the
/// real rules, in miniature. Signed in as somebody else, every write into
/// users/{uid}/… is denied, permanently, exactly as it would be on the server.
FakeFirebaseFirestore _rejectingDb() => FakeFirebaseFirestore(
      authObject: Stream.value(const {'uid': 'somebody_else'}),
      securityRules: '''
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth.uid == uid;
    }
  }
}
''',
    );

/// A Firestore whose writes land locally but never reach the server: the
/// commit point is where an offline device stops, and it stops with the
/// SDK's own 'unavailable'.
class _OfflineDb extends FakeFirebaseFirestore {
  @override
  Future<void> waitForPendingWrites() async => throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
        message: 'Failed to reach the backend.',
      );
}

/// The artist does something while the upload waits for the server.
class _BusyDb extends FakeFirebaseFirestore {
  _BusyDb(this.meanwhile);

  final Future<void> Function() meanwhile;
  var _done = false;

  @override
  Future<void> waitForPendingWrites() async {
    if (_done) return;
    _done = true;
    await meanwhile();
  }
}

/// The artist does something once so many writes are through.
class _SlowStorage extends SharedPreferencesStorePlatform {
  _SlowStorage(this.inner);

  final SharedPreferencesStorePlatform inner;
  (int, void Function())? after;
  var _through = 0;

  Future<bool> _write(Future<bool> Function() write) async {
    await Future<void>.delayed(Duration.zero);
    if (after case (final writes, final act) when _through++ == writes) {
      after = null;
      act();
    }
    return write();
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) =>
      _write(() => inner.setValue(valueType, key, value));

  @override
  Future<bool> remove(String key) => _write(() => inner.remove(key));

  @override
  Future<bool> clear() => inner.clear();

  @override
  Future<Map<String, Object>> getAll() => inner.getAll();
}

/// The storage of an app that ends after [left] more writes.
class _EndingStorage extends SharedPreferencesStorePlatform {
  _EndingStorage(this.inner);

  final SharedPreferencesStorePlatform inner;
  int? left;
  var asked = 0;

  Future<bool> _write(Future<bool> Function() write) async {
    final left = this.left;
    if (left == null) return write();
    asked++;
    if (left == 0) return true;
    this.left = left - 1;
    return write();
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) =>
      _write(() => inner.setValue(valueType, key, value));

  @override
  Future<bool> remove(String key) => _write(() => inner.remove(key));

  @override
  Future<bool> clear() => _write(inner.clear);

  @override
  Future<Map<String, Object>> getAll() => inner.getAll();

  @override
  Future<Map<String, Object>> getAllWithParameters(
          GetAllParameters parameters) =>
      inner.getAllWithParameters(parameters);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('happy path: everything lands in the cloud, the local registry is left '
      'EMPTY, keychain untouched', () async {
    final (local, secure) = await _seedTwoBands();
    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);
    final progress = <(String, int, int)>[];

    await migrator.uploadLocalBands(_uid,
        onProgress: (name, done, total) => progress.add((name, done, total)));

    final bands = db.collection('users').doc(_uid).collection('bands');
    final bandA = (await bands.doc('acc_a').get()).data()!;
    expect(bandA['name'], 'Alpha');
    expect(bandA['createdAtMs'], 1);
    expect((bandA['tipJar'] as Map)['url'], 'https://buy.stripe.com/x');
    expect((bandA['bandSettings'] as Map)['lastGoalMinor'], 7500);
    final bandB = (await bands.doc('acc_b').get()).data()!;
    expect((bandB['relayJar'] as Map)['jarId'], 'jar_1');

    final sessionDoc =
        await bands.doc('acc_a').collection('sessions').doc('sess_1').get();
    expect((sessionDoc.data()!['tips'] as List), hasLength(1));
    final tipDoc =
        await bands.doc('acc_b').collection('relayTips').doc('relay_r1').get();
    expect(tipDoc.data()!['amountMinor'], 700);

    final secretsA =
        await bands.doc('acc_a').collection('secrets').doc('v1').get();
    expect(secretsA.exists, isFalse,
        reason: 'the Stripe key never enters Firestore; the cloud repository '
            'hands it from the keychain to the server');
    final secretsB =
        await bands.doc('acc_b').collection('secrets').doc('v1').get();
    expect(secretsB.data()!['relaySecret'], 'jar_secret_1');

    // The local side: bands wiped, registry EMPTY, flag cleared. The move used
    // to leave one fresh unnamed band behind — a deliberate placeholder, so
    // that switching back to the local profile landed on a ready band. An empty
    // local profile is routable (it lands on the create step, #38/#40), and the
    // placeholder was a profile the artist never made: unnamed, dataless, and
    // exactly the phantom of #50 by another route.
    expect(local.accountHasData('acc_a'), isFalse);
    expect(local.accountHasData('acc_b'), isFalse);
    final registry = local.readAccountsRegistry()!;
    expect(registry.accounts, isEmpty);
    expect(registry.activeId, '');
    expect(migrator.hasPendingUpload, isFalse);

    // Keychain entries stay: they are now the cloud profile's cache under
    // the same band ids.
    expect(await secure.readApiKey('acc_a'), 'rk_live_1');
    expect(await secure.readRelaySecret('acc_b'), 'jar_secret_1');

    expect(progress.first, ('Alpha', 0, 2));
    expect(progress.last, ('Beta', 2, 2));
  });

  test('resume after a crash mid-upload: identical end state, no duplicates',
      () async {
    final (local, secure) = await _seedTwoBands();
    final db = FakeFirebaseFirestore();
    // The crashed run got as far as band A's doc and its session before
    // dying: flag set, some docs written, nothing wiped.
    await local.saveCloudUploadPending(_uid, ['acc_a', 'acc_b']);
    final bands = db.collection('users').doc(_uid).collection('bands');
    await bands.doc('acc_a').set({
      'name': 'Alpha',
      'createdAtMs': 1,
      'tipJar': _tipJar.toJson(),
      'bandSettings': const BandSettings(lastGoalMinor: 7500).toJson(),
      'updatedAtMs': 1,
    });
    await bands
        .doc('acc_a')
        .collection('sessions')
        .doc('sess_1')
        .set(_session().toJson());

    final migrator = CloudMigrator(local: local, secure: secure, db: db);
    expect(migrator.hasPendingUpload, isTrue);
    await migrator.uploadLocalBands(_uid);

    expect((await bands.get()).docs.map((d) => d.id), ['acc_a', 'acc_b']);
    expect((await bands.doc('acc_a').collection('sessions').get()).docs,
        hasLength(1),
        reason: 'doc ids are the stable local ids — a resume overwrites, '
            'never duplicates');
    expect((await bands.doc('acc_b').collection('relayTips').get()).docs,
        hasLength(1));
    expect(local.accountHasData('acc_a'), isFalse);
    expect(local.readAccountsRegistry()!.accounts, isEmpty);
    expect(migrator.hasPendingUpload, isFalse);
  });

  test('resume after a crash inside the local wipe does not re-upload the '
      'wiped bands — cloud bandSettings survive', () async {
    final (local, secure) = await _seedTwoBands();
    final db = FakeFirebaseFirestore();
    // The crashed run got past the commit point AND the wipe loop, but died
    // before the registry reset: everything is safely in the cloud, the
    // local blobs are gone, and both bands are still claimed by the flag.
    await local.saveCloudUploadPending(_uid, ['acc_a', 'acc_b']);
    final bands = db.collection('users').doc(_uid).collection('bands');
    await bands.doc('acc_a').set({
      'name': 'Alpha',
      'createdAtMs': 1,
      'tipJar': _tipJar.toJson(),
      'bandSettings': const BandSettings(lastGoalMinor: 7500).toJson(),
      'updatedAtMs': 1,
    });
    await bands.doc('acc_b').set({
      'name': 'Beta',
      'createdAtMs': 2,
      'relayJar': _relayJar.toJson(),
      'updatedAtMs': 1,
    });
    await local.wipeAccount('acc_a');
    await local.wipeAccount('acc_b');

    final migrator = CloudMigrator(local: local, secure: secure, db: db);
    await migrator.uploadLocalBands(_uid);

    final bandA = (await bands.doc('acc_a').get()).data()!;
    expect((bandA['bandSettings'] as Map)['lastGoalMinor'], 7500,
        reason: 'a wiped band re-read answers default settings — the upload '
            'must omit the absent blob, not merge defaults over the cloud');
    expect((bandA['tipJar'] as Map)['url'], 'https://buy.stripe.com/x');
    // The resume still finishes the crashed run's cleanup.
    final registry = local.readAccountsRegistry()!;
    expect(registry.accounts, isEmpty,
        reason: 'the registry reset the crash interrupted still happens');
    expect(migrator.hasPendingUpload, isFalse);
    expect(local.readActiveCloudBand(_uid), 'acc_a',
        reason: 'the cloud profile still opens on the migrated band');
  });

  test('resume still uploads a band that was only ever named — "no local data" '
      'is not proof it was already in the cloud', () async {
    final (local, secure) = await _seedTwoBands();
    // A third band the artist named and never configured: no jar, no settings,
    // no history. It holds no local data — and it has NOT been uploaded.
    final registry = local.readAccountsRegistry()!;
    await local.saveAccountsRegistry(AccountsRegistry(
      accounts: [
        ...registry.accounts,
        const BandAccount(id: 'acc_c', name: 'Gamma', createdAtMs: 3),
      ],
      activeId: registry.activeId,
    ));
    // The crashed run died inside the upload loop: the flag claims all three,
    // nothing is wiped yet, and Gamma never made it to the cloud.
    await local.saveCloudUploadPending(_uid, ['acc_a', 'acc_b', 'acc_c']);

    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);
    await migrator.uploadLocalBands(_uid);

    expect(local.accountHasData('acc_c'), isFalse,
        reason: 'the band this test is about holds no local data at all');
    final gamma = await db
        .collection('users')
        .doc(_uid)
        .collection('bands')
        .doc('acc_c')
        .get();
    expect(gamma.exists, isTrue,
        reason: 'skipping empty-looking bands on a resume would strand a band '
            'the artist named but had not configured yet');
    expect(gamma.data()!['name'], 'Gamma');
  });

  test('a locked keychain skips secrets but never the migration', () async {
    final (local, secure) = await _seedTwoBands();
    secure.failing = true;
    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);

    await migrator.uploadLocalBands(_uid);

    final bands = db.collection('users').doc(_uid).collection('bands');
    expect((await bands.doc('acc_a').get()).exists, isTrue);
    expect((await bands.doc('acc_a').collection('secrets').doc('v1').get())
        .exists, isFalse,
        reason: 'the secret stays local-only; the band still works here');
    expect((await bands.doc('acc_b').collection('secrets').doc('v1').get())
        .exists, isFalse);
    expect(local.readAccountsRegistry()!.accounts, isEmpty);
    expect(migrator.hasPendingUpload, isFalse);
  });

  test('a stale flag for a different uid is discarded and the upload starts '
      'fresh for the new one', () async {
    final (local, secure) = await _seedTwoBands();
    await local.saveCloudUploadPending('uid_old', ['acc_a']);
    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);

    await migrator.uploadLocalBands(_uid);

    final bands = db.collection('users').doc(_uid).collection('bands');
    expect((await bands.get()).docs.map((d) => d.id), ['acc_a', 'acc_b'],
        reason: 'BOTH bands go up — the old flag\'s band list must not '
            'constrain a fresh run for a new uid');
    expect(
        (await db.collection('users').doc('uid_old').collection('bands').get())
            .docs,
        isEmpty);
    expect(migrator.hasPendingUpload, isFalse);
  });

  test('a stale flag with nothing local left is simply cleared', () async {
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    await local.saveCloudUploadPending('uid_old', ['acc_a']);
    final db = FakeFirebaseFirestore();
    final migrator =
        CloudMigrator(local: local, secure: FakeSecureStore(), db: db);

    await migrator.uploadLocalBands(_uid);

    expect(migrator.hasPendingUpload, isFalse);
    expect(
        (await db.collection('users').doc(_uid).collection('bands').get()).docs,
        isEmpty);
  });

  test('resume after a crash between the local reset and the flag clear does '
      'not re-upload the fresh band', () async {
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    // An upload crashed under a build that still left the placeholder band
    // behind, and this build resumes it: whatever the registry holds now, only
    // the bands the crashed run CLAIMED are pre-sign-in data. (The boot sweep
    // takes the placeholder itself — it is a phantom like any other, #50.)
    await local.saveAccountsRegistry(const AccountsRegistry(
      accounts: [BandAccount(id: 'acc_fresh', name: '', createdAtMs: 9)],
      activeId: 'acc_fresh',
    ));
    await local.saveCloudUploadPending(_uid, ['acc_a', 'acc_b']);
    final db = FakeFirebaseFirestore();
    final migrator =
        CloudMigrator(local: local, secure: FakeSecureStore(), db: db);

    await migrator.uploadLocalBands(_uid);

    expect(migrator.hasPendingUpload, isFalse);
    expect(
        (await db.collection('users').doc(_uid).collection('bands').get()).docs,
        isEmpty,
        reason: 'the fresh band was never claimed by the crashed run — it is '
            'not pre-sign-in data to move');
    expect(local.readAccountsRegistry()!.accounts.single.id, 'acc_fresh',
        reason: 'the registry is left exactly as the finished run set it');
  });

  test('a REJECTED write is permanent: it throws with the reason, keeps the '
      'profiles, and does not promise a resume', () async {
    // #30: the migrator threw, the caller swallowed it, and the pending flag
    // stayed set — so every launch re-ran the identical doomed upload and
    // told the artist the same reassuring lie about it.
    final (local, secure) = await _seedTwoBands();
    final migrator =
        CloudMigrator(local: local, secure: secure, db: _rejectingDb());

    final failure = await migrator
        .uploadLocalBands(_uid)
        .then<Object?>((_) => null, onError: (Object e) => e);

    expect(failure, isA<CloudUploadException>());
    final e = failure! as CloudUploadException;
    expect(e.transient, isFalse);
    expect(e.toString(), contains('permanent'), reason: 'the log says why');
    // The flag is gone: a permanent failure re-armed forever is the bug.
    expect(migrator.hasPendingUpload, isFalse);
    // And nothing local was destroyed on the way out — the wipe lives past
    // the commit point, so the profiles are still here to try again with.
    expect(local.accountHasData('acc_a'), isTrue);
    expect(local.readRelayJar('acc_b'), isNotNull);
    expect(local.readAccountsRegistry()!.accounts, hasLength(2));
    // The account refused the first one and never heard of the second.
    for (final id in ['acc_a', 'acc_b']) {
      expect(local.accountHasToo(id), isFalse);
      expect(local.accountCopy(id).exists, isFalse);
    }
  });

  test('a move that ends early: only a band that was sent may be in the '
      'account', () async {
    final (local, secure) = await _seedTwoBands();
    var here = true;
    final migrator = CloudMigrator(
        local: local,
        secure: secure,
        db: FakeFirebaseFirestore(),
        accountHere: () => here);
    await expectLater(
        migrator.uploadLocalBands(_uid,
            // The first one has arrived, and the account leaves.
            onProgress: (_, done, _) => here = done == 0),
        throwsA(isA<CloudUploadException>()));
    await local.endCloudUpload(_uid);
    expect(local.accountCopy('acc_a').uses, contains('plink_1'));
    expect(local.accountHasToo('acc_a'), isTrue);
    expect(local.accountCopy('acc_b').exists, isFalse);
    expect(local.accountHasToo('acc_b'), isFalse);
  });

  test('a move of an older version that ends: every band may be in the '
      'account', () async {
    final (local, _) = await _seedTwoBands();
    await local.prefs.setString(
        'cloud_upload_pending_v1', '{"uid":"$_uid","bandIds":["acc_a"]}');
    await local.endCloudUpload(_uid);
    expect(local.accountCopy('acc_a').inDoubt('plink_1'), isTrue);
    expect(local.accountCopy('acc_b').exists, isFalse);
  });

  test('a move of an older version goes on: the account keeps the tip link it '
      'has got since', () async {
    final (local, secure) = await _seedTwoBands();
    final db = FakeFirebaseFirestore();
    final band = db.doc('users/$_uid/bands/acc_a');
    await band.set({
      'name': 'Alpha',
      'createdAtMs': 1,
      'tipJar': {..._tipJar.toJson(), 'paymentLinkId': 'plink_2'},
    });
    await local.prefs.setString(
        'cloud_upload_pending_v1', '{"uid":"$_uid","bandIds":["acc_a"]}');
    await CloudMigrator(local: local, secure: secure, db: db)
        .uploadLocalBands(_uid);
    expect(((await band.get()).data()!['tipJar'] as Map)['paymentLinkId'],
        'plink_2');
    expect(local.hasBand('acc_a'), isFalse);
  });

  test('a band stays when its secrets changed during the upload', () async {
    final (local, secure) = await _seedTwoBands();
    final db = _BusyDb(() async {
      await secure.writeApiKey('acc_a', 'rk_live_2');
    });
    final landOn = await CloudMigrator(local: local, secure: secure, db: db)
        .uploadLocalBands(_uid);
    expect(landOn, 'acc_b');
    expect(local.readActiveCloudBand(_uid), 'acc_b');
    final left = local.readAccountsRegistry()!;
    expect([for (final band in left.accounts) band.id], ['acc_a']);
    expect(left.activeId, 'acc_a');
    expect(local.readTipJar('acc_a'), isNotNull);
  });

  test('a band deleted during the upload does not come back', () async {
    final (local, secure) = await _seedTwoBands();
    final db = _BusyDb(() => local.removeBand('acc_a'));
    await CloudMigrator(local: local, secure: secure, db: db)
        .uploadLocalBands(_uid);
    expect(local.readAccountsRegistry()!.accounts, isEmpty);
    expect(local.readCloudUploadPending(), isNull);
  });

  test('a payment method removed here stays in the account', () async {
    final (local, secure) = await _seedTwoBands();
    final db = _BusyDb(() => local.clearRelayJar('acc_b'));
    final migrator = CloudMigrator(local: local, secure: secure, db: db);
    await migrator.uploadLocalBands(_uid);
    expect(local.hasBand('acc_b'), isTrue);

    await migrator.uploadLocalBands(_uid);
    final band = await db.doc('users/$_uid/bands/acc_b').get();
    expect((band.data()!['relayJar'] as Map)['jarId'], 'jar_1');
    expect(local.hasBand('acc_b'), isFalse);
  });

  group('a move that was cut off goes on:', () {
    const path = 'users/$_uid/bands/acc_b';

    /// The account has everything of both, and both are still here.
    Future<(LocalStore, FakeSecureStore, _BusyDb)> cutOff() async {
      final (local, secure) = await _seedTwoBands();
      final db = _BusyDb(() async => throw FirebaseException(
          plugin: 'cloud_firestore', code: 'unavailable'));
      await expectLater(
          CloudMigrator(local: local, secure: secure, db: db)
              .uploadLocalBands(_uid),
          throwsA(isA<CloudUploadException>()));
      expect(local.readCloudUploadPending(), isNotNull);
      return (local, secure, db);
    }

    /// Another phone sets up a new tip page in the account.
    Future<void> newPage(_BusyDb db) async {
      await db.doc(path).update({
        'name': 'Beta Moon',
        'relayJar': {..._relayJar.toJson(), 'jarId': 'jar_2'},
      });
      await db
          .doc('$path/secrets/v1')
          .set({'relaySecret': 'jar_secret_2'}, SetOptions(merge: true));
    }

    Future<Map<String, dynamic>> account(_BusyDb db) async => {
          ...(await db.doc(path).get()).data()!,
          ...(await db.doc('$path/secrets/v1').get()).data()!,
        };

    for (final (signOut, open) in [
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      test('the account keeps a new name and a new tip page'
          '${signOut ? ', also after a sign-out' : ''}'
          '${open ? ', with the account open' : ''}', () async {
        final (local, secure, db) = await cutOff();
        if (open) {
          final repo = FirestoreRepository(
              uid: _uid, db: db, local: local, resolveSecure: () => secure);
          addTearDown(repo.dispose);
          await pumpEventQueue();
          repo.accountHasData('acc_b');
          await pumpEventQueue();
        }
        await newPage(db);
        await pumpEventQueue();
        expect(await secure.readRelaySecret('acc_b'),
            open ? 'jar_secret_2' : 'jar_secret_1',
            reason: 'the open account keeps its own secret here');
        if (signOut) await local.endCloudUpload(_uid);
        // The sets and tips of this device still go up.
        await local.appendRelayHistory('acc_b', [
          Tip.relayTip(
            amountMinor: 900,
            currency: 'eur',
            method: TipMethod.revolut,
            ts: 1751500003000,
            serial: 1,
            relayId: 'r2',
          ),
        ]);
        await CloudMigrator(local: local, secure: secure, db: db)
            .uploadLocalBands(_uid);
        final band = await account(db);
        expect(band['name'], 'Beta Moon');
        expect((band['relayJar'] as Map)['jarId'], 'jar_2');
        expect(band['relaySecret'], 'jar_secret_2');
        expect((await db.collection('$path/relayTips').get()).docs,
            hasLength(2));
        expect(local.readAccountsRegistry()!.accounts, isEmpty);
      });
    }

    for (final replaced in [false, true]) {
      test('a secret that is still missing there goes '
          '${replaced ? 'to no page from another phone' : 'to its page'}',
          () async {
        final (local, secure) = await _seedTwoBands();
        await secure.deleteRelaySecret('acc_b');
        final db = _BusyDb(() async => throw FirebaseException(
            plugin: 'cloud_firestore', code: 'unavailable'));
        await CloudMigrator(local: local, secure: secure, db: db)
            .uploadLocalBands(_uid)
            .then((_) {}, onError: (_) {});
        expect(local.readSentDetails(_uid, 'acc_b')!.secret, isFalse);
        if (replaced) await newPage(db);
        await secure.writeRelaySecret('acc_b', 'jar_secret_1');
        await CloudMigrator(local: local, secure: secure, db: db)
            .uploadLocalBands(_uid);
        final band = await account(db);
        expect((band['relayJar'] as Map)['jarId'],
            replaced ? 'jar_2' : 'jar_1');
        expect(band['relaySecret'],
            replaced ? 'jar_secret_2' : 'jar_secret_1');
      });
    }

    for (final heard in [true, false]) {
      test('another account gets no page with the secret of another one'
          '${heard ? '' : ', also when the first never answered'}', () async {
        final (local, secure, db) = await cutOff();
        if (!heard) {
          // The upload arrived, and the app was closed before the answer.
          await local.forgetInAccount(_uid, 'acc_b');
          await local.noteSending(_uid, 'acc_b');
          // Another phone was faster than the next start here.
          await newPage(db);
        }
        final repo = FirestoreRepository(
            uid: _uid, db: db, local: local, resolveSecure: () => secure);
        addTearDown(repo.dispose);
        await pumpEventQueue();
        repo.accountHasData('acc_b');
        await pumpEventQueue();
        if (heard) await newPage(db);
        await pumpEventQueue();
        expect(await secure.readRelaySecret('acc_b'), 'jar_secret_2');

        await CloudMigrator(local: local, secure: secure, db: db)
            .uploadLocalBands('uid_2');
        final band = (await db.doc('users/uid_2/bands/acc_b').get()).data()!;
        final secrets =
            (await db.doc('users/uid_2/bands/acc_b/secrets/v1').get()).data();
        expect((band['relayJar'] as Map?)?['jarId'], isNull);
        expect(secrets?['relaySecret'], isNull);
        final ana = await account(db);
        expect((ana['relayJar'] as Map)['jarId'], 'jar_2');
        expect(ana['relaySecret'], 'jar_secret_2');
      });
    }

    test('a tip page removed here takes none from the account', () async {
      final (local, secure, db) = await cutOff();
      await newPage(db);
      await local.clearRelayJar('acc_b');
      await CloudMigrator(local: local, secure: secure, db: db)
          .uploadLocalBands(_uid);
      final band = await account(db);
      expect((band['relayJar'] as Map)['jarId'], 'jar_2');
      expect(band['relaySecret'], 'jar_secret_2');
    });

    test('a name changed here reaches the account', () async {
      final (local, secure, db) = await cutOff();
      await db.doc(path).update({'name': 'Beta Moon'});
      await local.saveAccountsRegistry(
          local.readAccountsRegistry()!.withRenamed('acc_b', 'Beta Sun'));
      await CloudMigrator(local: local, secure: secure, db: db)
          .uploadLocalBands(_uid);
      expect((await account(db))['name'], 'Beta Sun');
    });

    test('a set with a new goal takes no new name from the account', () async {
      final (local, secure, db) = await cutOff();
      await db.doc(path).update({'name': 'Beta Moon'});
      await local.saveBandSettings(
          'acc_b',
          local
              .readBandSettings('acc_b')
              .copyWith(lastGoalMinor: 900, lastGoalCurrency: 'nok'));
      await CloudMigrator(local: local, secure: secure, db: db)
          .uploadLocalBands(_uid);
      final band = await account(db);
      expect(band['name'], 'Beta Moon');
      final settings =
          BandSettings.fromJson((band['bandSettings'] as Map).cast());
      expect((settings.lastGoalMinor, settings.lastGoalCurrency), (900, 'nok'));
      expect(local.hasBand('acc_b'), isFalse);
    });

    for (var writes = 0; writes < 8; writes++) {
      test('a name saved here while a replaced page is taken off reaches the '
          'account (after $writes writes)', () async {
        final (local, secure, db) = await cutOff();
        final storage = _SlowStorage(SharedPreferencesStorePlatform.instance);
        final before = SharedPreferencesStorePlatform.instance;
        SharedPreferencesStorePlatform.instance = storage;
        addTearDown(() => SharedPreferencesStorePlatform.instance = before);
        storage.after = (writes, () => local.saveAccountsRegistry(
            local.readAccountsRegistry()!.withRenamed('acc_b', 'Beta Sun'))
            .ignore());
        await local.noteAccountCopy(_uid, 'acc_b',
            tipJar: null, links: const [], page: 'jar_2', confirmed: true);
        storage.after?.$2();
        await pumpEventQueue();
        expect(local.readRelayJar('acc_b'), isNull);

        await CloudMigrator(local: local, secure: secure, db: db)
            .uploadLocalBands(_uid);
        expect((await account(db))['name'], 'Beta Sun');
      });
    }

    test('a band deleted in the account goes up whole', () async {
      final (local, secure, db) = await cutOff();
      await db.doc('$path/secrets/v1').delete();
      await db.doc(path).delete();
      await CloudMigrator(local: local, secure: secure, db: db)
          .uploadLocalBands(_uid);
      final band = await account(db);
      expect(band['name'], 'Beta');
      expect(band['relaySecret'], 'jar_secret_1');
    });

    test('another account gets everything, and a deleted one is forgotten',
        () async {
      final (local, secure, db) = await cutOff();
      expect(local.readSentDetails(_uid, 'acc_b'), isNotNull);
      expect(local.readSentDetails('uid_2', 'acc_b'), isNull);
      await CloudMigrator(local: local, secure: secure, db: _OfflineDb())
          .uploadLocalBands('uid_2')
          .then((_) {}, onError: (_) {});
      await local.disownStripeLeftovers(_uid);
      expect(local.readSentDetails(_uid, 'acc_b'), isNull);
      expect(local.readSentDetails('uid_2', 'acc_b'), isNotNull);
      expect(db, isNotNull);
    });
  });

  test('the app ends while a band leaves the device: the account keeps what '
      'was changed there since, and nothing of the band stays here', () async {
    // After every write to the storage of the device.
    var writes = 0;
    for (var end = 0; end <= writes; end++) {
      final (local, secure) = await _seedTwoBands();
      final whole = SharedPreferencesStorePlatform.instance;
      final storage = _EndingStorage(whole);
      SharedPreferencesStorePlatform.instance = storage;
      final db = _BusyDb(() async => storage.left = end);
      await CloudMigrator(local: local, secure: secure, db: db)
          .uploadLocalBands(_uid);
      writes = storage.asked;

      // The next start has what the storage has.
      SharedPreferencesStorePlatform.instance = whole;
      SharedPreferences.resetStatic();
      final again = LocalStore(await SharedPreferences.getInstance());
      for (final id in ['acc_a', 'acc_b']) {
        await db.doc('users/$_uid/bands/$id').update({'name': 'Moon'});
      }
      await CloudMigrator(local: again, secure: secure, db: db)
          .uploadLocalBands(_uid);
      final a = (await db.doc('users/$_uid/bands/acc_a').get()).data()!;
      final b = (await db.doc('users/$_uid/bands/acc_b').get()).data()!;
      // With nothing pending any more there was nothing left to go on with.
      expect([a['name'], b['name']], ['Moon', 'Moon'], reason: 'end $end');
      expect(a['tipJar'], isNotNull, reason: 'end $end');
      expect(b['relayJar'], isNotNull, reason: 'end $end');
      expect(again.readAccountsRegistry()!.accounts, isEmpty,
          reason: 'end $end');
      expect(again.accountHasData('acc_a'), isFalse, reason: 'end $end');
      expect(again.accountHasData('acc_b'), isFalse, reason: 'end $end');
    }
    expect(writes, greaterThan(20));
  });

  test('an OFFLINE failure is transient: it throws, and the pending flag '
      'survives so the next boot really does resume', () async {
    final (local, secure) = await _seedTwoBands();
    final migrator =
        CloudMigrator(local: local, secure: secure, db: _OfflineDb());

    final failure = await migrator
        .uploadLocalBands(_uid)
        .then<Object?>((_) => null, onError: (Object e) => e);

    expect(failure, isA<CloudUploadException>());
    expect((failure! as CloudUploadException).transient, isTrue);
    // The one case where "it will resume" is true — so the flag stays, and
    // the local bands stay with it.
    expect(migrator.hasPendingUpload, isTrue);
    expect(local.readCloudUploadPending()!.bandIds, ['acc_a', 'acc_b']);
    expect(local.accountHasData('acc_a'), isTrue);
  });

  test('a fresh run with a selection moves only the ticked bands and leaves '
      'the rest local, untouched', () async {
    // The per-profile move: the artist ticked one of two local bands. The
    // ticked one goes up and is wiped locally; the unticked one is not
    // uploaded, not wiped, and stays in the registry exactly as it was. Before
    // the fix there was no way to say "just this one" — uploadLocalBands moved
    // the whole registry, all or nothing.
    final (local, secure) = await _seedTwoBands();
    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);

    final active =
        await migrator.uploadLocalBands(_uid, selectedBandIds: {'acc_a'});

    final bands = db.collection('users').doc(_uid).collection('bands');
    expect((await bands.get()).docs.map((d) => d.id), ['acc_a'],
        reason: 'only the ticked band reaches the cloud');
    expect(active, 'acc_a', reason: 'the app lands on a band that moved');
    // acc_a moved: local data wiped, out of the registry.
    expect(local.accountHasData('acc_a'), isFalse);
    // acc_b is the whole point — it was left behind, and it must be exactly
    // where it was: not in the cloud, still in the registry, data intact.
    expect((await bands.doc('acc_b').get()).exists, isFalse);
    final registry = local.readAccountsRegistry()!;
    expect(registry.accounts.map((b) => b.id), ['acc_b'],
        reason: 'an unticked profile stays local — nothing is deleted');
    expect(registry.activeId, 'acc_b',
        reason: 'the emptied slot re-points at a band that still exists');
    expect(local.readRelayJar('acc_b'), isNotNull);
    expect(local.readRelayHistory('acc_b'), hasLength(1),
        reason: 'the relay-tip archive — the only record of those tips '
            'anywhere — is untouched');
    expect(migrator.hasPendingUpload, isFalse);
  });

  test('a fresh run with an EMPTY selection moves nothing and loses nothing',
      () async {
    final (local, secure) = await _seedTwoBands();
    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);

    final active =
        await migrator.uploadLocalBands(_uid, selectedBandIds: <String>{});

    expect(active, isNull);
    expect(
        (await db.collection('users').doc(_uid).collection('bands').get()).docs,
        isEmpty);
    // Both bands are precisely where they started.
    expect(local.readAccountsRegistry()!.accounts.map((b) => b.id),
        ['acc_a', 'acc_b']);
    expect(local.accountHasData('acc_a'), isTrue);
    expect(local.readRelayJar('acc_b'), isNotNull);
    expect(migrator.hasPendingUpload, isFalse);
  });

  test('a resume ignores a later selection — the crashed run\'s flag governs',
      () async {
    // Selection is a FRESH-run affordance. Once a pending flag exists, the set
    // it recorded is the truth; a new pick must not narrow (or widen) a move
    // already half-committed, or a crash-resume could strand a band the first
    // run had claimed.
    final (local, secure) = await _seedTwoBands();
    await local.saveCloudUploadPending(_uid, ['acc_a', 'acc_b']);
    final db = FakeFirebaseFirestore();
    final migrator = CloudMigrator(local: local, secure: secure, db: db);

    await migrator.uploadLocalBands(_uid, selectedBandIds: {'acc_a'});

    expect(
        (await db.collection('users').doc(_uid).collection('bands').get())
            .docs
            .map((d) => d.id),
        ['acc_a', 'acc_b'],
        reason: 'the resume moves what the flag claims, not what a new pick '
            'says');
    expect(local.readAccountsRegistry()!.accounts, isEmpty);
    expect(migrator.hasPendingUpload, isFalse);
  });

  test('a band that lost its payment method here still counts as used in the '
      'account', () async {
    final (local, secure) = await _seedTwoBands();
    await local.clearRelayJar('acc_b');
    await secure.deleteRelaySecret('acc_b');
    await local.prefs.remove('relay_history_v1_acc_b');
    final db = FakeFirebaseFirestore();
    await CloudMigrator(local: local, secure: secure, db: db)
        .uploadLocalBands(_uid);

    final bands = db.collection('users').doc(_uid).collection('bands');
    expect((await bands.doc('acc_a').get()).data(),
        isNot(contains('hadPaymentMethod')));
    final repo = FirestoreRepository(
        uid: _uid, db: db, local: local, resolveSecure: () => secure);
    addTearDown(repo.dispose);
    await pumpEventQueue();
    repo.accountHasData('acc_b');
    await pumpEventQueue();
    expect(repo.accountHasData('acc_b'), isTrue);
  });
}
