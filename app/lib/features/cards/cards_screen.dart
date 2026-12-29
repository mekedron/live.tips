import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/stripe_onboarding.dart';
import '../../core/theme.dart';
import '../../data/stripe/stripe_client.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../domain/pending_redirect.dart';
import '../../domain/stripe_connection.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/cards_trip.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/terms_notice.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/sign_in_sheet.dart';
import '../account/signed_out.dart';
import '../first_start/choose_way_screen.dart';
import '../first_start/qr_ready_screen.dart';
import '../first_start/start_flow.dart';
import '../first_start/start_widgets.dart';
import '../save/save_cards.dart';
import '../save/save_profile.dart';
import '../save/saved_profiles_screen.dart';
import '../stripe/stripe_connected_view.dart';
import '../stripe/stripe_key_form.dart';
import '../stripe/stripe_widgets.dart';
import 'no_key_sheet.dart';

/// Where an artist creates an account at Stripe.
const kStripeSignUpUrl = 'https://dashboard.stripe.com/register';

Route<bool> cardsRoute({bool paste = false, bool start = false}) =>
    MaterialPageRoute<bool>(
        builder: (_) => CardsScreen(paste: paste, start: start));

/// To Stripe for a key and back. True once cards work.
Future<bool> openCards(BuildContext context, {bool paste = false}) async =>
    await Navigator.of(context).push(cardsRoute(paste: paste)) ?? false;

enum _Step {
  /// "Save your profile", before Stripe is opened.
  save,

  /// Signed in, and the profile is on its way.
  saving,

  /// What to do at Stripe.
  connect,

  /// "First, create your Stripe account".
  account,

  /// Back from Stripe.
  paste,

  /// The app may not read what was copied.
  field,
  connecting,

  /// The key is there, and [_Problem] says why it does not go on.
  problem,
  done,
}

enum _Problem {
  /// Not a key at all, or one that Stripe does not know.
  notTheKey,

  /// A key from another place in Stripe.
  otherKey,
  rights,

  /// Goes on by itself.
  offline,
  stripeBusy,
  ours,
  otherAccount,

  /// The current terms have to be accepted first.
  terms;

  /// Trying again with the same key can help.
  bool get passes => this == offline || this == stripeBusy || this == ours;
}

/// "Cards": saves the profile, sends the artist to Stripe for a key, and
/// connects it with one tap when they are back.
class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key, this.paste = false, this.start = false});

  /// The artist has been at Stripe already.
  final bool paste;

  /// A step of the first start: "Do this later" leads Home.
  final bool start;

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('start.cards.title'),
        child: _CardsPage(paste: paste, start: start),
      );
}

class _CardsPage extends ConsumerStatefulWidget {
  const _CardsPage({required this.paste, required this.start});

  final bool paste;
  final bool start;

  @override
  ConsumerState<_CardsPage> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<_CardsPage>
    with WidgetsBindingObserver {
  static const _tries = 3;

  _Step _step = _Step.connect;
  _Problem _problem = _Problem.notTheKey;
  KeyCheckResult? _checks;

  /// The pasted key, only here and only until Stripe has answered.
  String? _key;
  bool _changesAccount = false;
  final _field = TextEditingController();

  /// The phone asks whether the app may read what was copied.
  bool _asking = false;
  Timer? _askingSoon;

  /// Whose cards these are. A key never goes to another profile.
  late RootWorld _world;

  Completer<void>? _pausing;
  bool _newCode = false;
  bool _oldLinkOff = false;
  bool _pageHasOldLink = false;
  StripeConnected? _connected;

  late final StripeKeyController _keys;
  late final StripeTrip _trip;
  late final CardsWaitNotifier _wait;
  late final VoidCallback _deaf;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _keys = ref.read(stripeKeyProvider.notifier)..keyPageOpened();
    _trip = ref.read(stripeTripProvider);
    _wait = ref.read(cardsWaitProvider.notifier);
    _deaf = ref.read(onlineNewsProvider)(_goOn);
    _world = ref.read(rootWorldProvider);
    if (widget.paste) {
      _step = _Step.paste;
    } else if (_savingNow) {
      _step = _Step.saving;
    } else if (canSaveProfileNow(ref)) {
      _step = _Step.save;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _deaf();
    _askingSoon?.cancel();
    _keys.keyPageClosed();
    _key = null;
    _field.dispose();
    if (_pausing case final pausing? when !pausing.isCompleted) {
      pausing.complete();
    }
    // Not now: the page may close while the app is building.
    unawaited(Future.microtask(() => _wait.set(false)).catchError((_) {}));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _goOn();
  }

  void _goOn() {
    if (_pausing case final pausing? when !pausing.isCompleted) {
      pausing.complete();
    }
  }

  void _go(_Step step) {
    if (mounted) setState(() => _step = step);
  }

  // --- Saving the profile first ---

  /// A profile of this phone is on its way into an account.
  bool get _savingNow =>
      ref.read(artistKindProvider) == ArtistKind.noAccount &&
      ref.read(localStoreProvider).readProfileSave() != null &&
      ref.read(profileSaveProvider)?.phase != SavePhase.failed;

  Future<void> _signedIn({required bool guest}) async {
    if (!guest) {
      _go(_Step.saving);
      _tellWaiting();
    }
    await profileSignedIn(context, ref, guest: guest);
    if (mounted) _lookAtSaving();
  }

  /// The move waits as long as somebody works with the profile. Here nobody
  /// does, as long as nothing covers this page.
  void _tellWaiting() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final waits = _step == _Step.saving &&
            (ModalRoute.of(context)?.isCurrent ?? false);
        _wait.set(waits);
        // [ProfileSaveHost] asks only when Home is in sight.
        if (waits &&
            ref.read(profileSaveProvider)?.phase == SavePhase.asking) {
          Navigator.of(context).push(savedProfilesRoute());
        }
      });

  void _lookAtSaving() {
    if (!mounted) return;
    if (_step == _Step.save) {
      // A guest added a sign-in, and nothing had to move.
      if (ref.read(artistKindProvider) == ArtistKind.signedIn) {
        _go(_Step.connect);
      }
      return;
    }
    if (_step != _Step.saving) return;
    final save = ref.read(profileSaveProvider);
    if (ref.read(localStoreProvider).readProfileSave() != null) return;
    if (save == null) {
      // The artist went back, or the sign-in is over.
      _go(_Step.save);
    } else if (save.phase == SavePhase.done &&
        !ref.read(appStateProvider).switching) {
      _afterSaving();
    }
  }

  void _afterSaving() {
    final now = ref.read(rootWorldProvider);
    if (now.profileId != _world.profileId) return _leave();
    _world = now;
    _go(_Step.connect);
  }

  /// Another profile is open: this page is none of its business.
  void _lookAtWorld(RootWorld now) {
    if (now != _world && _step != _Step.saving) _leave();
  }

  // --- To Stripe and back ---

  void _openStripe() {
    // Not awaited: a browser opens a page only right at the tap.
    unawaited(_trip.begin(_world.profileId));
    unawaited(_keys.goesForKey());
    ref.read(openPageProvider)(createKeyUrl(
        webhook: ref.read(artistKindProvider) == ArtistKind.signedIn));
    _key = null;
    _changesAccount = false;
    _go(_Step.paste);
  }

  Future<void> _paste() async {
    if (_askingSoon != null) return;
    _askingSoon = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _asking = true);
    });
    String? text;
    try {
      text = (await Clipboard.getData('text/plain'))?.text?.trim();
    } catch (_) {
      // Refused, or the browser cannot do it: the artist pastes it by hand.
    }
    _askingSoon?.cancel();
    _askingSoon = null;
    if (!mounted) return;
    setState(() => _asking = false);
    if (text == null || text.isEmpty) return _go(_Step.field);
    _take(text);
  }

  void _pasteByHand() {
    final text = _field.text.trim();
    if (text.isNotEmpty) _take(text);
  }

  void _take(String text) {
    _field.clear();
    if (text.startsWith('pk_') || text.startsWith('sk_')) {
      return _stop(_Problem.otherKey);
    }
    if (stripeKeyFormatError(context.s, text) != null) {
      return _stop(_Problem.notTheKey);
    }
    _key = text;
    _changesAccount = false;
    unawaited(_connect(acceptsTerms: _acceptsTerms(watch: false)));
  }

  void _stop(_Problem problem, {KeyCheckResult? checks}) {
    if (!mounted) return;
    setState(() {
      _problem = problem;
      _checks = checks;
      _step = _Step.problem;
      if (!problem.passes &&
          problem != _Problem.terms &&
          problem != _Problem.otherAccount) {
        _key = null;
      }
    });
  }

  /// Whether the button also accepts the terms. Only a signed-in artist's key
  /// makes Stripe report to live.tips, and only that needs them.
  bool _acceptsTerms({bool watch = true}) {
    final kind = watch
        ? ref.watch(artistKindProvider)
        : ref.read(artistKindProvider);
    final accepted = watch
        ? ref.watch(termsAcceptedProvider)
        : ref.read(termsAcceptedProvider);
    return kind == ArtistKind.signedIn && accepted.value == false;
  }

  /// Connects [_key]. What passes is tried again, without a word for the first
  /// times. Without the internet it goes on for as long as the page is open.
  ///
  /// [acceptsTerms] only from a page that shows the line about them.
  Future<void> _connect({bool acceptsTerms = false}) async {
    final key = _key;
    if (key == null) return;
    final s = context.s;
    final hadWay = ref.read(appStateProvider).connected;
    final codeBefore = ref.read(appStateProvider).activeQrUrl;
    final linkBefore = ref.read(appStateProvider).tipJar?.paymentLinkId;
    _go(_Step.connecting);
    var failures = 0;
    while (true) {
      final (problem, checks) = await _try(s, key, acceptsTerms, (result) {
        final after = ref.read(appStateProvider).activeQrUrl;
        _connected = StripeConnected(
          newKey: stripeKeyTail(key),
          oldTail: result.oldKeyTail,
          hadTipLink: result.hadTipLink,
          changedAccount: result.changedAccount,
          oldKeyLive: result.oldKeyLive,
        );
        _newCode = codeBefore != null && after != codeBefore;
        _pageHasOldLink = result.pageHasOldLink;
        // What could not be switched off is on the list of what is left.
        _oldLinkOff = !ref.read(localStoreProvider).readStripeLeftovers().any(
            (kept) => kept.left.linkList.any((link) => link.id == linkBefore));
      });
      // Left, or on the way to Stripe for another key.
      if (!mounted || _key != key) return;
      if (problem == null) {
        _key = null;
        unawaited(_trip.end());
        if (hadWay) return _go(_Step.done);
        unawaited(Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const QrReadyScreen())));
        return;
      }
      if (!problem.passes) return _stop(problem, checks: checks);
      if (problem == _Problem.offline) {
        _stop(problem);
      } else if (++failures >= _tries) {
        return _stop(problem);
      }
      final pausing = _pausing = Completer<void>();
      final timer = Timer(
          Duration(seconds: problem == _Problem.offline ? 10 : 2), _goOn);
      await pausing.future;
      timer.cancel();
      if (!mounted || _key != key) return;
    }
  }

  /// One try. Null means that the key works.
  Future<(_Problem?, KeyCheckResult?)> _try(
      AppLocalizations s,
      String key,
      bool acceptsTerms,
      void Function(StripeConnectResult result) connected) async {
    final app = ref.read(appStateProvider);
    if (ref.read(rootWorldProvider) != _world) {
      _leave();
      return (_Problem.ours, null);
    }
    final draft = tipPageDraft(s, app);
    try {
      final result = ref.read(artistKindProvider) == ArtistKind.noAccount
          ? await _keys.connectHere(key,
              draft: draft, changeAccount: _changesAccount)
          : await _keys.connect(key,
              draft: draft,
              changeAccount: _changesAccount,
              termsLanguage: acceptsTerms ? s.locale.languageCode : null);
      if (mounted) {
        connected(result);
        // Whether Stripe's word reaches us. The artist does not wait for it.
        if (ref.read(artistKindProvider) == ArtistKind.signedIn) {
          unawaited(_keys.testConnection().catchError((_) => false));
        }
      }
      return (null, null);
    } on StripeConnectException catch (e) {
      return switch (e.failure) {
        StripeConnectFailure.permissions => (_Problem.rights, e.checks),
        StripeConnectFailure.invalid => (_Problem.notTheKey, null),
        StripeConnectFailure.account ||
        StripeConnectFailure.mode =>
          (_Problem.otherAccount, null),
        StripeConnectFailure.offline => (
            e.outage ? _Problem.stripeBusy : _Problem.offline,
            null
          ),
        StripeConnectFailure.server ||
        StripeConnectFailure.elsewhere =>
          (_Problem.ours, null),
        StripeConnectFailure.terms => (_Problem.terms, null),
      };
    } on BandGone {
      _leave();
      return (_Problem.ours, null);
    } on StripeApiException catch (e) {
      return switch (stripeProblemOf(e)) {
        StripeProblem.dead => (_Problem.notTheKey, null),
        StripeProblem.noPermission => (
            _Problem.rights,
            StripeRequests.permissionsWithout(e.resource,
                webhook: ref.read(artistKindProvider) == ArtistKind.signedIn)
          ),
        StripeProblem.offline => (_Problem.offline, null),
        StripeProblem.busy => (_Problem.stripeBusy, null),
      };
    } catch (e) {
      // Only the kind of the error: its text is nobody's business here.
      debugPrint('cards: ${e.runtimeType}');
      return (
        stripeProblemOf(e) == StripeProblem.offline
            ? _Problem.offline
            : _Problem.ours,
        null
      );
    }
  }

  /// The key is from another Stripe account than the QR code. Without the old
  /// account there would be no way on, so the artist may change it, except
  /// where another phone still uses the old one with a working key.
  bool get _mayChange {
    final app = ref.watch(appStateProvider);
    return app.artist == ArtistKind.noAccount || app.canChangeStripe;
  }

  Future<void> _changeAccount() async {
    if (!await confirmStripeChange(
            context, ref.read(appStateProvider).displayName) ||
        !mounted) {
      return;
    }
    _changesAccount = true;
    await _connect();
  }

  // --- Leaving ---

  void _leave() {
    if (!mounted) return;
    _key = null;
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    if (route == null || !route.isActive) return;
    if (route.isCurrent) return navigator.pop(false);
    navigator.removeRoute(route);
  }

  void _later() {
    unawaited(_trip.end());
    _key = null;
    final navigator = Navigator.of(context);
    widget.start
        ? navigator.popUntil((route) => route.isFirst)
        : navigator.pop(false);
  }

  void _back() {
    switch (_step) {
      case _Step.account:
        _go(_Step.connect);
      case _Step.field:
        _field.clear();
        _go(_Step.paste);
      case _Step.paste || _Step.problem:
        unawaited(_trip.end());
        _key = null;
        _goOn();
        _go(_Step.connect);
      case _Step.done:
        Navigator.of(context).pop(true);
      case _Step.save || _Step.saving || _Step.connect || _Step.connecting:
        break; // the page closes by itself
    }
  }

  Future<void> _noKey() async {
    final choice = await showNoKeySheet(
      context,
      hasWay: ref.read(appStateProvider).connected,
      // In the tap itself, or the browser does not open the page.
      onOpenStripe: _openStripe,
    );
    if (!mounted) return;
    switch (choice) {
      case NoKeyChoice.noAccount:
        unawaited(_trip.end());
        _go(_Step.account);
      case NoKeyChoice.later:
        _later();
      case null:
        break;
    }
  }

  // --- The page ---

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(rootWorldProvider, (_, now) {
        _lookAtWorld(now);
        _lookAtSaving();
      })
      ..listen(profileSaveProvider, (_, _) => _lookAtSaving())
      ..listen(artistKindProvider, (_, _) => _lookAtSaving())
      ..listen(appStateProvider.select((app) => app.switching),
          (_, _) => _lookAtSaving())
      // Another key makes other requests. Heard here, or Home would hear of it
      // in the middle of a build, when this page uncovers it.
      ..listen(stripeRequestsProvider, (_, _) {});
    // Again whenever something covers this page or stops doing so.
    ModalRoute.isCurrentOf(context);
    _tellWaiting();
    return PopScope(
      canPop: switch (_step) {
        _Step.save || _Step.saving || _Step.connect || _Step.connecting => true,
        _ => false,
      },
      onPopInvokedWithResult: (popped, _) {
        if (!popped) return _back();
        // The artist left. With another world open, the key is gone already.
        if (_step == _Step.connecting && _key != null) unawaited(_trip.end());
      },
      child: switch (_step) {
        _Step.save => _savePage(context),
        _Step.saving => _savingPage(context),
        _Step.connect => _connectPage(context),
        _Step.account => _accountPage(context),
        _Step.paste => _pastePage(context),
        _Step.field => _fieldPage(context),
        _Step.connecting => _connectingPage(context),
        _Step.problem => _problemPage(context),
        _Step.done => _donePage(context),
      },
    );
  }

  /// Small and sideways there is only room for the words.
  bool get _roomy => MediaQuery.sizeOf(context).height >= 600;

  Widget _page({
    IconData? icon,
    StartBadgeKind kind = StartBadgeKind.plain,
    required String heading,
    required List<Widget> under,
    required List<Widget> bottom,
  }) =>
      StartPage(
        title: context.s.t('start.cards.title'),
        top: [
          if (icon != null && _roomy) ...[
            SizedBox(height: MediaQuery.sizeOf(context).height >= 700 ? 40 : 8),
            StartBadge(icon, kind: kind),
            const SizedBox(height: 18),
          ],
          StartHeading(heading, centered: icon != null),
          ...under,
        ],
        bottom: bottom,
      );

  Widget _spinner() => const Padding(
        padding: EdgeInsets.only(top: 28),
        child: Center(
          child: SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(strokeWidth: 3.5),
          ),
        ),
      );

  Widget _savePage(BuildContext context) {
    final s = context.s;
    final auth = ref.watch(authControllerProvider);
    final guest = ref.watch(artistKindProvider) == ArtistKind.guest;
    return _page(
      icon: Icons.person_rounded,
      heading: s.t('start.save.title'),
      under: [
        StartLead(s.t('start.save.sheet_body'), centered: true),
        StartLead(s.t('start.save.sheet_note'), centered: true),
      ],
      bottom: [
        if (signInErrorText(context, auth) case final error?) ...[
          StartNote(
            icon: Icons.warning_amber_rounded,
            text: error,
            attention: true,
          ),
          const SizedBox(height: 12),
        ],
        SignInRows(
          origin: RedirectOrigin.cards,
          link: guest,
          onSignedIn: (_) => unawaited(_signedIn(guest: guest)),
        ),
        const SizedBox(height: 4),
        StartTextButton(
          label: s.t('start.not_now'),
          onPressed: auth.busy
              ? null
              : () {
                  ref.read(authControllerProvider.notifier).forgetError();
                  _go(_Step.connect);
                },
        ),
        BoldText(
          s.t('start.cards.save_note'),
          size: 13,
          color: context.lt.textSecondary,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const LegalNotice(),
      ],
    );
  }

  Widget _savingPage(BuildContext context) {
    final s = context.s;
    final phase = ref.watch(profileSaveProvider)?.phase;
    final state = switch (phase) {
      SavePhase.offline => 'offline',
      SavePhase.failed => 'failed',
      _ => 'running',
    };
    final stuck = state != 'running';
    return _page(
      icon: switch (state) {
        'offline' => Icons.wifi_off_rounded,
        'failed' => Icons.warning_amber_rounded,
        _ => Icons.person_rounded,
      },
      kind: state == 'failed' ? StartBadgeKind.problem : StartBadgeKind.plain,
      heading: s.t('start.saving.$state'),
      under: [
        StartLead(
          s.t(stuck ? 'start.saving.${state}_body' : 'start.cards.saving_body'),
          centered: true,
        ),
        if (state != 'failed') _spinner(),
      ],
      bottom: [
        if (state == 'failed') ...[
          LtPrimaryButton(
            label: s.t('start.saving.retry'),
            icon: Icons.refresh_rounded,
            onPressed: () =>
                unawaited(ref.read(profileSaveProvider.notifier).goOn()),
          ),
          const SizedBox(height: 4),
        ],
        if (stuck)
          StartTextButton(
            label: s.t('start.cards.unsaved'),
            // The move waits then, until this page is closed.
            onPressed: () => _go(_Step.connect),
          ),
      ],
    );
  }

  Widget _connectPage(BuildContext context) {
    final s = context.s;
    final webhook = ref.watch(artistKindProvider) == ArtistKind.signedIn;
    return StartPage(
      title: s.t('start.cards.title'),
      top: [
        StartHeading(s.t('start.cards.get_title')),
        StartLead(s.t('start.cards.get_body')),
        const SizedBox(height: 18),
        StartSteps([
          s.t('start.cards.step_1'),
          s.t('start.cards.step_2'),
          s.t('start.cards.step_3'),
          s.t(switch (ref.watch(stripeReturnProvider)) {
            StripeReturn.tab => 'start.cards.back_tab',
            StripeReturn.homeScreen => 'start.cards.back_home_screen',
            StripeReturn.overlay => 'start.cards.back_overlay',
          }),
        ]),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('settings.stripe_key.open_form'),
          icon: Icons.open_in_new_rounded,
          onPressed: _openStripe,
        ),
        const SizedBox(height: 4),
        StartTextButton(
          label: s.t('start.cards.no_account'),
          color: context.lt.accent,
          onPressed: () => _go(_Step.account),
        ),
        StartTextButton(
          label: s.t('start.cards.what'),
          onPressed: () => showStripeKeyHelp(context, webhook: webhook),
        ),
        // Elsewhere "Back" is the way out.
        if (widget.start)
          StartTextButton(
            label: s.t('start.cards.later'),
            onPressed: _later,
          ),
      ],
    );
  }

  Widget _accountPage(BuildContext context) {
    final s = context.s;
    final app = ref.watch(appStateProvider);
    // Only for somebody who cannot get a tip yet.
    final others = app.connected
        ? const <TipMethod>[]
        : [
            for (final way in waysOf(app))
              if (way != TipMethod.stripe) way,
          ];
    return StartPage(
      title: s.t('start.cards.title'),
      top: [
        StartHeading(s.t('start.cards.account_title')),
        StartLead(s.t('start.cards.account_body')),
        const SizedBox(height: 18),
        StartSteps([
          for (var i = 1; i <= 4; i++) s.t('start.cards.account_$i'),
        ]),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 14),
          StartNote(
            icon: Icons.bolt_rounded,
            text: s.t('start.cards.tonight', {
              'ways': switch ([for (final w in others) w.l10nLabel(context)]) {
                [final only] => only,
                final all => s.t('start.cards.or', {
                    'first': all.take(all.length - 1).join(', '),
                    'last': all.last,
                  }),
              },
            }),
          ),
          StartTextButton(
            label: s.t('start.cards.another_way'),
            color: context.lt.accent,
            onPressed: () => widget.start
                ? Navigator.of(context).pop(false)
                : unawaited(Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                        builder: (_) => const AddWayScreen()))),
          ),
        ],
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.cards.create_account'),
          icon: Icons.open_in_new_rounded,
          onPressed: () => ref.read(openPageProvider)(kStripeSignUpUrl),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          style:
              OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => _go(_Step.connect),
          child: Text(s.t('start.cards.have_account')),
        ),
      ],
    );
  }

  /// Where the key is kept.
  Widget _keyNote(BuildContext context) => StartNote(
        icon: Icons.lock_rounded,
        text: context.s.t(ref.watch(keyInBrowserStorageProvider) &&
                ref.watch(stripeReturnProvider) == StripeReturn.tab
            ? 'start.cards.note_browser'
            : 'start.cards.note_device'),
      );

  Widget _dontHaveIt(BuildContext context) => StartTextButton(
        label: context.s.t('start.cards.no_key'),
        color: context.lt.accent,
        onPressed: () => unawaited(_noKey()),
      );

  Widget _pastePage(BuildContext context) {
    final s = context.s;
    final asks = _asking
        ? switch (ref.watch(asksToPasteProvider)) {
            true => 'start.cards.asks_iphone',
            false => 'start.cards.asks_android',
            null => null,
          }
        : null;
    return _page(
      icon: Icons.key_rounded,
      heading: s.t('start.cards.paste_title'),
      under: [
        StartLead(s.t(asks ?? 'start.cards.paste_body'), centered: true),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.cards.paste'),
          icon: Icons.content_paste_rounded,
          onPressed: () => unawaited(_paste()),
        ),
        if (_acceptsTerms()) ...[
          const SizedBox(height: 12),
          const LegalNotice(),
        ],
        const SizedBox(height: 4),
        _dontHaveIt(context),
        const SizedBox(height: 8),
        _keyNote(context),
      ],
    );
  }

  Widget _fieldPage(BuildContext context) {
    final s = context.s;
    final terms = _acceptsTerms();
    return _page(
      icon: Icons.key_rounded,
      heading: s.t('start.cards.field_title'),
      under: [
        StartLead(s.t('start.cards.field_body'), centered: true),
        const SizedBox(height: 18),
        TextField(
          controller: _field,
          autocorrect: false,
          enableSuggestions: false,
          // Nobody next to the artist needs to read it.
          obscureText: true,
          textInputAction: TextInputAction.done,
          decoration:
              InputDecoration(hintText: s.t('start.cards.field_hint')),
          onChanged: (_) => setState(() {}),
          // The keyboard can cover the line about the terms, so its button
          // accepts nothing.
          onSubmitted: (_) => terms ? null : _pasteByHand(),
        ),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.cards.connect'),
          onPressed: _field.text.trim().isEmpty ? null : _pasteByHand,
        ),
        if (terms) ...[
          const SizedBox(height: 12),
          const LegalNotice(),
        ],
        const SizedBox(height: 4),
        _dontHaveIt(context),
        const SizedBox(height: 8),
        _keyNote(context),
      ],
    );
  }

  Widget _connectingPage(BuildContext context) => _page(
        icon: Icons.key_rounded,
        heading: context.s.t('start.cards.connecting'),
        under: [
          StartLead(context.s.t('start.cards.connecting_body'), centered: true),
          _spinner(),
        ],
        bottom: const [],
      );

  Widget _problemPage(BuildContext context) {
    final s = context.s;
    final problem = _problem;
    final texts = switch (problem) {
      _Problem.notTheKey => 'not_the_key',
      _Problem.otherKey => 'other_key',
      _Problem.rights => 'rights',
      _Problem.offline => 'offline',
      _Problem.stripeBusy => 'busy',
      _Problem.ours => 'ours',
      _Problem.otherAccount => 'other_account',
      _Problem.terms => 'terms',
    };
    final again = LtPrimaryButton(
      label: s.t('start.cards.again'),
      icon: Icons.open_in_new_rounded,
      onPressed: _openStripe,
    );
    final later = StartTextButton(
        label: s.t('start.cards.later'), onPressed: _later);
    return _page(
      icon: problem == _Problem.offline || problem == _Problem.terms
          ? Icons.key_rounded
          : Icons.warning_amber_rounded,
      kind: problem == _Problem.offline || problem == _Problem.terms
          ? StartBadgeKind.plain
          : StartBadgeKind.problem,
      heading: s.t('start.cards.$texts'),
      under: [
        StartLead(s.t('start.cards.${texts}_body'), centered: true),
        if (problem == _Problem.offline) ...[
          const SizedBox(height: 18),
          StartNote(
            icon: Icons.wifi_off_rounded,
            text: s.t('start.cards.offline_note'),
          ),
          _spinner(),
        ],
      ],
      bottom: switch (problem) {
        _Problem.notTheKey || _Problem.otherKey => [
            again,
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () => unawaited(_paste()),
              icon: const Icon(Icons.content_paste_rounded, size: 20),
              label: Text(s.t('start.cards.paste')),
            ),
            if (_acceptsTerms()) ...[
              const SizedBox(height: 12),
              const LegalNotice(),
            ],
            const SizedBox(height: 4),
            _dontHaveIt(context),
          ],
        _Problem.rights => [
            again,
            const SizedBox(height: 4),
            if (_checks case final checks? when !checks.allOk)
              StartTextButton(
                label: s.t('start.cards.missing'),
                onPressed: () => showMissingRights(context, checks),
              ),
          ],
        _Problem.offline => [later],
        _Problem.stripeBusy || _Problem.ours => [
            LtPrimaryButton(
              label: s.t('start.saving.retry'),
              icon: Icons.refresh_rounded,
              onPressed: () => unawaited(_connect()),
            ),
            const SizedBox(height: 4),
            later,
          ],
        _Problem.otherAccount => [
            again,
            const SizedBox(height: 4),
            if (_mayChange)
              StartTextButton(
                label: s.t('start.cards.use_this_account'),
                onPressed: () => unawaited(_changeAccount()),
              )
            else
              later,
          ],
        _Problem.terms => [
            LtPrimaryButton(
              label: s.t('start.cards.connect'),
              onPressed: () => unawaited(_connect(acceptsTerms: true)),
            ),
            const SizedBox(height: 12),
            const LegalNotice(),
          ],
      },
    );
  }

  Widget _donePage(BuildContext context) {
    final s = context.s;
    void done() => Navigator.of(context).pop(true);
    return _page(
      icon: Icons.check_rounded,
      kind: StartBadgeKind.done,
      heading: s.t('start.cards.done'),
      under: [
        StartLead(
          _newCode
              ? '${s.t('start.cards.done_new_code')} '
                  '${s.t(_oldLinkOff ? 'start.cards.done_old_off' : 'start.cards.done_old_on')}'
              : s.t('start.cards.done_body'),
          centered: true,
        ),
        if (_pageHasOldLink) ...[
          const SizedBox(height: 12),
          StartLead(s.t('start.cards.done_page_late'), centered: true),
        ],
        if (_connected case final connected?) StripeOldKey(connected: connected),
      ],
      bottom: [
        if (_newCode) ...[
          LtPrimaryButton(
            label: s.t('start.cards.see_code'),
            icon: Icons.qr_code_2_rounded,
            onPressed: () => unawaited(Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                    builder: (_) => const QrReadyScreen()))),
          ),
          const SizedBox(height: 4),
          StartTextButton(label: s.t('start.cards.close'), onPressed: done),
        ] else
          LtPrimaryButton(label: s.t('start.cards.close'), onPressed: done),
      ],
    );
  }
}
