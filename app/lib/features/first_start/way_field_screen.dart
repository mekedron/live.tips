import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/relay/relay_client.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../onboarding/onboarding_flow.dart';
import '../settings/relay_method_screen.dart' show NameProfileButton, ProfileWithoutName, changeRelayMethod;
import 'qr_ready_screen.dart';
import 'start_widgets.dart';
import 'way_value.dart';

/// The one field for Revolut, MobilePay or Monzo.
class WayFieldScreen extends StatelessWidget {
  const WayFieldScreen({super.key, required this.way, this.add = false})
      : assert(way != TipMethod.stripe);

  final TipMethod way;

  /// Adds the way to a profile that has one, and saves at once. In the first
  /// start the QR code screen saves.
  final bool add;

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: way.l10nLabel(context),
        child: _WayFieldPage(way: way, add: add),
      );
}

class _WayFieldPage extends ConsumerStatefulWidget {
  const _WayFieldPage({required this.way, required this.add});

  final TipMethod way;
  final bool add;

  @override
  ConsumerState<_WayFieldPage> createState() => _WayFieldScreenState();
}

class _WayFieldScreenState extends ConsumerState<_WayFieldPage> {
  final _field = TextEditingController();
  late final String _bandId = ref.read(appStateProvider).accountId;
  bool _busy = false;

  /// While the artist types, a half name is not a mistake yet. Pasting it, or
  /// a pause, ends that.
  bool _judge = false;
  Timer? _pause;
  String? _failure;
  bool _nameless = false;

  TipMethod get _way => widget.way;

  @override
  void initState() {
    super.initState();
    _bandId;
    if (widget.add) return;
    final draft = ref.read(onboardingDraftProvider);
    _field.text = switch (_way) {
          TipMethod.revolut => draft?.revolutUsername,
          TipMethod.mobilepay => draft?.mobilepayBoxId,
          TipMethod.monzo => draft?.monzoUsername,
          TipMethod.stripe => null,
        } ??
        '';
  }

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData('text/plain'))?.text?.trim();
    if (text == null || text.isEmpty || !mounted) return;
    setState(() {
      _field.text = text;
      _judge = true;
      _failure = null;
    });
  }

  void _typed() {
    _pause?.cancel();
    setState(() {
      _failure = null;
      _judge = false;
    });
    _pause = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _judge = true);
    });
  }

  void _continue() {
    final value = readWayValue(_way, _field.text).value;
    if (value == null) {
      setState(() => _judge = _field.text.trim().isNotEmpty);
      return;
    }
    if (_busy) return;
    if (widget.add) {
      unawaited(_add(value));
      return;
    }
    ref.read(onboardingDraftProvider.notifier).update((d) => switch (_way) {
          TipMethod.revolut => d.copyWith(revolutUsername: value),
          TipMethod.mobilepay => d.copyWith(mobilepayBoxId: value),
          TipMethod.monzo => d.copyWith(monzoUsername: value),
          TipMethod.stripe => d,
        });
    // This button creates the tip page, and the line under it says so.
    if (ref.read(accountsDirectoryProvider).active.isLocal) {
      unawaited(ref.read(recordLocalTermsAcceptanceProvider)(
          context.s.locale.languageCode));
    }
    pushOnboardingStep(context, ref, after: _way);
  }

  Future<void> _add(String value) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final s = context.s;
    final app = ref.read(appStateProvider);
    if (app.accountId != _bandId) {
      // Another profile is open by now, and this name is not its.
      navigator.pop();
      return;
    }
    final newCode = app.firstWayChangesCode;
    final saved = s.t('settings.relay_method.method_saved_snack',
        {'method': _way.l10nLabel(context)});
    setState(() {
      _busy = true;
      _failure = null;
      _nameless = false;
    });
    try {
      await changeRelayMethod(
        ref,
        app,
        ref.read(accountDataRepositoryProvider),
        method: _way,
        value: value,
        language: s.locale.languageCode,
      );
      if (!mounted) return;
      if (newCode) {
        unawaited(navigator.pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const QrReadyScreen())));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(saved)));
        navigator.pop();
      }
    } on BandGone {
      // Deleted meanwhile, and its page with it.
    } on ProfileWithoutName {
      if (mounted) {
        setState(() {
          _nameless = true;
          _failure = s.t('settings.account_details.error_name_required');
        });
      }
    } on RelayNetworkException {
      if (mounted) {
        setState(() => _failure = s.t('start.field.offline'));
      }
    } catch (e) {
      debugPrint('tip page not changed: $e');
      if (mounted) setState(() => _failure = s.t('start.field.not_saved'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The name is saved now, and the line that asked for it goes.
    ref.listen(appStateProvider.select((app) => app.activeAccount?.name),
        (_, name) {
      if (!_nameless || (name ?? '').trim().isEmpty) return;
      setState(() {
        _nameless = false;
        _failure = null;
      });
    });
    final c = context.lt;
    final s = context.s;
    final app = {'app': _way.l10nLabel(context)};
    final wire = _way.wire;
    final read = readWayValue(_way, _field.text);
    final typed = _field.text.trim().isNotEmpty;
    final error = typed && _judge ? wayProblemText(context, _way, read.problem) : null;
    // With an account the terms were accepted at the sign-in. Without one the
    // first of these ways creates the tip page, and that accepts them.
    final terms = ref.watch(accountsDirectoryProvider).active.isLocal &&
        ref.watch(appStateProvider).relayJar == null;
    return StartPage(
      title: _way.l10nLabel(context),
      top: [
        StartHeading(s.t('start.field.${wire}_title', app)),
        StartLead(s.t('start.field.${wire}_help', app)),
        const SizedBox(height: 16),
        if (_way == TipMethod.mobilepay) ...[
          StartSteps([
            for (var i = 1; i <= 3; i++)
              s.t('start.field.mobilepay_step_$i', app),
          ]),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _field,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: s.t('start.field.${wire}_hint'),
            errorText: error ?? _failure,
            errorMaxLines: 4,
            suffixIcon: IconButton(
              tooltip: s.t('settings.relay_method.paste_tooltip'),
              icon: Icon(Icons.content_paste_rounded,
                  size: 20, color: c.accent),
              onPressed: () => unawaited(_paste()),
            ),
          ),
          onChanged: (_) => _typed(),
          onSubmitted: (_) => _continue(),
        ),
        if (_nameless) ...[
          const SizedBox(height: 14),
          const NameProfileButton(),
        ],
        const SizedBox(height: 14),
        LtCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.help_outline_rounded,
                      size: 20, color: c.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child:
                        BoldText(s.t('start.field.check', app), size: 14.5),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                s.t('start.field.${wire}_rule', app),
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
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.continue'),
          busy: _busy,
          onPressed: read.value == null || _busy ? null : _continue,
        ),
        if (terms) ...[
          const SizedBox(height: 12),
          const LegalNotice(),
        ],
      ],
    );
  }
}
