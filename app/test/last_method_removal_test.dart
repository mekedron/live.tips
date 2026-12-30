import 'package:cloud_firestore/cloud_firestore.dart'
    show FieldValue, FirebaseException;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';

const _band = kTestAccountId;
const _jarId = 'jar_foxes';
const _secret = 'sec_foxes';
const _google = AuthUser(
    uid: 'uid_google',
    kind: AccountKind.google,
    providers: [AccountKind.google]);

const _page = RelayJar(
  jarId: _jarId,
  tipUrl: 'https://tip.live.tips/t/$_jarId',
  artistName: 'The Foxes',
  currency: 'gbp',
  monzoUsername: 'neonfoxes',
  createdAtMs: 1,
);

const _songs = BandSettings(
  songRequests: SongRequestSettings(
    enabled: true,
    defaultPriceMinor: 700,
    methods: ['monzo'],
    songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
    currency: 'gbp',
  ),
);

/// Deletions and changes as `authorizeJar` in firebase/functions/src/jars.ts
/// decides them: a page that is gone is `not-found`, and else the secret or the owner counts.
class _Server {
  _Server(this.auth);

  final FakeAuthService auth;
  bool offline = false;

  /// This device can read the page.
  bool claimed = false;
  String? broken;

  /// The server does not take the sign-in of a claim just now.
  bool signInRefused = false;

  /// Page id to the secret it takes and its owner.
  final pages = <String, ({String secret, String? owner})>{};

  late final backend = FakeCallables({
    'deleteJar': (args) {
      _authorize(args);
      pages.remove(args['jarId']);
      return const {'ok': true};
    },
    'setJarRequests': (args) {
      _authorize(args);
      offered = ((args['config'] as Map?)?['songs'] as List?)?.length;
      return const {'ok': true};
    },
    'createJar': (args) {
      if (offline) throw Exception('Failed host lookup');
      pages['jar_new'] = (secret: 'sec_new', owner: null);
      made = args['profile'] as Map;
      return const {
        'jarId': 'jar_new',
        'secret': 'sec_new',
        'tipUrl': 'https://tip.live.tips/t/jar_new',
      };
    },
    'claimJar': (args) {
      final page = pages[args['jarId']];
      if (page == null) throw FakeFunctionsException('not-found');
      if (signInRefused) {
        throw FakeFunctionsException('unauthenticated', 'sign-in required');
      }
      if (args['secret'] != page.secret) {
        throw FakeFunctionsException('unauthenticated', 'unauthorized');
      }
      return const {'ok': true};
    },
    'updateJarProfile': (args) {
      _authorize(args);
      shown = ((args['profile'] as Map)['methods'] as Map).keys.toSet();
      return const {'ok': true};
    },
  });

  /// The methods that the last change left on the page.
  Set<Object?>? shown;

  /// What a new page shows.
  Map? made;

  /// How many songs the last change left there.
  int? offered;

  void _authorize(Map<String, dynamic> args) {
    if (offline) throw Exception('Failed host lookup');
    if (broken case final code?) throw FakeFunctionsException(code);
    final page = pages[args['jarId']];
    if (page == null) throw FakeFunctionsException('not-found');
    final owner = page.owner != null && page.owner == auth.currentUser?.uid;
    if (!owner && args['secret'] != page.secret) {
      throw FakeFunctionsException('permission-denied');
    }
  }
}

typedef _World = ({
  _Server server,
  FakeSecureStore secure,
  FakeFirebaseFirestore db,
  ProviderContainer container,
});

/// The Monzo screen, or that of [method], of a band whose tip page has only
/// Monzo, or [page]. With
/// [locked] the storage of the device cannot be read, from the start. With
/// [brokeOff] a change of the currency did not reach the page: the card link has
/// another one, and the band has song requests.
Future<_World> _open(WidgetTester tester,
    {required bool account,
    bool secret = true,
    bool owned = true,
    bool locked = false,
    bool brokeOff = false,
    TipMethod method = TipMethod.monzo,
    RelayJar page = _page}) async {
  tester.view
    ..physicalSize = const Size(600, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = await seededStore(bandName: 'The Foxes');
  final db = FakeFirebaseFirestore();
  final link = tipLink('https://buy.stripe.com/plink_1');
  if (account) {
    await db.doc('users/${_google.uid}/bands/$_band').set({
      'name': 'The Foxes',
      'createdAtMs': 1,
      'relayJar': page.toJson(),
      if (brokeOff) ...{
        'tipJar': link.toJson(),
        'bandSettings': _songs.toJson(),
      },
    });
    await store.saveActiveCloudBand(_google.uid, _band);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _google.uid, name: 'Maya', kind: _google.kind),
    ], activeAccountId: _google.uid));
  } else {
    await store.saveRelayJar(_band, page);
    if (brokeOff) {
      await store.saveTipJar(_band, link);
      await store.saveBandSettings(_band, _songs);
    }
  }
  final secure = FakeSecureStore({
    if (secret) '${SecureStore.kRelaySecretBase}_$_band': _secret,
  })
    ..failing = locked;
  final auth = account
      ? FakeAuthService(user: _google)
      : FakeAuthService(
          nextUser:
              const AuthUser(uid: 'uid_device', kind: AccountKind.anonymous));
  final server = _Server(auth);
  server.pages[_jarId] =
      (secret: _secret, owner: account && owned ? _google.uid : null);
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(store),
    secureStoreProvider.overrideWithValue(secure),
    firestoreProvider.overrideWithValue(db),
    authServiceProvider.overrideWithValue(auth),
    deviceIdProvider.overrideWithValue('dev_a'),
    initialApiKeyProvider.overrideWithValue(null),
    initialRelaySecretProvider.overrideWithValue(
        secret && !locked ? _secret : null),
    relayClientProvider.overrideWith((ref) => RelayClient(
        auth: ref.watch(relayAuthProvider),
        invoke: server.backend.call,
        read: (_) => server.claimed
            ? Future.value({
                'profile': {'currency': 'gbp', 'methods': <String, Object?>{}},
              })
            : throw FirebaseException(
                plugin: 'cloud_firestore', code: 'permission-denied'))),
  ]);
  addTearDown(container.dispose);
  container.read(appStateProvider);
  await tester.runAsync(pumpEventQueue);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      locale: const Locale('en'),
      theme: buildLightTheme(),
      home: const Scaffold(body: Text('Settings')),
    ),
  ));
  final world = (server: server, secure: secure, db: db, container: container);
  expect(_stored(world), isNotNull);
  await _show(tester, method);
  return world;
}

Future<void> _show(WidgetTester tester, TipMethod method) async {
  tester.state<NavigatorState>(find.byType(Navigator)).push(
      MaterialPageRoute<void>(
          builder: (_) => RelayMethodScreen(method: method)));
  await _turns(tester);
  expect(_field(tester), isNotEmpty);
}

/// Not pumpAndSettle: the button behind the second question keeps turning.
Future<void> _turns(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(pumpEventQueue);
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await _turns(tester);
}

Future<void> _remove(WidgetTester tester) async {
  await _tap(tester, 'Remove Monzo');
  await _confirm(tester);
}

/// The question names the method, and says what becomes of the QR codes.
Future<void> _confirm(WidgetTester tester) async {
  expect(find.text('Remove Monzo?'), findsOneWidget);
  expect(
      find.text('Without Monzo your tip page closes, and printed QR codes that '
          'open it stop working. Your tip history stays in this profile.'),
      findsOneWidget);
  await tester.tap(find.widgetWithText(FilledButton, 'Remove Monzo'));
  await _turns(tester);
}

String _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

RelayJar? _stored(_World world) => world.container
    .read(accountDataRepositoryProvider)
    .readRelayJar(world.container.read(appStateProvider).accountId);

/// The band has its page, in the open app and in what is stored.
bool _kept(_World world) =>
    world.container.read(appStateProvider).relayJar?.monzoUsername ==
        'neonfoxes' &&
    _stored(world)?.monzoUsername == 'neonfoxes';

bool _forgotten(_World world) =>
    world.container.read(appStateProvider).relayJar == null &&
    _stored(world) == null;

const _tryAgain =
    'live.tips could not do this right now. Try again in a moment.';
const _bothMethods = RelayJar(
  jarId: _jarId,
  tipUrl: 'https://tip.live.tips/t/$_jarId',
  artistName: 'The Foxes',
  currency: 'gbp',
  revolutUsername: 'foxes',
  monzoUsername: 'neonfoxes',
  createdAtMs: 1,
);

/// Another phone takes the page from the band.
Future<void> _lostElsewhere(WidgetTester tester, _World world) async {
  await world.db
      .doc('users/${_google.uid}/bands/$_band')
      .update({'relayJar': FieldValue.delete()});
  await _turns(tester);
  expect(_forgotten(world), isTrue);
}

const _disconnected =
    'Monzo removed. Printed QR codes for your tip page no longer work.';
const _staysOnline = 'Your tip page stays online';

void main() {
  for (final MapEntry(key: method, value: page) in {
    TipMethod.revolut: _page.copyWith(revolutUsername: 'foxes'),
    TipMethod.mobilepay: _page.copyWith(mobilepayBoxId: 'box'),
  }.entries) {
    testWidgets('the question and the message name ${method.name}',
        (tester) async {
      final name = method == TipMethod.revolut ? 'Revolut' : 'MobilePay';
      await _open(tester,
          account: false,
          method: method,
          page: RelayJar.fromJson(page.toJson()..remove('monzoUsername')));
      await _tap(tester, 'Remove $name');
      expect(find.text('Remove $name?'), findsOneWidget);
      expect(find.textContaining('Without $name your tip page closes'),
          findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove $name'));
      await _turns(tester);
      expect(
          find.text('$name removed. Printed QR codes for your tip page no '
              'longer work.'),
          findsOneWidget);
    });
  }

  for (final account in [true, false]) {
    group(account ? 'in an account' : 'without an account', () {
      testWidgets('without internet the method stays, and the next try takes '
          'the page offline', (tester) async {
        final world = await _open(tester, account: account);
        world.server.offline = true;
        await _remove(tester);

        expect(find.text(_disconnected), findsNothing);
        expect(find.text('No connection. Check the network and try again.'),
            findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
        expect(world.secure.values.values, contains(_secret));

        world.server.offline = false;
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(find.byType(RelayMethodScreen), findsNothing);
        expect(world.server.pages, isEmpty);
        expect(_forgotten(world), isTrue);
      });

      for (final code in ['internal', 'unauthenticated', 'resource-exhausted']) {
        testWidgets('the method stays when the server answers $code',
            (tester) async {
          final world = await _open(tester, account: account);
          world.server.broken = code;
          await _remove(tester);
          expect(find.text(_disconnected), findsNothing);
          expect(
              find.text('live.tips could not do this right now. Try again in a '
                  'moment.'),
              findsOneWidget);
          expect(_field(tester), 'neonfoxes');
          expect(_kept(world), isTrue);
        });
      }

      testWidgets('a page that is already gone can be removed', (tester) async {
        final world = await _open(tester, account: account);
        world.server.pages.clear();
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(_forgotten(world), isTrue);
      });

      testWidgets('after "Cancel" the field shows the method again',
          (tester) async {
        final world = await _open(tester, account: account);
        await _tap(tester, 'Remove Monzo');
        await _tap(tester, 'Cancel');
        expect(_field(tester), 'neonfoxes');

        // Emptied by hand, it is the same question.
        await tester.enterText(find.byType(TextField), '');
        await _tap(tester, 'Save');
        await _tap(tester, 'Cancel');
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
        expect(world.server.backend.calls.where((c) => c.name == 'deleteJar'),
            isEmpty);
      });

      testWidgets('a page the server does not let go is never called '
          'disconnected, and the artist decides', (tester) async {
        final world = await _open(tester, account: account, owned: false);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await _remove(tester);
        expect(find.text(_staysOnline), findsOneWidget);
        await _tap(tester, 'Cancel');
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);

        await _remove(tester);
        await _tap(tester, 'Remove here anyway');
        expect(find.text(_disconnected), findsNothing);
        expect(
            find.text('Monzo removed here. Your tip page is still online.'),
            findsOneWidget);
        expect(world.server.pages, contains(_jarId));
        expect(_forgotten(world), isTrue);
      });

      testWidgets('without the secret the server is asked all the same',
          (tester) async {
        final world = await _open(tester, account: account, secret: false);
        await _remove(tester);
        expect(world.server.backend.calls.last.args, {'jarId': _jarId});
        if (account) {
          // The owner needs none.
          expect(find.text(_disconnected), findsOneWidget);
          expect(world.server.pages, isEmpty);
          expect(_forgotten(world), isTrue);
        } else {
          expect(find.text(_staysOnline), findsOneWidget);
          expect(_kept(world), isTrue);
          await _tap(tester, 'Cancel');
        }
      });

      testWidgets('storage that cannot be read is no missing secret: the next '
          'try takes the page offline', (tester) async {
        final world =
            await _open(tester, account: account, owned: false, locked: true);
        await _remove(tester);
        expect(find.text(_staysOnline), findsNothing);
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);

        world.secure.failing = false;
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(world.server.pages, isEmpty);
        expect(_forgotten(world), isTrue);
      });

      testWidgets('the app cannot forget the deleted page at once: it says so, '
          'and the next try ends it', (tester) async {
        final world = await _open(tester, account: account);
        world.secure.failing = true;
        await _remove(tester);
        expect(world.server.pages, isEmpty);
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');

        world.secure.failing = false;
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(_forgotten(world), isTrue);
      });

      testWidgets('"Remove here anyway" that fails says so', (tester) async {
        final world = await _open(tester, account: account, owned: false);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await _remove(tester);
        world.secure.failing = true;
        await _tap(tester, 'Remove here anyway');
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
      });

      testWidgets('one of two methods without the secret', (tester) async {
        final world = await _open(tester,
            account: account, secret: false, page: _bothMethods);
        await _tap(tester, 'Remove Monzo');
        if (account) {
          // The owner needs none.
          expect(find.text('Monzo removed'), findsOneWidget);
          expect(world.server.shown, {'revolutUsername'});
        } else {
          expect(find.text(_staysOnline), findsOneWidget);
          await _tap(tester, 'Remove here anyway');
          expect(
              find.text('Monzo removed here. Your tip page is still online.'),
              findsOneWidget);
          expect(world.server.shown, isNull);
        }
        expect(_stored(world)?.hasMonzo, isFalse);
        expect(_stored(world)?.revolutUsername, 'foxes');
      });

      testWidgets('one of two methods with storage that cannot be read',
          (tester) async {
        final world = await _open(tester,
            account: account, owned: false, locked: true, page: _bothMethods);
        await _tap(tester, 'Remove Monzo');
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
      });

      testWidgets('one of two methods of a page that is gone', (tester) async {
        final world =
            await _open(tester, account: account, page: _bothMethods);
        world.server.pages.clear();
        await _tap(tester, 'Remove Monzo');
        expect(find.text('Monzo removed'), findsOneWidget);
        expect(_stored(world)?.hasMonzo, isFalse);
      });

      group('after a currency change that broke off, with song requests:', () {
        SongRequestSettings songs(_World world) => world.container
            .read(accountDataRepositoryProvider)
            .readBandSettings(_band)
            .songRequests;

        testWidgets('the last method goes with its page', (tester) async {
          final world = await _open(tester, account: account, brokeOff: true);
          await _remove(tester);
          expect(find.text(_disconnected), findsOneWidget);
          expect(world.server.pages, isEmpty);
          expect(_forgotten(world), isTrue);
          // Their prices are in the currency of the page that is gone.
          expect(songs(world).enabled, isFalse);
        });

        testWidgets('the page is gone already', (tester) async {
          final world = await _open(tester, account: account, brokeOff: true);
          world.server.pages.clear();
          await _remove(tester);
          expect(find.text(_disconnected), findsOneWidget);
          expect(_forgotten(world), isTrue);
          expect(songs(world).enabled, isFalse);
        });

        testWidgets('the page refuses the app', (tester) async {
          final world = await _open(tester,
              account: account, owned: false, brokeOff: true);
          world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
          await _remove(tester);
          expect(find.text(_staysOnline), findsOneWidget);
          await _tap(tester, 'Cancel');
          expect(_kept(world), isTrue);
          expect(songs(world).enabled, isTrue);

          await _remove(tester);
          await _tap(tester, 'Remove here anyway');
          expect(
              find.text('Monzo removed here. Your tip page is still online.'),
              findsOneWidget);
          expect(_forgotten(world), isTrue);
        });

        testWidgets('the device has no secret', (tester) async {
          final world = await _open(tester,
              account: account, secret: false, brokeOff: true);
          await _remove(tester);
          if (account) {
            // The owner needs none.
            expect(find.text(_disconnected), findsOneWidget);
            expect(world.server.pages, isEmpty);
          } else {
            expect(find.text(_staysOnline), findsOneWidget);
            await _tap(tester, 'Remove here anyway');
          }
          expect(_forgotten(world), isTrue);
        });

        testWidgets('storage that cannot be read is no missing secret',
            (tester) async {
          final world = await _open(tester,
              account: account, owned: false, locked: true, brokeOff: true);
          await _remove(tester);
          expect(find.text(_tryAgain), findsOneWidget);
          expect(_kept(world), isTrue);
          world.secure.failing = false;
          await _remove(tester);
          expect(find.text(_disconnected), findsOneWidget);
        });

        testWidgets('without internet nothing changes', (tester) async {
          final world = await _open(tester, account: account, brokeOff: true);
          world.server.offline = true;
          await _remove(tester);
          expect(find.text('No connection. Check the network and try again.'),
              findsOneWidget);
          expect(_kept(world), isTrue);
          expect(songs(world).enabled, isTrue);
        });

        testWidgets('one of two methods of a page that is gone',
            (tester) async {
          final world = await _open(tester,
              account: account, brokeOff: true, page: _bothMethods);
          world.server.pages.clear();
          await _tap(tester, 'Remove Monzo');
          expect(find.text('Monzo removed'), findsOneWidget);
          expect(_stored(world)?.hasMonzo, isFalse);
        });

        testWidgets('one of two methods without the secret: no song stays on '
            'the page at an old number', (tester) async {
          final world = await _open(tester,
              account: account,
              secret: false,
              brokeOff: true,
              page: _bothMethods);
          await _tap(tester, 'Remove Monzo');
          if (account) {
            expect(find.text('Monzo removed'), findsOneWidget);
            expect(world.server.shown, contains('revolutUsername'));
            expect(world.server.offered, 0);
          } else {
            expect(find.text(_staysOnline), findsOneWidget);
            await _tap(tester, 'Remove here anyway');
            expect(world.server.shown, isNull);
          }
          expect(_stored(world)?.hasMonzo, isFalse);
        });
      });

      testWidgets('the internet goes between the two questions',
          (tester) async {
        final world = await _open(tester, account: account, owned: false);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await _remove(tester);
        world.server.offline = true;
        await _tap(tester, 'Remove here anyway');
        expect(find.text('No connection. Check the network and try again.'),
            findsOneWidget);
        expect(_kept(world), isTrue);
      });
    });
  }

  testWidgets('two taps on "Save" in one instant save once and close only that '
      'page', (tester) async {
    final world = await _open(tester, account: false);
    await tester.enterText(find.byType(TextField), 'newfoxes');
    // Before the button is built anew.
    tester.widget<LtPrimaryButton>(find.byType(LtPrimaryButton))
      ..onPressed!()
      ..onPressed!();
    await _turns(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byType(RelayMethodScreen), findsNothing);
    expect(
        world.server.backend.names.where((n) => n == 'updateJarProfile'),
        hasLength(1));
    expect(_stored(world)?.monzoUsername, 'newfoxes');
  });

  group('another name is saved, and the page does not take it:', () {
    Future<void> save(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'newfoxes');
      await _tap(tester, 'Save');
    }

    void expectNewPage(_World world) {
      expect(find.text('Monzo saved'), findsOneWidget);
      expect(world.server.made!['methods'],
          containsPair('monzoUsername', 'newfoxes'));
      expect(world.server.made!['methods'],
          containsPair('revolutUsername', 'foxes'));
      expect(_stored(world)?.jarId, 'jar_new');
      expect(_stored(world)?.monzoUsername, 'newfoxes');
      expect(world.container.read(appStateProvider).relayJar?.jarId, 'jar_new');
      expect(world.container.read(appStateProvider).relaySecret, 'sec_new');
      // Home says that the printed QR codes have to be printed again.
      expect(world.container.read(relayLinkNoticeProvider), _page.tipUrl);
    }

    for (final brokeOff in [false, true]) {
      final when = brokeOff ? ' after a currency change that broke off' : '';

      testWidgets('it refuses the app$when, without an account',
          (tester) async {
        final world = await _open(tester,
            account: false, brokeOff: brokeOff, page: _bothMethods);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await save(tester);
        expectNewPage(world);
      });

      testWidgets('it is gone$when, without an account', (tester) async {
        final world = await _open(tester,
            account: false, brokeOff: brokeOff, page: _bothMethods);
        world.server.pages.clear();
        await save(tester);
        expectNewPage(world);
      });
    }

    testWidgets('it is gone, in an account', (tester) async {
      final world = await _open(tester, account: true, page: _bothMethods);
      world.server.pages.clear();
      await save(tester);
      expectNewPage(world);
    });

    testWidgets('the device has no secret for it', (tester) async {
      final world = await _open(tester,
          account: false, secret: false, page: _bothMethods);
      await save(tester);
      expectNewPage(world);
    });

    testWidgets('storage that cannot be read makes no new page',
        (tester) async {
      final world = await _open(tester,
          account: false, locked: true, page: _bothMethods);
      await save(tester);
      expect(find.text(_tryAgain), findsOneWidget);
      expect(world.server.made, isNull);
      expect(_kept(world), isTrue);
    });

    for (final code in ['internal', 'unauthenticated', 'invalid-argument']) {
      testWidgets('$code makes no new page', (tester) async {
        final world = await _open(tester, account: false, page: _bothMethods);
        world.server.broken = code;
        await save(tester);
        expect(find.text(_tryAgain), findsOneWidget);
        expect(world.server.made, isNull);
        expect(_kept(world), isTrue);
      });
    }

    group('a page that an account uses, too:', () {
      Future<_World> shared(WidgetTester tester) async {
        final world = await _open(tester, account: false, page: _bothMethods);
        await world.container.read(localStoreProvider).noteAccountCopy(
            'uid_other', _band,
            tipJar: null, links: const [], page: _jarId, confirmed: true);
        return world;
      }

      testWidgets('a refusal that can pass makes no new page', (tester) async {
        final world = await shared(tester);
        world.server
          ..claimed = true
          ..broken = 'unauthenticated';
        await save(tester);
        expect(world.server.backend.names, contains('updateJarProfile'));
        expect(find.text(_tryAgain), findsOneWidget);
        expect(world.server.made, isNull);
        expect(_kept(world), isTrue);
      });

      testWidgets('nor does a sign-in refused before the page is read',
          (tester) async {
        final world = await shared(tester);
        world.server.signInRefused = true;
        await save(tester);
        expect(world.server.backend.names, contains('claimJar'));
        expect(find.text(_tryAgain), findsOneWidget);
        expect(world.server.made, isNull);
        expect(_kept(world), isTrue);
      });

      testWidgets('a wrong secret makes one', (tester) async {
        final world = await shared(tester);
        world.server.pages[_jarId] =
            (secret: 'sec_other', owner: 'uid_other');
        await save(tester);
        expect(world.server.backend.names, isNot(contains('updateJarProfile')));
        expectNewPage(world);
      });
    });

    testWidgets('an account keeps a page that refuses this device',
        (tester) async {
      final world =
          await _open(tester, account: true, owned: false, page: _bothMethods);
      world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
      await save(tester);
      expect(world.server.made, isNull);
      expect(_kept(world), isTrue);
    });
  });

  testWidgets('a page that an account uses, too, and that refuses the app: the '
      'last method goes after a currency change that broke off, and the page '
      'stays online', (tester) async {
    final world = await _open(tester, account: false, brokeOff: true);
    await world.container.read(localStoreProvider).noteAccountCopy(
        'uid_other', _band,
        tipJar: null, links: const [], page: _jarId, confirmed: true);
    world.server.pages[_jarId] = (secret: 'sec_other', owner: 'uid_other');
    await _remove(tester);
    // Its QR codes go on working.
    expect(find.text('Monzo removed'), findsOneWidget);
    expect(_forgotten(world), isTrue);
    expect(world.server.pages, contains(_jarId));
  });

  group('the band loses its page on another phone while this one asks', () {
    testWidgets('a page left online there goes offline here', (tester) async {
      final world = await _open(tester, account: true);
      await _tap(tester, 'Remove Monzo');
      await _lostElsewhere(tester, world);
      expect(world.server.pages, isNotEmpty);
      await _confirm(tester);
      expect(world.server.pages, isEmpty);
      expect(find.text(_disconnected), findsOneWidget);
    });

    testWidgets('a page deleted there is gone', (tester) async {
      final world = await _open(tester, account: true);
      await _tap(tester, 'Remove Monzo');
      world.server.pages.clear();
      await _lostElsewhere(tester, world);
      await _confirm(tester);
      expect(find.text(_disconnected), findsOneWidget);
    });

    testWidgets('without internet the next try is about the same page',
        (tester) async {
      final world = await _open(tester, account: true);
      await _tap(tester, 'Remove Monzo');
      await _lostElsewhere(tester, world);
      world.server.offline = true;
      await _confirm(tester);
      expect(find.text(_disconnected), findsNothing);
      expect(find.text('No connection. Check the network and try again.'),
          findsOneWidget);
      expect(_field(tester), 'neonfoxes');

      world.server.offline = false;
      await _remove(tester);
      expect(world.server.pages, isEmpty);
      expect(find.text(_disconnected), findsOneWidget);
    });

    testWidgets('a page the server does not let go is not called disconnected',
        (tester) async {
      final world = await _open(tester, account: true, owned: false);
      world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
      await _tap(tester, 'Remove Monzo');
      await _lostElsewhere(tester, world);
      await _confirm(tester);
      expect(find.text(_staysOnline), findsOneWidget);
      await _tap(tester, 'Remove here anyway');
      expect(find.text(_disconnected), findsNothing);
      expect(find.text('Monzo removed here. Your tip page is still online.'),
          findsOneWidget);
    });
  });
}
