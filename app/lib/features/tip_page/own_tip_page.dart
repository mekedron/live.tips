import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase/transact.dart' show isConnectionTrouble;
import '../../data/relay/relay_client.dart';
import '../../data/repository/account_data_repository.dart' show answeredSoon;
import '../../domain/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/new_flow.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../account/signed_out_dialog.dart';
import '../save/save_cards.dart';
import '../save/save_profile.dart';
import '../settings/relay_method_screen.dart';
import 'tip_page_widgets.dart';

/// Whether a saving of the open profile was begun and waits to go on.
bool _saving(WidgetRef ref) =>
    ref.watch(newFlowProvider) &&
    ((ref.watch(profileSaveProvider)?.underWay ?? false) ||
        ref.read(localStoreProvider).readProfileSave() != null);

/// Whether [OwnTipPageRow] has something to offer. A profile without an account
/// has to be saved first, and not every device can do that.
bool showsOwnTipPage(WidgetRef ref) =>
    ref.watch(artistKindProvider) != ArtistKind.noAccount ||
    canSaveProfile(ref) ||
    _saving(ref);

/// "My own tip page", for an artist who takes only cards: whether the QR code
/// opens it or Stripe's own page. Switched off it stays, because printed codes
/// may open it.
class OwnTipPageRow extends ConsumerStatefulWidget {
  const OwnTipPageRow({super.key});

  @override
  ConsumerState<OwnTipPageRow> createState() => _OwnTipPageRowState();
}

class _OwnTipPageRowState extends ConsumerState<OwnTipPageRow> {
  final _task = PageTask();
  bool _busy = false;
  String? _error;

  Future<void> _switch(bool on) async {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    // Taken now: another band can be open when the server has answered.
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // The account could not keep the change.
      if (!await ensureSignedIn(context, ref, asks: true) || !mounted) return;
      if (!on) {
        await answeredSoon(
          ref
              .read(appStateProvider.notifier)
              .saveQrMode(repo, app.accountId, QrMode.stripe),
        );
      } else if (await switchOnTipPage(ref, app, repo) && mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.t('start.cards.done_new_code'))),
        );
      }
    } on BandGone {
      // Deleted meanwhile, and its page with it. Or the sign-in has ended.
      if (mounted) await ensureSignedIn(context, ref);
    } on ProfileWithoutName {
      _fail(s.t('settings.account_details.error_name_required'));
    } catch (e) {
      // What the server says is for the log.
      debugPrint('tip page not switched: $e');
      if (!mounted || !await ensureSignedIn(context, ref)) return;
      _fail(
        s.t(
          e is RelayNetworkException
              ? 'stripe.error.no_connection'
              : 'settings.error_server',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _fail(String error) {
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final title = s.t('tip_page.own');
    final subtitle = s.t('tip_page.own_body');
    if (ref.watch(artistKindProvider) == ArtistKind.noAccount) {
      final saves = canSaveProfile(ref);
      return LtRow(
        icon: Icons.web_rounded,
        title: title,
        subtitle: subtitle,
        chevron: true,
        // One that is under way is tried again at once.
        onTap: () => unawaited(
          saves
              ? saveProfile(context, ref)
              : ref.read(profileSaveProvider.notifier).goOn(),
        ),
      );
    }
    final on = ref.watch(
      appStateProvider.select((app) => app.effectiveQrMode == QrMode.connected),
    );
    void change(bool on) => unawaited(_task.run(context, () => _switch(on)));
    return MergeSemantics(
      child: LtRow(
        icon: Icons.web_rounded,
        title: title,
        subtitle: subtitle,
        error: _error,
        onTap: _busy ? null : () => change(!on),
        // As wide as the switch, so that the text does not move.
        trailing: _busy
            ? const SizedBox(
                width: 60,
                height: 48,
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              )
            : Switch(value: on, onChanged: change),
      ),
    );
  }
}

/// "Delete tip page", for a page that is there for cards alone while the QR code
/// does not open it.
class DeleteTipPageButton extends ConsumerStatefulWidget {
  const DeleteTipPageButton({super.key});

  @override
  ConsumerState<DeleteTipPageButton> createState() =>
      _DeleteTipPageButtonState();
}

class _DeleteTipPageButtonState extends ConsumerState<DeleteTipPageButton> {
  final _task = PageTask();
  bool _busy = false;

  Future<bool> _confirmed(AppState app) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) {
          final s = context.s;
          return AlertDialog(
            title: Text(s.t('tip_page.delete_title')),
            content: Text(
              [
                s.t('tip_page.delete_body'),
                if (app.takesCards) s.t('tip_page.delete_stripe_stays'),
              ].join(' '),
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
                child: Text(s.t('common.delete')),
              ),
            ],
          );
        },
      ) ??
      false;

  Future<void> _delete() async {
    // Taken now: another band can be open when the server has answered.
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    if (!await ensureSignedIn(context, ref) || !mounted) return;
    if (!await _confirmed(app) || !mounted) return;
    setState(() => _busy = true);
    try {
      // The account could not note that the page is gone.
      if (!await ensureSignedIn(context, ref, asks: true) || !mounted) return;
      final s = context.s;
      final messenger = ScaffoldMessenger.of(context);
      void say(String key) =>
          messenger.showSnackBar(SnackBar(content: Text(s.t(key))));
      try {
        // The button is gone with the page, and the message comes all the same.
        if (await deleteTipPage(ref, app, repo) && messenger.mounted) {
          say('tip_page.deleted');
        }
      } on BandGone {
        // Deleted meanwhile, and its page with it. Or the sign-in has ended.
        if (mounted) await ensureSignedIn(context, ref);
      } on SetRuns {
        say('tip_page.delete_set_runs');
      } catch (e) {
        // What the server says is for the log.
        debugPrint('tip page not deleted: $e');
        if (!mounted || !await ensureSignedIn(context, ref)) return;
        say(
          e is RelayNetworkException || isConnectionTrouble(e)
              ? 'stripe.error.no_connection'
              : 'settings.error_server',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => QuietButton(
    icon: Icons.delete_outline_rounded,
    label: context.s.t('tip_page.delete'),
    busy: _busy,
    onPressed: () => unawaited(_task.run(context, _delete)),
  );
}
