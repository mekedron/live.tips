import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../domain/stripe_connection.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/venue_providers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../first_start/start_widgets.dart';
import 'card_tips.dart';
import 'new_key_button.dart';
import 'stripe_connected_view.dart';
import 'stripe_get_key_screen.dart';
import 'stripe_key_form.dart';
import 'stripe_key_sheet.dart';
import 'stripe_leaving.dart';
import 'stripe_move_card.dart';
import 'stripe_send_key_screen.dart';
import 'stripe_steps_screen.dart';
import 'stripe_two_ways.dart';
import 'stripe_widgets.dart';

/// Settings, Stripe, for a band of an account. What it shows depends on where
/// the key is: on this device, on another one or on none.
class StripeSettingsView extends ConsumerStatefulWidget {
  const StripeSettingsView({super.key});

  @override
  ConsumerState<StripeSettingsView> createState() => _StripeSettingsViewState();
}

class _StripeSettingsViewState extends ConsumerState<StripeSettingsView> {
  final _task = PageTask();
  bool _removing = false;
  bool _testing = false;
  String? _error;

  /// A disconnect got as far as the tip link. It stays off until the next try
  /// comes through.
  bool _linkOff = false;
  final _form = GlobalKey();
  final _errorText = GlobalKey();

  /// What was on the page when a key was handed in. It stays until the answer:
  /// the band changes on the way, and a page that followed it would take the
  /// form away from under its own request.
  bool _connecting = false;
  List<Widget>? _whileConnecting;
  StripeConnected? _connected;

  Future<void> _retry() async {
    setState(() => _testing = true);
    await ref.read(stripeKeyProvider.notifier).testConnection();
    if (mounted) setState(() => _testing = false);
  }

  Future<void> _disconnect() async {
    setState(() => _error = null);
    try {
      final done = await disconnectStripeWithQuestions(context, ref,
          onBusy: (busy) => setState(() => _removing = busy));
      if (!done || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.s.t('settings.stripe_key.disconnected_snack'))));
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _linkOff = e is StripeTipLinkOff ||
              ref.read(appStateProvider).tipLinkOff;
          _error = _linkOff
              ? context.s.t('stripe.disconnect_link_off')
              : context.s.t('stripe.disconnect_failed');
        });
        _showError();
      }
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  /// It stands at the very end of the page, below the button.
  void _showError() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final text = _errorText.currentContext;
        if (text != null) {
          Scrollable.ensureVisible(text,
              alignment: 1, duration: const Duration(milliseconds: 250));
        }
      });

  void _onConnecting(bool connecting) => setState(() {
        _connecting = connecting;
        _whileConnecting = null;
      });

  void _onConnected(StripeConnectResult result, String key) {
    setState(() {
      _connected = StripeConnected(
        newKey: stripeKeyTail(key),
        oldTail: result.oldKeyTail,
        hadTipLink: result.hadTipLink,
        changedAccount: result.changedAccount,
        oldKeyLive: result.oldKeyLive,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final connected = _connected;
    // A disconnect whose answer was lost came through after all.
    ref.listen(appStateProvider.select((app) => app.hasStripe), (_, connected) {
      if (!connected && _error != null) {
        setState(() {
          _error = null;
          _linkOff = false;
        });
      }
    });
    return Scaffold(
      appBar:
          AppBar(title: Text(context.s.t('settings.stripe_key.title'))),
      body: StripePage(
        bottom: connected == null && ref.watch(newFlowProvider)
            ? _disconnectButton(ref.watch(appStateProvider))
            : const [],
        children: connected != null
            ? [
                StripeConnectedView(
                  connected: connected,
                  onDone: () => Navigator.of(context).pop(),
                ),
              ]
            : _connecting
                ? _whileConnecting ??= _content(context)
                : _content(context),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final venue = ref.watch(venueModeActiveProvider);
    final guest = app.artist == ArtistKind.guest;
    final works = app.canChangeStripe;
    final idle = app.stripeKeyIdle;
    final newFlow = ref.watch(newFlowProvider);
    // The band has moved, or was connected before there was a server for it.
    final moved = app.hasStripe && !app.stripeUnmoved;
    final late = !venue &&
        (newFlow
            ? CardTips.of(app) == CardTips.late
            : !guest &&
                app.stripeMoved &&
                !app.stripeConnection!.verified);
    final moving = StripeMoveCard.shows(ref) && !venue;
    // The new flow offers both ways to a key where this device has none.
    if (newFlow && moved && !works && !venue) {
      return _keyNeeded(app);
    }

    return [
      if (late) ...[_lateNotice(app, works: works), const SizedBox(height: 16)],
      Text(
        s.t(app.hasStripe
            ? moved && works && !venue && !newFlow
                ? 'settings.stripe_key.intro_connected'
                : 'settings.stripe_key.intro'
            : 'settings.stripe_key.intro_new'),
        style: TextStyle(
          fontFamily: kFontBody,
          fontSize: 14,
          height: 1.5,
          color: c.textSecondary,
        ),
      ),
      const SizedBox(height: 20),
      if (app.stripeNeedsJar && !venue) const StripeFinishSetupButton(),
      if (moving) ...[
        const StripeMoveCard(),
      ] else ...[
        if (moved || idle) ...[
          LtRowGroup(children: [
            _keyRow(app, venue: venue),
            if (moved && !venue)
              if (!works) ...[
                if (devicesToAskForKey(ref.watch(devicesProvider), app)
                        ?.isNotEmpty ??
                    false)
                  LtRow(
                    icon: Icons.qr_code_rounded,
                    title: s.t('stripe.row.get'),
                    chevron: true,
                    onTap: _removing
                        ? null
                        : () => openGetStripeKey(context, ref),
                  ),
              ] else if (app.artist == ArtistKind.signedIn)
                LtRow(
                  icon: Icons.devices_rounded,
                  title: s.t('stripe.row.send'),
                  subtitle: s.t('stripe.row.send_sub'),
                  chevron: true,
                  onTap: _removing
                      ? null
                      : () => openSendStripeKey(context, ref),
                ),
          ]),
          const SizedBox(height: 14),
        ],
        if (!venue && newFlow)
          NewKeyButton(enabled: !_removing && !_testing)
        else if (!venue) ...[
          if (moved && works) ...[
            StripeReplaceWarning(s.t('stripe.replace_warning')),
            const SizedBox(height: 14),
          ],
          // Without a working key the form is behind "Create a new key in Stripe".
          if (works || !moved) ...[
            StripeCreateKeyCard(webhook: !guest),
            const SizedBox(height: 14),
          ],
          StripeKeyForm(
            // The notice above comes and goes; what is typed here stays.
            key: _form,
            title: s.t(app.hasStripe
                ? 'settings.stripe_key.paste_title_connected'
                : 'settings.stripe_key.paste_title_new'),
            buttonLabel: s.t(moved && works
                ? 'settings.stripe_key.verify_update'
                : 'settings.stripe_key.verify_connect'),
            mayChangeAccount: moved && works,
            onBusy: _onConnecting,
            onConnected: _onConnected,
            onCreate: moved && !works
                ? () async {
                    final done = await openStripeSteps(context);
                    if (done && mounted) Navigator.of(this.context).pop();
                  }
                : null,
            busyElsewhere: _removing || _testing,
          ),
        ],
      ],
      if (!newFlow) ..._disconnectButton(app),
    ];
  }

  List<Widget> _disconnectButton(AppState app) {
    final c = context.lt;
    final s = context.s;
    return [
      if (app.hasStripe) ...[
        const SizedBox(height: 14),
        LtDangerButton(
          label: s.t('settings.stripe_key.disconnect_button'),
          onPressed: _removing || _testing || _connecting
              ? null
              : () => _task.run(context, _disconnect),
          busy: _removing,
        ),
      ],
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(
          _error!,
          key: _errorText,
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 13,
            height: 1.45,
            color: c.danger,
          ),
        ),
      ],
    ];
  }

  /// The new flow on a device without a key that works.
  List<Widget> _keyNeeded(AppState app) {
    final c = context.lt;
    final s = context.s;
    final tips = CardTips.of(app);
    final arrive = tips == CardTips.arrive;
    return [
      if (arrive) ...[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.successContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 22, color: c.success),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  s.t(tips.title),
                  style: outfitStyle(15, c.text, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
      Text(
        s.t(arrive ? 'start.key.why' : tips.title),
        style: outfitStyle(20, c.text, weight: FontWeight.w700),
      ),
      StartLead(s.t(!arrive
          ? tips == CardTips.maybe
              ? 'start.key.maybe_missing'
              : 'start.key.missing'
          : app.apiKey == null
              ? 'start.key.why_body'
              : 'start.key.why_dead')),
      const SizedBox(height: 18),
      // A key that is here and does not work can be looked at and removed.
      if (app.apiKey != null) ...[
        LtRowGroup(children: [_keyRow(app, venue: false)]),
        const SizedBox(height: 12),
      ],
      StripeTwoWays(
        onGet: app.artist == ArtistKind.signedIn && !_removing
            ? () => openGetStripeKey(context, ref)
            : null,
        onCreate: _removing ? null : () => openStripeSteps(context),
      ),
    ];
  }

  Widget _keyRow(AppState app, {required bool venue}) {
    final s = context.s;
    final here = app.apiKey != null;
    final trouble = app.stripeKeyTrouble;
    final (status, onTap) = switch (trouble) {
      _ when !here => (s.t('stripe.row.not_here'), null),
      StripeKeyTrouble.unfit => (
          s.t('stripe.row.unfit', {'band': stripeBandName(s, app.displayName)}),
          () => showStripeKeySheet(context, ref),
        ),
      StripeKeyTrouble.dead => (
          s.t('stripe.row.dead'),
          () => showStripeKeySheet(context, ref),
        ),
      null => (s.t('stripe.row.here'), null),
    };
    final idle = app.stripeKeyIdle;
    final tail = stripeKeyTail(
        here ? app.apiKey! : app.stripeConnection?.keyHint ?? '');
    return LtRow(
      icon: Icons.key_rounded,
      // Without a connection nobody but the key's own device knows its end.
      title: tail.isEmpty ? '—' : stripeHint(tail),
      subtitle: status,
      onTap: venue ? null : onTap,
      chevron: !venue && onTap != null,
      trailing: idle
          ? TextButton(
              onPressed: () => confirmRemoveStripeKey(context, ref),
              child: Text(s.t('stripe.unfit.remove')),
            )
          : onTap != null
              ? null
              : StatusPill(
                  status:
                      app.isTestMode ? LtKeyStatus.test : LtKeyStatus.live,
                  compact: true,
                ),
    );
  }

  /// 5g with a working key, 4g without.
  Widget _lateNotice(AppState app, {required bool works}) {
    final s = context.s;
    if (works) {
      return StripeNotice(
        icon: Icons.timer_outlined,
        title: s.t(_testing ? 'stripe.wait.title' : 'stripe.late.title'),
        body: s.t(
            _testing ? 'stripe.wait.body' : 'stripe.late.body_settings'),
        action: s.t('stripe.late.retry'),
        onAction: _testing ? null : _retry,
      );
    }
    final others =
        otherDevicesWithKey(ref.watch(devicesProvider), app.accountId);
    return StripeNotice(
      icon: Icons.timer_outlined,
      title: s.t('stripe.late.title'),
      body: others == null
          ? s.t('stripe.sheet.unknown')
          : others.isEmpty
              ? s.t('stripe.late.body_nowhere')
              : s.t(
                  ref.watch(newFlowProvider)
                      ? 'stripe.late.body_no_key_page'
                      : 'stripe.late.body_no_key',
                  {'device': deviceName(s, others.first)}),
    );
  }
}
