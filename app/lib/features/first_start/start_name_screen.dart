import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/countries.dart';
import '../../l10n/app_localizations.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import 'country_picker.dart';
import 'no_way_screen.dart';
import 'practice_tip_screen.dart';
import 'start_flow.dart';
import 'start_widgets.dart';

/// The first question: the name, with the country filled in from the phone.
///
/// A profile is born here and nowhere else in the new flow, out of the name the
/// artist typed.
class StartNameScreen extends ConsumerStatefulWidget {
  const StartNameScreen({
    super.key,
    this.createsProfile = false,
    this.practice = true,
  });

  /// The artist asked for a new profile. Otherwise the open one is named.
  final bool createsProfile;

  /// Whether the practice tip comes next. Not from Home, where the artist has
  /// been before and "See the stage" is a button of its own.
  final bool practice;

  @override
  ConsumerState<StartNameScreen> createState() => _StartNameScreenState();
}

class _StartNameScreenState extends ConsumerState<StartNameScreen> {
  final _name = TextEditingController();
  String? _country;
  String? _error;
  bool _busy = false;

  /// Cleared as soon as the profile is there, so coming back to this screen
  /// renames it instead of making a second one.
  late bool _pendingProfile = widget.createsProfile;

  @override
  void initState() {
    super.initState();
    final open =
        widget.createsProfile ? null : ref.read(appStateProvider).activeAccount;
    _name.text = open?.name ?? '';
    _country = open?.country ??
        countryFromLocales(
            WidgetsBinding.instance.platformDispatcher.locales);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _chooseCountry() async {
    final picked = await pickCountry(context, selected: _country);
    if (picked != null && mounted) setState(() => _country = picked);
  }

  Future<void> _continue() async {
    if (_busy) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.s.t('start.name.missing'));
      return;
    }
    if (_country == null) {
      await _chooseCountry();
      if (!mounted || _country == null) return;
    }
    setState(() => _busy = true);
    try {
      await _save(name, _country!);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(String name, String country) async {
    final thanks = context.s.t('onboarding.details.thanks_default');
    final failed = context.s.t('start.name.failed');
    final notifier = ref.read(appStateProvider.notifier);
    if (_pendingProfile || ref.read(appStateProvider).activeAccount == null) {
      final created = await notifier.createFirstBand();
      if (!mounted) return;
      if (created == null) {
        setState(() => _error = failed);
        return;
      }
      _pendingProfile = false;
    }
    final draft = ref.read(onboardingDraftProvider) ?? const OnboardingDraft();
    ref.read(onboardingDraftProvider.notifier).set(draft.copyWith(
          name: name,
          currency: currencyOfCountry(country),
          thankYouMessage: thanks,
        ));
    await notifier.renameBand(
      ref.read(accountDataRepositoryProvider),
      ref.read(appStateProvider).accountId,
      name,
      country: country,
    );
    // Closing, when the account was deleted: nothing opens on top any more.
    if (!mounted || ModalRoute.of(context)?.isActive == false) return;
    unawaited(_next(country));
  }

  Future<void> _next(String country) async {
    final navigator = Navigator.of(context);
    if (waysToGetTipped(country).isEmpty) {
      final change = await navigator.push<bool>(MaterialPageRoute(
        builder: (_) => NoWayScreen(country: country),
      ));
      if (change == true && mounted) await _chooseCountry();
    } else if (widget.practice) {
      await navigator.push(MaterialPageRoute<void>(
        builder: (_) => PracticeTipScreen(
          currency: currencyOfCountry(country),
          onContinue: (context) => pushWayChoice(context, ref, country),
        ),
      ));
    } else {
      pushWayChoice(context, ref, country);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final language = s.locale.languageCode;
    final country = _country;
    return StartPage(
      top: [
        StartHeading(s.t('start.name.title')),
        StartLead(s.t('start.name.body')),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          autofocus: _name.text.isEmpty,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          // As many as the tip page takes.
          maxLength: 50,
          decoration: InputDecoration(
            hintText: s.t('start.name.hint'),
            errorText: _error,
            errorMaxLines: 3,
            counterText: '',
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => unawaited(_continue()),
        ),
        const SizedBox(height: 14),
        LtCard(
          onTap: () => unawaited(_chooseCountry()),
          child: StartRow(
            icon: Icons.public_rounded,
            soft: false,
            title: country == null
                ? s.t('start.country.choose')
                : waysToGetTipped(country).isEmpty
                    // Nothing is paid out there, so there is no currency.
                    ? countryName(country, language)
                    : s.t('start.country.row', {
                        'country': countryName(country, language),
                        'currency':
                            currencyInWords(currencyOfCountry(country), language),
                      }),
            body: s.t(country == null
                ? 'start.country.choose_body'
                : 'start.country.change'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.continue'),
          icon: Icons.arrow_forward_rounded,
          busy: _busy,
          onPressed: () => unawaited(_continue()),
        ),
      ],
    );
  }
}
