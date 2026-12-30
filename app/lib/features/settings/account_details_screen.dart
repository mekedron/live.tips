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
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../first_start/country_picker.dart';
import '../first_start/start_flow.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_leaving.dart';
import '../stripe/stripe_widgets.dart';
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
class AccountDetailsScreen extends ConsumerStatefulWidget {
  const AccountDetailsScreen({super.key});

  @override
  ConsumerState<AccountDetailsScreen> createState() =>
      _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends ConsumerState<AccountDetailsScreen> {
  final _nameController = TextEditingController();
  final _thanksController = TextEditingController();
  late String _currency;
  String? _country;
  bool _busy = false;
  String? _error;
  bool _seededThanks = false;

  /// What the fields showed at first. Only what differs from it is saved: another
  /// device can have changed the rest. Null for one the artist has changed once
  /// a save began. The band may have that by now, and then the first value is a
  /// change, too.
  String? _firstName, _firstCurrency, _firstThanks, _firstCountry;

  /// The band the fields were filled from. The page can outlive it: a band
  /// deleted on another device takes the next one to the front.
  late final String _bandId;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _bandId = app.accountId;
    _nameController.text = _firstName = app.displayName;
    _firstCurrency = _currency = app.currency;
    _firstCountry = _country = app.activeAccount?.country;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seededThanks) return;
    _seededThanks = true;
    _thanksController.text = _firstThanks =
        ref.read(appStateProvider).thankYouMessage ??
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
    // A refusal always names itself — and it asks the same guard switch/add/
    // sign-out ask, so a session that died with its tab can no longer wedge
    // this shut.
    if (!accountActionAllowed(context, ref,
        sessionKey: 'settings.main.stop_session_remove_profile')) {
      return;
    }
    final profile = ref.read(accountsDirectoryProvider).active;
    final cloud = !profile.isLocal;
    final inAccount = !cloud &&
        ref.read(localStoreProvider).accountKeeps(app.accountId);
    // The account may have a part of it, and that stays.
    final partInAccount = !cloud &&
        ref.read(localStoreProvider).accountCopy(app.accountId).exists;
    final hasOthers = app.accounts.length > 1;
    final name = app.displayName.isEmpty
        ? s.t('settings.main.this_profile_fallback')
        : app.displayName;
    // Gathered now: the key goes with the profile.
    final cleanUp = await ref
        .read(stripeKeyProvider.notifier)
        .cleanUpFor(app.accountId);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteProfileDialog(
        warning: deleteStripeWarning(context, [cleanUp]),
        title: s.t('settings.main.delete_title', {'name': name}),
        body: (cloud
                ? s.t('settings.main.delete_body_cloud',
                    {'name': name, 'account': _accountLabel(profile)})
                : inAccount
                    ? s.t('settings.main.delete_body_in_account',
                        {'name': name})
                    : s.t(partInAccount
                        ? 'settings.main.delete_body_part_in_account'
                        : 'settings.main.delete_body_local')) +
            (hasOthers ? s.t('settings.main.delete_body_others_suffix') : ''),
        // Type-to-confirm exactly where the act reaches past this device and
        // past this artist's other devices. The local profile's delete is
        // just as permanent, but it destroys only what is in front of you.
        typeToConfirm: cloud,
      ),
    );
    if (confirmed != true || !mounted) return;
    // Taken now: the removal closes this screen, and what is still to do must
    // not depend on it.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final notifier = ref.read(appStateProvider.notifier);
    final keys = ref.read(stripeKeyProvider.notifier);
    final data = ref.read(accountDataRepositoryProvider);
    if (cloud) {
      // This device may not have heard of a set that shows the tip page.
      String? refusal;
      try {
        final set = await ref.read(setOnServerProvider)(profile.id);
        if (liveBandId(set) != null) {
          refusal = 'settings.main.stop_session_remove_profile';
        }
      } catch (e) {
        debugPrint('running set not read: ${e.runtimeType}');
        refusal = 'settings.main.delete_offline_snack';
      }
      if (refusal != null) {
        messenger.showSnackBar(SnackBar(content: Text(s.t(refusal))));
        return;
      }
    }
    final attempt = await leftovers.begin(StripeLeaving.profile, [cleanUp]);
    if (!cloud) {
      await keys.leavePage(data, app.accountId, gone: cleanUp.linkIds, using: cleanUp.requests);
    }
    final bool removed;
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
        SnackBar(content: Text(s.t('settings.main.delete_offline_snack'))),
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
    final data = ref.read(accountDataRepositoryProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final usualThanks = s.t('settings.account_details.default_thanks');
    final typedName = _nameController.text.trim();
    final typedThanks = _thanksController.text.trim();
    String? changed(String? now, String? first) => now == first ? null : now;
    final newName = changed(typedName, _firstName?.trim());
    final newCurrency = changed(_currency, _firstCurrency);
    final newThanks = changed(
        typedThanks.isEmpty ? usualThanks : typedThanks, _firstThanks?.trim());
    final newCountry = changed(_country, _firstCountry);
    // The band as the save will find it.
    final app = notifier.asStored(data, _bandId);
    final name = newName ?? app.displayName;
    final currency = newCurrency ?? app.currency;
    final thankYou = newThanks ?? app.thankYouMessage ?? usualThanks;

    if (typedName.isEmpty) {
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
    // Another band is open. Of a deleted one there is nothing to say.
    void lost() => notifier.hasBand(data, _bandId)
        ? setState(() => _error = notSaved)
        : Navigator.of(context).pop();
    if (!here()) return lost();

    // Nobody is asked to replace a link that has to stay for a set. The save
    // looks again: a set can start while the artist reads the question.
    if (currencyChanged) {
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        await ref
            .read(stripeKeyProvider.notifier)
            .keepTipLink(data, _bandId);
      } catch (e) {
        if (mounted) setState(() => _error = stripeErrorText(context.s, e));
        return;
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      if (!mounted) return;
      if (!here()) return lost();
    }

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
      if (newName != null) _firstName = null;
      if (newCurrency != null) _firstCurrency = null;
      if (newThanks != null) _firstThanks = null;
      if (newCountry != null) _firstCountry = null;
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
            name: newName,
            currency: newCurrency,
            thankYouMessage: newThanks,
            country: newCountry,
            usualThanks: usualThanks,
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
    final currencyReplacesLink =
        app.tipJar != null &&
        !(app.tipJar!.isDemo) &&
        _currency != _firstCurrency &&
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
                          if (picked != null) {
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
                    subtitle: activeProfile.isLocal
                        ? context.s.t(ref
                                .read(localStoreProvider)
                                .accountKeeps(app.accountId)
                            ? 'settings.main.delete_profile_subtitle_in_account'
                            : ref
                                    .read(localStoreProvider)
                                    .accountCopy(app.accountId)
                                    .exists
                                ? 'settings.main.delete_profile_subtitle_part_in_account'
                                : 'settings.main.delete_profile_subtitle_local')
                        : context.s
                            .t('settings.main.delete_profile_subtitle_cloud'),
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
