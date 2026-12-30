import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/firebase/sign_in_methods.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/sign_in_method.dart';
import 'package:live_tips/domain/sign_out_note.dart';
import 'package:live_tips/features/account/redirect_sign_in_gate.dart';
import 'package:live_tips/features/account/sign_out_flow_gate.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/sign_in_methods_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/route_depth.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';

/// "Sign out everywhere else" with the question whose the sign-ins are: what the
/// artist sees, what the server hears, and that it hears nothing before an
/// account of the artist's own is there.

const _uid = 'uid_ana';
const _google = kGoogleMethod; // casey@example.com
const _apple = kAppleMethod; // casey@example.org
const _foreign = SignInMethod(
    kind: AccountKind.google, id: 'google-max', email: 'max@example.com');

/// Answers like the server: what is not kept is unlinked.
class _Codes extends LinkCodeService {
  _Codes(this.auth, this.methods);

  final FakeAuthService auth;
  final FakeSignInMethodService methods;
  final calls = <({List<SignInMethod> keep, List<SignInMethod> remove})>[];

  /// Thrown by the next call.
  LinkCodeError? error;
  bool unfinished = false;
  int others = 2;

  /// Until this completes the answer waits.
  Completer<void>? gate;

  @override
  Future<RevokedSessions> revokeAllOtherDevices(String currentDeviceId,
      {List<SignInMethod> keep = const [],
      List<SignInMethod> remove = const []}) async {
    calls.add((keep: keep, remove: remove));
    await gate?.future;
    if (error case final e?) {
      error = null;
      throw e;
    }
    final gone = [
      for (final m in auth.user!.methods)
        if (!keep.contains(m)) (kind: m.kind, email: m.email),
    ];
    auth.user = auth.withMethods(keep);
    methods.list = {for (final m in keep) m.kind: m.id};
    return RevokedSessions(
        revokedCount: others,
        token: kOwnToken,
        unfinished: unfinished,
        removed: gone);
  }
}

class _Auth extends FakeAuthService {
  _Auth({super.user, super.nextUser});

  /// Thrown by the next look at the account.
  Object? unread;

  /// Removed on the server, but Firebase's web library still names them after
  /// every reload, until the next sign-in.
  List<SignInMethod> stillNamed = const [];

  @override
  Future<AuthUser?> refresh() async {
    if (unread case final error?) throw error;
    await super.refresh();
    return withMethods([...user!.methods, ...stillNamed]);
  }

  @override
  Future<AuthUser?> signInWithCustomToken(String token) {
    stillNamed = const [];
    return super.signInWithCustomToken(token);
  }
}

/// A set that is on the stage, or not.
class _Set extends LiveSessionController {
  _Set(this.playing);

  final bool playing;

  @override
  LiveState? build() => playing
      ? LiveState(
          session: LiveSession(
              id: 'set',
              startedAt: DateTime(2026),
              currency: 'eur',
              goalMinor: 1000))
      : null;

  void end() => state = null;
}

/// A set that was cut off and waits for "Resume session", or none.
class _Stored extends StoredSessionNotifier {
  _Stored(this.waits);

  final bool waits;

  @override
  LiveSession? build() => waits
      ? LiveSession(
          id: 'set',
          startedAt: DateTime(2026),
          currency: 'eur',
          goalMinor: 1000)
      : null;

  void discard() => state = null;
}

/// The profile that is open. Empty while the cloud has not answered.
class _Profile extends Notifier<String> {
  _Profile(this.atStart);

  final String atStart;

  @override
  String build() => atStart;

  void open(String id) => state = id;
}

final _profile = NotifierProvider<_Profile, String>(() => _Profile('foxes'));

class _Loaded extends LocalizationsDelegate<AppLocalizations> {
  const _Loaded(this.texts);

  final AppLocalizations texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(texts);

  @override
  bool shouldReload(_Loaded old) => false;
}

AuthUser _ana(List<SignInMethod> methods, {String? email = 'casey@example.com'}) =>
    AuthUser(
        uid: _uid,
        kind: methods.isEmpty ? AccountKind.anonymous : methods.first.kind,
        displayName: 'Ana',
        email: email,
        methods: methods);

class _World {
  _World(this.tester, this.local, this.auth, this.server)
      : codes = _Codes(auth, server);

  final WidgetTester tester;
  final LocalStore local;
  final _Auth auth;
  final FakeSignInMethodService server;
  final _Codes codes;
  final launched = <Uri>[];
  bool playing = false;
  bool stored = false;
  bool venue = false;

  /// Answers when the app asks for a token of its own.
  Future<String> Function() mint = () async => kOwnToken;
  String profile = 'foxes';
  AppLocalizations? texts;
  late ProviderContainer container;

  static Future<_World> open(
    WidgetTester tester,
    List<SignInMethod> methods, {
    KeptMethods? list,
    String? email = 'casey@example.com',
    SignOutNote? note,
    bool web = false,
    PendingRedirect? pending,
    BridgeResponse? bridge,
    List<SignInMethod>? afterTrip,
    bool venue = false,
    String profile = 'foxes',
    bool playing = false,
    bool stored = false,
    AppLocalizations? texts,
  }) async {
    await tester.binding.setSurfaceSize(const Size(420, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final local = await seededStore(bandName: 'The Foxes');
    await local.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(const AppAccount(
            id: 'uid_other', name: 'Other', kind: AccountKind.google))
        .withAccount(const AppAccount(
            id: _uid, name: 'Ana', kind: AccountKind.google))
        .withActive(_uid));
    if (note != null) await local.saveSignOutNote(_uid, note);
    if (pending != null) await local.savePendingRedirect(pending);
    final auth = _Auth(
        user: _ana(methods, email: email),
        nextUser: _ana(afterTrip ?? methods, email: email));
    final w = _World(tester, local, auth, FakeSignInMethodService(auth, list: list));
    w
      ..venue = venue
      ..profile = profile
      ..playing = playing
      ..stored = stored
      ..texts = texts;
    await w.start(web: web, bridge: bridge);
    return w;
  }

  /// The app starts, also again.
  Future<void> start({bool web = false, BridgeResponse? bridge}) async {
    await tester.pumpWidget(const SizedBox());
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      authServiceProvider.overrideWithValue(auth),
      signInMethodServiceProvider.overrideWithValue((_) => server),
      accountLinkCodesProvider.overrideWithValue((_) => codes),
      linkTokenMinterProvider.overrideWithValue((_) => mint()),
      webRedirectSignInProvider.overrideWithValue(web),
      bridgeResponseProvider.overrideWithValue(bridge),
      bridgeLauncherProvider.overrideWithValue((uri) async => launched.add(uri)),
      devicesProvider.overrideWith((ref) => Stream.value(const [])),
      liveSessionProvider.overrideWith(() => _Set(playing)),
      storedSessionProvider.overrideWith(() => _Stored(stored)),
      venueModeActiveProvider.overrideWithValue(venue),
      _profile.overrideWith(() => _Profile(profile)),
      rootWorldProvider.overrideWith((ref) {
        // Also what the real one watches.
        ref.watch(appStateProvider.select((a) => a.accountId));
        return RootWorld(
            accountId: ref.watch(
                accountsDirectoryProvider.select((d) => d.activeAccountId)),
            profileId: ref.watch(_profile));
      }),
      deviceRegistryProvider
          .overrideWithValue(DeviceRegistry(db: null, deviceId: 'dev_a')),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: texts?.locale,
        supportedLocales: [texts?.locale ?? const Locale('en')],
        localizationsDelegates: [
          if (texts case final texts?) _Loaded(texts),
          ...kTestL10nDelegates,
        ],
        theme: buildLightTheme(),
        navigatorObservers: [container.read(routeDepthObserverProvider)],
        home: RedirectSignInGate(
          child: SignOutFlowGate(
            child: Scaffold(
              body: Builder(
                builder: (context) => Column(children: [
                  for (final (name, page) in const [
                    ('security', SecurityScreen()),
                    ('methods', SignInMethodsScreen()),
                  ])
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(RootBoundRoute<void>(builder: (_) => page)),
                      child: Text(name),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    ));
    await settle();
  }

  /// Not pumpAndSettle: the page spins while it waits.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> tap(String text) async {
    final button = find.text(text).last;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await settle();
  }

  Future<void> back() async {
    await tester.tap(find.byType(BackButton).last);
    await settle();
  }

  Future<void> press() async {
    await tap('security');
    await tap('Sign out everywhere else');
  }

  Future<void> openProfile(String id) async {
    container.read(_profile.notifier).open(id);
    await settle();
  }

  Future<void> confirm() async {
    await tap('Continue');
    await tap('Sign out others');
  }

  SignOutNote? get note => local.readSignOutNote(_uid);

  void expectNobodySignedOut() => expect(codes.calls, isEmpty);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final one = find.text('Is this account yours?');
  final two = find.text('Are these accounts yours?');
  final choose = find.text('Now choose your own account');
  final finish = find.text("Let's finish this");
  final help = find.text('How do I know if it\'s mine?');

  /// How often the red sentence stands under an account.
  Finder marked() => find.textContaining('It will be removed and');

  testWidgets('nothing foreign: one more tap, and today\'s message',
      (tester) async {
    final w = await _World.open(tester, [_apple, _google]);
    await w.press();
    expect(two, findsOneWidget);
    expect(find.text('casey@example.com'), findsOneWidget);
    expect(find.text('casey@example.org'), findsOneWidget);
    expect(marked(), findsNothing);
    await w.tap('Continue');
    expect(find.text('Will be removed'), findsNothing);
    await w.tap('Sign out others');
    expect(w.codes.calls.single.keep, [_apple, _google]);
    expect(w.codes.calls.single.remove, isEmpty);
    expect(find.text('Signed out 2 other device(s).'), findsOneWidget);
    expect(w.auth.log, ['sign in again']);
    expect(w.local.readSignOutPress(), isNull);
  });

  testWidgets('a foreign account beside an own one is named, removed and named '
      'again', (tester) async {
    final w = await _World.open(tester, [_apple, _foreign]);
    await w.press();
    await w.tap('Not mine');
    expect(marked(), findsOneWidget);
    await w.tap('Continue');
    expect(find.text('Will be removed'), findsOneWidget);
    expect(find.text('Google, max@example.com'), findsOneWidget);
    expect(find.textContaining('Your other devices are signed out. Each one'),
        findsOneWidget);
    await w.tap('Cancel');
    w.expectNobodySignedOut();
    await w.confirm();
    expect(w.codes.calls.single.keep, [_apple]);
    expect(w.codes.calls.single.remove, [_foreign]);
    expect(find.text('Everyone else is signed out'), findsOneWidget);
    expect(find.text('Google, max@example.com'), findsOneWidget);
    expect(find.text('Apple, casey@example.org'), findsOneWidget);
    expect(find.text('Other devices signed out'), findsOneWidget);
    await w.tap('OK');
    expect(find.byType(SecurityScreen), findsOneWidget);
  });

  testWidgets('an account that opens nothing starts as "Not mine", at every '
      'press', (tester) async {
    final w = await _World.open(tester, [_apple, _foreign],
        list: {AccountKind.apple: _apple.id});
    for (var i = 0; i < 2; i++) {
      await w.press();
      expect(
          find.textContaining("It can't open your live.tips account now."),
          findsOneWidget);
      await w.back();
      await w.back();
    }
    await w.press();
    await w.confirm();
    expect(w.codes.calls.single.remove, [_foreign]);
  });

  testWidgets('the list changed: the new one has no answer, and "Continue" '
      'waits for it', (tester) async {
    final w = await _World.open(tester, [_apple]);
    await w.press();
    expect(one, findsOneWidget);
    w.codes.error = const LinkCodeError(
        LinkCodeErrorKind.unknown, null, MethodRefusal.changed);
    w.auth.user = _ana([_apple, _foreign]);
    await w.confirm();
    expect(find.text('This list has just changed.'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Tap “Mine” or “Not mine” first.'), findsOneWidget);
    expect(w.local.readSignOutPress(), isNull);
    w.codes.calls.clear();
    await w.tap('Continue');
    expect(find.text('Sign out others'), findsNothing);
    await w.tap('Not mine');
    await w.confirm();
    expect(w.codes.calls.single.remove, [_foreign]);
  });

  testWidgets('without internet nobody is signed out, and it can be tried '
      'again', (tester) async {
    final w = await _World.open(tester, [_apple]);
    w.auth.unread = TimeoutException('offline');
    await w.press();
    expect(find.text('Nobody was signed out'), findsOneWidget);
    w.auth.unread = null;
    await w.tap('Try again');
    expect(one, findsOneWidget);
    w.server.errors['kept'] = TimeoutException('offline');
    await w.back();
    await w.tap('Sign out everywhere else');
    expect(find.text('Nobody was signed out'), findsOneWidget);
    w.expectNobodySignedOut();
  });

  testWidgets('nobody leaves while the others are signed out', (tester) async {
    final w = await _World.open(tester, [_apple]);
    await w.press();
    final gate = w.codes.gate = Completer<void>();
    await w.confirm();
    expect(find.text('Keep live.tips open.'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    await tester.binding.handlePopRoute();
    await w.settle();
    expect(find.text('Keep live.tips open.'), findsOneWidget);
    gate.complete();
    await w.settle();
    expect(find.text('Signed out 2 other device(s).'), findsOneWidget);
  });

  testWidgets('not finished: "Try again" asks again', (tester) async {
    final w = await _World.open(tester, [_apple]);
    await w.press();
    w.codes.unfinished = true;
    await w.confirm();
    expect(find.text('Not finished yet'), findsOneWidget);
    await w.tap('Try again');
    expect(one, findsOneWidget);
  });

  testWidgets('what went at the first try is named after the second, and no '
      'device is counted when there was none', (tester) async {
    final w = await _World.open(tester, [_apple, _foreign]);
    await w.press();
    await w.tap('Not mine');
    w.codes
      ..unfinished = true
      ..others = 0;
    await w.confirm();
    w.codes.unfinished = false;
    await w.tap('Try again');
    expect(one, findsOneWidget);
    await w.confirm();
    expect(w.codes.calls.last.remove, isEmpty);
    expect(find.text('Everyone else is signed out'), findsOneWidget);
    expect(find.text('Google, max@example.com'), findsOneWidget);
    expect(find.text('Other devices signed out'), findsNothing);
  });

  testWidgets('a guest who opened "Sign-in methods" on a slow connection keeps '
      'the session of the sign-out', (tester) async {
    final w = await _World.open(tester, [], email: null, web: true);
    final slow = Completer<String>();
    w.mint = () => slow.future;
    await w.tap('methods');
    await w.back();
    await tester.pump(const Duration(seconds: 16));
    await w.press();
    await w.tap('Sign out others');
    expect(find.text('Signed out 2 other device(s).'), findsOneWidget);
    expect(w.auth.redeemedTokens, [kOwnToken]);
    slow.complete('from before');
    await w.settle();
    expect(w.auth.redeemedTokens, [kOwnToken]);
  });

  testWidgets('a guest is asked nothing new', (tester) async {
    final w = await _World.open(tester, [], email: null);
    await w.press();
    await w.tap('Sign out others');
    expect(w.codes.calls.single.keep, isEmpty);
    expect(find.text('Signed out 2 other device(s).'), findsOneWidget);
  });

  testWidgets('a guest who turns out to have an account linked sees the page',
      (tester) async {
    final w = await _World.open(tester, [], email: null);
    await w.press();
    w.codes.error = const LinkCodeError(
        LinkCodeErrorKind.unknown, null, MethodRefusal.noneLeft);
    w.auth.user = _ana([_foreign]);
    await w.tap('Sign out others');
    expect(one, findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  for (final list in <KeptMethods?>[
    null,
    {AccountKind.google: _google.id},
  ]) {
    testWidgets(
        'the only sign-in is gone '
        '${list == null ? '' : 'from an account with a list '}'
        'though the account has an email: it asks for one and sends nothing',
        (tester) async {
      final w = await _World.open(tester, [], list: list);
      await w.press();
      expect(finish, findsOneWidget);
      expect(find.text("You can't sign in again yet."), findsOneWidget);
      w.expectNobodySignedOut();
      expect(w.server.list, list);
      await w.tap('Not now');
      expect(find.byType(SecurityScreen), findsOneWidget);
      // It comes back at the next start, and not before.
      await w.back();
      expect(finish, findsNothing);
      await w.start();
      expect(finish, findsOneWidget);
      w.expectNobodySignedOut();
    });
  }

  group('the only account is foreign, on a phone:', () {
    /// Has to be reset before the test ends, not after it.
    void onPhone(String what, Future<void> Function(WidgetTester) body) =>
        testWidgets(what, (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          try {
            await body(tester);
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        });

    Future<_World> marking(WidgetTester tester, {KeptMethods? list}) async {
      final w = await _World.open(tester, [_foreign], list: list);
      await w.press();
      await w.tap('Not mine');
      await w.tap('Continue');
      expect(choose, findsOneWidget);
      expect(find.textContaining('before we remove max@example.com. Choose '
          'your Google or Apple account.'), findsOneWidget);
      expect(find.text('max@example.com is removed.', findRichText: true),
          findsOneWidget);
      w.expectNobodySignedOut();
      return w;
    }

    for (final list in <KeptMethods?>[
      null,
      {AccountKind.google: _foreign.id},
    ]) {
      final where = list == null ? '' : ' (with a list)';
      onPhone('the other kind is added, and the rest runs by itself$where',
          (tester) async {
        final w = await marking(tester, list: list);
        w.auth.picks = _apple;
        await w.tap('Choose my Apple account');
        expect(w.codes.calls.single.keep, [_apple]);
        expect(w.codes.calls.single.remove, [_foreign]);
        expect(find.text('Everyone else is signed out'), findsOneWidget);
        expect(w.note, isNull);
      });

      onPhone('so it is with the same kind$where', (tester) async {
        final w = await marking(tester, list: list);
        w.auth.picks = _google;
        await w.tap('Choose my Google account');
        expect(w.codes.calls.single.keep, [_google]);
        // It is not linked any more.
        expect(w.codes.calls.single.remove, isEmpty);
        expect(w.auth.user!.methods, [_google]);
        expect(find.text('Everyone else is signed out'), findsOneWidget);
        expect(find.text('Google, max@example.com'), findsOneWidget);
        expect(find.text('Google, casey@example.com'), findsOneWidget);
      });
    }

    onPhone('two marked accounts, and the own one takes the place of one: both '
        'are named', (tester) async {
      final w = await _World.open(tester, [_apple, _foreign]);
      await w.press();
      for (final button in find.text('Not mine').evaluate().toList()) {
        await tester.tap(find.byWidget(button.widget));
        await w.settle();
      }
      await w.tap('Continue');
      w.auth.picks = _google;
      await w.tap('Choose my Google account');
      expect(w.codes.calls.single.remove, [_apple]);
      expect(find.text('Apple, casey@example.org'), findsOneWidget);
      expect(find.text('Google, max@example.com'), findsOneWidget);
    });

    onPhone('the marked account again: back to the question', (tester) async {
      final w = await marking(tester);
      w.auth.picks = _foreign;
      await w.tap('Choose my Google account');
      expect(find.text('You chose the same account again.'), findsOneWidget);
      expect(marked(), findsOneWidget);
      w.expectNobodySignedOut();
      // It is theirs after all.
      await w.tap('Mine');
      await w.confirm();
      expect(w.codes.calls.single.keep, [_foreign]);
    });

    onPhone('a closed page: nothing happened', (tester) async {
      final w = await marking(tester);
      await w.tap('Choose my Google account');
      expect(choose, findsOneWidget);
      w.expectNobodySignedOut();
      expect(w.auth.user!.methods, [_foreign]);
      // Back twice ends it for good.
      await w.back();
      expect(one, findsOneWidget);
      await w.back();
      expect(w.note, isNull);
      await w.back();
      await w.start();
      expect(one, findsNothing);
    });

    onPhone('a link that fails after the removal: the app asks again, also '
        'after a restart, and signs nobody out', (tester) async {
      final w = await marking(tester);
      w.auth
        ..picks = _google
        ..linkError = FirebaseAuthException(code: 'internal-error');
      await w.tap('Choose my Google account');
      expect(w.auth.user!.methods, isEmpty);
      expect(finish, findsOneWidget);
      w.expectNobodySignedOut();
      await w.start();
      expect(finish, findsOneWidget);
      w.auth.linkError = null;
      await w.tap('Choose my Google account');
      expect(w.codes.calls.single.keep, [_google]);
      expect(w.note, isNull);
      expect(find.text('Everyone else is signed out'), findsOneWidget);
      expect(find.text('Google, max@example.com'), findsOneWidget);
    });

    onPhone('another account came while the artist chose theirs: the app does '
        'not go on by itself', (tester) async {
      final w = await marking(tester);
      w.auth.picks = _apple;
      const stranger = SignInMethod(
          kind: AccountKind.google, id: 'google-3', email: 'x@example.com');
      w.auth.onLink = () => w.auth.user = _ana([stranger, _apple]);
      await w.tap('Choose my Apple account');
      w.expectNobodySignedOut();
      expect(two, findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(marked(), findsNothing);
    });

    onPhone('an account that opens another live.tips account: nothing is '
        'removed, and the help protects this one', (tester) async {
      final w = await marking(tester);
      w.auth.picks = _google;
      w.server.errors['remove'] = const MethodRefusedException(MethodRefusal.inUse);
      await w.tap('Choose my Google account');
      expect(choose, findsOneWidget);
      expect(
          find.text(
              'This Google account already opens another live.tips account.'),
          findsOneWidget);
      expect(w.auth.user!.methods, [_foreign]);
      await w.tap('I only have this one');
      expect(find.text('Free your Google account'), findsOneWidget);
      expect(w.note!.keepAccount, isTrue);
      expect(
          find.text("In Settings, tap the account's name. Then tap Security and "
              'Delete account.', findRichText: true),
          findsOneWidget);
      // Said here, and not once more where they sign in with it.
      expect(w.container.read(authControllerProvider).error, isNull);
      await w.tap('OK');
      expect(find.byType(SecurityScreen), findsOneWidget);
      await w.tap('Delete account');
      expect(find.text('This is the account you want to keep.'), findsOneWidget);
      await w.tap('OK');
      expect(find.byType(TextField), findsNothing);

      // Away and back: the app asks again.
      final directory = w.container.read(accountsDirectoryProvider.notifier);
      await directory.setActive('uid_other');
      await w.settle();
      expect(one, findsNothing);
      await directory.setActive(_uid);
      await w.settle();
      expect(one, findsOneWidget);
      expect(find.text("You didn't finish."), findsOneWidget);
      expect(marked(), findsOneWidget);
      // Ending it lifts the protection.
      await w.back();
      expect(w.note, isNull);
      w.expectNobodySignedOut();
    });
  });

  testWidgets('in a browser an account that was removed elsewhere is not asked '
      'about', (tester) async {
    final w = await _World.open(tester, [_apple], web: true);
    w.auth.stillNamed = [_foreign];
    await w.press();
    expect(one, findsOneWidget);
    expect(find.text('max@example.com'), findsNothing);
    await w.confirm();
    expect(w.codes.calls.single.keep, [_apple]);
  });

  group('the only account is foreign, on the web:', () {
    const trip = PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: true,
        uid: _uid,
        origin: RedirectOrigin.signOutOthers,
        nonce: 'n1');
    const note = SignOutNote(marked: [_foreign]);
    BridgeResponse back({String? id, String? error}) => BridgeResponse(
        nonce: 'n1',
        token: error == null ? 'token' : null,
        linkedId: id,
        error: error);

    testWidgets('it goes, the page leaves, and the answers are stored',
        (tester) async {
      final w = await _World.open(tester, [_foreign], web: true);
      await w.press();
      await w.tap('Not mine');
      await w.tap('Continue');
      expect(find.text('Google or Apple opens, then you come back here.'),
          findsOneWidget);
      await w.tap('Choose my Google account');
      expect(w.auth.log, ['sign in again', 'remove google for somebody']);
      expect(w.launched, hasLength(1));
      expect(w.note!.marked, [_foreign]);
      final record = w.local.readPendingRedirect()!;
      expect(record.origin, RedirectOrigin.signOutOthers);
      w.expectNobodySignedOut();
    });

    testWidgets('back before the profile is there, it waits', (tester) async {
      final w = await _World.open(tester, [_foreign],
          web: true,
          note: note,
          pending: trip,
          bridge: back(id: _google.id),
          afterTrip: [_google],
          profile: '');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      w.expectNobodySignedOut();
      await w.openProfile('foxes');
      expect(w.codes.calls.single.keep, [_google]);
      expect(find.text('Everyone else is signed out'), findsOneWidget);
    });

    testWidgets('back with an own account the rest runs by itself',
        (tester) async {
      final w = await _World.open(tester, [],
          web: true,
          note: note,
          pending: trip,
          bridge: back(id: _google.id),
          afterTrip: [_google]);
      expect(w.codes.calls.single.keep, [_google]);
      // Gone before the trip.
      expect(find.text('Everyone else is signed out'), findsOneWidget);
      expect(find.text('Google, max@example.com'), findsOneWidget);
      expect(w.note, isNull);
    });

    testWidgets('another Google is there instead: the page asks',
        (tester) async {
      const stranger = SignInMethod(
          kind: AccountKind.google, id: 'google-3', email: 'x@example.com');
      for (final bridge in [
        back(id: _google.id),
        back(error: 'auth/provider-already-linked'),
      ]) {
        final w = await _World.open(tester, [stranger],
            web: true, note: note, pending: trip, bridge: bridge);
        w.expectNobodySignedOut();
        expect(w.auth.log, isNot(contains(startsWith('keep'))));
        expect(one, findsOneWidget);
        expect(find.text('New'), findsOneWidget);
      }
    });

    testWidgets('the marked account again: the page asks', (tester) async {
      final w = await _World.open(tester, [],
          web: true,
          note: note,
          pending: trip,
          bridge: back(id: _foreign.id),
          afterTrip: [_foreign]);
      w.expectNobodySignedOut();
      expect(find.text('You chose the same account again.'), findsOneWidget);
      expect(marked(), findsOneWidget);
    });

    testWidgets('they closed Google\'s page: it asks for an account, now and '
        'after a restart', (tester) async {
      final w = await _World.open(tester, [],
          web: true,
          note: note,
          pending: trip,
          bridge: back(error: 'auth/popup-closed-by-user'));
      expect(finish, findsOneWidget);
      w.expectNobodySignedOut();
      await w.start(web: true);
      expect(finish, findsOneWidget);
      w.expectNobodySignedOut();
    });

    testWidgets('it opens another live.tips account: said where they can '
        'choose another', (tester) async {
      final w = await _World.open(tester, [],
          web: true,
          note: note,
          pending: trip,
          bridge: back(error: 'auth/credential-already-in-use'));
      expect(finish, findsOneWidget);
      expect(find.text('Choose a different account.'), findsOneWidget);
      expect(find.text('I only have this one'), findsOneWidget);
      expect(w.container.read(authControllerProvider).error, isNull);
      w.expectNobodySignedOut();
    });
  });

  testWidgets('back from linking in Settings, the artist is in and hears that '
      'the new account may be missing', (tester) async {
    final w = await _World.open(tester, [_apple], web: true);
    w.server
      ..list = {AccountKind.apple: _apple.id}
      ..errors['keep'] = TimeoutException('offline');
    w.auth.nextUser = _ana([_apple, _google]);
    await w.local.savePendingRedirect(const PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: true,
        uid: _uid,
        origin: RedirectOrigin.settings,
        nonce: 'n1'));
    await w.start(
        web: true,
        bridge: BridgeResponse(
            nonce: 'n1', token: 'token', linkedId: _google.id));
    expect(w.container.read(authControllerProvider).user!.methods,
        [_apple, _google]);
    expect(
        find.text('Your Google account may not be added yet. To check, go to '
            "Settings, tap your account's name, then “Sign-in methods”."),
        findsOneWidget);
    expect(w.container.read(shellTabRequestProvider), isNotNull,
        reason: 'they go on where they left');
  });

  group('the answer got lost', () {
    testWidgets('and this device was signed out: the sheet names the account '
        'that stays', (tester) async {
      final w = await _World.open(tester, [_google]);
      await w.press();
      w.codes.error = const LinkCodeError(LinkCodeErrorKind.unknown);
      await w.tap('Continue');
      w.auth.unread = FirebaseAuthException(code: 'user-token-expired');
      await w.tap('Sign out others');
      expect(find.text('Sign in again'), findsOneWidget);
      expect(
          find.text('This device was signed out too. Sign in with your Google '
              'account casey@example.com.'),
          findsOneWidget);
      // Signing in again forgets the email.
      w.auth.nextUser = _ana([_google]);
      await w.tap('Sign in with Google');
      expect(find.text('Sign in again'), findsNothing);
      expect(w.container.read(authControllerProvider).user?.uid, _uid);
      expect(w.local.readSignOutPress(), isNull);
    });

    testWidgets('and this session still works: today\'s message, and the way back '
        'in is there if it ends a moment later', (tester) async {
      final w = await _World.open(tester, [_google]);
      await w.press();
      w.codes.error = const LinkCodeError(LinkCodeErrorKind.unknown);
      await w.confirm();
      expect(find.text("Couldn't sign the other devices out."), findsOneWidget);
      expect(w.container.read(authControllerProvider).user?.uid, _uid);
      expect(w.local.readSignOutPress()?.kept, _google);
      // The next one that comes through needs no way back.
      await tester.pump(const Duration(seconds: 5));
      await w.settle();
      await w.tap('Sign out everywhere else');
      await w.confirm();
      expect(w.local.readSignOutPress(), isNull);
    });

    testWidgets('and nobody knows: the way back in stays noted', (tester) async {
      final w = await _World.open(tester, [_google]);
      await w.press();
      w.codes.error = const LinkCodeError(LinkCodeErrorKind.unknown);
      await w.tap('Continue');
      w.auth.unread = TimeoutException('offline');
      await w.tap('Sign out others');
      expect(find.text("Couldn't sign the other devices out."), findsOneWidget);
      expect(w.local.readSignOutPress()?.kept, _google);
    });
  });

  group('an address hidden by Apple', () {
    const hidden = SignInMethod(
        kind: AccountKind.apple,
        id: 'apple-1',
        email: 'k7x2m9q4tz@privaterelay.appleid.com');

    testWidgets('comes with help for the device in the hand', (tester) async {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        debugDefaultTargetPlatformOverride = platform;
        final w = await _World.open(tester, [hidden, _google]);
        await w.press();
        expect(find.text('Email hidden by Apple'), findsOneWidget);
        expect(help, findsOneWidget);
        await w.tap("How do I know if it's mine?");
        expect(
            find.text("Open the iPhone's Settings app, then tap your name.",
                findRichText: true),
            platform == TargetPlatform.iOS ? findsOneWidget : findsNothing);
        expect(
            find.text('Look at the address there. Does it start with k7x2m9?',
                findRichText: true),
            findsOneWidget);
        await w.tap('OK');
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('and no address at all', (tester) async {
      final w = await _World.open(tester,
          [const SignInMethod(kind: AccountKind.apple, id: 'apple-1')]);
      await w.press();
      expect(find.text('Email not known'), findsOneWidget);
      await w.tap('Not mine');
      await w.tap('Continue');
      expect(find.textContaining('before we remove this Apple account.'),
          findsOneWidget);
    });
  });

  group('"Sign-in methods"', () {
    testWidgets('shows what opens nothing and removes it without a question',
        (tester) async {
      final w = await _World.open(tester, [_apple, _foreign],
          list: {AccountKind.apple: _apple.id});
      await w.tap('methods');
      expect(find.text('max@example.com'), findsOneWidget);
      expect(find.text("Can't open this live.tips account"), findsOneWidget);
      await w.tap('Remove');
      expect(find.text('Google removed.'), findsOneWidget);
      expect(w.auth.log, contains('remove google'));
      expect(w.auth.user!.methods, [_apple]);
    });

    testWidgets('shows an account that another device has linked since',
        (tester) async {
      final w = await _World.open(tester, [_apple]);
      expect(w.container.read(authControllerProvider).user!.methods, [_apple]);
      w.auth.user = _ana([_apple, _foreign]);
      await w.tap('methods');
      expect(find.text('max@example.com'), findsOneWidget);
    });

    testWidgets('without internet shows what the app knows', (tester) async {
      final w = await _World.open(tester, [_apple]);
      w.auth.unread = TimeoutException('offline');
      await w.tap('methods');
      expect(find.text('casey@example.org'), findsOneWidget);
    });

    testWidgets('in a browser what was removed leaves the page', (tester) async {
      final w = await _World.open(tester, [_apple, _foreign],
          list: {AccountKind.apple: _apple.id}, web: true);
      w.auth.stillNamed = [_foreign];
      await w.tap('methods');
      await w.tap('Remove');
      expect(find.text('Google removed.'), findsOneWidget);
      expect(find.text('max@example.com'), findsNothing);
    });

    testWidgets('says what "Unlink" does on an account with a list',
        (tester) async {
      for (final list in <KeptMethods?>[
        null,
        {AccountKind.apple: _apple.id, AccountKind.google: _google.id},
      ]) {
        final w = await _World.open(tester, [_apple, _google], list: list);
        await w.tap('methods');
        await w.tap('Unlink');
        expect(
            find.text("After this, casey@example.com can't open this live.tips "
                'account. You can still sign in with Apple. Some devices that '
                'signed in with Google may have to sign in again.'),
            list == null ? findsNothing : findsOneWidget);
      }
    });

    testWidgets('leads to the sign-out for an account nobody knows',
        (tester) async {
      final w = await _World.open(tester, [_foreign]);
      await w.tap('methods');
      await w.tap("Don't know one of these accounts?");
      expect(one, findsOneWidget);
    });

    testWidgets('sends Android to the browser for Apple, with a list only',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const hint = 'To add Apple, open live.tips in the browser on this phone.';
      for (final list in <KeptMethods?>[
        null,
        {AccountKind.google: _google.id},
      ]) {
        final w = await _World.open(tester, [_google], list: list);
        await w.tap('methods');
        expect(find.text(hint), list == null ? findsNothing : findsOneWidget);
        expect(find.text('Link'), list == null ? findsOneWidget : findsNothing);
      }
      debugDefaultTargetPlatformOverride = null;
    });
  });

  testWidgets('it does not open above a running set, and opens after it',
      (tester) async {
    final w = await _World.open(tester, [_foreign],
        note: const SignOutNote(marked: [_foreign]), playing: true);
    expect(one, findsNothing);
    (w.container.read(liveSessionProvider.notifier) as _Set).end();
    await w.settle();
    expect(one, findsOneWidget);
    expect(find.text("You didn't finish."), findsOneWidget);
    w.expectNobodySignedOut();
  });

  testWidgets('a set that waits to be resumed comes first', (tester) async {
    final w = await _World.open(tester, [],
        note: const SignOutNote(marked: [_foreign]), stored: true);
    expect(finish, findsNothing);
    (w.container.read(storedSessionProvider.notifier) as _Stored).discard();
    await w.settle();
    expect(finish, findsOneWidget);
  });

  testWidgets('"Delete account" says which account it is', (tester) async {
    const hidden = SignInMethod(
        kind: AccountKind.apple,
        id: 'apple-1',
        email: 'k7x2m9q4tz@privaterelay.appleid.com');
    for (final (methods, email, lines) in [
      ([_google], null, ['Google', 'casey@example.com']),
      (
        [hidden, _google],
        null,
        ['Apple', 'Email hidden by Apple', hidden.email!, 'casey@example.com']
      ),
      (<SignInMethod>[], 'ana@example.com', ['ana@example.com']),
      (<SignInMethod>[], null, ['Ana']),
    ]) {
      final w = await _World.open(tester, methods, email: email);
      await w.tap('security');
      await w.tap('Delete account');
      expect(find.text('Delete this account?'), findsOneWidget);
      for (final line in lines) {
        expect(
            find.descendant(
                of: find.byType(AlertDialog),
                matching: find.text(line, findRichText: true)),
            findsOneWidget,
            reason: line);
      }
    }
  });

  testWidgets('at the start it waits for the profile, and another profile does '
      'not end it', (tester) async {
    final w = await _World.open(tester, [_foreign],
        note: const SignOutNote(marked: [_foreign]), profile: '');
    expect(one, findsNothing);
    await w.openProfile('foxes');
    expect(one, findsOneWidget);
    await w.openProfile('owls');
    expect(one, findsOneWidget);
    // Their own way back does.
    await w.back();
    expect(one, findsNothing);
    w.expectNobodySignedOut();
  });

  testWidgets('it does not open on the tablet of a venue', (tester) async {
    final w = await _World.open(tester, [_foreign],
        note: const SignOutNote(marked: [_foreign]), venue: true);
    expect(one, findsNothing);
    w.expectNobodySignedOut();
  });

  for (final locale in kSupportedLocales) {
    testWidgets('on a small phone everything fits: $locale', (tester) async {
      final s = (await tester.runAsync(() => AppLocalizations.load(locale)))!;
      // The letters of the test font are square, so wider than real ones.
      tester.platformDispatcher.textScaleFactorTestValue = 0.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final w = await _World.open(tester, [_foreign], texts: s);
      await tester.binding.setSurfaceSize(const Size(360, 640));
      await w.tap('security');
      await w.tap(s.t('settings.security.sign_out_others'));
      expect(find.text(s.t('sign_out_others.heading_one')), findsOneWidget);
      await w.tap(s.t('sign_out_others.not_mine'));
      await w.tap(s.t('onboarding.method_select.continue'));
      expect(find.text(s.t('sign_out_others.choose_title')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
