import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException, User, UserInfo;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/firebase/push_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/account/signed_out.dart';
import 'package:live_tips/features/cards/cards_screen.dart';
import 'package:live_tips/features/fan_view/fan_view_screen.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/first_start/way_field_screen.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_done_screen.dart';
import 'package:live_tips/features/onboarding/profile_pick_screen.dart';
import 'package:live_tips/features/onboarding/relay_setup_screen.dart';
import 'package:live_tips/features/save/save_cards.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/cloud_account_screen.dart';
import 'package:live_tips/features/settings/notification_settings_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/sign_in_methods_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/features/stripe/stripe_get_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/ended_account.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:live_tips/widgets/legal_notice.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:live_tips/widgets/profile_switcher.dart';

import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;

/// TIP-147: an account can lose its sign-in without anybody tapping "Sign out".
/// Home says so and leads back in, and says nothing in every other case.

const _casey = AppAccount(
    id: 'uid_casey',
    name: 'Casey',
    kind: AccountKind.google,
    email: 'casey@example.com',
    lastUsedAtMs: 2);
const _guest = AppAccount(
    id: 'uid_guest', name: '', kind: AccountKind.anonymous, lastUsedAtMs: 2);
const _ben = AppAccount(
    id: 'uid_ben', name: 'Ben', kind: AccountKind.apple, lastUsedAtMs: 1);

const _title = 'You are signed out';
const _body = 'New tips may not show here, and changes are not saved. '
    'Sign in with the same account as before:\ncasey@example.com';
const _guestTitle = 'This guest profile is closed';

MockUser _user(AppAccount account) => MockUser(
      uid: account.id,
      email: account.email,
      displayName: account.name,
      isAnonymous: account.kind == AccountKind.anonymous,
      providerData: [
        if (account.kind != AccountKind.anonymous)
          UserInfo.fromJson({
            'providerId': '${account.kind.name}.com',
            'uid': 'p',
            'isAnonymous': false,
            'isEmailVerified': true,
          }),
      ],
    );

/// Whoever listens hears at once who is signed in, as from Firebase itself.
class _Auth extends MockFirebaseAuth {
  _Auth() {
    stateChangedStream.listen(_news.add);
  }

  final _news = StreamController<User?>.broadcast();

  @override
  Stream<User?> authStateChanges() => Stream.multi((to) {
        to.add(currentUser);
        final sub = _news.stream.listen(to.add);
        to.onCancel = sub.cancel;
      });

  @override
  Stream<User?> userChanges() => authStateChanges();
}

Future<void> _signInAs(FirebaseAuth auth, AppAccount account) async {
  final mock = (auth as MockFirebaseAuth)..mockUser = _user(account);
  await (account.kind == AccountKind.anonymous
      ? mock.signInAnonymously()
      : mock.signInWithCustomToken('t'));
}

/// A phone with a sign-in of its own for each account, as in `main`.
class _Phone {
  _Phone({this.newFlow = true});

  final bool newFlow;
  final db = FakeFirebaseFirestore();
  final secure = FakeSecureStore();
  var slots = <String, String>{};
  final apps = <String, _Auth>{};

  /// The app of an account that does not open, as with a broken file.
  String? broken;

  /// The server never answers when this phone leaves an account.
  bool unreachable = false;

  /// How long this phone takes to write down that a sign-in is gone.
  Duration? slow;
  late LocalStore local;
  late AccountSessions sessions;
  ProviderContainer? _container;
  ProviderContainer get container => _container!;

  /// Who comes back from the sign-in, or what goes wrong with it.
  Object next = _casey;
  final asked = <String>[];

  /// Holds the sign-in page open.
  Completer<void>? page;
  final codes = _Codes();

  /// Every account that was called ended, in whatever frame.
  final ended = <String?>[];

  AccountSessions _open({bool firebase = true}) => !firebase
      ? AccountSessions.unavailable()
      : AccountSessions(
          defaultHandles:
              SessionHandles(auth: _Auth(), firestore: db),
          readSlots: () => slots,
          saveSlots: (next) async {
            slots = Map.of(next);
            if (slow case final wait?) await Future<void>.delayed(wait);
          },
          openApp: (name) async {
            if (name == broken) throw StateError('cannot open');
            return SessionHandles(
                auth: apps[name] ??= _Auth(), firestore: db);
          },
          closeApp: (_) async {},
        );

  /// [open] is the first of [accounts].
  Future<void> start(List<AppAccount> accounts,
      {int bands = 2, bool methods = true, bool stripe = false}) async {
    local = await seededStore();
    await local.saveAccountsRegistry(
        const AccountsRegistry(accounts: [], activeId: ''));
    await local.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      ...accounts,
    ], activeAccountId: accounts.first.id));
    sessions = _open();
    for (final account in accounts) {
      final pending = await sessions.begin();
      await _signInAs(pending.auth, account);
      await sessions.commit(pending, account.id);
    }
    for (final account in accounts) {
      await db.doc('users/${account.id}').set({
        'termsAcceptance': {'version': kTermsVersion, 'language': 'before'},
      });
    }
    for (var i = 1; i <= bands; i++) {
      await db.doc('users/${accounts.first.id}/bands/b$i').set({
        'name': 'Band $i',
        'createdAtMs': i,
        if (methods)
          'relayJar': {
            'jarId': 'jar_$i',
            'tipUrl': 'https://tip.live.tips/t/jar_$i',
            'artistName': 'Band $i',
            'currency': 'eur',
            'revolutUsername': 'foxy',
            'createdAtMs': 1,
          },
        if (stripe) ...{
          'tipJar': const TipJar(
                  productId: 'prod_1',
                  priceId: 'price_1',
                  paymentLinkId: 'plink_1',
                  url: 'https://buy.stripe.com/test_1',
                  currency: 'eur',
                  displayName: 'Band',
                  livemode: false)
              .toJson(),
          'stripeConnection': const {
            'connectionId': 'con_1',
            'livemode': false,
            'keyHint': 'rk_test_…abcd',
            'custody': 'device',
          },
        },
      });
    }
    await local.saveActiveCloudBand(accounts.first.id, 'b1');
    _contain();
  }

  void _contain() {
    _container?.dispose();
    _container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(null),
      accountSessionsProvider.overrideWithValue(sessions),
      newFlowReleaseProvider
          .overrideWithValue(newFlow ? NewFlow.everyone : NewFlow.off),
      slotAuthServiceFactoryProvider
          .overrideWithValue((auth) => _SignInPage(auth, this)),
      deviceRegistryProvider.overrideWith((ref) => _Registry(this)),
      functionsProvider.overrideWithValue(null),
      stageCapabilityProvider.overrideWithValue(false),
      pushServiceProvider.overrideWithValue(PushService(messaging: null)),
      describeDeviceProvider.overrideWithValue(
          () async => const DeviceDescription(name: 'Phone', platform: 'ios')),
      linkCodeServiceProvider.overrideWithValue(codes),
      deletedAccountsProvider.overrideWith((ref) => _NoneDeleted(ref)),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      jarClaimerFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret, required bandId}) =>
              null),
    ]);
    container.listen(
        endedAccountProvider, (_, account) => ended.add(account?.id),
        fireImmediately: true);
  }

  /// The app was closed, and starts again as `main` does it.
  Future<void> restart({bool firebase = true}) async {
    ended.clear();
    sessions = _open(firebase: firebase);
    await sessions.restore();
    final directory = local.readAccountsDirectory()!;
    if (!directory.active.isLocal &&
        !sessions.isAlive(directory.activeAccountId)) {
      await local.saveAccountsDirectory(directory.withActive(kLocalAccountId));
    }
    _contain();
  }

  /// The server ended the sign-in, and the app hears of it.
  Future<void> end(AppAccount account) =>
      sessions.sessionFor(account.id)!.auth.signOut();

  String get active =>
      container.read(accountsDirectoryProvider).activeAccountId;
}

class _Registry extends DeviceRegistry {
  _Registry(this.phone)
      : super(
            db: phone.db,
            deviceId: 'phone',
            describe: () async =>
                const DeviceDescription(name: 'Phone', platform: 'ios'));

  final _Phone phone;

  @override
  Future<void> leave(String uid) =>
      phone.unreachable ? Completer<void>().future : super.leave(uid);
}

class _NoneDeleted extends DeletedAccounts {
  _NoneDeleted(super.ref);

  @override
  Future<bool> clearedForCode() async => true;
}

class _Codes extends LinkCodeService {
  int redeemed = 0;

  /// Runs before the first phone has said yes.
  Future<void> Function()? waiting;

  @override
  Future<String> redeemLinkCode({
    required String code,
    required String deviceName,
    required String devicePlatform,
    String? deviceId,
  }) async {
    redeemed++;
    return 'nonce';
  }

  @override
  Future<String> awaitToken({
    required String code,
    required String nonce,
    Duration interval = const Duration(seconds: 2),
    Duration timeout = const Duration(minutes: 2),
    bool Function()? keepWaiting,
  }) async {
    await waiting?.call();
    return 'token';
  }
}

/// The page of Apple or Google.
class _SignInPage extends AuthService {
  _SignInPage(FirebaseAuth super.auth, this.phone) : _slot = auth;

  final _Phone phone;
  final FirebaseAuth _slot;

  Future<AuthUser?> _signIn(String provider) async {
    phone.asked.add(provider);
    await phone.page?.future;
    final next = phone.next;
    if (next is! AppAccount) throw next;
    await _signInAs(_slot, next);
    return toAuthUser(_slot.currentUser!);
  }

  @override
  Future<AuthUser?> signInWithApple({bool link = false}) => _signIn('apple');

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) => _signIn('google');
}

/// The name of the profile on Home, which opens "Your profiles".
final _switcher = find
    .descendant(
        of: find.byType(BandNameButton),
        matching: find.byIcon(Icons.expand_more_rounded))
    .first;

Finder _card(String title) => find.descendant(
    of: find.byType(StepCard), matching: find.text(title));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<_Phone> phoneOf(WidgetTester tester, bool newFlow,
      List<AppAccount> accounts,
      {int bands = 2, bool methods = true, bool stripe = false}) async {
    final phone = _Phone(newFlow: newFlow);
    tester.view.physicalSize = const Size(700, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
        () => phone.start(accounts,
            bands: bands, methods: methods && !stripe, stripe: stripe));
    addTearDown(() => phone.container.dispose());
    return phone;
  }

  Future<void> show(WidgetTester tester, _Phone phone, [Widget? page]) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: page == null
          ? LiveTipsApp(key: UniqueKey())
          : MaterialApp(
              key: UniqueKey(),
              theme: buildLightTheme(),
              localizationsDelegates: kTestL10nDelegates,
              home: page,
            ),
    ));
    await settle(tester);
  }

  /// The timers of the app end before the test does.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  }

  Future<void> end(WidgetTester tester, _Phone phone, AppAccount who) async {
    await tester.runAsync(() => phone.end(who));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> restart(WidgetTester tester, _Phone phone,
      {bool firebase = true}) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
    await tester.runAsync(() => phone.restart(firebase: firebase));
  }

  for (final newFlow in [true, false]) {
    group(newFlow ? 'with the new flow' : 'without the new flow', () {
      testWidgets('Home says it, and one tap leads back in', (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        expect(find.byType(AppShell), findsOneWidget);
        expect(find.text(_title), findsNothing);

        await end(tester, phone, _casey);
        expect(_card(_title), findsOneWidget);
        expect(find.text(_body), findsOneWidget);
        expect(find.text('Not now'), findsNothing);
        expect(find.byType(StepCard), findsOneWidget);
        expect(find.text('Save your profile'), findsNothing);
        expect(find.byType(LegalNotice), findsNothing);
        expect(find.textContaining('Go live'), findsWidgets);

        phone.page = Completer();
        await tester.tap(find.text('Sign in with Google'));
        await settle(tester);
        expect(_card('Signing you in…'), findsOneWidget);
        expect(find.text('casey@example.com'), findsOneWidget);
        expect(find.text('Sign in with Google'), findsNothing);

        phone.page!.complete();
        await settle(tester);
        expect(phone.asked, ['google']);
        expect(phone.sessions.isSignedIn(_casey.id), isTrue);
        expect(find.text(_title), findsNothing);
        expect(phone.container.read(accountDataRepositoryProvider),
            isA<FirestoreRepository>());
        final account = (await phone.db.doc('users/${_casey.id}').get()).data();
        // The fake database forgets fields it was not told about.
        expect(account?['termsAcceptance']?['language'], anyOf(isNull, 'before'),
            reason: 'no acceptance line stands beside the button');
        expect(phone.local.readPendingTermsAcceptance(_casey.id), isNull);
        await close(tester);
      });

      testWidgets('a profile without a payment method reads the same',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey],
            bands: 1, methods: false);
        await show(tester, phone);
        expect(find.byType(SetupHomeScreen), findsOneWidget);
        await end(tester, phone, _casey);
        expect(find.byType(SetupHomeScreen), findsOneWidget);
        expect(_card(_title), findsOneWidget);
        expect(find.byIcon(Icons.qr_code_2_rounded), findsNothing);
        await close(tester);
      });

      testWidgets('what went wrong with the sign-in stands under the card',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        await end(tester, phone, _casey);
        phone.next = FirebaseAuthException(code: 'network-request-failed');
        await tap(tester, find.text('Sign in with Google'));
        expect(_card(_title), findsOneWidget);
        expect(
            find.text(phone.container
                .read(authControllerProvider)
                .error!
                .text(tester.element(find.byType(AppShell)).s)),
            findsOneWidget);
        phone.next = _casey;
        await tap(tester, find.text('Sign in with Google'));
        expect(find.text(_title), findsNothing);
        await close(tester);
      });

      testWidgets('during a set the card has no button', (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        await tester.runAsync(() => phone.container
            .read(liveSessionProvider.notifier)
            .start(goalMinor: 10000));
        await end(tester, phone, _casey);
        expect(phone.container.read(liveSessionProvider), isNotNull);
        expect(_card(_title), findsOneWidget);
        expect(
            find.text('New tips may not show here. '
                'Finish your set, then sign in again.'),
            findsOneWidget);
        expect(find.text('Sign in with Google'), findsNothing);
        await close(tester);
      });

      if (newFlow) {
        for (final (who, line) in [
          (_casey, 'Finish your set, then sign in again.'),
          (_guest, 'Finish your set, then start a new profile.'),
        ]) {
          testWidgets('the stage says it to ${who.kind.name}, not "No internet"',
              (tester) async {
            mockWakelock();
            final phone = await phoneOf(tester, newFlow, [who]);
            await show(tester, phone);
            await tester.runAsync(() => phone.container
                .read(liveSessionProvider.notifier)
                .start(goalMinor: 10000));
            unawaited(tester
                .state<NavigatorState>(find.byType(Navigator).first)
                .push(MaterialPageRoute<void>(
                    builder: (_) => const LiveScreen())));
            await settle(tester);
            expect(find.byType(LiveScreen), findsOneWidget);
            expect(find.textContaining('New tips may not show'), findsNothing);
            await end(tester, phone, who);
            expect(find.text('New tips may not show here. $line'),
                findsOneWidget);
            expect(find.textContaining('No internet'), findsNothing);
            await close(tester);
          });
        }
      }

      group('a guest', () {
        testWidgets('reads the truth, and is asked before anything goes',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_guest]);
          phone.secure.values['live_tips_relay_secret_b1'] = 'x';
          await show(tester, phone);
          await end(tester, phone, _guest);
          expect(_card(_guestTitle), findsOneWidget);
          expect(find.textContaining("A guest can't sign in again. New tips"),
              findsOneWidget);
          expect(find.textContaining('Sign in with'), findsNothing);

          await tap(tester, find.text('Remove it and start new'));
          expect(find.text('Remove this guest account?'), findsOneWidget);
          await tap(tester, find.text('Cancel'));
          expect(phone.active, _guest.id);
          expect(_card(_guestTitle), findsOneWidget);

          await tap(tester, find.text('Remove it and start new'));
          await tap(tester, find.widgetWithText(FilledButton, 'Remove'));
          expect(phone.active, kLocalAccountId);
          expect(
              phone.container
                  .read(accountsDirectoryProvider)
                  .contains(_guest.id),
              isFalse);
          expect(phone.slots, isEmpty);
          expect(find.byType(AppShell), findsNothing);
          expect(find.text(_guestTitle), findsNothing);
          await close(tester);
        });

        testWidgets('after a restart, too', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_guest]);
          await tester.runAsync(() => phone.end(_guest));
          await restart(tester, phone);
          await show(tester, phone);
          expect(find.byType(ProfilePickScreen), findsOneWidget);
          expect(_card(_guestTitle), findsOneWidget);
          expect(find.textContaining("so its profile can't be opened"),
              findsOneWidget);
          expect(find.text('Create a new profile'), findsNothing);
          expect(find.text('Switch account'), findsNothing);
          await tap(tester, find.text('Remove it and start new'));
          await tap(tester, find.widgetWithText(FilledButton, 'Remove'));
          expect(find.byType(ProfilePickScreen), findsNothing,
              reason: 'the device is empty, and starts from the beginning');
          await close(tester);
        });
      });

      group('after a restart', () {
        testWidgets('the page "Your profiles" leads back in', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await tester.runAsync(() => phone.end(_casey));
          await restart(tester, phone);
          await show(tester, phone);
          expect(find.byType(ProfilePickScreen), findsOneWidget);
          expect(_card(_title), findsOneWidget);
          expect(
              find.text('Your profiles are closed now. Sign in with the same '
                  'account as before:\ncasey@example.com'),
              findsOneWidget);
          expect(find.text('Create a new profile'), findsOneWidget);
          expect(find.text('No profile on this device yet'), findsNothing);
          expect(find.text('Switch account'), findsNothing);

          await tap(tester, find.text('Sign in with Google'));
          expect(phone.active, _casey.id);
          expect(find.byType(AppShell), findsOneWidget);
          expect(find.text(_title), findsNothing);
          await close(tester);
        });

        testWidgets('what is left at Stripe waits for the sign-in',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await phone.local.keepStripeLeftovers(const KeptLeftovers(
            'plink_tip',
            StripeLeftovers(bandName: 'Band', links: true),
            uid: null,
            later: true,
          ));
          await tester.runAsync(() => phone.end(_casey));
          await restart(tester, phone);
          await show(tester, phone);
          expect(_card(_title), findsOneWidget);
          expect(find.text('Open the list'), findsNothing);
          await tap(tester, find.text('Sign in with Google'));
          expect(find.byType(AppShell), findsOneWidget);
          expect(find.text('Open the list'), findsOneWidget);
          await close(tester);
        });

        testWidgets('several accounts: the last one, and the way to the others',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey, _ben]);
          await tester.runAsync(() async {
            await phone.end(_ben);
            await phone.end(_casey);
          });
          await restart(tester, phone);
          await show(tester, phone);
          expect(_card(_title), findsOneWidget);
          expect(find.textContaining('casey@example.com'), findsOneWidget);
          expect(find.text('Switch account'), findsOneWidget);
          await close(tester);
        });

        testWidgets('beside an account that is signed in the way to it stays',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey, _ben]);
          await tester.runAsync(() => phone.end(_casey));
          await restart(tester, phone);
          await show(tester, phone);
          expect(_card(_title), findsOneWidget);
          await tap(tester, find.text('Switch account'));
          await tap(tester, find.text('Ben'));
          expect(phone.active, _ben.id);
          expect(find.text(_title), findsNothing);
          await close(tester);
        });
      });

      group('says nothing', () {
        testWidgets('without internet, and in no frame of a start',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await restart(tester, phone);
          // Firebase keeps the sign-in on the phone, with or without internet.
          await tester.pumpWidget(UncontrolledProviderScope(
              container: phone.container, child: const LiveTipsApp()));
          for (var i = 0; i < 40; i++) {
            expect(find.byType(SignedOutCard), findsNothing, reason: 'frame $i');
            await tester.runAsync(() => pumpEventQueue(times: 3));
            await tester.pump(const Duration(milliseconds: 16));
          }
          await settle(tester);
          expect(find.byType(AppShell), findsOneWidget);
          expect(find.byType(SignedOutCard), findsNothing);
          expect(phone.ended.toSet(), {null});
          await close(tester);
        });

        testWidgets('when the sign-in did not open at the start',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          phone.broken = phone.slots[_casey.id];
          await restart(tester, phone);
          await show(tester, phone);
          expect(find.byType(ProfilePickScreen), findsOneWidget);
          expect(find.byType(SignedOutCard), findsNothing);
          await close(tester);
        });

        testWidgets('when Firebase did not start', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await restart(tester, phone, firebase: false);
          await show(tester, phone);
          expect(find.byType(ProfilePickScreen), findsOneWidget);
          expect(find.byType(SignedOutCard), findsNothing);
          await close(tester);
        });

        testWidgets('while the artist signs out', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await show(tester, phone);
          phone.slow = const Duration(milliseconds: 500);
          var over = false;
          unawaited(phone.container
              .read(signOutProvider)()
              .whenComplete(() => over = true));
          for (var i = 0; i < 100 && !over; i++) {
            await tester.runAsync(() => pumpEventQueue(times: 3));
            await tester.pump(const Duration(milliseconds: 100));
            expect(find.byType(SignedOutCard), findsNothing, reason: 'frame $i');
          }
          expect(over, isTrue);
          await settle(tester);
          expect(find.byType(SignedOutCard), findsNothing);
          expect(phone.ended.toSet(), {null});
          await close(tester);
        });

        testWidgets('while an account that was deleted leaves', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await show(tester, phone);
          phone.slow = const Duration(milliseconds: 500);
          var over = false;
          unawaited(phone.container
              .read(leaveAccountProvider)(_casey.id)
              .whenComplete(() => over = true));
          for (var i = 0; i < 100 && !over; i++) {
            await tester.runAsync(() => pumpEventQueue(times: 1));
            await tester.pump(const Duration(milliseconds: 16));
            expect(find.byType(SignedOutCard), findsNothing, reason: 'frame $i');
          }
          expect(over, isTrue);
          await settle(tester);
          expect(phone.ended.toSet(), {null});
          await close(tester);
        });

        testWidgets('while the open guest is removed', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_guest]);
          await tester.runAsync(() => phone.end(_guest));
          await tester.runAsync(pumpEventQueue);
          expect(phone.ended.last, _guest.id);
          phone.ended.clear();
          await tester.runAsync(
              () => phone.container.read(forgetAccountProvider)(_guest.id));
          await tester.runAsync(pumpEventQueue);
          expect(phone.ended.toSet(), {null});
          expect(phone.container.read(endedAccountsProvider), isEmpty);
        });

        testWidgets('on the tablet of a venue', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await tester.runAsync(() async {
            await phone.local.saveDeviceKind(DeviceKind.venue);
            phone._contain();
            await phone.container
                .read(venueSessionProvider.notifier)
                .start(_casey.id);
            await phone.end(_casey);
            await pumpEventQueue();
          });
          expect(phone.container.read(endedAccountProvider), isNull);
          expect(phone.container.read(endedAccountsProvider), isEmpty);
          await tester.runAsync(() => phone.container
              .read(venueSessionProvider.notifier)
              .endSession());
          await tester.pump(const Duration(hours: 13));
        });
      });

      testWidgets('"Your profiles" has the card, and offers nothing dead',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        await end(tester, phone, _casey);
        await tap(tester, _switcher);
        final sheet = find.byType(BottomSheet);
        Finder inSheet(Finder what) =>
            find.descendant(of: sheet, matching: what);
        expect(inSheet(find.byType(SignedOutCard)), findsOneWidget);
        expect(inSheet(find.text('Add a profile')), findsNothing);
        expect(inSheet(find.text('Revolut')), findsNothing);
        expect(inSheet(find.text('Not set up yet')), findsNothing);
        expect(inSheet(find.textContaining('Signed in')), findsNothing);
        final rows = tester.widgetList<ProfileRow>(inSheet(find.byType(ProfileRow)));
        expect({for (final row in rows) row.band.id: row.enabled},
            {'b1': true, 'b2': false});

        await tap(tester, inSheet(find.text('Sign in with Google')));
        expect(sheet, findsNothing);
        expect(find.text(_title), findsNothing);
        await tap(tester, _switcher);
        expect(inSheet(find.text('Revolut')), findsNWidgets(2));
        await close(tester);
      });

      testWidgets('"Your accounts" says all of it on a narrow phone',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey, _guest]);
        // The test font is twice as wide as the app's, so this is even less.
        tester.view.physicalSize = const Size(320, 1400);
        tester.platformDispatcher.textScaleFactorTestValue = 0.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await show(tester, phone);
        await end(tester, phone, _casey);
        await end(tester, phone, _guest);
        await tap(tester, _switcher);
        await tap(tester, find.text('Switch account'));
        for (final text in [
          'Signed out. Tap to sign in again.',
          "Closed. A guest can't sign in again.",
        ]) {
          final line = tester.renderObject<RenderParagraph>(find.descendant(
              of: find.text(text), matching: find.byType(RichText)));
          expect(line.didExceedMaxLines, isFalse);
          expect(line.size.height, greaterThan(2.5 * 12 * 0.6),
              reason: 'it takes more than two lines here');
        }
        expect(find.textContaining('Signed in'), findsNothing);
        await close(tester);
      });

      testWidgets('History has the message instead of the numbers',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        phone.container
            .read(shellTabRequestProvider.notifier)
            .request(ShellTab.history);
        await settle(tester);
        expect(find.byType(SignedOutBody), findsNothing);
        await end(tester, phone, _casey);
        expect(find.byType(SignedOutBody), findsOneWidget);
        expect(find.text('All-time tips'), findsNothing);
        await tap(
            tester,
            find.descendant(
                of: find.byType(SignedOutBody),
                matching: find.text('Sign in with Google')));
        expect(find.byType(SignedOutBody), findsNothing);
        await close(tester);
      });

      testWidgets('Settings and "Cloud account" say it, and can remove it',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        await end(tester, phone, _casey);
        phone.container
            .read(shellTabRequestProvider.notifier)
            .request(ShellTab.settings);
        await settle(tester);
        expect(find.text('Save your profile'), findsNothing);
        expect(find.textContaining('Google ·'), findsNothing);
        await tap(tester, find.text(_title));
        final page = find.byType(CloudAccountScreen);
        expect(
            find.descendant(of: page, matching: find.byType(SignedOutCard)),
            findsOneWidget);
        expect(find.descendant(of: page, matching: find.text('Sign out')),
            findsNothing);

        await tap(tester, find.text('Remove from this device'));
        expect(find.text('Remove this account?'), findsOneWidget);
        expect(find.textContaining('a Stripe key does not come back'),
            findsOneWidget);
        await tap(tester, find.text('Cancel'));
        expect(phone.active, _casey.id);
        await tap(tester, find.text('Remove from this device'));
        await tap(tester, find.widgetWithText(FilledButton, 'Remove'));
        expect(page, findsNothing);
        expect(phone.local.readAccountsDirectory()!.contains(_casey.id), isFalse);
        expect((await phone.db.collection('users/${_casey.id}/bands').get()).docs,
            hasLength(2), reason: 'the account itself keeps everything');
        await close(tester);
      });

      testWidgets('during a set nothing is removed', (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        phone.container.listen(appStateProvider, (_, _) {});
        await show(tester, phone, const Scaffold(body: CloudAccountScreen()));
        await tester.runAsync(() => phone.container
            .read(liveSessionProvider.notifier)
            .start(goalMinor: 10000));
        expect(phone.container.read(liveSessionProvider), isNotNull);
        await end(tester, phone, _casey);
        await tap(tester, find.text('Remove from this device'));
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(phone.active, _casey.id);
        await close(tester);
      });

      group('a normal sign-out without internet', () {
        /// Every answer is late: of the server, and of this phone.
        Future<_Phone> slowPhone(WidgetTester tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey, _ben]);
          phone.unreachable = true;
          return phone;
        }

        Future<void> signOut(WidgetTester tester, _Phone phone) async {
          phone.slow = const Duration(seconds: 4);
          await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }

        /// Until the account has left the phone.
        Future<void> untilGone(
            WidgetTester tester, _Phone phone, void Function() look) async {
          var steps = 0;
          while (phone.container
              .read(accountsDirectoryProvider)
              .accounts
              .any((a) => a.id == _casey.id)) {
            expect(++steps, lessThan(60), reason: 'the sign-out ends');
            look();
            await tester.runAsync(() => pumpEventQueue(times: 10));
            await tester.pump(const Duration(milliseconds: 500));
          }
          expect(steps, greaterThan(6), reason: 'it took its time');
        }

        testWidgets('"Your accounts" says it from the tap to the end',
            (tester) async {
          final phone = await slowPhone(tester);
          await show(tester, phone);
          await tap(tester, _switcher);
          await tap(tester, find.text('Switch account'));
          await tap(tester, find.byIcon(Icons.more_horiz_rounded));
          await tap(tester, find.text('Sign out'));
          await signOut(tester, phone);
          await untilGone(tester, phone, () {
            expect(find.text('Signing you out…'), findsOneWidget);
            expect(find.text('Signed out. Tap to sign in again.'), findsNothing);
          });
          await close(tester);
        });

        testWidgets('"Cloud account" says it at once', (tester) async {
          final phone = await slowPhone(tester);
          await show(tester, phone, const CloudAccountScreen());
          await tap(tester, find.text('Sign out'));
          await signOut(tester, phone);
          await untilGone(tester, phone, () {
            expect(find.text('Signing you out…'), findsOneWidget);
            expect(find.text(_title), findsNothing);
          });
          await close(tester);
        });
      });

      for (final (name, screen) in [
        ('Security', const SecurityScreen()),
        ('Sign-in methods', const SignInMethodsScreen()),
      ]) {
        testWidgets('"$name" has the message and the button', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await show(tester, phone, screen as Widget);
          await end(tester, phone, _casey);
          expect(find.text(_title), findsOneWidget);
          expect(find.text(_body), findsOneWidget);
          await tap(tester, find.text('Sign in with Google'));
          expect(find.text(_title), findsNothing);
          expect(find.byType(SignedOutBody), findsNothing);
          await close(tester);
        });

        testWidgets('"$name" while the artist signs out', (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await show(tester, phone, screen as Widget);
          await tester
              .runAsync(() => phone.container.read(signOutProvider)());
          await tester.pump();
          expect(find.text('Signing you out…'), findsOneWidget);
          expect(find.text(_title), findsNothing);
          await close(tester);
        });
      }

      for (final (name, screen) in [
        ('Create new tip link', const JarSetupScreen(recreate: true)),
        ('Revolut', const RelayMethodScreen(method: TipMethod.revolut)),
        ('Suggested amounts', const SuggestedAmountsScreen()),
        ('Song requests', const SongRequestsScreen()),
        ('Profile details', const AccountDetailsScreen()),
        ('Stripe', const StripeKeyScreen()),
        ('Connect Stripe', const StripeStepsScreen()),
        ('Get the key', const StripeGetKeyScreen()),
        ('Cards', const CardsScreen()),
        ('Notifications', const NotificationSettingsScreen()),
        ('Add a way to get tipped', const AddWayScreen()),
        ('Your tip page', const TipPageScreen()),
        ('Add Monzo',
            const WayFieldScreen(way: TipMethod.monzo, add: true)),
        ('First start: the QR code', const QrReadyScreen()),
        ('First start of today: the QR code', const OnboardingDoneScreen()),
        ('First start of today: Stripe', const ConnectScreen()),
      ]) {
        testWidgets('"$name" changes nothing, and has the message',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey]);
          await show(tester, phone);
          final page = find.byType(screen.runtimeType);
          unawaited(tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .push(MaterialPageRoute<void>(builder: (_) => screen)));
          await settle(tester);
          expect(page, findsOneWidget);
          Finder on(Finder what) => find.descendant(of: page, matching: what);
          expect(on(find.byType(SignedOutBody)), findsNothing);
          final buttons = find.byWidgetPredicate(
              (w) => w is ButtonStyleButton || w is InkWell || w is TextField);
          expect(on(buttons), findsWidgets);

          await end(tester, phone, _casey);
          expect(on(find.text(_title)), findsOneWidget);
          expect(on(find.text(_body)), findsOneWidget);
          expect(
              find.descendant(
                  of: page,
                  matching: find.ancestor(
                      of: find.text('Sign in with Google'), matching: buttons)),
              findsWidgets);
          expect(on(find.byType(TextField)), findsNothing);
          expect(on(find.byType(LtPrimaryButton)), findsOneWidget);

          await tap(tester, find.text('Sign in with Google'));
          expect(on(find.byType(SignedOutBody)), findsNothing);
          expect(on(buttons), findsWidgets);
          await close(tester);
        });
      }

      // The new flow has them on "Your tip page", which closes as a whole.
      for (final stripe in [if (!newFlow) ...[true, false]]) {
        final button = stripe ? 'Create new tip link' : 'New tip page link';
        for (final width in [700.0, 1300.0]) {
          testWidgets('Home has no "$button", $width wide', (tester) async {
            final phone =
                await phoneOf(tester, newFlow, [_casey], stripe: stripe);
            tester.view.physicalSize = Size(width, 1800);
            // The test font is twice as wide as the app's.
            tester.platformDispatcher.textScaleFactorTestValue = 0.6;
            addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
            await show(tester, phone);
            expect(find.text(button), findsOneWidget);
            await end(tester, phone, _casey);
            expect(find.text(button), findsNothing);
            expect(_card(_title), findsOneWidget);
            await tap(tester, find.text('Sign in with Google'));
            expect(find.text(button), findsOneWidget);
            await close(tester);
          });
        }
      }

      if (newFlow) {
        testWidgets('Home leads to the message, and fans still see the page',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey], stripe: true);
          await show(tester, phone);
          await end(tester, phone, _casey);
          await tap(tester, find.text('Edit'));
          expect(find.byType(TipPageScreen), findsOneWidget);
          expect(find.byType(SignedOutBody), findsOneWidget);
          await tester.pageBack();
          await settle(tester);
          expect(_card(_title), findsOneWidget);
          await tap(tester, find.text('See it as a fan'));
          expect(find.byType(FanViewScreen), findsOneWidget);
          expect(find.byType(SignedOutBody), findsNothing);
          await close(tester);
        });
      }

      testWidgets('"New tip page link" was tapped already: the page stays',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await phone.secure.writeRelaySecret('b1', 'secret');
        await show(tester, phone);
        if (newFlow) await tap(tester, find.text('Edit'));
        await tap(tester, find.text('New tip page link'));
        expect(find.byType(AlertDialog), findsOneWidget);
        await end(tester, phone, _casey);
        await tap(tester, find.widgetWithText(FilledButton, 'Replace link'));
        expect(phone.container.read(renewingTipPagesProvider), isEmpty);
        expect(phone.container.read(appStateProvider).relayJar!.jarId, 'jar_1');
        expect(newFlow ? find.text(_title) : _card(_title), findsOneWidget);
        await close(tester);
      });

      testWidgets('a song that was being typed is not kept anywhere',
          (tester) async {
        final phone = await phoneOf(tester, newFlow, [_casey]);
        await show(tester, phone);
        unawaited(tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(MaterialPageRoute<void>(
                builder: (_) => const SongRequestsScreen())));
        await settle(tester);
        await tap(tester, find.text('Add a song'));
        await tester.enterText(find.byType(TextField).first, 'Blackbird');
        await end(tester, phone, _casey);
        await tap(tester, find.byType(LtPrimaryButton).last);
        expect(find.text(_title), findsOneWidget);
        expect(
            phone.container.read(appStateProvider).band.songRequests.songs,
            isEmpty);
        expect(tester.takeException(), isNull);
        await close(tester);
      });

      group('the sixth account', () {
        final five = [
          for (var i = 1; i <= 5; i++)
            AppAccount(id: 'uid_$i', name: 'A$i', kind: AccountKind.google),
        ];
        const limit = "This phone already has 5 accounts. Open one you don't "
            'need and sign out of it. Then make a new code on your first phone.';

        Future<void> scan(WidgetTester tester, _Phone phone) async {
          await show(tester, phone, const Scaffold(body: Text('before')));
          unawaited(tester.state<NavigatorState>(find.byType(Navigator)).push(
              CodeEntryRoute<void>(
                  builder: (_) => const ScanDeviceScreen(
                      initialCode: '23456789ABCDEFGH'))));
          await settle(tester);
        }

        testWidgets('is refused before its code is used', (tester) async {
          final phone = await phoneOf(tester, newFlow, five);
          await scan(tester, phone);
          expect(phone.codes.redeemed, 0);
          expect(find.text(limit), findsOneWidget);
          await tap(tester, find.text('OK'));
          expect(find.text('before'), findsOneWidget);
          await close(tester);
        });

        testWidgets('reads the same when the last place went meanwhile',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, five.sublist(1));
          phone.codes.waiting = () async {
            final pending = await phone.sessions.begin();
            await _signInAs(pending.auth, five.first);
            await phone.sessions.commit(pending, five.first.id);
          };
          await scan(tester, phone);
          expect(phone.codes.redeemed, 1);
          expect(find.text(limit), findsOneWidget);
          await close(tester);
        });

        testWidgets('an ended sign-in takes no place', (tester) async {
          final phone = await phoneOf(tester, newFlow, five);
          await tester.runAsync(() => phone.end(five.last));
          phone.codes.waiting = () => Completer<void>().future;
          await scan(tester, phone);
          expect(phone.codes.redeemed, 1);
          expect(find.text(limit), findsNothing);
          await close(tester);
        });

        testWidgets('with Google: under the card of the ended one',
            (tester) async {
          final phone = await phoneOf(tester, newFlow, [_casey, ...five.sublist(1)]);
          await show(tester, phone);
          await end(tester, phone, _casey);
          await tester.runAsync(() async {
            final pending = await phone.sessions.begin();
            await _signInAs(pending.auth, five.first);
            await phone.sessions.commit(pending, five.first.id);
          });
          await tap(tester, find.text('Sign in with Google'));
          expect(phone.asked, isEmpty);
          expect(
              find.text("This phone already has 5 accounts. Open one you don't "
                  'need and sign out of it. Then try again.'),
              findsOneWidget);
          await close(tester);
        });
      });
    });
  }

  // Last, because the fonts stay for every test after it.
  group('on a phone held sideways', () {
    setUpAll(loadAppFonts);

    testWidgets('History shows the button', (tester) async {
      final phone = await phoneOf(tester, true, [_casey]);
      // An iPhone, with its bar at the bottom, in the longest language.
      tester.view.physicalSize = const Size(844, 390);
      tester.view.padding = const FakeViewPadding(bottom: 21);
      tester.view.viewPadding = const FakeViewPadding(bottom: 21);
      tester.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await show(tester, phone);
      phone.container
          .read(shellTabRequestProvider.notifier)
          .request(ShellTab.history);
      await end(tester, phone, _casey);
      final button = find.descendant(
          of: find.byType(SignedOutBody),
          matching: find.byType(LtPrimaryButton));
      final room = tester.getRect(find.byType(SignedOutBody));
      expect(tester.getRect(button).bottom, lessThanOrEqualTo(room.bottom));
      await close(tester);
    });
  });
}
