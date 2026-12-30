import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';

/// TIP-78: once a day the tip page of every band of the open account gets what
/// the account's database has, so that a change that never reached it does not
/// stay lost.

const _maya = AuthUser(
    uid: 'uid_maya', kind: AccountKind.google, providers: [AccountKind.google]);
const _other = AuthUser(
    uid: 'uid_other', kind: AccountKind.google, providers: [AccountKind.google]);

final _amounts = SuggestedAmounts(currency: 'eur', amounts: [300, 700, 1500]);
const _songs = SongRequestSettings(
  enabled: true,
  defaultPriceMinor: 700,
  methods: ['revolut'],
  songs: [SongEntry(id: 'sng_a1', title: 'Wonderwall')],
  currency: 'eur',
);

final _dollars = _songs.copyWith(currency: 'usd');

Map<String, dynamic> _page(String jarId, {String currency = 'eur'}) => {
      'jarId': jarId,
      'tipUrl': 'https://tip.live.tips/t/$jarId',
      'artistName': 'Maya',
      'currency': currency,
      'revolutUsername': 'maya',
      'createdAtMs': 1,
    };

Map<String, dynamic> _band(
  String jarId, {
  String link = 'https://buy.stripe.com/now',
  String currency = 'eur',
  SongRequestSettings songs = _songs,
}) =>
    {
      'name': 'Maya',
      'createdAtMs': 1,
      'relayJar': _page(jarId, currency: currency),
      'tipJar': tipLink(link, currency: currency).toJson(),
      'bandSettings':
          BandSettings(suggestedAmounts: _amounts, songRequests: songs)
              .toJson(),
    };

class _Db extends FakeFirebaseFirestore {
  /// Runs when a transaction is saved, before the app hears of it.
  Future<void> Function()? saved;

  /// Holds back the server's answer to what the app has written.
  Completer<void>? answer;

  @override
  Future<void> waitForPendingWrites() async => answer?.future;

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
      {Duration timeout = const Duration(seconds: 30),
      int maxAttempts = 5}) async {
    final result = await super.runTransaction(transactionHandler,
        timeout: timeout, maxAttempts: maxAttempts);
    await saved?.call();
    return result;
  }
}

class _World {
  /// With [db] it is another device of the same account.
  _World([_Db? db]) : db = db ?? _Db();

  final _Db db;
  final secrets = <String, String>{};
  final auth = FakeAuthService(user: _maya);
  final Map<String, Map<String, dynamic> Function(Map<String, dynamic>)>
      routes = {};
  late final backend = FakeCallables(routes);

  /// Holds back the server's answer.
  Future<void> Function(String name, Map<String, dynamic> args)? before;
  late final LocalStore store;
  late final ProviderContainer container;

  DocumentReference<Map<String, dynamic>> band(String id,
          {AuthUser of = _maya}) =>
      db.doc('users/${of.uid}/bands/$id');

  FirestoreRepository get repo =>
      container.read(accountDataRepositoryProvider) as FirestoreRepository;

  StripeKeyController get keys => container.read(stripeKeyProvider.notifier);

  /// What the pages were told; connecting a page to its band is another matter.
  List<RelayCall> get told =>
      [for (final c in backend.calls) if (c.name != 'claimJar') c];

  List<String> get names => [for (final c in told) c.name];

  Future<void> start(Map<String, Map<String, dynamic>> bands,
      {Map<String, Map<String, dynamic>> others = const {}}) async {
    store = await seededStore();
    for (final (of, all) in [(_maya, bands), (_other, others)]) {
      for (final MapEntry(key: id, value: data) in all.entries) {
        await band(id, of: of).set(data);
        final jarId = (data['relayJar'] as Map?)?['jarId'];
        if (jarId == null) continue;
        secrets['${SecureStore.kRelaySecretBase}_$id'] = 'sec_$jarId';
      }
    }
    await store.saveActiveCloudBand(_maya.uid, bands.keys.first);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _maya.uid, name: 'Maya', kind: _maya.kind),
      AppAccount(id: _other.uid, name: 'Other', kind: _other.kind),
    ], activeAccountId: _maya.uid));
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore(secrets)),
      firestoreProvider.overrideWithValue(db),
      authServiceProvider.overrideWithValue(auth),
      deviceIdProvider.overrideWithValue('dev_a'),
      relayClientProvider.overrideWith((ref) => RelayClient(
          auth: ref.watch(relayAuthProvider),
          invoke: (name, args) async {
            final answer = await backend.call(name, args);
            await before?.call(name, args);
            return answer;
          })),
    ]);
    addTearDown(container.dispose);
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: RelayKeepalive(
        child: Consumer(builder: (context, ref, _) {
          ref.watch(relayLinkNoticeProvider);
          return const SizedBox();
        }),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> comeBack(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  Future<void> aDayLater(String bandId) => store.writeRelaySeenAt(
      bandId,
      DateTime.now()
          .subtract(const Duration(hours: 25))
          .millisecondsSinceEpoch);
}

// A document with a change of this device that the server has not taken yet.
// Implementing the sealed class is deliberate, like fake_cloud_firestore's own
// fakes.
// ignore: subtype_of_sealed_class
class _Unsent extends Fake
    implements DocumentSnapshot<Map<String, dynamic>> {
  _Unsent(this._inner);
  final DocumentSnapshot<Map<String, dynamic>> _inner;

  @override
  Map<String, dynamic>? data() => _inner.data();

  @override
  SnapshotMetadata get metadata => _Pending();
}

class _Pending extends Fake implements SnapshotMetadata {
  @override
  bool get hasPendingWrites => true;
  @override
  bool get isFromCache => false;
}

Map<String, dynamic> _gone(Map<String, dynamic> args) =>
    args['jarId'] == 'jar_new'
        ? const {}
        : throw FakeFunctionsException('not-found');

Map<String, dynamic> _newPage(Map<String, dynamic> _) => {
      'jarId': 'jar_new',
      'secret': 'sec_new',
      'tipUrl': 'https://tip.live.tips/t/jar_new',
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every band of the open account, once a day, and no other '
      'account', (tester) async {
    final w = _World();
    await w.start(
      {'band_a': _band('jar_a'), 'band_b': _band('jar_b')},
      others: {'band_x': _band('jar_x')},
    );
    await w.open(tester);

    expect(w.told, hasLength(4));
    for (final (id, jarId) in [('band_a', 'jar_a'), ('band_b', 'jar_b')]) {
      final profile = w.told.singleWhere(
          (c) => c.name == 'updateJarProfile' && c.args['jarId'] == jarId);
      expect(profile.args['secret'], 'sec_$jarId');
      expect((profile.args['profile'] as Map)['methods'], {
        'stripeUrl': 'https://buy.stripe.com/now',
        'revolutUsername': 'maya',
      });
      expect(profile.args['stripeLinkCurrency'], 'eur');
      expect(profile.args['suggestedAmounts'], _amounts.toJson());
      final songs = w.told.singleWhere(
          (c) => c.name == 'setJarRequests' && c.args['jarId'] == jarId);
      expect(songs.args['config'], requestsConfigWire(_songs,
          page: RelayJar.fromJson(_page(jarId))));
      expect(songs.args.keys, unorderedEquals(['jarId', 'secret', 'config']),
          reason: 'a running set keeps its queue, and its open requests');
      expect(w.store.readRelaySeenAt(id), isNotNull);
    }

    await w.comeBack(tester);
    expect(w.told, hasLength(4));

    await w.aDayLater('band_b');
    await w.comeBack(tester);
    expect([for (final c in w.told.skip(4)) c.args['jarId']],
        ['jar_b', 'jar_b']);
  });

  testWidgets('a profile that is only on this phone keeps its page, too, while '
      'an account is open', (tester) async {
    final w = _World();
    w.routes['updateJarProfile'] =
        (args) => args['jarId'] == 'jar_here' ? _gone(args) : const {};
    w.routes['createJar'] = _newPage;
    await w.start({'band_a': _band('jar_a')});
    await w.store.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: 'band_here', name: 'Luna Ray', createdAtMs: 1),
    ], activeId: 'band_here'));
    await w.store.saveRelayJar(
        'band_here', RelayJar.fromJson(_page('jar_here')));
    await w.container
        .read(secureStoreProvider)
        .writeRelaySecret('band_here', 'sec_jar_here');
    await w.open(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(w.store.readRelaySeenAt('band_a'), isNotNull);
    expect(w.store.readRelaySeenAt('band_here'), isNotNull);
    expect(w.store.readRelayJar('band_here')?.jarId, 'jar_new');
    expect((await w.band('band_here').get()).exists, isFalse);
    expect(w.container.read(appStateProvider).accountId, 'band_a');
  });

  testWidgets('a band that switched its songs off: the page offers none, '
      'whatever number the price was left at', (tester) async {
    final w = _World();
    await w.start({
      'band_a': _band('jar_a',
          songs: const SongRequestSettings(defaultPriceMinor: 1)),
    });
    await w.open(tester);
    expect(w.backend.argsFor('setJarRequests')['config'], kNoSongsWire);
  });

  testWidgets('song requests are on without a song: the page offers none, and '
      'the refresh is done for the day', (tester) async {
    final w = _World();
    await w.start({
      'band_a': _band('jar_a',
          songs: const SongRequestSettings(enabled: true, currency: 'eur')),
    });
    await w.open(tester);
    expect(w.backend.argsFor('setJarRequests')['config'], kNoSongsWire);
    expect(w.store.readRelaySeenAt('band_a'), isNotNull);
  });

  testWidgets('songs that nobody can pay for go off the page with the refresh',
      (tester) async {
    final w = _World();
    await w.start({
      'band_a': _band('jar_a', songs: _songs.copyWith(methods: const [])),
    });
    await w.open(tester);
    expect(w.backend.argsFor('setJarRequests')['config'], kNoSongsWire);
  });

  testWidgets('the day counts only when the songs arrived, too',
      (tester) async {
    final w = _World();
    w.routes['setJarRequests'] =
        (_) => throw FakeFunctionsException('unavailable');
    await w.start({'band_a': _band('jar_a')});
    await w.open(tester);
    expect(w.names, ['updateJarProfile', 'setJarRequests']);
    expect(w.store.readRelaySeenAt('band_a'), isNull);

    w.routes.remove('setJarRequests');
    await w.comeBack(tester);
    expect(w.names.skip(2), ['updateJarProfile', 'setJarRequests']);
    expect(w.store.readRelaySeenAt('band_a'), isNotNull);
  });

  group('only what the account\'s database has confirmed', () {
    for (final what in ['band_a', 'v1']) {
      testWidgets('nothing while ${what == 'v1' ? 'the secret' : 'the band'} '
          'has an unsent change', (tester) async {
        final w = _World();
        await w.start({'band_a': _band('jar_a')});
        w.repo.serverDocOverride = (doc) async {
          final snap = await doc.get();
          return doc.id == what ? _Unsent(snap) : snap;
        };
        await w.open(tester);
        expect(w.told, isEmpty);
        expect(w.store.readRelaySeenAt('band_a'), isNull);

        w.repo.serverDocOverride = null;
        await w.comeBack(tester);
        expect(w.names, ['updateJarProfile', 'setJarRequests']);
      });
    }

    testWidgets('it waits for a change once, and not for long', (tester) async {
      final w = _World();
      await w.start({'band_a': _band('jar_a')});
      var asked = 0;
      w.repo.serverDocOverride = (doc) async {
        if (doc.id == 'band_a') asked++;
        return _Unsent(await doc.get());
      };
      w.db.answer = Completer<void>();
      await w.open(tester);
      expect(asked, 1);
      var turn = false;
      unawaited(w.keys
          .changeTipPage(w.repo, 'band_a', (_, _, _) async => turn = true));
      await tester.pump(const Duration(seconds: 4));
      expect(turn, isFalse);
      await tester.pump(const Duration(seconds: 2));
      expect(turn, isTrue);
      expect(asked, 1);
      expect(w.told, isEmpty);
      expect(w.store.readRelaySeenAt('band_a'), isNull);
    });

    testWidgets('nothing without an answer', (tester) async {
      final w = _World();
      await w.start({'band_a': _band('jar_a')});
      w.repo.serverDocOverride = (_) => Completer<Never>().future;
      await w.open(tester);
      await tester.pump(const Duration(seconds: 10));
      expect(w.told, isEmpty);

      // And the band's other changes do not wait any longer.
      var turn = false;
      await w.keys
          .changeTipPage(w.repo, 'band_a', (_, _, _) async => turn = true);
      expect(turn, isTrue);
    });

    testWidgets('and not an older copy on the device', (tester) async {
      final w = _World();
      await w.start({'band_a': _band('jar_a')});
      w.repo;
      await tester.pumpAndSettle();
      w.repo.applyBandsSnapshot(
          {'band_a': _band('jar_a', link: 'https://buy.stripe.com/old')},
          fromCache: false);
      await w.open(tester);
      expect(
          ((w.backend.argsFor('updateJarProfile')['profile'] as Map)['methods']
              as Map)['stripeUrl'],
          'https://buy.stripe.com/now');
    });
  });

  testWidgets('it waits for the change that is under way, and sends what that '
      'one left', (tester) async {
    final w = _World();
    await w.start({'band_a': _band('jar_a')});
    w.container.read(appStateProvider);
    await tester.pumpAndSettle();
    final go = Completer<void>();
    final change = w.keys.changeTipPage(w.repo, 'band_a', (_, _, _) async {
      await go.future;
      await w.repo
          .saveTipJar('band_a', tipLink('https://buy.stripe.com/newer'));
    });
    await w.open(tester);
    expect(w.told, isEmpty);

    go.complete();
    await change;
    await tester.pumpAndSettle();
    expect(
        ((w.backend.argsFor('updateJarProfile')['profile'] as Map)['methods']
            as Map)['stripeUrl'],
        'https://buy.stripe.com/newer');
  });

  testWidgets('a currency change that broke off: no song at an old number in '
      'the new currency', (tester) async {
    final w = _World();
    await w.start({'band_a': _band('jar_a', currency: 'sek')});
    await w.open(tester);
    expect(
        (w.backend.argsFor('updateJarProfile')['profile'] as Map)['currency'],
        'sek');
    expect(w.backend.argsFor('setJarRequests')['config'], kNoSongsWire);
  });

  testWidgets('another account is opened on the way: nothing more is sent',
      (tester) async {
    final w = _World();
    w.routes['updateJarProfile'] = (args) {
      if (args['jarId'] == 'jar_a') {
        w.auth.nextUser = _other;
        unawaited(w.container
            .read(authControllerProvider.notifier)
            .signInWithGoogle());
      }
      return const {};
    };
    await w.start(
      {'band_a': _band('jar_a'), 'band_b': _band('jar_b')},
      others: {'band_x': _band('jar_x')},
    );
    await w.open(tester);
    await tester.pumpAndSettle();
    expect([
      for (final c in w.told) (c.name, c.args['jarId']),
    ], [
      ('updateJarProfile', 'jar_a'),
      ('updateJarProfile', 'jar_x'),
      ('setJarRequests', 'jar_x'),
    ]);
  });

  group('the page is gone', () {
    testWidgets('and the band still has it: it gets a new one, with its songs',
        (tester) async {
      final w = _World();
      w.routes
        ..['updateJarProfile'] = _gone
        ..['createJar'] = _newPage;
      await w.start({'band_a': _band('jar_a')});
      await w.open(tester);

      final band = (await w.band('band_a').get()).data()!;
      expect((band['relayJar'] as Map)['jarId'], 'jar_new');
      final secret = await w.band('band_a').collection('secrets').doc('v1').get();
      expect(secret.data()!['relaySecret'], 'sec_new');
      expect(await w.repo.readRelaySecret('band_a'), 'sec_new');
      final app = w.container.read(appStateProvider);
      expect((app.relayJar?.jarId, app.relaySecret), ('jar_new', 'sec_new'));
      expect(w.container.read(relayLinkNoticeProvider),
          'https://tip.live.tips/t/jar_a');
      expect(w.backend.argsFor('createJar')['suggestedAmounts'],
          _amounts.toJson());
      expect(w.told.last.name, 'setJarRequests');
      expect(w.told.last.args['jarId'], 'jar_new');
      expect(w.store.readRelaySeenAt('band_a'), isNotNull);
    });

    for (final mode in QrMode.values) {
      testWidgets('and it was for cards alone: the new one, too, and the switch '
          'stays as it was (${mode.name})', (tester) async {
        final w = _World();
        w.routes
          ..['updateJarProfile'] = _gone
          ..['createJar'] = _newPage;
        await w.start({
          'band_a': {
            ..._band('jar_a'),
            'relayJar': _page('jar_a')..remove('revolutUsername'),
            'bandSettings': BandSettings(qrMode: mode).toJson(),
          },
        });
        await w.open(tester);
        final app = w.container.read(appStateProvider);
        expect(app.relayJar?.jarId, 'jar_new');
        expect(app.hasCardOnlyPage, isTrue);
        expect(app.effectiveQrMode, mode);
        expect(
            (w.backend.argsFor('createJar')['profile'] as Map)['methods'],
            {'stripeUrl': 'https://buy.stripe.com/now'});
        expect(w.container.read(relayLinkNoticeProvider),
            'https://tip.live.tips/t/jar_a');
      });
    }

    testWidgets('because another device replaced it: that page stays, and none '
        'is left over', (tester) async {
      final w = _World();
      w.routes
        ..['updateJarProfile'] = _gone
        ..['createJar'] = (args) {
          unawaited(w.band('band_a').set(
              {'relayJar': _page('jar_theirs')}, SetOptions(merge: true)));
          return _newPage(args);
        };
      await w.start({'band_a': _band('jar_a')});
      await w.open(tester);

      final band = (await w.band('band_a').get()).data()!;
      expect((band['relayJar'] as Map)['jarId'], 'jar_theirs');
      expect(w.backend.argsFor('deleteJar')['jarId'], 'jar_new');
      expect(await w.repo.readRelaySecret('band_a'), isNot('sec_new'));
      expect(w.container.read(relayLinkNoticeProvider), isNull);
      expect(w.store.readRelaySeenAt('band_a'), isNull);
    });

    for (final code in ['permission-denied', 'unauthenticated']) {
      testWidgets('a refusal ($code) is no such thing: the QR code still works',
          (tester) async {
        final w = _World();
        w.routes['updateJarProfile'] =
            (_) => throw FakeFunctionsException(code);
        await w.start({'band_a': _band('jar_a')});
        await w.open(tester);
        expect(w.names, ['updateJarProfile']);
        expect(w.store.readRelaySeenAt('band_a'), isNull);
      });
    }
  });

  group('another device changes the band meanwhile', () {
    /// The currencies the page was told, one after the other.
    List<Object?> currencies(_World w) => [
          for (final call in w.told)
            if (call.name == 'updateJarProfile')
              (call.args['profile'] as Map)['currency'],
        ];

    String linkOf(RelayCall call) => ((call.args['profile'] as Map)['methods']
        as Map)['stripeUrl'] as String;

    testWidgets('the page ends with what the band has', (tester) async {
      final w = _World();
      var first = true;
      w.routes['updateJarProfile'] = (_) {
        // The other device has told the page already, and this comes after it.
        if (first) {
          unawaited(w.band('band_a').set({
            'tipJar': tipLink('https://buy.stripe.com/newer').toJson(),
          }, SetOptions(merge: true)));
        }
        first = false;
        return const {};
      };
      await w.start({'band_a': _band('jar_a')});
      await w.open(tester);
      expect(linkOf(w.told.lastWhere((c) => c.name == 'updateJarProfile')),
          'https://buy.stripe.com/newer');
      expect(w.names, [
        for (var i = 0; i < 2; i++) ...['updateJarProfile', 'setJarRequests'],
      ]);
      expect(w.store.readRelaySeenAt('band_a'), isNotNull);
    });

    testWidgets('and its band arrives after the refresh was done: the page '
        'does not stay in the old currency', (tester) async {
      final w = _World();
      await w.start({'band_a': _band('jar_a', currency: 'usd', songs: _dollars)});
      // The other device has told the page the kroner already. The band
      // follows, because no song may be sold for the old number in between.
      await w.open(tester);
      expect(currencies(w), ['usd']);
      expect(w.store.readRelaySeenAt('band_a'), isNotNull);

      await w.band('band_a').set(_band('jar_a',
          currency: 'nok', songs: _dollars.copyWith(enabled: false)));
      await tester.pumpAndSettle();
      expect(currencies(w), ['usd', 'nok']);
      expect(w.told.last.name, 'setJarRequests');
      expect(w.told.last.args['config'], kNoSongsWire);

      // Once is enough, whatever else happens to the band.
      await w.band('band_a').set({'updatedAtMs': 3}, SetOptions(merge: true));
      await tester.pumpAndSettle();
      expect(currencies(w), ['usd', 'nok']);
    });

    testWidgets('long after the refresh: that device has told the page',
        (tester) async {
      final w = _World();
      await w.start({'band_a': _band('jar_a', currency: 'usd', songs: _dollars)});
      await w.open(tester);
      await w.store.writeRelaySeenAt(
          'band_a',
          DateTime.now()
              .subtract(const Duration(hours: 1))
              .millisecondsSinceEpoch);
      await w.band('band_a').set(_band('jar_a', currency: 'nok'));
      await tester.pumpAndSettle();
      expect(currencies(w), ['usd']);
    });

    testWidgets('again and again: it gives up for now, and the day does not '
        'count', (tester) async {
      final w = _World();
      var n = 0;
      w.routes['updateJarProfile'] = (_) {
        unawaited(w.band('band_a').set({
          'tipJar': tipLink('https://buy.stripe.com/${n++}').toJson(),
        }, SetOptions(merge: true)));
        return const {};
      };
      await w.start({'band_a': _band('jar_a')});
      await w.open(tester);
      expect(n, inInclusiveRange(2, 5));
      expect(w.store.readRelaySeenAt('band_a'), isNull);
    });
  });

  group('this device gives the band another currency:', () {
    Object? currency(RelayCall call) =>
        (call.args['profile'] as Map)['currency'];
    List<Object?> currencies(_World w) => [
          for (final call in w.told)
            if (call.name == 'updateJarProfile') currency(call),
        ];
    Future<void> kroner(_World w) => w.keys.saveDetails(
        name: 'Maya', currency: 'nok', thankYouMessage: 'Thanks');
    Map<String, dynamic> dollars(SongRequestSettings songs) =>
        _band('jar_a', currency: 'usd', songs: songs)..remove('tipJar');

    for (final (what, songs) in [
      ('with songs', _dollars),
      ('without songs', const SongRequestSettings()),
    ]) {
      testWidgets('$what: the page is told again once the account has it',
          (tester) async {
        final w = _World();
        await w.start({'band_a': dollars(songs)});
        await w.open(tester);
        w.backend.calls.clear();

        final answer = w.db.answer = Completer<void>();
        await kroner(w);
        await tester.pumpAndSettle();
        final before = currencies(w).length;
        expect(w.store.readRelaySeenAt('band_a'), isNull,
            reason: 'the app can be closed before the account answers');

        answer.complete();
        await tester.pumpAndSettle();
        expect(currencies(w).skip(before), ['nok']);
        expect(w.told.last.args['config'], kNoSongsWire);
        expect(w.store.readRelaySeenAt('band_a'), isNotNull);
      });
    }

    testWidgets('another one refreshes the page meanwhile: it ends in the new '
        'currency, and the two are done with it', (tester) async {
      final phone = _World();
      final tablet = _World(phone.db);
      Object? page;
      for (final w in [phone, tablet]) {
        w.routes['updateJarProfile'] = (args) {
          page = (args['profile'] as Map)['currency'];
          return const {};
        };
        await w.start({'band_a': dollars(_dollars)});
      }
      await phone.open(tester);
      final old = (await phone.band('band_a').get()).data()!;
      final server = phone.db.doc('users/before/bands/band_a');
      await server.set(old);

      // The tablet hears nothing of the change until the account has it.
      tablet.repo.serverDocOverride =
          (doc) => doc.path == phone.band('band_a').path
              ? server.get()
              : doc.get();
      final answer = phone.db.answer = Completer<void>();
      await kroner(phone);
      await tester.pumpAndSettle();
      expect(page, 'nok');
      final band = await tablet.repo.fetchTipPage('band_a');
      await tablet.container.read(relayClientProvider).updateJar(
          jar: band.page!,
          secret: 'sec_jar_a',
          artistName: 'Maya',
          message: null);
      expect(page, 'usd');

      answer.complete();
      await tester.pumpAndSettle();
      expect(page, 'nok');

      // The tablet hears of it now.
      tablet.repo.serverDocOverride = null;
      await tablet.open(tester);
      expect(page, 'nok');
      final said = (phone.told.length, tablet.told.length);
      for (var i = 0; i < 5; i++) {
        await phone.band('band_a').set({'updatedAtMs': i},
            SetOptions(merge: true));
        await tester.pump(const Duration(minutes: 1));
        await tester.pumpAndSettle();
      }
      expect((phone.told.length, tablet.told.length), said);
    });
  });

  group('another device changed a price while this one had no network', () {
    /// The price of the songs, as the page was told it.
    List<Object?> prices(_World w) => [
          for (final call in w.told)
            if (call.name == 'setJarRequests')
              (call.args['config'] as Map)['defaultPriceMinor'],
        ];

    /// The day's refresh was done an hour ago.
    Future<_World> world(WidgetTester tester) async {
      final w = _World();
      await w.start({'band_a': _band('jar_a')});
      await w.open(tester);
      await w.store.writeRelaySeenAt(
          'band_a',
          DateTime.now()
              .subtract(const Duration(hours: 1))
              .millisecondsSinceEpoch);
      w.backend.calls.clear();
      return w;
    }

    Future<void> theirs(_World w) => w.band('band_a').update(
        {'bandSettings.songRequests.defaultPriceMinor': 900});

    testWidgets('and the news of it comes before the songs are sent: once is '
        'enough', (tester) async {
      final w = await world(tester);
      await theirs(w);
      await tester.pumpAndSettle();
      await w.keys.publishSongs(w.repo, 'band_a');
      await tester.pumpAndSettle();
      expect(prices(w), [900]);
    });

    testWidgets('and the news of it comes while the songs are sent: the page '
        'does not keep the old price', (tester) async {
      final w = await world(tester);
      w.routes['setJarRequests'] = (_) {
        if (prices(w).length == 1) unawaited(theirs(w));
        return const {};
      };
      await w.keys.publishSongs(w.repo, 'band_a');
      await tester.pumpAndSettle();
      expect(prices(w), [700, 900]);
      expect(w.store.readRelaySeenAt('band_a'), isNotNull);

      // It is not told again and again.
      await w.band('band_a').set({'updatedAtMs': 3}, SetOptions(merge: true));
      await w.comeBack(tester);
      expect(prices(w), [700, 900]);
    });

    testWidgets('and the news of it comes long after the songs were sent: the '
        'account is asked', (tester) async {
      final w = await world(tester);
      // Only the server has it.
      final late = w.db.doc('users/late/bands/band_a');
      await late.set((await w.band('band_a').get()).data()!);
      await late.update({'bandSettings.songRequests.defaultPriceMinor': 900});
      w.repo.serverDocOverride =
          (doc) => doc.path == w.band('band_a').path ? late.get() : doc.get();
      await w.keys.publishSongs(w.repo, 'band_a');
      await tester.pumpAndSettle();
      expect(prices(w), [700, 900]);
      expect(w.repo.readBandSettings('band_a').songRequests.defaultPriceMinor,
          700);

      w.repo.serverDocOverride = null;
      await theirs(w);
      await tester.pumpAndSettle();
      expect(prices(w), [700, 900]);
    });

    testWidgets('and the account does not answer: the page gets it when the '
        'app is opened the next time', (tester) async {
      final w = await world(tester);
      w.repo.serverDocOverride = (_) async =>
          throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      await w.keys.publishSongs(w.repo, 'band_a');
      await tester.pumpAndSettle();
      expect(prices(w), [700]);
      expect(w.store.readRelaySeenAt('band_a'), isNull);

      await theirs(w);
      w.repo.serverDocOverride = null;
      await w.comeBack(tester);
      expect(prices(w), [700, 900]);
    });

    testWidgets('nobody did: the songs are sent once', (tester) async {
      final w = await world(tester);
      await w.keys.publishSongs(w.repo, 'band_a');
      await tester.pumpAndSettle();
      expect(prices(w), [700]);
    });
  });

  testWidgets('a save of the artist waits for one page at most, and for no '
      'songs', (tester) async {
    final w = _World();
    final bands = ['band_a', 'band_b', 'band_c', 'band_d'];
    await w.start({for (final id in bands) id: _band('jar_$id')});
    final answer = Completer<void>();
    w.before = (name, args) async {
      if (name == 'updateJarProfile') await answer.future;
    };
    await w.open(tester);
    // News from the account while the first page does not answer.
    for (final id in bands) {
      await w.band(id).set({'updatedAtMs': 2}, SetOptions(merge: true));
      await tester.pumpAndSettle();
    }
    List<String>? before;
    final save = w.keys.changeTipPage(
        w.repo, 'band_a', (_, _, _) async => before = [...w.names]);
    await tester.pumpAndSettle();
    expect(before, isNull);

    answer.complete();
    await save;
    expect(before, ['updateJarProfile']);

    // And afterwards every page gets everything.
    await tester.pumpAndSettle();
    for (final id in bands) {
      expect(w.told.where((c) => c.args['jarId'] == 'jar_$id').last.name,
          'setJarRequests');
      expect(w.store.readRelaySeenAt(id), isNotNull);
    }
  });

  testWidgets('the account has the new page, but its answer is lost: the '
      'artist still hears that the old link is dead', (tester) async {
    final w = _World();
    w.routes
      ..['updateJarProfile'] = _gone
      ..['createJar'] = _newPage;
    w.db.saved = () async => throw FirebaseException(
        plugin: 'cloud_firestore', code: 'unavailable');
    await w.start({'band_a': _band('jar_a')});
    await w.open(tester);
    w.db.saved = null;
    await w.comeBack(tester);
    expect(w.container.read(appStateProvider).relayJar?.jarId, 'jar_new');
    expect(w.container.read(relayLinkNoticeProvider),
        'https://tip.live.tips/t/jar_a');

    // Once.
    await w.container.read(appStateProvider.notifier).dismissRelayLinkNotice();
    await w.comeBack(tester);
    expect(w.container.read(relayLinkNoticeProvider), isNull);
  });

  testWidgets('another account is opened right after the page was replaced: '
      'its songs do not go out in the name of that one', (tester) async {
    final w = _World();
    w.routes
      ..['updateJarProfile'] = _gone
      ..['createJar'] = _newPage;
    w.db.saved = () async {
      w.db.saved = null;
      w.auth.nextUser = _other;
      await w.container.read(authControllerProvider.notifier).signInWithGoogle();
    };
    await w.start({'band_a': _band('jar_a')});
    await w.open(tester);
    expect(((await w.band('band_a').get()).data()!['relayJar'] as Map)['jarId'],
        'jar_new');
    expect(w.names, ['updateJarProfile', 'createJar']);
    expect(w.store.readRelaySeenAt('band_a'), isNull);
  });

  testWidgets('"New tip page link": songs that did not reach the new page are '
      'sent again', (tester) async {
    final w = _World();
    await w.start({'band_a': _band('jar_a')});
    await w.open(tester);
    w.backend.calls.clear();

    w.routes
      ..['createJar'] = _newPage
      ..['setJarRequests'] =
          (_) => throw FakeFunctionsException('unavailable');
    await w.keys
        .replaceTipPage(w.repo, 'band_a', w.container.read(relayClientProvider));
    await tester.pumpAndSettle();
    w.routes.remove('setJarRequests');
    w.backend.calls.clear();

    await w.comeBack(tester);
    expect(w.names, ['updateJarProfile', 'setJarRequests']);
    expect(w.told.last.args['jarId'], 'jar_new');
    expect((w.told.last.args['config'] as Map)['enabled'], isTrue);
  });

  testWidgets('a new card link that did not reach the page is sent when the '
      'app is opened the next time', (tester) async {
    final w = _World();
    await w.start({'band_a': _band('jar_a')});
    await w.open(tester);
    w.routes['updateJarProfile'] =
        (_) => throw FakeFunctionsException('unavailable');
    await w.repo.saveTipJar('band_a', tipLink('https://buy.stripe.com/newer'));
    await w.keys.followTipLink(w.repo, 'band_a');
    w.routes.clear();
    w.backend.calls.clear();

    await w.comeBack(tester);
    expect(
        ((w.backend.argsFor('updateJarProfile')['profile'] as Map)['methods']
            as Map)['stripeUrl'],
        'https://buy.stripe.com/newer');
  });

  testWidgets('without an account the check waits in the same line',
      (tester) async {
    final w = _World();
    await w.start({'band_a': _band('jar_a')});
    await w.container
        .read(accountsDirectoryProvider.notifier)
        .setActive(kLocalAccountId);
    w.auth.user = null;
    await w.store.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: 'band_l', name: 'L', createdAtMs: 1),
    ], activeId: 'band_l'));
    await w.store.saveRelayJar('band_l', RelayJar.fromJson(_page('jar_l')));
    await w.container
        .read(secureStoreProvider)
        .writeRelaySecret('band_l', 'sec_jar_l');
    final go = Completer<void>();
    final repo = w.container.read(accountDataRepositoryProvider);
    final change =
        w.keys.changeTipPage(repo, 'band_l', (_, _, _) => go.future);
    await w.open(tester);
    expect(w.told, isEmpty);
    go.complete();
    await change;
    await tester.pumpAndSettle();
    expect([for (final c in w.told) c.args['jarId']], everyElement('jar_l'));
    expect(w.names, isNotEmpty);
  });
}
