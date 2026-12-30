import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/countries.dart';
import '../../core/currencies.dart';
import '../../core/theme.dart';
import '../../data/relay/relay_client.dart';
import '../../domain/app_account.dart';
import '../../domain/stripe_leftovers.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/new_flow.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../account/signed_out.dart';
import '../first_start/country_picker.dart';
import '../first_start/start_flow.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_leaving.dart';
import 'songs_go_off_dialog.dart';
import '../venue/venue_reapproval_screen.dart';

/// Edits everything a band carries from onboarding — the artist/band name,
/// its currency, and the thank-you message — from one page, and pushes the
/// change everywhere it lives: the local registry, the Stripe payment link,
/// and the connected-mode tip page on the relay.
///
/// The currency is the sharp edge: a Stripe price can't change currency, so
/// switching it means a fresh payment link (and a dead old QR). The screen
/// warns before doing that; a name/message-only edit is updated in place and
/// keeps the link.
///
/// The profile's one removal lives here too, at the bottom — Settings' profile
/// group collapsed to two rows (details, switch), and a destructive act
/// belongs inside the page that is ABOUT the thing it destroys, not flat on
/// the settings list beside the theme picker.
class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('settings.profile_details.title'),
        child: const _AccountDetailsPage(),
      );
}

class _AccountDetailsPage extends ConsumerStatefulWidget {
  const _AccountDetailsPage();

  @override
  ConsumerState<_AccountDetailsPage> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends ConsumerState<_AccountDetailsPage> {
  final _nameController = TextEditingController();
  final _thanksController = TextEditingController();
  late String _currency;
  String? _country;
  bool _busy = false;
  String? _error;
  bool _seededThanks = false;

  /// The band the fields were filled from. The page can outlive it: a band
  /// deleted on another device takes the next one to the front.
  late final String _bandId;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _bandId = app.accountId;
    _nameController.text = app.displayName;
    _currency = app.currency;
    _country = app.activeAccount?.country;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seededThanks) return;
    _seededThanks = true;
    final app = ref.read(appStateProvider);
    _thanksController.text =
        app.tipJar?.thankYouMessage ??
        app.relayJar?.message ??
        app.activeAccount?.thankYouMessage ??
        context.s.t('settings.account_details.default_thanks');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _thanksController.dispose();
    super.dispose();
  }

  /// What the dialogs call the account a cloud profile belongs to: the email
  /// if there is one (that is the thing an artist recognizes as "my account"),
  /// else its name, else the provider.
  String _accountLabel(AppAccount profile) =>
      profile.email ?? accountDisplayName(context, profile);

  /// DELETES the profile — from the ACCOUNT, on every device, for good. This
  /// is what the row labelled "Remove this profile from this device" used to
  /// run while promising the opposite (#27), so the dialog says the word
  /// delete, names the account it is deleting from, says "every other device",
  /// and — since a tap can't be taken back — makes the artist type the word.
  ///
  /// The ONLY removal a profile has (#37). A profile is in the account or it is
  /// not; there is no third state in which this device holds fewer of them than
  /// the artist's other phone. An artist walking away from a borrowed tablet
  /// signs the ACCOUNT out — which takes every profile off it, offline, and
  /// deletes nothing.
  Future<void> _confirmDeleteProfile() async {
    // On a venue device, destroying a profile is an account-level act — it
    // needs the same fresh phone approval as switching one.
    if (!await ensureVenueReapproval(context, ref)) return;
    if (!mounted) return;
    final s = context.s;
    final app = ref.read(appStateProvider);
    final notDeleted = ref.read(newFlowProvider)
        ? 'start.details.not_deleted'
        : 'settings.main.delete_offline_snack';
    // A refusal always names itself — and it asks the same guard switch/add/
    // sign-out ask, so a session that died with its tab can no longer wedge
    // this shut.
    if (!accountActionAllowed(context, ref,
        sessionKey: 'settings.main.stop_session_remove_profile')) {
      return;
    }
    final profile = ref.read(accountsDirectoryProvider).active;
    final cloud = !profile.isLocal;
    final hasOthers = app.accounts.length > 1;
    final name = app.displayName.isEmpty
        ? s.t('settings.main.this_profile_fallback')
        : app.displayName;
    // An account can have the profile already, while the phone still has it.
    final keeper = ref.read(profileSaveProvider.notifier);
    final (:copy, :account) = await keeper.copyInAccount(app.accountId);
    if (!mounted) return;
    if (copy == AccountCopy.unknown || copy == AccountCopy.signedOut) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(s.t(copy == AccountCopy.unknown
              ? notDeleted
              : 'start.save.delete_signed_out'))));
      return;
    }
    // Deleting takes the account's copy along only when "Save your profile" put
    // it there. One that an earlier move left behind stays in the account.
    final inAccount = cloud || copy == AccountCopy.there;
    final movedBefore = ref
        .read(localStoreProvider)
        .accountsWithCopy(app.accountId)
        .isNotEmpty;
    // A copy is promised only when our server has just confirmed it.
    final (copy: earlier, :unsure, :gone) = inAccount
        ? (copy: AccountCopy.none, unsure: false, gone: const <String>{})
        : await keeper.copyOfEarlierMove(app.accountId);
    if (!mounted) return;
    final accountKeeps = earlier == AccountCopy.there;
    // The artist has moved or saved it once and may count on that copy.
    final notConfirmed = !inAccount && !accountKeeps && movedBefore;
    // Gathered now: the key goes with the profile.
    final keys = ref.read(stripeKeyProvider.notifier);
    var cleanUp =
        await keys.cleanUpFor(app.accountId, unsure: unsure, gone: gone);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteProfileDialog(
        warning: deleteStripeWarning(context, [cleanUp]),
        title: s.t('settings.main.delete_title', {'name': name}),
        body: (inAccount
                ? s.t('settings.main.delete_body_cloud', {
                    'name': name,
                    'account': cloud ? _accountLabel(profile) : account,
                  })
                : accountKeeps
                    ? s.t('settings.main.delete_body_in_account',
                        {'name': name})
                    : earlier == AccountCopy.unknown
                        ? s.t('settings.main.delete_body_not_checked',
                            {'name': name})
                        : s.t(earlier == AccountCopy.part
                            ? 'settings.main.delete_body_part_in_account'
                            : 'settings.main.delete_body_local')) +
            (hasOthers ? s.t('settings.main.delete_body_others_suffix') : ''),
        // Type-to-confirm where the act reaches past this device and past
        // this artist's other devices, or where the artist may count on a copy
        // that nobody has confirmed. The delete of a profile that was never
        // anywhere else is just as permanent, but it destroys only what is in
        // front of you.
        typeToConfirm: inAccount || notConfirmed,
      ),
    );
    if (confirmed != true || !mounted) return;
    // Taken now: the removal closes this screen, and what is still to do must
    // not depend on it.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final notifier = ref.read(appStateProvider.notifier);
    final data = ref.read(accountDataRepositoryProvider);
    try {
      cleanUp = await keys.askForWebhook(cleanUp);
    } on Exception {
      // The server was not reached or refused, and nothing was removed.
      messenger.showSnackBar(
        SnackBar(content: Text(s.t(notDeleted))),
      );
      return;
    }
    // From here on the profile lets go.
    await keeper.forgetCopies(app.accountId, gone);
    final attempt = await leftovers.begin(StripeLeaving.profile, [cleanUp]);
    if (!cloud) {
      await keys.leavePage(data, app.accountId,
          gone: cleanUp.linkIds, deleted: true, using: cleanUp.requests);
    }
    final bool removed;
    if (copy == AccountCopy.there) {
      try {
        await keeper.deleteCopy(app.accountId);
      } catch (_) {
        await leftovers.refused(attempt);
        messenger.showSnackBar(
          SnackBar(content: Text(s.t(notDeleted))),
        );
        return;
      }
    }
    try {
      removed = await notifier.removeAccount(app.accountId);
    } catch (_) {
      await leftovers.unclear(attempt);
      rethrow;
    }
    if (!removed) {
      await leftovers.refused(attempt);
      // A cloud band's wipe refuses offline rather than half-deleting.
      // Nothing was removed — and a silent no-op would read as a dead
      // button. The snack points at the removal that DOES work offline.
      messenger.showSnackBar(
        SnackBar(content: Text(s.t(notDeleted))),
      );
      return;
    }
    await leftovers.confirm(attempt);
    if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
    await leftovers.cleanUp([cleanUp]);
  }

  Future<void> _chooseCountry() async {
    final picked = await pickCountry(context, selected: _country);
    if (picked == null || !mounted) return;
    setState(() {
      _country = picked;
      // Once there is a way to get tipped, the currency is a choice of its own.
      if (currencyFollowsCountry(ref.read(appStateProvider))) {
        _currency = currencyOfCountry(picked);
      }
      _error = null;
    });
  }

  Future<void> _save() async {
    final s = context.s;
    final app = ref.read(appStateProvider);
    final name = _nameController.text.trim();
    final currency = _currency;
    final country = _country;
    final thankYou = _thanksController.text.trim().isEmpty
        ? s.t('settings.account_details.default_thanks')
        : _thanksController.text.trim();

    if (name.isEmpty) {
      setState(
        () => _error = s.t('settings.account_details.error_name_required'),
      );
      return;
    }
    final tipJar = app.tipJar;
    final pageChanged = app.detailsAtStripeChange(name, currency, thankYou);
    final currencyChanged = pageChanged && tipJar!.currency != currency;
    final notSaved = s.t('settings.account_details.not_saved', {
      'name': app.displayName.isEmpty
          ? s.t('settings.main.your_profile_fallback')
          : app.displayName,
    });
    // Whether the page still shows the band of this save.
    bool here() =>
        mounted && ref.read(appStateProvider).accountId == _bandId;
    final data = ref.read(accountDataRepositoryProvider);
    final notifier = ref.read(appStateProvider.notifier);
    // Another band is open. Of a deleted one there is nothing to say.
    void lost() => notifier.hasBand(data, _bandId)
        ? setState(() => _error = notSaved)
        : Navigator.of(context).pop();
    if (!here()) return lost();

    // The links of the songs go off with the old currency.
    final songLinks = app.songCurrency != currency &&
        app.band.songRequests.stripeLinkTargets.isNotEmpty;
    if ((pageChanged || songLinks) && !await ensureStripeKey(context, ref)) {
      return;
    }
    if (!mounted) return;
    final songsGoOff = app.songsGoOff(currency);

    // A Stripe price can't switch currency — warn that the link is replaced.
    if (currencyChanged) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            context.s.t('settings.account_details.replace_link_title'),
          ),
          content: SingleChildScrollView(
            child: Text([
              context.s.t('settings.account_details.replace_link_body'),
              if (songsGoOff)
                songsGoOffText(context.s, app.knownSongCurrency),
            ].join('\n\n')),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.s.t('settings.account_details.cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                context.s.t('settings.account_details.replace_link_confirm'),
              ),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    } else if (songsGoOff) {
      final ok = await confirmSongsGoOff(context, app.knownSongCurrency);
      if (!ok || !mounted) return;
    }
    if (!here()) return lost();
    if (currencyChanged && ref.read(stripeRequestsProvider) == null) {
      // The key went away while the artist was asked.
      await showStripeKeySheet(context, ref);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    // Taken now: the save goes on when the artist leaves the page, and has to
    // say it when it fails then.
    final messenger = ScaffoldMessenger.of(context);
    final route = ModalRoute.of(context);
    bool there() => here() && (route?.isActive ?? true);
    void failed(String message) => mounted && (route?.isActive ?? true)
        ? setState(() => _error = message)
        : messenger.showSnackBar(SnackBar(content: Text(notSaved)));
    // The save may find another key by its turn.
    var key = ref.read(appStateProvider).keyInUse;
    try {
      final save = await ref.read(stripeKeyProvider.notifier).saveDetails(
            name: name,
            currency: currency,
            thankYouMessage: thankYou,
            country: country,
            using: (now) => key = now,
          );
      // Said whenever it comes. Without a network there is no answer yet.
      unawaited(save.confirmed.then((_) {}, onError: (Object _) {
        if (messenger.mounted && notifier.hasBand(data, _bandId)) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(notSaved)));
        }
      }));
      if (mounted && (route?.isCurrent ?? true)) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.t('settings.profile_details.saved_snack'))),
        );
        Navigator.of(context).pop();
      }
    } on BandGone {
      if (mounted && (route?.isCurrent ?? true)) Navigator.of(context).pop();
    } on DetailsNotSaved {
      if (mounted && there() && !ref.read(appStateProvider).canChangeStripe) {
        await tellStripeKeyIsNoUse(context, ref);
      } else {
        failed(notSaved);
      }
    } on RelayApiException {
      failed(s.t('settings.error_server'));
    } catch (e) {
      if (!mounted || !there()) return failed(notSaved);
      final text = await tellStripeError(context, ref, key, e);
      if (text != null) failed(text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final app = ref.watch(appStateProvider);
    final newFlow = ref.watch(newFlowProvider);
    final currencyFollows =
        newFlow && _country != null && currencyFollowsCountry(app);
    // Whose profile this is — the delete row's subtitle says whether the act
    // stops at this device (local) or reaches the whole account (cloud).
    final activeProfile = ref.watch(accountsDirectoryProvider).active;
    final local = ref.read(localStoreProvider);
    // When an account may have a copy, only the dialog says so: it asks.
    final deleteSubtitle = !activeProfile.isLocal ||
            local.readSentProfile(_bandId) != null
        ? 'settings.main.delete_profile_subtitle_cloud'
        : local.accountsWithCopy(_bandId).isEmpty
            ? 'settings.main.delete_profile_subtitle_local'
            : null;
    final currencyReplacesLink =
        app.tipJar != null &&
        !(app.tipJar!.isDemo) &&
        app.tipJar!.currency != _currency;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.s.t('settings.profile_details.title')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                context.s.t(newFlow
                    ? 'start.details.intro'
                    : 'settings.account_details.intro'),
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
                    _FieldLabel(
                      context.s.t('settings.account_details.name_label'),
                    ),
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: context.s.t(
                          'settings.account_details.name_hint',
                        ),
                      ),
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                    ),
                    const SizedBox(height: 5),
                    Text(
                      context.s.t('settings.account_details.name_help'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        color: c.textMuted,
                      ),
                    ),
                    if (!currencyFollows) ...[
                      const SizedBox(height: 16),
                      _FieldLabel(
                        context.s.t('settings.account_details.currency_label'),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final picked = await showLtPicker<String>(
                            context: context,
                            title: context.s.t(
                              'settings.account_details.currency_picker_title',
                            ),
                            values: newFlow
                                ? kNewFlowCurrencies
                                : kSupportedCurrencies,
                            selected: _currency,
                            labelOf: currencyLabel,
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              _currency = picked;
                              _error = null;
                            });
                          }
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
                    ],
                    const SizedBox(height: 16),
                    _FieldLabel(
                      context.s.t('settings.account_details.thanks_label'),
                    ),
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
                      context.s.t('settings.account_details.thanks_help'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (newFlow) ...[
                const SizedBox(height: 14),
                CountryRow(
                  country: _country,
                  withCurrency: currencyFollows,
                  onTap: () => unawaited(_chooseCountry()),
                ),
              ],
              if (currencyReplacesLink) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.danger.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.danger.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 20,
                        color: c.danger,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.s.t(
                            'settings.account_details.currency_warning',
                          ),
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
              ],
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
                label: context.s.t('settings.account_details.save_button'),
                busy: _busy,
                onPressed: _save,
              ),
              const SizedBox(height: 24),
              // ONE removal, and it is account-wide (#37). "Remove from this
              // device" existed for a few hours and had to go with the model
              // it came from: a profile is in the account or it is not, and it
              // is on every device either way. The artist ending a gig on a
              // borrowed tablet signs the account OUT — offline-safe, and it
              // takes the whole account with it instead of one profile.
              LtRowGroup(
                children: [
                  LtRow(
                    icon: Icons.delete_forever_rounded,
                    iconColor: c.danger,
                    title: context.s.t('settings.main.delete_profile_row'),
                    titleColor: c.danger,
                    subtitle: deleteSubtitle == null
                        ? null
                        : context.s.t(deleteSubtitle),
                    chevron: true,
                    onTap: _confirmDeleteProfile,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The delete confirmation. With [typeToConfirm] the artist has to type the
/// word before the button lights up — the ceremony a cloud profile's delete
/// deserves, because it reaches every device they own and there is nothing
/// anywhere to restore it from. Without it (the local profile) the red button
/// stands alone, as it always has.
class _DeleteProfileDialog extends StatefulWidget {
  const _DeleteProfileDialog({
    required this.title,
    required this.body,
    required this.typeToConfirm,
    this.warning,
  });

  final String title;
  final String body;
  final bool typeToConfirm;

  /// What stays in the artist's Stripe account.
  final Widget? warning;

  @override
  State<_DeleteProfileDialog> createState() => _DeleteProfileDialogState();
}

class _DeleteProfileDialogState extends State<_DeleteProfileDialog> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final word = s.t('settings.main.delete_confirm_word');
    final armed = !widget.typeToConfirm ||
        _typed.text.trim().toUpperCase() == word.toUpperCase();
    return AlertDialog(
      constraints: const BoxConstraints(maxWidth: 440),
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.body),
          if (widget.warning != null) ...[
            const SizedBox(height: 16),
            widget.warning!,
          ],
          if (widget.typeToConfirm) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _typed,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText:
                    s.t('settings.main.delete_confirm_hint', {'word': word}),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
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
          onPressed: armed ? () => Navigator.of(context).pop(true) : null,
          child: Text(s.t('common.delete')),
        ),
      ],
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
