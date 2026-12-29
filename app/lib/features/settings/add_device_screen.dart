import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/auth_service.dart';
import '../../data/firebase/link_codes.dart';
import '../../domain/pending_redirect.dart';
import '../../l10n/app_localizations.dart';
import '../../state/add_phone_next.dart';
import '../../state/auth_providers.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../first_start/open_profile_screen.dart';
import '../first_start/start_widgets.dart';
import '../save/save_profile.dart';

/// "Add a phone" of the new flow. It asks an artist without a sign-in to save the profile first:
/// there is nothing yet that another phone could open.
///
/// [failed]: back from Apple or Google in a browser, and the sign-in did not
/// work. The page says why.
Future<void> openAddPhone(BuildContext context, WidgetRef ref,
    {bool failed = false}) async {
  final guest = ref.read(artistKindProvider) == ArtistKind.guest;
  final user = await Navigator.of(context).push(MaterialPageRoute<AuthUser>(
      builder: (_) => AddDeviceScreen(signInFailed: failed)));
  if (user == null || !context.mounted) return;
  await savedForPhone(context, ref, guest: guest);
}

/// What the button in Security is called that lets another device in. Texts
/// quote it.
String addDeviceLabel(AppLocalizations s, {required bool newFlow}) =>
    s.t(newFlow ? 'start.add_phone.title' : 'settings.security.add_device');

/// The artist signed in on "Add a phone". It opens again, now with the code, as
/// soon as the profile is saved ([addPhoneNextProvider]).
Future<void> savedForPhone(BuildContext context, WidgetRef ref,
    {required bool guest}) async {
  ref.read(addPhoneNextProvider.notifier).set(true);
  // The profile is saved only when no page works with it any more.
  Navigator.of(context).popUntil((route) => route.isFirst);
  await profileSignedIn(context, ref, guest: guest);
}

/// Device A: mint a link code, show it as a QR, and watch it come to life.
///
/// The QR carries the code and nothing else — no nonce, no token. A stranger
/// who photographs the screen can redeem the code, but redeeming only parks it
/// in `claimed`: this screen then shows WHO is asking, and nobody gets in until
/// the artist taps confirm. That tap is the whole security model, so the copy
/// asks the question honestly ("is that device in front of you, right now?").
class AddDeviceScreen extends ConsumerStatefulWidget {
  const AddDeviceScreen({super.key, this.signInFailed = false});

  final bool signInFailed;

  @override
  ConsumerState<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends ConsumerState<AddDeviceScreen> {
  LinkCode? _code;

  /// The account that was open when this page was.
  late final String? _uid;

  /// Held, not re-derived per build: the countdown rebuilds this screen every
  /// second, and a fresh stream each time would tear down and re-open the
  /// Firestore listener on every tick.
  Stream<LinkCodeState>? _codeStream;
  LinkCodeErrorKind? _error;
  bool _creating = true;
  bool _confirming = false;

  /// "Sign it in" came too late for the code.
  bool _tooLate = false;
  bool _denied = false;
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  late final bool _newFlow = ref.read(newFlowProvider);

  /// Decided once: while the page closes, the sign-in is there already.
  late final bool _saveFirst =
      _newFlow && ref.read(artistKindProvider) != ArtistKind.signedIn;

  @override
  void initState() {
    super.initState();
    _uid = ref.read(authControllerProvider).user?.uid;
    if (!_saveFirst) {
      unawaited(_create());
      return;
    }
    if (widget.signInFailed) return;
    // What went wrong with an earlier sign-in says nothing about this one.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(authControllerProvider.notifier).forgetError();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _creating = true;
      _error = null;
      _tooLate = false;
      _denied = false;
      _code = null;
      _codeStream = null;
    });
    try {
      final service = ref.read(accountLinkCodesProvider)(_uid);
      final code = await service.createLinkCode();
      if (!mounted) return;
      setState(() {
        _code = code;
        _codeStream = service.watchLinkCode(code.code);
        _creating = false;
      });
      _startTicker();
    } on LinkCodeError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.kind;
        _creating = false;
      });
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    void tick() {
      final code = _code;
      if (code == null) return;
      final left = DateTime.fromMillisecondsSinceEpoch(code.expiresAtMs)
          .difference(DateTime.now());
      if (!mounted) return;
      setState(() => _remaining = left.isNegative ? Duration.zero : left);
    }

    tick();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  bool get _expired => _code != null && _remaining == Duration.zero;

  Future<void> _confirm(String code) async {
    setState(() => _confirming = true);
    try {
      await ref.read(accountLinkCodesProvider)(_uid).confirmLinkCode(code);
    } on LinkCodeError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.kind;
        _tooLate = switch (e.kind) {
          LinkCodeErrorKind.failedPrecondition ||
          LinkCodeErrorKind.notFound =>
            true,
          _ => false,
        };
      });
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  /// "That's not my device." Nothing to call: an unconfirmed code is inert and
  /// dies on its own within two minutes. We stop showing it and stop watching.
  void _deny() {
    _ticker?.cancel();
    setState(() {
      _denied = true;
      _code = null;
      _codeStream = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_saveFirst) return _saveFirstPage(context);
    if (_newFlow) return _newPage(context);
    final s = context.s;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.add_device.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: _body(context),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_creating) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) return _errorCard(context, _error!);
    if (_denied) return _deniedCard(context);
    final code = _code;
    if (code == null) return _errorCard(context, LinkCodeErrorKind.unknown);
    if (_expired) return _expiredCard(context);

    // The code is live: the doc tells us the moment somebody scans it.
    return StreamBuilder<LinkCodeState>(
      stream: _codeStream,
      builder: (context, snapshot) {
        final state = snapshot.data;
        return switch (state?.status) {
          LinkCodeStatus.claimed => _claimedCard(context, code, state!),
          LinkCodeStatus.confirmed => _waitingCard(context),
          LinkCodeStatus.used => _successCard(context, state!),
          LinkCodeStatus.expired => _expiredCard(context),
          _ => _qrCard(context, code),
        };
      },
    );
  }

  Widget _qrCard(BuildContext context, LinkCode code) {
    final c = context.lt;
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.t('settings.add_device.intro'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 13.5,
            height: 1.45,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        LtCard(
          child: Column(
            children: [
              QrBlock(data: code.url),
              const SizedBox(height: 14),
              LtPill(
                icon: Icons.timer_outlined,
                label: s.t('settings.add_device.expires_in', {
                  'time': mmss(_remaining),
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LtSectionLabel(s.t('settings.add_device.code_label')),
        const SizedBox(height: 6),
        SelectableText(
          code.code,
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 13,
            letterSpacing: 0.6,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _claimedCard(BuildContext context, LinkCode code, LinkCodeState state) {
    final c = context.lt;
    final s = context.s;
    final name = state.requesterName?.trim().isNotEmpty == true
        ? state.requesterName!
        : s.t('settings.security.unnamed_device');
    final platform = state.requesterPlatform ?? '';
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.shield_outlined, size: 36, color: c.accent),
          const SizedBox(height: 12),
          Text(
            s.t('settings.add_device.claimed_title', {'name': name}),
            textAlign: TextAlign.center,
            style: outfitStyle(19, c.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            s.t('settings.add_device.claimed_body', {
              'name': name,
              'platform': platform,
            }),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          // This tap is the ONLY thing between that device and the whole
          // account — and the name above is whatever the device claims to
          // be. Say both plainly, especially for a tablet the artist does
          // not own; do not soften it.
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.warningContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 18, color: c.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.t('settings.add_device.claimed_unverified'),
                        style: outfitStyle(12.5, c.text,
                            weight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  s.t('settings.add_device.claimed_risk'),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 12.5,
                    height: 1.45,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LtPrimaryButton(
            label: s.t('settings.add_device.confirm'),
            icon: Icons.check_rounded,
            busy: _confirming,
            onPressed: () => _confirm(code.code),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _confirming ? null : _deny,
            child: Text(s.t('settings.add_device.deny')),
          ),
        ],
      ),
    );
  }

  Widget _waitingCard(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return LtCard(
      child: Column(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 14),
          Text(
            s.t('settings.add_device.finishing'),
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: kFontBody, color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _successCard(BuildContext context, LinkCodeState state) {
    final c = context.lt;
    final s = context.s;
    final name = state.requesterName?.trim().isNotEmpty == true
        ? state.requesterName!
        : s.t('settings.security.unnamed_device');
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle_rounded, size: 40, color: c.success),
          const SizedBox(height: 12),
          Text(
            s.t('settings.add_device.success_title'),
            textAlign: TextAlign.center,
            style: outfitStyle(19, c.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            s.t('settings.add_device.success_body', {'name': name}),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          LtPrimaryButton(
            label: s.t('settings.add_device.done'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _expiredCard(BuildContext context) => _noticeCard(
        context,
        icon: Icons.timer_off_rounded,
        message: context.s.t('settings.add_device.expired'),
        actionLabel: context.s.t('settings.add_device.regenerate'),
        onAction: _create,
      );

  Widget _deniedCard(BuildContext context) => _noticeCard(
        context,
        icon: Icons.block_rounded,
        message: context.s.t('settings.add_device.denied'),
        actionLabel: context.s.t('settings.add_device.regenerate'),
        onAction: _create,
      );

  Widget _errorCard(BuildContext context, LinkCodeErrorKind kind) {
    final s = context.s;
    final message = switch (kind) {
      LinkCodeErrorKind.failedPrecondition =>
        s.t('settings.add_device.error_anonymous'),
      LinkCodeErrorKind.resourceExhausted =>
        s.t('settings.add_device.error_too_many'),
      LinkCodeErrorKind.unauthenticated =>
        s.t('settings.add_device.error_signed_out'),
      _ => s.t('settings.add_device.error_generic'),
    };
    return _noticeCard(
      context,
      icon: Icons.error_outline_rounded,
      message: message,
      // An anonymous account cannot mint a code however many times it retries.
      actionLabel: kind == LinkCodeErrorKind.failedPrecondition
          ? null
          : s.t('settings.add_device.regenerate'),
      onAction: _create,
    );
  }

  Widget _noticeCard(
    BuildContext context, {
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final c = context.lt;
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, size: 34, color: c.textMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 18),
            LtPrimaryButton(
              label: actionLabel,
              icon: Icons.refresh_rounded,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------ the new flow

  Widget _saveFirstPage(BuildContext context) {
    final s = context.s;
    return StartPage(
      title: s.t('start.add_phone.title'),
      top: [
        const SizedBox(height: 24),
        const StartBadge(Icons.person_rounded),
        const SizedBox(height: 16),
        StartHeading(s.t('start.screen.save_first'), centered: true),
        StartLead(s.t('start.add_phone.save_body'), centered: true),
        const SizedBox(height: 24),
        SignInHere(
          origin: RedirectOrigin.phone,
          link: ref.watch(artistKindProvider) == ArtistKind.guest,
          onSignedIn: (user) => Navigator.of(context).pop(user),
        ),
      ],
      bottom: const [LegalNotice()],
    );
  }

  Widget _newPage(BuildContext context) {
    final code = _code;
    if (_creating || _error != null || _denied || code == null || _expired) {
      return _newStill(context);
    }
    return StreamBuilder<LinkCodeState>(
      stream: _codeStream,
      builder: (context, snapshot) {
        final state = snapshot.data;
        return switch (state?.status) {
          LinkCodeStatus.claimed => _newAsk(context, code, state!),
          LinkCodeStatus.confirmed => _newBusy(context,
              text: context.s.t('start.add_phone.finishing')),
          LinkCodeStatus.used => _newDone(context, state!),
          LinkCodeStatus.expired =>
            _newNotice(context, 'start.add_phone.expired'),
          _ => _newCode(context, code),
        };
      },
    );
  }

  /// Without a code that works.
  Widget _newStill(BuildContext context) {
    if (_creating) return _newBusy(context);
    if (_error != null) {
      return _newNotice(
          context,
          switch (_error) {
            _ when _tooLate => 'start.add_phone.expired',
            LinkCodeErrorKind.resourceExhausted => 'start.add_phone.too_many',
            LinkCodeErrorKind.unauthenticated ||
            LinkCodeErrorKind.failedPrecondition =>
              'start.add_phone.signed_out',
            _ => 'start.add_phone.failed',
          });
    }
    return _newNotice(context,
        _denied ? 'start.add_phone.denied' : 'start.add_phone.expired');
  }

  Widget _newCode(BuildContext context, LinkCode code) {
    final s = context.s;
    final lead = StartLead(s.t('start.add_phone.body'));
    final warning = StartNote(
      icon: Icons.warning_amber_rounded,
      text: s.t('start.add_phone.warning'),
      attention: true,
    );
    final card = LtCard(
      child: Column(
        children: [
          QrBlock(data: code.url),
          const SizedBox(height: 14),
          LtPill(
            icon: Icons.timer_outlined,
            label:
                s.t('start.add_phone.left', {'time': mmss(_remaining)}),
          ),
        ],
      ),
    );
    return StartPage(
      title: s.t('start.add_phone.title'),
      top: [lead, const SizedBox(height: 18), card],
      bottom: [warning],
      sideways: (
        left: [lead, const SizedBox(height: 18), warning],
        right: [card],
      ),
    );
  }

  Widget _newAsk(BuildContext context, LinkCode code, LinkCodeState state) {
    final s = context.s;
    return StartPage(
      title: s.t('start.add_phone.title'),
      top: [
        const SizedBox(height: 24),
        const StartBadge(Icons.smartphone_rounded),
        const SizedBox(height: 16),
        StartHeading(
          s.t('settings.add_device.claimed_title',
              {'name': _requester(s, state)}),
          centered: true,
          maxLines: 3,
        ),
        StartLead(s.t('start.add_phone.ask_body'), centered: true),
        const SizedBox(height: 20),
        // The tap below is the only thing between that phone and the account.
        StartNote(
          icon: Icons.warning_amber_rounded,
          text: s.t('start.add_phone.ask_warning'),
          attention: true,
        ),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('settings.add_device.confirm'),
          busy: _confirming,
          onPressed: () => _confirm(code.code),
        ),
        const SizedBox(height: 4),
        StartTextButton(
          label: s.t('start.add_phone.not_mine'),
          onPressed: _confirming ? null : _deny,
        ),
      ],
    );
  }

  Widget _newBusy(BuildContext context, {String? text}) => StartPage(
        title: context.s.t('start.add_phone.title'),
        top: [
          const SizedBox(height: 56),
          const Center(
            child: SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 3.5),
            ),
          ),
          const SizedBox(height: 12),
          if (text != null) StartLead(text, centered: true),
        ],
      );

  Widget _newDone(BuildContext context, LinkCodeState state) {
    final s = context.s;
    return StartPage(
      title: s.t('start.add_phone.title'),
      top: [
        const SizedBox(height: 40),
        const StartBadge(Icons.check_rounded, kind: StartBadgeKind.done),
        const SizedBox(height: 16),
        StartHeading(s.t('start.add_phone.done'), centered: true),
        StartLead(
          s.t('start.add_phone.done_body', {'name': _requester(s, state)}),
          centered: true,
        ),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('settings.add_device.done'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _newNotice(BuildContext context, String text) {
    final s = context.s;
    return StartPage(
      title: s.t('start.add_phone.title'),
      top: [
        const SizedBox(height: 40),
        const StartBadge(Icons.qr_code_rounded, kind: StartBadgeKind.problem),
        const SizedBox(height: 16),
        StartLead(s.t(text), centered: true),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('settings.add_device.regenerate'),
          onPressed: _create,
        ),
      ],
    );
  }

  String _requester(AppLocalizations s, LinkCodeState state) {
    final name = state.requesterName?.trim() ?? '';
    return name.isEmpty ? s.t('settings.security.unnamed_device') : name;
  }
}

/// "4:05".
String mmss(Duration d) {
  final minutes = d.inMinutes;
  final seconds = d.inSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
