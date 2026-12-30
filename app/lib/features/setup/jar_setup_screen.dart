import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/currencies.dart';
import '../../core/theme.dart';
import '../../data/repository/account_data_repository.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../domain/tip_jar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/ended_account.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/profile_switcher.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../../widgets/qr_card.dart';
import '../account/signed_out_dialog.dart';
import '../settings/songs_go_off_dialog.dart';
import '../settings/stage_preview_screen.dart';
import '../shell/app_shell.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_widgets.dart';

/// Creates the artist's tip jar (Product + pay-what-you-want Price +
/// Payment Link) in their Stripe account. Step number comes from the
/// onboarding draft (falls back to 2 of 2 when there is none).
///
/// Shown as the root screen right after connecting, and pushed from settings
/// with [recreate] to replace an existing link (the old one is deactivated).
class JarSetupScreen extends ConsumerStatefulWidget {
  const JarSetupScreen({super.key, this.recreate = false});

  final bool recreate;

  @override
  ConsumerState<JarSetupScreen> createState() => _JarSetupScreenState();
}

class _JarSetupScreenState extends ConsumerState<JarSetupScreen> {
  final _nameController = TextEditingController();
  final _thanksController = TextEditingController();
  String _currency = 'eur';
  bool _busy = false;
  final _task = PageTask();
  String? _error;
  TipJar? _created;

  /// What made [_created], and can switch it off again whatever becomes of the
  /// key.
  StripeRequests? _maker;

  /// Whether a "Done" has run for [_created]. After one that failed the artist
  /// can leave without the link, and the tip page may show it already.
  bool _tried = false;
  TipJar? _previousJar;
  bool _appliedThanksDefault = false;

  /// The band this page is about. Another one can be open by the time Stripe
  /// has answered.
  late final AccountDataRepository _repo;
  late final String _bandId;
  late final StripeKeyController _keys;

  @override
  void initState() {
    super.initState();
    _keys = ref.read(stripeKeyProvider.notifier);
    final app = ref.read(appStateProvider);
    _repo = ref.read(accountDataRepositoryProvider);
    _bandId = app.accountId;
    _previousJar = app.tipJar;
    if (widget.recreate && app.tipJar != null) {
      _nameController.text = app.tipJar!.displayName;
      _currency = app.tipJar!.currency;
      _thanksController.text = app.tipJar!.thankYouMessage;
      _appliedThanksDefault = true;
    } else {
      // Adding Stripe to a band that already has a relay jar: match its
      // currency so the two never diverge (e.g. relay in EUR, Stripe in USD).
      _currency = app.relayJar?.currency ??
          app.activeAccount?.currency ??
          _currency;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Prefill the localized default thank-you message once (context isn't
    // available in initState). Skipped when recreating, which already loaded
    // the existing message above.
    if (!_appliedThanksDefault) {
      _appliedThanksDefault = true;
      final app = ref.read(appStateProvider);
      _thanksController.text = app.relayJar?.message ??
          app.activeAccount?.thankYouMessage ??
          context.s.t('setup.thanks_default');
    }
  }

  @override
  void dispose() {
    // "Done" may still be giving it to the band, and sees to it then.
    if (!_busy) unawaited(_dropCreated(mayBeOnPage: _tried));
    _nameController.dispose();
    _thanksController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.s.t('setup.error_name_required'));
      return;
    }
    // The account could not keep the new link.
    if (!await ensureSignedIn(context, ref) || !mounted) return;
    final app = ref.read(appStateProvider);
    if (app.accountId != _bandId) return;
    if (app.songsGoOff(_currency) &&
        !await confirmSongsGoOff(context, app.knownSongCurrency)) {
      return;
    }
    if (!mounted || ref.read(appStateProvider).accountId != _bandId) return;
    // Not the shared one: that is closed as soon as another band is open.
    var requests = ref.read(stripeRequestsFactoryProvider)();
    if (requests == null) {
      await ensureStripeKey(context, ref);
      return;
    }
    // Another one may be in use by its turn.
    var key = ref.read(appStateProvider).keyInUse;
    final keys = ref.read(stripeKeyProvider.notifier);

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      requests = await keys.requestsForTipLink(requests, _repo, _bandId,
          using: (now) => key = now);
      if (!mounted) return;
      // It can have ended without this device knowing.
      if (!await ensureSignedIn(context, ref, asks: true) || !mounted) return;
      if (requests == null) {
        if (_keyWorks) {
          // It could not be read just now.
          setState(() => _error = context.s.t('stripe.error.busy'));
        } else {
          await tellStripeKeyIsNoUse(context, ref);
        }
        return;
      }
      // The link that the new one replaces.
      _previousJar = _repo.readTipJar(_bandId);
      if (_previousJar != null) await keys.keepTipLink(_repo, _bandId);
      if (!mounted) return;
      final jar = await requests.createTipJar(
        currency: _currency,
        displayName: name,
        thankYouMessage: _thanksController.text.trim().isEmpty
            ? context.s.t('setup.thanks_fallback')
            : _thanksController.text.trim(),
      );
      await keys.announceTipLink(requests, _repo, _bandId, jar);
      if (!mounted) {
        // Left before the new link was shown: the band keeps the old one.
        await requests.retireOrphan(jar);
        return;
      }
      _maker = requests;
      _tried = false;
      requests = null; // Closed with the page.
      setState(() => _created = jar);
    } catch (e) {
      if (!mounted) return;
      if (!await ensureSignedIn(context, ref) || !mounted) return;
      final text = await tellStripeError(context, ref, key, e);
      if (mounted) setState(() => _error = text);
    } finally {
      requests?.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Whether this device has a key for the band that it knows nothing bad of.
  bool get _keyWorks {
    final app = ref.read(appStateProvider);
    return app.accountId == _bandId && app.canChangeStripe;
  }

  /// The band did not get [_created]: that link goes off.
  Future<void> _dropCreated({required bool mayBeOnPage}) async {
    final jar = _created;
    final maker = _maker;
    _created = null;
    _maker = null;
    if (jar != null && maker != null) {
      await _keys.dropNewTipLink(maker, _repo, _bandId, jar,
          mayBeOnPage: mayBeOnPage);
    }
    maker?.close();
  }

  /// Commits the new jar to the band. The old link goes off once nothing uses it
  /// any more, so stale QR codes stop working. The link was shown for
  /// a while: when the band has got another link or Stripe account since, the
  /// new one is switched off, and the artist starts again. So it is when a set
  /// has started since: the old link has to stay for that.
  Future<void> _finish({ShellTab? thenOpen}) async {
    final jar = _created;
    if (jar == null || _busy) return;
    // Without it the new link would be switched off.
    if (!await ensureSignedIn(context, ref) || !mounted) return;
    // Captured up front: setTipJar can swap RootGate's home away from this
    // screen (fresh onboarding), unmounting us before the pushes below.
    final app = ref.read(appStateProvider);
    // The band was deleted on another device, or another account is open.
    if (app.accountId != _bandId) return _leave();
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final tabs = ref.read(shellTabRequestProvider.notifier);
    final keys = ref.read(stripeKeyProvider.notifier);
    final notifier = ref.read(appStateProvider.notifier);
    final maker = _maker!;
    final triedBefore = _tried;
    var kept = false;
    var requests = ref.read(stripeRequestsFactoryProvider)();
    var key = app.keyInUse;
    Future<void>? songs;
    setState(() {
      _busy = true;
      _tried = true;
      _error = null;
    });
    try {
      Future<bool>? given;
      if (requests != null) {
        (:requests, :given, :songs) = await keys.giveTipLink(
            requests, _repo, _bandId, jar,
            replaces: _previousJar, using: (now) => key = now);
      }
      // It can have ended since the tap. The new link stays for the next one.
      if (given == null && mounted && !await ensureSignedIn(context, ref)) {
        return;
      }
      final busy = mounted ? context.s.t('stripe.error.busy') : null;
      if (requests == null && mounted && _keyWorks) {
        // It could not be read just now.
        setState(() => _error = busy);
        return;
      }
      if (requests == null || given == null) {
        await maker.retireOrphan(jar);
        maker.close();
        _maker = null;
        if (!mounted) return;
        setState(() => _created = null);
        _keyWorks
            ? setState(() => _error = busy)
            : await tellStripeKeyIsNoUse(context, ref);
        return;
      }
      if (!await given) {
        // After a sign-out the band and its fan page may have the new link.
        if (notifier.bandDeleted(_repo, _bandId)) {
          await requests.retireOrphan(jar);
        }
        if (mounted) await ensureSignedIn(context, ref);
        return;
      }
      kept = true;
    } on SetRuns catch (e) {
      // Nothing was changed for this try.
      await _dropCreated(mayBeOnPage: triedBefore);
      if (mounted) setState(() => _error = stripeErrorText(context.s, e));
      return;
    } catch (e) {
      if (notifier.bandDeleted(_repo, _bandId)) await maker.retireOrphan(jar);
      if (!mounted) return;
      if (!await ensureSignedIn(context, ref) || !mounted) return;
      final text = await tellStripeError(context, ref, key, e);
      if (mounted) setState(() => _error = text);
      return;
    } finally {
      // Their old links go off with the same client, and nobody waits for that.
      unawaited((songs ?? Future<void>.value())
          .whenComplete(() => requests?.close()));
      if (kept) {
        _maker = null;
        maker.close();
      }
      mounted
          ? setState(() => _busy = false)
          : unawaited(_dropCreated(mayBeOnPage: true));
    }
    if (thenOpen != null) {
      tabs.request(thenOpen);
    }
    if (widget.recreate) {
      if (mounted) _closeRoute(navigator, route);
      return;
    }
    // Fresh (RootGate's hasStripe-but-no-jar fallback): setTipJar swaps
    // RootGate to the shell on its own — nothing more to push.
  }

  /// Back on the page with the new link. It says that the link is live, so this
  /// is "Done", too. When the artist does not sign in again for that, the page
  /// closes without the link.
  Future<void> _back() async {
    await _finish();
    if (mounted &&
        _created != null &&
        !_tried &&
        ref.read(endedAccountProvider) != null) {
      await _leave();
    }
  }

  /// Closes the page without the link, which goes off ([dispose]). When there is
  /// no page below, this one is as before the link was made.
  Future<void> _leave() async {
    final route = ModalRoute.of(context);
    if (route != null && !route.isFirst) {
      return _closeRoute(Navigator.of(context), route);
    }
    await _dropCreated(mayBeOnPage: _tried);
    if (mounted) setState(() {});
  }

  /// The artist can have left the page already, which then still closes, or have
  /// opened another one on top of it.
  static void _closeRoute(NavigatorState navigator, ModalRoute<void>? route) {
    if (route == null || !route.isActive) return;
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  /// Backs out of Stripe setup. A key that was connected just now goes. Any
  /// other one stays, and the artist can go on in Settings: Stripe shows a key
  /// only once.
  Future<void> _cancelSetup() async {
    final notifier = ref.read(appStateProvider.notifier);
    final isNew = notifier.stripeKeyIsNew;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.s.t('setup.cancel_title')),
        content: Text(
            context.s.t(isNew ? 'setup.cancel_body' : 'setup.leave_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.s.t('setup.keep_setting_up')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.s.t(isNew
                ? 'settings.stripe_key.disconnect_confirm'
                : 'setup.leave')),
          ),
        ],
      ),
    );
    // Another band or key can be open by now.
    if (confirmed != true || !mounted) return;
    if (ref.read(appStateProvider).accountId != _bandId) return;
    await (isNew && notifier.stripeKeyIsNew
        ? notifier.cancelStripeSetup()
        : notifier.leaveStripeSetup());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _created == null || _busy || _tried,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_task.run(context, _back));
      },
      child: _buildPage(),
    );
  }

  Widget _buildPage() {
    return Scaffold(
      appBar: _created != null
          ? null
          : AppBar(
              title: Text(
                widget.recreate
                    ? context.s.t('setup.recreate_title')
                    : context.s.t('setup.create_title'),
              ),
              automaticallyImplyLeading: widget.recreate,
              actions: [
                if (widget.recreate)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      child: LtPill(
                        label: context.s.t('setup.replaces_old_link'),
                      ),
                    ),
                  )
                else ...[
                  if (ref.watch(
                        appStateProvider.select((s) => s.accounts.length),
                      ) >
                      1)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Center(child: BandChip()),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextButton(
                      onPressed: _cancelSetup,
                      child: Text(context.s.t('setup.cancel')),
                    ),
                  ),
                ],
              ],
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: _created != null ? _buildSuccess() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildForm() {
    final c = context.lt;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (widget.recreate) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.danger.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.danger.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 20, color: c.danger),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.s.t('setup.recreate_warning'),
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 13,
                      height: 1.4,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          context.s.t('setup.intro'),
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 14,
            height: 1.5,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        LtCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FieldLabel(context.s.t('setup.name_label')),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: context.s.t('setup.name_hint'),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                context.s.t('setup.name_help'),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 12,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              _FieldLabel(context.s.t('setup.currency')),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final picked = await showLtPicker<String>(
                    context: context,
                    title: context.s.t('setup.currency'),
                    values: ref.read(newFlowProvider)
                        ? kNewFlowCurrencies
                        : kSupportedCurrencies,
                    selected: _currency,
                    labelOf: currencyLabel,
                  );
                  if (picked != null) setState(() => _currency = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: c.bg,
                    border: Border.all(color: c.border, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          currencyLabel(_currency),
                          style: TextStyle(
                            fontFamily: kFontBody,
                            fontSize: 15,
                            color: c.text,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.expand_more_rounded,
                        size: 22,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _FieldLabel(context.s.t('setup.thanks_label')),
              TextField(
                controller: _thanksController,
                maxLength: 200,
                maxLines: 2,
                minLines: 1,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(counterText: ''),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.s.t('setup.thanks_help'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                  Text(
                    '${_thanksController.text.characters.length}/200',
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 12,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          _ErrorText(_error!),
        ],
        const SizedBox(height: 20),
        LtPrimaryButton(
          label: context.s.t('setup.create_button'),
          busy: _busy,
          onPressed: () => _task.run(context, _create),
        ),
      ],
    );
  }

  Widget _buildSuccess() {
    final c = context.lt;
    final jar = _created!;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.successContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 34, color: c.success),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.s.t('setup.success_title'),
          textAlign: TextAlign.center,
          style: outfitStyle(26, c.text, weight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          context.s.t('setup.success_body'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 14,
            height: 1.5,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        LtCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              QrBlock(data: jar.url, size: 180),
              const SizedBox(height: 16),
              _LinkPill(url: jar.url),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SoftAction(
                icon: Icons.ios_share_rounded,
                label: context.s.t('setup.share'),
                onTap: () =>
                    SharePlus.instance.share(ShareParams(text: jar.url)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SoftAction(
                icon: Icons.print_rounded,
                label: context.s.t('setup.poster'),
                onTap: () => _task.run(
                    context, () => _finish(thenOpen: ShellTab.poster)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SoftAction(
                icon: Icons.theater_comedy_rounded,
                label: context.s.t('setup.stage'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StagePreviewScreen()),
                ),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          _ErrorText(_error!),
        ],
        const SizedBox(height: 32),
        LtPrimaryButton(
          busy: _busy,
          label: widget.recreate
              ? context.s.t('setup.done')
              : context.s.t('setup.go_home'),
          onPressed: () => _task.run(context, _finish),
        ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontFamily: kFontBody,
          fontSize: 13,
          height: 1.45,
          color: context.lt.danger,
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: outfitStyle(13, context.lt.text)),
    );
  }
}

class _LinkPill extends StatelessWidget {
  const _LinkPill({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => copyTipLink(context, url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: c.bg,
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                url.replaceFirst(RegExp('^https?://'), ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: c.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.content_copy_rounded, size: 16, color: c.accent),
          ],
        ),
      ),
    );
  }
}

class _SoftAction extends StatelessWidget {
  const _SoftAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Material(
      color: c.accentSoft,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: c.onAccentSoft),
              const SizedBox(width: 6),
              Text(label, style: outfitStyle(13.5, c.onAccentSoft)),
            ],
          ),
        ),
      ),
    );
  }
}
