import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/currencies.dart';
import '../../core/theme.dart';
import '../../data/repository/account_data_repository.dart' show answeredSoon;
import '../../l10n/app_localizations.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import '../settings/songs_go_off_dialog.dart';
import 'method_select_screen.dart';
import 'onboarding_flow.dart';

/// First onboarding step: the band's details — name, currency, and the
/// thank-you message fans see. Collected once, up front, so the later method
/// steps never re-ask; they reuse these when building the Stripe link and the
/// tip page.
///
/// It is also the ONE place a profile is born. [createsProfile] says this run
/// was opened by an artist asking for a new one ("Add a profile", "Create a new
/// profile") rather than finishing the one they are standing in — and the band
/// is written HERE, out of the name they just typed, not on the tap that opened
/// the form. Tapping "Create" used to write an unnamed band immediately; backing
/// out of this screen left it behind, active, and — on a cloud account, where
/// the profile set is the same on every device (#37) — on every phone and tablet
/// the artist owns, forcing the picker on every cold boot of each of them (#44).
class OnboardingDetailsScreen extends ConsumerStatefulWidget {
  const OnboardingDetailsScreen({super.key, this.createsProfile = false});

  /// This run creates a profile; without it the run names the active one.
  final bool createsProfile;

  @override
  ConsumerState<OnboardingDetailsScreen> createState() =>
      _OnboardingDetailsScreenState();
}

class _OnboardingDetailsScreenState
    extends ConsumerState<OnboardingDetailsScreen> {
  final _nameController = TextEditingController();
  final _thanksController = TextEditingController();
  String _currency = 'eur';
  String? _error;
  bool _busy = false;
  // The default thank-you text is localized, so it can't be set until
  // dependencies (Localizations) are available — see didChangeDependencies.
  bool _thanksInitialized = false;

  /// Still to be written: this run asked for a new profile and has not named it
  /// yet. Cleared the moment it is created, so coming BACK to this step and
  /// continuing again renames that profile instead of minting a second one.
  late bool _pendingProfile = widget.createsProfile;

  @override
  void initState() {
    super.initState();
    // A profile that was named but never got a payment method comes back
    // through here ("Set it up"): it already has a name, and asking for it
    // again on an empty field reads like the profile was lost. A run that is
    // CREATING a profile prefills nothing — the active band is somebody else,
    // and its name is not a suggestion for the new one.
    final open =
        widget.createsProfile ? null : ref.read(appStateProvider).activeAccount;
    _nameController.text = open?.name ?? '';
    // Coming back to this step (or re-adding a band) — prefill from the draft.
    final draft = ref.read(onboardingDraftProvider);
    if (draft != null) {
      if (draft.name.isNotEmpty) _nameController.text = draft.name;
      _thanksController.text = draft.thankYouMessage;
      _currency = draft.currency;
    }
    // What the profile holds is newer: Settings can change it during the run.
    _thanksController.text = open?.thankYouMessage ?? _thanksController.text;
    _currency = open?.currency ?? _currency;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Prefill the default thank-you message once, only when nothing (draft or
    // prior edit) already populated the field.
    if (!_thanksInitialized) {
      _thanksInitialized = true;
      if (_thanksController.text.isEmpty) {
        _thanksController.text = context.s.t(
          'onboarding.details.thanks_default',
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _thanksController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.s.t('onboarding.details.name_required'));
      return;
    }
    final app = ref.read(appStateProvider);
    if (!_pendingProfile &&
        app.songsGoOff(_currency) &&
        (!await confirmSongsGoOff(context, app.knownSongCurrency) ||
            !mounted)) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _save(name);
    } catch (_) {
      if (mounted) {
        setState(() =>
            _error = context.s.t('widgets.profile_switcher.add_failed'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(String name) async {
    final typed = _thanksController.text.trim();
    final thankYou =
        typed.isEmpty ? context.s.t('onboarding.details.thanks_default') : typed;
    // THE mint, and the only one. A fresh cloud account walks in here with no
    // profile at all (the app no longer invents one the moment the account
    // reads back empty — the fabrication went to the cloud and undid deletions
    // made on other devices, #26); and an artist who asked for another profile
    // walks in here with [createsProfile]. Either way this — a name they just
    // typed — is the moment a profile is asked for, and the band is created now.
    // A tap on "Create a new profile" is not that moment: abandoning the form
    // used to leave the unnamed band behind, on every device the account has.
    final creates =
        _pendingProfile || ref.read(appStateProvider).activeAccount == null;
    if (creates) {
      final created = await ref.read(appStateProvider.notifier).createFirstBand(
          name: name, currency: _currency, thankYouMessage: thankYou);
      if (!mounted) return;
      if (created == null) {
        setState(() => _error =
            context.s.t('widgets.profile_switcher.add_failed'));
        return;
      }
      _pendingProfile = false;
    }
    // Preserve any methods already picked (back-navigation), just refresh the
    // details.
    final existing = ref.read(onboardingDraftProvider);
    ref
        .read(onboardingDraftProvider.notifier)
        .set(
          (existing ?? const OnboardingDraft()).copyWith(
            name: name,
            currency: _currency,
            thankYouMessage: thankYou,
          ),
        );
    // The registry name is what the switcher and home show: a new band was
    // created with it, the open one gets it now.
    if (!creates) {
      await answeredSoon(ref.read(appStateProvider.notifier).renameBand(
          ref.read(accountDataRepositoryProvider),
          ref.read(appStateProvider).accountId,
          name,
          currency: _currency,
          thankYouMessage: thankYou));
    }
    // Closing, when the account was deleted: nothing opens on top any more.
    if (!mounted || ModalRoute.of(context)?.isActive == false) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MethodSelectScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.s.t('onboarding.details.title')),
        actions: const [
          OnboardingProgress(step: OnboardingStep.details, pillOnly: true),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              const OnboardingProgress(step: OnboardingStep.details),
              const SizedBox(height: 16),
              Text(
                context.s.t('onboarding.details.heading'),
                style: outfitStyle(22, c.text, weight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                context.s.t('onboarding.details.subtitle'),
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
                    _FieldLabel(context.s.t('onboarding.details.name_label')),
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: context.s.t('onboarding.details.name_hint'),
                      ),
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                    ),
                    const SizedBox(height: 5),
                    Text(
                      context.s.t('onboarding.details.name_help'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(
                      context.s.t('onboarding.details.currency_label'),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final picked = await showLtPicker<String>(
                          context: context,
                          title: context.s.t(
                            'onboarding.details.currency_picker_title',
                          ),
                          values: kSupportedCurrencies,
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
                    _FieldLabel(context.s.t('onboarding.details.thanks_label')),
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
                      decoration: const InputDecoration(counterText: ''),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      context.s.t('onboarding.details.thanks_help'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 13,
                    height: 1.45,
                    color: c.danger,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              LtPrimaryButton(
                label: context.s.t('onboarding.details.continue'),
                trailingIcon: Icons.arrow_forward_rounded,
                busy: _busy,
                onPressed: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }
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
