import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/auth_service.dart' show OAuthProviderKind;
import '../../data/firebase/device_registry.dart';
import '../../data/firebase/link_codes.dart' show RemovedMethod;
import '../../data/firebase/sign_in_methods.dart';
import '../../domain/app_account.dart';
import '../../domain/pending_redirect.dart';
import '../../domain/sign_in_method.dart';
import '../../domain/sign_out_note.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/device_providers.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/sign_in_error.dart';
import '../../state/sign_out_others.dart';
import '../../widgets/account_mark.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../first_start/start_widgets.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_leaving.dart';
import 'sign_in_method_line.dart';
import 'sign_in_method_text.dart';
import 'sign_out_others_result.dart';

/// Another device that held a Stripe key when it was signed out.
typedef _WithKey = List<({String name, LostStripeKeys keys})>;

typedef _Outcome = ({SignOutOthersResult result, _WithKey withKey});

/// "Sign out everywhere else", from the tap to the last message: which accounts
/// are the artist's, the question, the sign-out and its result.
///
/// [resume] is the way back from Google's or Apple's page on the web, where the
/// artist chose their own account for it. [onBusy] hears when a guest waits: they
/// have no page of their own for it.
Future<void> signOutEverywhereElse(BuildContext context, WidgetRef ref,
    {RedirectResume? resume, ValueChanged<bool>? onBusy}) async {
  final others = ref.read(signOutOthersProvider.notifier);
  final local = ref.read(localStoreProvider);
  // What went at an earlier try of this one.
  var removed = const <RemovedMethod>[];
  while (true) {
    final uid = others.open;
    final user = ref.read(authControllerProvider).user;
    final _Outcome? outcome;
    // Without any sign-in there is nothing to ask about.
    final guest = user != null &&
        user.methods.isEmpty &&
        (user.email ?? '').isEmpty &&
        local.readSignOutNote(uid) == null;
    if (guest) {
      if (!await _confirm(context, const []) || !context.mounted) return;
      final withKey = _devicesWithKey(context, ref);
      onBusy?.call(true);
      final result = await others.start(uid);
      onBusy?.call(false);
      if (result == null) return;
      outcome = (result: result, withKey: withKey);
    } else {
      outcome = await Navigator.of(context).push(RootBoundRoute<_Outcome>(
        builder: (_) => SignOutOthersScreen(uid: uid, resume: resume),
      ));
      resume = null;
    }
    if (outcome == null) return;
    final (result: last, :withKey) = outcome;
    final result = last.copyWith(removed: withRemoved(removed, last.removed));
    if (!context.mounted) return others.keep(result);
    // Another device has linked an account to this guest meanwhile.
    if (guest && result.refusal == MethodRefusal.noneLeft) {
      await local.saveSignOutNote(uid, const SignOutNote());
      if (!context.mounted) return;
      continue;
    }
    final again =
        await showSignOutOthersResult(context, others, result, onPage: true);
    if (!context.mounted || !others.isOpen(result)) return;
    if (again) {
      removed = result.removed;
      continue;
    }
    if (result.revoked == null || withKey.isEmpty) return;
    return offerToReplaceStripeKeys(
      context,
      ref,
      devices: [for (final device in withKey) device.name],
      lost: {
        for (final device in withKey) ...device.keys,
      }.toList(),
    );
  }
}

/// Read before the sign-out: a device that is signed out no longer counts as
/// holding a key.
_WithKey _devicesWithKey(BuildContext context, WidgetRef ref) => [
      for (final device in ref.read(devicesProvider).value ?? const <DeviceInfo>[])
        if (!device.isCurrent)
          if (lostStripeKeys(ref, device) case final keys when keys.isNotEmpty)
            (name: deviceName(context.s, device), keys: keys),
    ];

Future<bool> _confirm(BuildContext context, List<SignInMethod> removed) async {
  final s = context.s;
  final c = context.lt;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          constraints: const BoxConstraints(maxWidth: 440),
          scrollable: true,
          title: Text(s.t('settings.security.sign_out_others_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final method in removed)
                SignOutFact(
                  icon: Icons.remove_circle_outline_rounded,
                  color: c.danger,
                  label: s.t('sign_out_others.will_be_removed'),
                  value: methodLine(context, method.kind, method.email),
                ),
              Text(s.t('settings.security.sign_out_others_body')),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(s.t('common.cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(s.t('settings.security.sign_out_others_confirm')),
            ),
          ],
        ),
      ) ==
      true;
}

enum _Phase {
  loading,
  offline,

  /// Which accounts are the artist's?
  step,

  /// None is, so they choose one of their own first.
  choose,
  waiting,
}

enum _Notice { changed, unfinished, same, inUse }

/// The page behind [signOutEverywhereElse]. It pops with what came of it, or
/// with null when nobody was signed out.
///
/// The sign-out is sent only with an account that stays. When the artist knows
/// none of the linked ones, they add their own first, which on the web means
/// leaving the page. [SignOutNote] keeps the answers for the way back.
class SignOutOthersScreen extends ConsumerStatefulWidget {
  const SignOutOthersScreen({super.key, required this.uid, this.resume});

  final String uid;
  final RedirectResume? resume;

  @override
  ConsumerState<SignOutOthersScreen> createState() =>
      _SignOutOthersScreenState();
}

class _SignOutOthersScreenState extends ConsumerState<SignOutOthersScreen> {
  _Phase _phase = _Phase.loading;
  _Notice? _notice;

  /// Google or Apple, for [_Notice.inUse].
  AccountKind _inUse = AccountKind.google;

  List<SignInMethod> _methods = const [];
  KeptMethods? _kept;

  /// Whether each account is the artist's. Null: they have to say it.
  Map<SignInMethod, bool?> _mine = {};

  /// The accounts this page has shown before.
  Set<SignInMethod>? _seen;
  Set<SignInMethod> _new = const {};

  /// While the page of Google or Apple is open.
  bool _choosing = false;

  AuthController get _auth => ref.read(authControllerProvider.notifier);

  SignOutNote? get _note =>
      ref.read(localStoreProvider).readSignOutNote(widget.uid);

  List<SignInMethod> _where(bool mine) =>
      [for (final m in _methods) if (_mine[m] == mine) m];

  /// Nothing is linked any more: the way in is missing until this is finished.
  bool get _finishing => _phase == _Phase.choose && _methods.isEmpty;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final resume = widget.resume;
    if (resume == null) {
      return _load(notice: _note == null ? null : _Notice.unfinished);
    }
    final kind = AccountKind.values.byName(resume.record.provider);
    if (resume.error case final error?) {
      _inUse = kind;
      final inUse = error.kind == SignInErrorKind.inUse;
      await _load(notice: inUse ? _Notice.inUse : _Notice.unfinished);
      if (!mounted) return;
      if (!inUse) _say(error);
      return _auth.forgetError();
    }
    final id = resume.linkedId;
    if (resume.user == null || id == null) {
      return _load(notice: _Notice.unfinished);
    }
    await _added(SignInMethod(kind: kind, id: id));
  }

  /// Asks the server which accounts are linked now. False when the page cannot
  /// go on: no answer, or this device is signed out itself.
  Future<bool> _read() async {
    setState(() => _phase = _Phase.loading);
    try {
      final user = await _auth.refreshUser(widget.uid);
      if (!mounted) return false;
      if (user == null) {
        // The first page says what to do.
        Navigator.of(context).popUntil((route) => route.isFirst);
        return false;
      }
      final kept =
          await ref.read(signInMethodServiceProvider)(widget.uid).kept();
      if (!mounted) return false;
      _methods = user.methods;
      _kept = kept;
      return true;
    } catch (e) {
      debugPrint('sign-in methods not read: $e');
      if (mounted) setState(() => _phase = _Phase.offline);
      return false;
    }
  }

  Future<void> _load({_Notice? notice}) async {
    if (!await _read()) return;
    final note = _note;
    final seen = _seen;
    final fresh = <SignInMethod>{};
    bool? mine(SignInMethod m) {
      if (note?.marked.contains(m) ?? false) return false;
      if (note?.added == m) return true;
      if (!_kept.opens(m)) return false;
      if (seen != null && seen.contains(m)) return _mine[m];
      if (seen == null && note == null) return true;
      // It came while the artist was at it, and nobody can say whose it is.
      fresh.add(m);
      return null;
    }

    _mine = {for (final m in _methods) m: mine(m)};
    _new = fresh;
    _seen = {...?seen, ..._methods};
    if (_methods.isEmpty) {
      if (note == null) {
        await ref
            .read(localStoreProvider)
            .saveSignOutNote(widget.uid, const SignOutNote());
        if (!mounted) return;
      }
      return setState(() {
        _phase = _Phase.choose;
        _notice = notice == _Notice.inUse ? notice : null;
      });
    }
    setState(() {
      final chooses = notice == _Notice.inUse && _where(false).length == _mine.length;
      _phase = chooses ? _Phase.choose : _Phase.step;
      _notice = notice == _Notice.inUse && !chooses
          ? _Notice.unfinished
          : fresh.isNotEmpty
              ? _Notice.changed
              : notice;
    });
  }

  Future<void> _continue() async {
    final keep = _where(true);
    final remove = _where(false);
    final note = _note;
    if (note != null) {
      // Their last word counts, also after a restart.
      await _save(note.marked.isEmpty && remove.isEmpty ? note : _marking(note));
      if (!mounted) return;
    }
    if (keep.isEmpty) {
      return setState(() {
        _notice = null;
        _phase = _Phase.choose;
      });
    }
    if (!await _confirm(context, remove) || !mounted) return;
    await _signOut(keep, remove);
  }

  /// [note] with what the artist has said on this page.
  SignOutNote _marking(SignOutNote? note) {
    final mine = _where(true);
    final added = note?.added;
    return SignOutNote(
      marked: {...?note?.marked, ..._where(false)}
          .where((m) => !mine.contains(m))
          .toList(),
      added: added != null && mine.contains(added) ? added : null,
      keepAccount: note?.keepAccount ?? false,
    );
  }

  Future<void> _save(SignOutNote note) =>
      ref.read(localStoreProvider).saveSignOutNote(widget.uid, note);

  Future<void> _choose(AccountKind kind) async {
    setState(() {
      _choosing = true;
      _notice = null;
    });
    // First, so that the app comes back here whatever happens next.
    await _save(_marking(_note));
    if (!mounted) return;
    final result = await _auth.linkAccount(
      widget.uid,
      OAuthProviderKind.values.byName(kind.name),
      origin: RedirectOrigin.signOutOthers,
      replaces: _methods.where((m) => m.kind == kind).firstOrNull,
    );
    if (!mounted) return;
    setState(() => _choosing = false);
    switch (result.end) {
      case LinkEnd.away:
        break;
      case LinkEnd.same:
        setState(() {
          _phase = _Phase.step;
          _notice = _Notice.same;
        });
      case LinkEnd.linked:
        await _added(result.added);
      case LinkEnd.cancelled:
        await _stopped();
      case LinkEnd.failed:
        final error = result.error!;
        final inUse = error.kind == SignInErrorKind.inUse;
        _inUse = kind;
        if (!inUse) _say(error);
        _auth.forgetError();
        await _stopped(notice: inUse ? _Notice.inUse : null);
    }
  }

  /// No account was added. Stays where the artist is, unless the accounts are
  /// not what they were.
  Future<void> _stopped({_Notice? notice}) async {
    final before = {..._methods};
    if (!await _read()) return;
    if (setEquals(before, {..._methods})) {
      return setState(() {
        _phase = _Phase.choose;
        _notice = notice;
      });
    }
    await _load(notice: notice ?? _Notice.unfinished);
  }

  /// The artist has just added [method]. The sign-out follows by itself, but
  /// never with an account whose owner they have not named.
  Future<void> _added(SignInMethod? method) async {
    final note = _note ?? const SignOutNote();
    if (method != null && !note.marked.contains(method)) {
      await _save(note.copyWith(added: method));
      if (!mounted) return;
    }
    if (!await _read()) return;
    final mine = _methods.where((m) => m == method).toList();
    final rest = [for (final m in _methods) if (m != method) m];
    if (mine.length == 1 &&
        !note.marked.contains(method) &&
        rest.every(note.marked.contains)) {
      return _signOut(mine, rest);
    }
    await _load(
        notice: note.marked.contains(method)
            ? _Notice.same
            : _Notice.unfinished);
  }

  Future<void> _signOut(
      List<SignInMethod> keep, List<SignInMethod> remove) async {
    final navigator = Navigator.of(context);
    final others = ref.read(signOutOthersProvider.notifier);
    final withKey = _devicesWithKey(context, ref);
    setState(() => _phase = _Phase.waiting);
    // The rest does not depend on this page: the artist may have left it.
    final result = await others.start(widget.uid, keep: keep, remove: remove);
    if (!mounted) {
      if (result != null) others.keep(result);
      return;
    }
    if (result == null) return navigator.pop();
    if (result.sessionOver) {
      return navigator.popUntil((route) => route.isFirst);
    }
    switch (result.refusal) {
      case MethodRefusal.changed || MethodRefusal.noneLeft:
        await _load(notice: _Notice.changed);
      default:
        if (result.revoked == null) _pause();
        navigator.pop<_Outcome>((result: result, withKey: withKey));
    }
  }

  void _say(SignInError error) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(error.text(context.s))));

  /// Not again by itself before the next start.
  void _pause() => ref.read(signOutFlowPausedProvider.notifier).pause();

  /// The way back at the top, and the phone's own.
  Future<void> _back() async {
    if (_choosing || _phase == _Phase.waiting) return;
    if (_phase == _Phase.choose && _methods.isNotEmpty) {
      return setState(() {
        _phase = _Phase.step;
        _notice = null;
      });
    }
    _pause();
    // It ends here, but not for an account that nobody could sign in to.
    if (_phase == _Phase.step && _methods.any((m) => _kept.opens(m))) {
      await ref.read(localStoreProvider).clearSignOutNote(widget.uid);
      if (!mounted) return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _onlyThisOne() async {
    // From now on this account must not be deleted by mistake.
    await _save((_note ?? const SignOutNote()).copyWith(keepAccount: true));
    if (!mounted) return;
    final goes = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FreeAccountSheet(kind: _inUse),
    );
    if (goes != true || !mounted) return;
    _pause();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) unawaited(_back());
        },
        child: switch (_phase) {
          _Phase.loading => _centred(context, back: true, children: const [
              Center(child: CircularProgressIndicator()),
            ]),
          _Phase.offline => _offline(context),
          _Phase.step => _step(context),
          _Phase.choose => _chooseOwn(context),
          _Phase.waiting => _waiting(context),
        },
      );

  AppBar _bar(BuildContext context, {required bool back}) => AppBar(
        automaticallyImplyLeading: false,
        leading: back ? BackButton(onPressed: () => unawaited(_back())) : null,
        title: Text(context.s.t('settings.security.sign_out_others')),
      );

  Widget _centred(BuildContext context,
          {required bool back, required List<Widget> children}) =>
      Scaffold(
        appBar: back ? _bar(context, back: true) : null,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      );

  Widget _offline(BuildContext context) {
    final s = context.s;
    return _centred(context, back: true, children: [
      Icon(Icons.wifi_off_rounded, size: 40, color: context.lt.textSecondary),
      const SizedBox(height: 16),
      Text(
        s.t('sign_out_others.offline_title'),
        textAlign: TextAlign.center,
        style: outfitStyle(20, context.lt.text, weight: FontWeight.w700),
      ),
      StartLead(s.t('sign_in.error.offline'), centered: true),
      const SizedBox(height: 20),
      LtPrimaryButton(
        label: s.t('stripe.late.retry'),
        onPressed: () => unawaited(_load(
            notice: _note == null ? _notice : _Notice.unfinished)),
      ),
    ]);
  }

  Widget _waiting(BuildContext context) {
    final s = context.s;
    return _centred(context, back: false, children: [
      const CircularProgressIndicator(),
      const SizedBox(height: 24),
      Text(
        s.t('sign_out_others.waiting_title'),
        textAlign: TextAlign.center,
        style: outfitStyle(20, context.lt.text, weight: FontWeight.w700),
      ),
      StartLead(s.t('sign_out_others.waiting_body'), centered: true),
    ]);
  }

  /// [top] scrolls away under the thumb only where a phone is too small for
  /// both parts.
  Widget _page(BuildContext context,
          {required bool back,
          required List<Widget> top,
          required List<Widget> bottom}) =>
      Scaffold(
        appBar: _bar(context, back: back),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(maxWidth: 640, minHeight: box.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: top,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: bottom,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _step(BuildContext context) {
    final s = context.s;
    final two = _methods.length > 1;
    final off = _methods.any((m) => !_kept.opens(m));
    final open = _mine.containsValue(null);
    return _page(
      context,
      back: true,
      top: [
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: switch (_notice!) {
              _Notice.same => _box(context, 'sign_out_others.notice_same'),
              _Notice.changed => _box(context, 'sign_out_others.notice_changed'),
              _Notice.unfinished ||
              _Notice.inUse =>
                _box(context, 'sign_out_others.notice_unfinished'),
            },
          ),
        StartHeading(s.t(two
            ? 'sign_out_others.heading_two'
            : 'sign_out_others.heading_one')),
        StartLead(s.t(two
            ? off
                ? 'sign_out_others.body_two_off'
                : 'sign_out_others.body_two'
            : off
                ? 'sign_out_others.body_one_off'
                : 'sign_out_others.body_one')),
        const SizedBox(height: 20),
        for (final (i, method) in _methods.indexed) ...[
          if (i > 0) const SizedBox(height: 14),
          _AccountCard(
            method: method,
            mine: _mine[method],
            opens: _kept.opens(method),
            isNew: _new.contains(method),
            onChanged: (mine) => setState(() => _mine[method] = mine),
          ),
        ],
      ],
      bottom: [
        if (open)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              s.t('sign_out_others.answer_first'),
              textAlign: TextAlign.center,
              style: _small(context),
            ),
          ),
        LtPrimaryButton(
          label: s.t('onboarding.method_select.continue'),
          onPressed: open ? null : () => unawaited(_continue()),
        ),
      ],
    );
  }

  Widget _chooseOwn(BuildContext context) {
    final s = context.s;
    final apple = _auth.canAdd(AccountKind.apple, _kept);
    final finishing = _finishing;
    final what = _methods.length > 1
        ? s.t('sign_out_others.choose_body_two')
        : finishing
            ? ''
            : methodSentence(context, 'sign_out_others.choose_body',
                _methods.single);
    return _page(
      context,
      back: !finishing,
      top: [
        if (_notice == _Notice.inUse && !finishing) ...[
          _inUseBox(context, 'sign_out_others.in_use_body'),
          const SizedBox(height: 20),
        ],
        StartHeading(s.t(finishing
            ? 'sign_out_others.finish_title'
            : 'sign_out_others.choose_title')),
        StartLead(finishing
            ? s.t(apple
                ? 'sign_out_others.finish_body'
                : 'sign_out_others.finish_body_google')
            : '$what ${s.t(apple ? 'sign_out_others.choose_any' : 'sign_out_others.choose_google_only')}'),
        const SizedBox(height: 20),
        if (finishing) ...[
          if (_notice == _Notice.inUse) ...[
            _inUseBox(context, 'sign_out_others.in_use_body_finish'),
            const SizedBox(height: 14),
          ],
          _box(context, 'sign_out_others.finish_box'),
        ] else
          LtCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LtSectionLabel(s.t('sign_out_others.next_header')),
                const SizedBox(height: 4),
                _NumberedLine(1, s.t('sign_out_others.next_1')),
                _NumberedLine(
                  2,
                  [
                    for (final m in _methods)
                      methodSentence(context, 'sign_out_others.next_2', m),
                  ].join('\n'),
                ),
                _NumberedLine(3, s.t('sign_out_others.next_3')),
              ],
            ),
          ),
      ],
      bottom: [
        for (final kind in [
          AccountKind.google,
          if (apple) AccountKind.apple,
        ]) ...[
          _ChooseButton(
            kind: kind,
            onPressed: _choosing ? null : () => unawaited(_choose(kind)),
          ),
          const SizedBox(height: 12),
        ],
        if (_choosing)
          const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else if (ref.watch(webRedirectSignInProvider) && !finishing)
          Text(
            s.t('sign_out_others.web_hint'),
            textAlign: TextAlign.center,
            style: _small(context),
          ),
        if (finishing)
          TextButton(
            onPressed: _choosing ? null : () => unawaited(_back()),
            child: Text(s.t('terms_notice.later')),
          ),
      ],
    );
  }

  /// [key] stands for a `_title` and a `_body`.
  Widget _box(BuildContext context, String key) => _WarningBox(
        title: context.s.t('${key}_title'),
        body: context.s.t('${key}_body', {
          // The label of the button below, as this phone shows it.
          'continue': context.s.t('onboarding.method_select.continue'),
        }),
      );

  Widget _inUseBox(BuildContext context, String body) => _WarningBox(
        title: context.s.t('sign_out_others.in_use_title',
            {'provider': accountProviderLabel(context, _inUse)}),
        body: context.s.t(body),
        link: context.s.t('sign_out_others.only_this'),
        onLink: () => unawaited(_onlyThisOne()),
      );
}

TextStyle _small(BuildContext context) => TextStyle(
      fontFamily: kFontBody,
      fontSize: 13,
      height: 1.45,
      color: context.lt.textSecondary,
    );

/// One linked account and the artist's answer about it.
class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.method,
    required this.mine,
    required this.opens,
    required this.isNew,
    required this.onChanged,
  });

  final SignInMethod method;
  final bool? mine;
  final bool opens;
  final bool isNew;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final marked = mine == false;
    return Container(
      padding: EdgeInsets.all(marked ? 15 : 16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: marked ? c.danger : c.border, width: marked ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SignInMethodLine(method)),
              if (isNew) ...[
                const SizedBox(width: 8),
                LtPill(label: s.t('sign_out_others.new')),
              ],
            ],
          ),
          const SizedBox(height: 12),
          LtSegmented<bool>(
            values: const [true, false],
            selected: mine,
            onChanged: onChanged,
            tall: true,
            labelOf: (mine) => s.t(
                mine ? 'sign_out_others.mine' : 'sign_out_others.not_mine'),
          ),
          if (marked)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.remove_circle_outline_rounded,
                      size: 18, color: c.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.t(opens
                          ? 'sign_out_others.marked'
                          : 'sign_out_others.marked_off'),
                      style: _small(context).copyWith(color: c.danger),
                    ),
                  ),
                ],
              ),
            ),
          if (method.emailHidden)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8)),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => _HiddenAddressSheet(method.email!),
                ),
                child: Text(s.t('sign_out_others.how_known')),
              ),
            ),
        ],
      ),
    );
  }
}

class _HiddenAddressSheet extends StatelessWidget {
  const _HiddenAddressSheet(this.address);

  final String address;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final iPhone = defaultTargetPlatform == TargetPlatform.iOS;
    final lines = [
      if (iPhone) ...[
        s.t('sign_out_others.help_iphone_1'),
        s.t('sign_out_others.help_iphone_2'),
        s.t('sign_out_others.help_iphone_3'),
      ] else ...[
        s.t('sign_out_others.help_web_1'),
        s.t('sign_out_others.help_web_2'),
        s.t('sign_out_others.help_web_3'),
      ],
      s.t('sign_out_others.help_4', {'start': hiddenAddressStart(address)}),
    ];
    return _HelpSheet(
      title: s.t('sign_out_others.help_title'),
      children: [
        Text(s.t('sign_out_others.help_lead'), style: _small(context)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.chip,
            borderRadius: BorderRadius.circular(12),
          ),
          child: HiddenAddress(
            address,
            style: _small(context).copyWith(fontSize: 14, color: c.text),
            start: c.danger,
          ),
        ),
        const SizedBox(height: 8),
        for (final (i, line) in lines.indexed) _NumberedLine(i + 1, line),
        const SizedBox(height: 10),
        Text(s.t('sign_out_others.help_end'), style: _small(context)),
      ],
    );
  }
}

/// How to free an account that opens another live.tips account. Pops with true
/// when the artist goes to do it.
class _FreeAccountSheet extends StatelessWidget {
  const _FreeAccountSheet({required this.kind});

  final AccountKind kind;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final provider = {'provider': accountProviderLabel(context, kind)};
    return _HelpSheet(
      title: s.t('sign_out_others.free_title', provider),
      result: true,
      children: [
        Text(s.t('sign_out_others.free_body'), style: _small(context)),
        const SizedBox(height: 4),
        _NumberedLine(
            1,
            s.t('sign_out_others.free_1', {
              'settings': s.t('settings.main.title'),
              'switch': s.t('settings.account.switch_title'),
            })),
        _NumberedLine(2, s.t('sign_out_others.free_2', provider)),
        _NumberedLine(3, s.t('sign_out_others.free_3')),
        _NumberedLine(
            4,
            s.t('sign_out_others.free_4', {
              'settings': s.t('settings.main.title'),
              'security': s.t('settings.security.row_title'),
              'delete': s.t('settings.sign_in_methods.delete_button'),
            })),
        _NumberedLine(5, s.t('sign_out_others.free_5')),
      ],
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet(
      {required this.title, required this.children, this.result});

  final String title;
  final List<Widget> children;

  /// What "OK" answers.
  final bool? result;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        style: outfitStyle(20, context.lt.text,
                            weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      ...children,
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LtPrimaryButton(
                label: context.s.t('common.ok'),
                onPressed: () => Navigator.of(context).pop(result),
              ),
            ],
          ),
        ),
      );
}

class _NumberedLine extends StatelessWidget {
  const _NumberedLine(this.number, this.text);

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LtStepNumber(number),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: BoldText(text, size: 14),
              ),
            ),
          ],
        ),
      );
}

class _WarningBox extends StatelessWidget {
  const _WarningBox(
      {required this.title, required this.body, this.link, this.onLink});

  final String title;
  final String body;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final style = _small(context)
        .copyWith(fontSize: 14, color: c.onWarningContainer);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.warningContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded,
              size: 20, color: c.onWarningContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: style.copyWith(fontWeight: FontWeight.w700)),
                Text(body, style: style),
                if (link != null)
                  InkWell(
                    onTap: onLink,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        link!,
                        style: style.copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: c.onWarningContainer,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChooseButton extends StatelessWidget {
  const _ChooseButton({required this.kind, required this.onPressed});

  final AccountKind kind;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: context.lt.card,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AccountMark(kind, size: 20),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                context.s.t(kind == AccountKind.apple
                    ? 'sign_out_others.choose_apple'
                    : 'sign_out_others.choose_google'),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
}
