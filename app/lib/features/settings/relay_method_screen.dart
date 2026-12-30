import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/transact.dart'
    show isConnectionTrouble, kTransactionPatience;
import '../../data/relay/relay_client.dart';
import '../../data/repository/account_data_repository.dart'
    show AccountDataRepository, LocalStoreRepository, answeredSoon;
import '../../data/repository/firestore_repository.dart';
import '../../domain/relay_jar.dart';
import '../../domain/tip_jar.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../../widgets/provider_terms_warning.dart';
import '../account/signed_out_dialog.dart';
import '../onboarding/relay_setup_screen.dart'
    show parseRelayMethodValue, relayMethodHint;

/// Edits a single connected-mode payment method — Revolut, MobilePay or Monzo
/// — on its own full-page screen (back arrow), mirroring the Stripe key editor.
/// The band's name and currency are set in Account Details, so they don't
/// appear here. The red trash button clears the field and saves, which is how
/// an artist removes a method; clearing the last one disconnects the tip page.
class RelayMethodScreen extends ConsumerStatefulWidget {
  const RelayMethodScreen({super.key, required this.method})
    : assert(method != TipMethod.stripe);

  final TipMethod method;

  @override
  ConsumerState<RelayMethodScreen> createState() => _RelayMethodScreenState();
}

/// The atom this method currently holds on [jar], or null when it's unset.
String? _jarValue(RelayJar? jar, TipMethod method) => switch (method) {
  TipMethod.revolut => (jar?.hasRevolut ?? false) ? jar!.revolutUsername : null,
  TipMethod.mobilepay =>
    (jar?.hasMobilePay ?? false) ? jar!.mobilepayBoxId : null,
  TipMethod.monzo => (jar?.hasMonzo ?? false) ? jar!.monzoUsername : null,
  TipMethod.stripe => null,
};

/// The methods of [page] once [method] has [value]: the others are untouched.
Map<TipMethod, String?> _valuesAfter(
  RelayJar? page,
  TipMethod method,
  String? value,
) => {
  for (final m in TipMethod.relayMethods)
    m: m == method ? value : _jarValue(page, m),
};

bool _noneSet(Map<TipMethod, String?> values) =>
    values.values.every((v) => v == null || v.isEmpty);

/// The server does not let this app change the tip page, now or later.
class TipPageOutOfReach implements Exception {
  const TipPageOutOfReach();
}

/// Puts [value] on a band's tip page as [method], or takes the method off when
/// it is null. A band without a tip page gets one with the first method, and
/// with [retires] loses it with the last. Returns the text that says what
/// happened, `settings.relay_method.*`.
///
/// A method goes only when the server took it off the page: on every error the
/// band keeps it, because fans can still see it. Throws [TipPageOutOfReach]
/// when the server refuses that for good; with [leavesPage] the method then
/// goes from the app alone. Throws [SetRuns] when the page would go while a set of
/// the band runs on any device: the QR code on its stage opens it.
///
/// [app] and [repo] are the ones the artist was looking at: another band can be
/// open when the artist or the server has answered.
Future<String> changeRelayMethod(
  WidgetRef ref,
  AppState app,
  AccountDataRepository repo, {
  required TipMethod method,
  required String? value,
  required String language,
  bool retires = false,
  bool leavesPage = false,
}) async {
  final notifier = ref.read(appStateProvider.notifier);
  final jar = app.relayJar;
  final client = ref.read(relayClientProvider);
  final keys = ref.read(stripeKeyProvider.notifier);
  final secure = ref.read(secureStoreProvider);
  final local = ref.read(localStoreProvider);
  // The artist can leave the page meanwhile, and [ref] goes with it.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final message = app.activeAccount?.thankYouMessage ??
      ref.context.s.t('settings.account_details.default_thanks');
  if (jar == null && ref.read(accountsDirectoryProvider).active.isLocal) {
    unawaited(ref.read(recordLocalTermsAcceptanceProvider)(language));
  }

  /// The page that goes, once the band has [page]. Another method can have come
  /// since the artist was asked.
  RelayJar? leaving(RelayJar? page) => page == null
      ? (value == null ? jar : null)
      : retires && _noneSet(_valuesAfter(page, method, value))
          ? page
          : null;

  return keys.changeTipPage(repo, app.accountId, (page, secret, link) async {
    final values = _valuesAfter(page, method, value);

    /// Storage that could not be read may give the secret the next time. It
    /// throws here, or it can be read again by now.
    Future<bool> secretMayCome(String? secret) async =>
        secret == null &&
        await secure.readRelaySecret(app.accountId) != null;

    /// Whether fans no longer see the method, now that the server got [send].
    Future<bool> takenOff(String? secret, Future<void> Function() send) async {
      try {
        await send();
        return true;
      } on RelayApiException catch (e) {
        if (e.isNotFound) return true;
        if (e.code != 'permission-denied') rethrow;
        if (await secretMayCome(secret)) rethrow;
        if (!leavesPage) throw const TipPageOutOfReach();
        return false;
      }
    }

    /// The page goes, and what is returned says what became of it.
    Future<String> retired(RelayJar page, String? secret) async {
      // The account's copy goes on with a page it uses, or may use, and so do
      // its QR codes.
      if (repo is LocalStoreRepository &&
          local.accountCopy(app.accountId).spares(page.jarId)) {
        return 'method_removed_snack';
      }
      return await takenOff(secret,
              () => client.deleteJar(jarId: page.jarId, secret: secret))
          ? 'disconnected_snack'
          : 'left_online_snack';
    }

    if (page == null) {
      if (value == null) {
        // The band lost its page on another device, which can have left it
        // online.
        return jar == null
            ? 'disconnected_snack'
            : retired(jar, secret ?? app.relaySecret);
      }
      // First tip-page method for this band: register a fresh jar. Name,
      // currency and message ride along from what's already configured.
      final result = await client.createJar(
        artistName: StripeKeyController.nameOf(repo, app.accountId),
        currency: link?.currency ?? app.currency,
        message: link?.thankYouMessage ?? message,
        stripeLink: link,
        revolutUsername: values[TipMethod.revolut],
        mobilepayBoxId: values[TipMethod.mobilepay],
        monzoUsername: values[TipMethod.monzo],
        suggestedAmounts:
            repo.readBandSettings(app.accountId).suggestedAmounts,
      );
      if (!await notifier.setRelayJar(
          repo, app.accountId, result.jar, result.secret)) {
        // A page without a band.
        await client.deleteJar(
            jarId: result.jar.jarId, secret: result.secret);
        throw const BandGone();
      }
      return 'created_snack';
    }
    if (leaving(page) != null) {
      final done = await retired(page, secret);
      await notifier.clearRelayJar(repo, app.accountId);
      return done;
    }
    // Build the jar explicitly so a cleared method becomes null (copyWith
    // can't null a field), then push the full profile to the relay.
    final updated = RelayJar(
      jarId: page.jarId,
      tipUrl: page.tipUrl,
      artistName: page.artistName,
      currency: page.currency,
      message: page.message,
      revolutUsername: values[TipMethod.revolut],
      mobilepayBoxId: values[TipMethod.mobilepay],
      monzoUsername: values[TipMethod.monzo],
      createdAtMs: page.createdAtMs,
    );
    Future<void> update() => keys
        .pageClient(repo, app.accountId)
        .updateJar(
          jar: updated,
          secret: secret,
          artistName: page.artistName,
          message: page.message,
          stripeLink: link,
        );
    var changed = true;
    if (value == null) {
      changed = await takenOff(secret, update);
    } else {
      try {
        await update();
      } on RelayApiException catch (e) {
        // A page of an account that refuses this device is still there, and the
        // account's other devices can change it.
        final lost = e.isNotFound ||
            repo is LocalStoreRepository &&
                StripeKeyController.pageIsLost(e);
        if (!lost || await secretMayCome(secret)) rethrow;
        await _giveNewPage(notifier, client, repo, app.accountId,
            lost: updated, link: link);
        return 'method_saved_snack';
      }
    }
    await answeredSoon(
        notifier.updateRelayJarLocal(repo, app.accountId, updated));
    if (!changed) return 'left_online_snack';
    return value == null ? 'method_removed_snack' : 'method_saved_snack';
  }, followsLink: true, before: (page) async {
    if (leaving(page) != null &&
        await _setRuns(container, repo, app.accountId)) {
      throw const SetRuns();
    }
  });
}

/// What the QR code of a set opens cannot go while the set runs.
class SetRuns implements Exception {
  const SetRuns();
}

/// Whether a set of band [bandId] of [repo] runs on any device, by the server's
/// word: this device may not have heard of it. Throws without an answer.
Future<bool> _setRuns(ProviderContainer container, AccountDataRepository repo,
    String bandId) async {
  // No other band can be open while a set runs here.
  if (container.read(liveSessionProvider) != null) return true;
  if (repo is! FirestoreRepository) return false;
  final set = await container
      .read(setOnServerProvider)(repo.uid)
      .timeout(kTransactionPatience);
  return liveBandId(set) == bandId;
}

/// Stripe is about to be disconnected from the band of [app] in [repo], and its
/// tip link goes off. Throws [SetRuns] when a set of the band runs on any device:
/// its stage can show that link, whatever the QR code of this device opens.
/// Throws, too, when nobody can say.
Future<void> keepTipLinkOfSet(ProviderContainer container,
    AccountDataRepository repo, AppState app) async {
  if (app.tipJar == null || app.tipLinkOff) return;
  if (await _setRuns(container, repo, app.accountId)) throw const SetRuns();
}

/// Band [bandId] of [repo] gets a new page in place of [lost], which takes no
/// more changes. It shows what [lost] should show by now. The app does the same by itself once a day
/// (`seen_ping.dart`), and Home then asks the artist to print the QR code again.
Future<void> _giveNewPage(
  AppStateNotifier notifier,
  RelayClient client,
  AccountDataRepository repo,
  String bandId, {
  required RelayJar lost,
  required TipJar? link,
}) async {
  final made = await client.createJar(
    artistName: lost.artistName,
    message: lost.message,
    currency: lost.currency,
    stripeLink: link,
    revolutUsername: lost.hasRevolut ? lost.revolutUsername : null,
    mobilepayBoxId: lost.hasMobilePay ? lost.mobilepayBoxId : null,
    monzoUsername: lost.hasMonzo ? lost.monzoUsername : null,
    suggestedAmounts: repo.readBandSettings(bandId).suggestedAmounts,
  );
  Future<void> delete() =>
      client.deleteJar(jarId: made.jar.jarId, secret: made.secret);
  final bool taken;
  try {
    taken = await notifier.adoptRelinkedJar(
        repo, bandId, made.jar, made.secret, gone: lost);
  } catch (_) {
    // An account may have it all the same, and only its answer was lost.
    if (repo is LocalStoreRepository) unawaited(delete().catchError((_) {}));
    rethrow;
  }
  if (taken) return;
  await delete();
  if (!notifier.hasBand(repo, bandId)) throw const BandGone();
  // Another device was faster. The next try changes its page.
  throw const DetailsNotSaved();
}

class _RelayMethodScreenState extends ConsumerState<RelayMethodScreen> {
  final _controller = TextEditingController();
  final _task = PageTask();
  bool _busy = false;
  bool _removing = false;
  String? _error;

  /// The app as it was before a removal that did not happen. When the band has
  /// lost its page since, on another device, the next try is about this one.
  AppState? _unfinished;

  /// The band the field was filled from.
  late final String _bandId;

  /// i18n keys are suffixed with the method's wire name, so one lookup serves
  /// every method — adding one means adding strings, not another branch.
  String get _wire => widget.method.wire;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _bandId = app.accountId;
    _controller.text = _jarValue(app.relayJar, widget.method) ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      setState(() {
        _controller.text = text;
        _error = null;
      });
    }
  }

  /// [now], or [_unfinished] when there is something left to remove from it.
  AppState _appToChange(AppState now) =>
      now.accountId == _bandId && now.relayJar == null
          ? _unfinished ?? now
          : now;

  /// The field shows what the band has, after a removal that did not happen.
  void _showStored() {
    final app = _appToChange(ref.read(appStateProvider));
    if (app.accountId != _bandId) return;
    _controller.text = _jarValue(app.relayJar, widget.method) ?? '';
  }

  Future<bool> _confirmed({
    required String title,
    required String body,
    required String confirm,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.s.t('settings.relay_method.cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirm, textAlign: TextAlign.center),
            ),
          ],
        ),
      ) ??
      false;

  /// Saves the field. An empty one takes the method off, and so does
  /// [removing], whatever the field says.
  Future<void> _save({bool removing = false}) async {
    final s = context.s;
    final named = {'method': widget.method.l10nLabel(context)};
    // Taken now: another band can be open when the server has answered.
    final app = _appToChange(ref.read(appStateProvider));
    final repo = ref.read(accountDataRepositoryProvider);
    final jar = app.relayJar;
    if (app.accountId != _bandId) {
      // Deleted on another device while the page was open: what is in the field
      // is not the next band's.
      Navigator.of(context).pop();
      return;
    }

    String? value;
    final raw = removing ? '' : _controller.text.trim();
    if (raw.isNotEmpty) {
      value = parseRelayMethodValue(widget.method, raw);
      if (value == null) {
        setState(
          () => _error = context.s.t(
            'settings.relay_method.error_${_wire}_invalid',
          ),
        );
        return;
      }
    }

    final retires =
        jar != null && _noneSet(_valuesAfter(jar, widget.method, value));

    // Nothing to add for a band with no tip page and an empty field.
    if (jar == null && value == null) {
      Navigator.of(context).pop();
      return;
    }

    // The account could not keep the change.
    if (!await ensureSignedIn(context, ref) || !mounted) return;

    // Clearing the last method retires the whole tip page — confirm first.
    if (retires) {
      final ok = await _confirmed(
        title: s.t('settings.relay_method.disconnect_title', named),
        body: s.t('settings.relay_method.disconnect_body', named),
        confirm: s.t('settings.relay_method.remove_button', named),
      );
      if (!mounted) return;
      if (!ok) {
        _showStored();
        return;
      }
    }

    setState(() {
      _busy = true;
      _removing = removing;
      _error = null;
    });
    try {
      Future<String> change({bool leavesPage = false}) => changeRelayMethod(
        ref,
        app,
        repo,
        method: widget.method,
        value: value,
        language: s.locale.languageCode,
        retires: retires,
        leavesPage: leavesPage,
      );
      String done;
      try {
        done = await change();
      } on TipPageOutOfReach {
        if (!mounted) return;
        final leave = await _confirmed(
          title: s.t('settings.relay_method.left_online_title'),
          body: s.t('settings.relay_method.left_online_body', named),
          confirm: s.t('settings.relay_method.left_online_confirm'),
        );
        if (!mounted) return;
        if (!leave) {
          _unfinished = app;
          _showStored();
          return;
        }
        done = await change(leavesPage: true);
      }
      _finish(s.t('settings.relay_method.$done', named));
    } on BandGone {
      // Deleted meanwhile, and its page with it. Or the sign-in has ended.
      if (mounted) await ensureSignedIn(context, ref);
    } catch (e) {
      // What the server says is for the log.
      debugPrint('tip page not changed: $e');
      if (!mounted) return;
      final signedIn = await ensureSignedIn(context, ref);
      if (!mounted) return;
      if (signedIn) {
        setState(() => _error = switch (e) {
              SetRuns() => s.t('settings.relay_method.set_runs', named),
              _ when e is RelayNetworkException || isConnectionTrouble(e) =>
                s.t('stripe.error.no_connection'),
              _ => s.t('settings.error_server'),
            });
      }
      if (value == null) {
        _unfinished = app;
        _showStored();
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _removing = false;
        });
      }
    }
  }

  void _finish(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop();
  }

  Widget _pasteButton(LtColors c) => IconButton(
    tooltip: context.s.t('settings.relay_method.paste_tooltip'),
    icon: Icon(Icons.content_paste_rounded, size: 20, color: c.accent),
    onPressed: _pasteFromClipboard,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final jar = _appToChange(ref.watch(appStateProvider)).relayJar;
    final currentlySet = _jarValue(jar, widget.method) != null;
    // A pasted share link is shown monospace so a long URL stays readable;
    // Revolut takes a bare handle behind an `@` instead.
    final linkHint = relayMethodHint(widget.method);
    return Scaffold(
      appBar: AppBar(title: Text(widget.method.l10nLabel(context))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                context.s.t('settings.relay_method.intro_$_wire'),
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
                      context.s.t('settings.relay_method.label_$_wire'),
                    ),
                    TextField(
                      controller: _controller,
                      autocorrect: false,
                      enableSuggestions: false,
                      style: linkHint == null
                          ? null
                          : const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13.5,
                            ),
                      decoration: InputDecoration(
                        prefixText: linkHint == null ? '@' : null,
                        hintText:
                            linkHint ??
                            context.s.t('settings.relay_method.hint_revolut'),
                        errorText: _error,
                        errorMaxLines: 3,
                        suffixIcon: _pasteButton(c),
                      ),
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _task.run(context, _save),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.s.t('settings.relay_method.help_$_wire'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        height: 1.4,
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ProviderTermsWarning(method: widget.method),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // With no account, the first method creates the tip page and so
              // accepts the terms. A signed-in artist accepted them at sign-in.
              if (jar == null &&
                  ref.watch(accountsDirectoryProvider).active.isLocal) ...[
                const LegalNotice(),
                const SizedBox(height: 14),
              ],
              LtPrimaryButton(
                label: context.s.t('settings.relay_method.save_button'),
                busy: _busy && !_removing,
                onPressed: _busy ? null : () => _task.run(context, _save),
              ),
              if (currentlySet) ...[
                const SizedBox(height: 12),
                LtDangerButton(
                  label: context.s.t('settings.relay_method.remove_button', {
                    'method': widget.method.l10nLabel(context),
                  }),
                  onPressed: _busy
                      ? null
                      : () =>
                            _task.run(context, () => _save(removing: true)),
                  busy: _removing,
                ),
              ],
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
