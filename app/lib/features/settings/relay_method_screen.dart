import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/transact.dart' show kTransactionPatience;
import '../../data/relay/relay_client.dart';
import '../../data/repository/account_data_repository.dart'
    show AccountDataRepository, LocalStoreRepository, answeredSoon;
import '../../data/repository/firestore_repository.dart';
import '../../data/secure_store.dart';
import '../../domain/app_settings.dart';
import '../../domain/relay_jar.dart';
import '../../domain/tip_jar.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../../widgets/provider_terms_warning.dart';
import '../account/signed_out.dart';
import '../account/signed_out_dialog.dart';
import '../first_start/way_value.dart';
import '../onboarding/relay_setup_screen.dart'
    show parseRelayMethodValue, relayMethodHint;
import 'account_details_screen.dart';

/// Edits a single connected-mode payment method — Revolut, MobilePay or Monzo
/// — on its own full-page screen (back arrow), mirroring the Stripe key editor.
/// The band's name and currency are set in Account Details, so they don't
/// appear here. The red trash button clears the field and saves, which is how
/// an artist removes a method; clearing the last one disconnects the tip page.
class RelayMethodScreen extends StatelessWidget {
  const RelayMethodScreen({super.key, required this.method})
    : assert(method != TipMethod.stripe);

  final TipMethod method;

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: method.l10nLabel(context),
        child: _RelayMethodPage(method: method),
      );
}

class _RelayMethodPage extends ConsumerStatefulWidget {
  const _RelayMethodPage({required this.method});

  final TipMethod method;

  @override
  ConsumerState<_RelayMethodPage> createState() => _RelayMethodScreenState();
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

/// Whether the tip page of the band stays when its last method goes. Fans can
/// still pay by card on it then, and the artist has the switch "My own tip page".
/// Without an account it goes: no card tip is told to it there.
bool _pageStays(WidgetRef ref, AppState app) =>
    ref.read(newFlowProvider) &&
    ref.read(artistKindProvider) != ArtistKind.noAccount &&
    app.takesCards;

/// The profile has no name, and fans would see a page without one.
class ProfileWithoutName implements Exception {
  const ProfileWithoutName();
}

/// The server does not let this app change the tip page, now or later.
class TipPageOutOfReach implements Exception {
  const TipPageOutOfReach();
}

/// Puts [value] on a band's tip page as [method], or takes the method off when
/// it is null. A band without a tip page gets one with the first method, and
/// with [retires] loses it with the last. In the new flow the QR code opens the
/// page from the first method on. Returns the text that says what happened,
/// `settings.relay_method.*`.
///
/// A method goes only when the server took it off the page: on every error the
/// band keeps it, because fans can still see it. Throws [TipPageOutOfReach]
/// when the server refuses that for good; with [leavesPage] the method then
/// goes from the app alone.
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
  final newFlow = ref.read(newFlowProvider);
  final message = app.activeAccount?.thankYouMessage ??
      ref.context.s.t('settings.account_details.default_thanks');
  if (jar == null && ref.read(accountsDirectoryProvider).active.isLocal) {
    unawaited(ref.read(recordLocalTermsAcceptanceProvider)(language));
  }
  return keys.changeTipPage(repo, app.accountId, (page, secret, link) async {
    final values = _valuesAfter(page, method, value);

    Future<void> firstMethodOpensPage() async {
      if (!newFlow || value == null || (page?.hasMethods ?? false)) return;
      await answeredSoon(
          notifier.saveQrMode(repo, app.accountId, QrMode.connected));
    }

    /// Whether fans no longer see the method, now that the server got [send].
    Future<bool> takenOff(String? secret, Future<void> Function() send) async {
      try {
        await send();
        return true;
      } on RelayApiException catch (e) {
        if (e.isNotFound) return true;
        if (e.code != 'permission-denied') rethrow;
        if (await _secretMayCome(secure, app.accountId, secret)) rethrow;
        if (!leavesPage) throw const TipPageOutOfReach();
        return false;
      }
    }

    /// The page goes, and what is returned says what became of it.
    Future<String> retired(RelayJar page, String? secret) async {
      // The account's copy goes on with a page it uses, or may use, and so do
      // its QR codes.
      if (repo is LocalStoreRepository &&
          ref.read(accountCopyProvider)(app.accountId).spares(page.jarId)) {
        await _leavePage(keys, secure, repo, app.accountId, page, secret);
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
      // First tip-page method for this band.
      await _createPage(notifier, client, repo, app,
          link: link, message: message, values: values);
      await firstMethodOpensPage();
      return 'created_snack';
    }
    // Only what the artist was asked about: another method can have come.
    if (retires && _noneSet(values)) {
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
    if (value != null) {
      await putOnTipPage(keys, notifier, client, secure, repo, app.accountId,
          page: updated, secret: secret, link: link);
      await firstMethodOpensPage();
      return 'method_saved_snack';
    }
    final changed = await takenOff(
        secret,
        () => keys.pageClient(repo, app.accountId).updateJar(
              jar: updated,
              secret: secret,
              artistName: page.artistName,
              message: page.message,
              stripeLink: link,
            ));
    await answeredSoon(
        notifier.updateRelayJarLocal(repo, app.accountId, updated));
    return changed ? 'method_removed_snack' : 'left_online_snack';
  }, followsLink: true);
}

/// Band [bandId] of [repo] is about to give up [page], which its account goes on
/// with: its songs come off it. Not when the page refuses this app for good.
Future<void> _leavePage(
  StripeKeyController keys,
  SecureStore secure,
  AccountDataRepository repo,
  String bandId,
  RelayJar page,
  String? secret,
) async {
  try {
    await keys.leaveOldPage(repo, bandId, page, secret);
  } on RelayApiException catch (e) {
    if (!StripeKeyController.pageIsLost(e) ||
        await _secretMayCome(secure, bandId, secret)) {
      rethrow;
    }
  }
}

/// Storage that could not be read may give the secret of a page the next time.
/// It throws here, or it can be read again by now.
Future<bool> _secretMayCome(
        SecureStore secure, String bandId, String? secret) async =>
    secret == null && await secure.readRelaySecret(bandId) != null;

/// Band [bandId] of [repo] gets [page] with new methods on it, at the address it
/// has. One that takes no more changes is replaced by a new one.
Future<void> putOnTipPage(
  StripeKeyController keys,
  AppStateNotifier notifier,
  RelayClient client,
  SecureStore secure,
  AccountDataRepository repo,
  String bandId, {
  required RelayJar page,
  required String? secret,
  required TipJar? link,
}) async {
  try {
    await keys.pageClient(repo, bandId).updateJar(
          jar: page,
          secret: secret,
          artistName: page.artistName,
          message: page.message,
          stripeLink: link,
        );
  } on RelayApiException catch (e) {
    // A page of an account that refuses this device is still there, and the
    // account's other devices can change it.
    final lost = e.isNotFound ||
        repo is LocalStoreRepository && StripeKeyController.pageIsLost(e);
    if (!lost || await _secretMayCome(secure, bandId, secret)) rethrow;
    return _giveNewPage(notifier, client, repo, bandId,
        lost: page, link: link);
  }
  await answeredSoon(notifier.updateRelayJarLocal(repo, bandId, page));
}

/// Registers a page for the band of [app]. Name, currency and message ride along
/// from what is already configured.
Future<void> _createPage(
  AppStateNotifier notifier,
  RelayClient client,
  AccountDataRepository repo,
  AppState app, {
  required TipJar? link,
  required String message,
  Map<TipMethod, String?> values = const {},
}) async {
  final name = StripeKeyController.nameOf(repo, app.accountId);
  if (name.isEmpty) throw const ProfileWithoutName();
  final made = await client.createJar(
    artistName: name,
    currency: link?.currency ?? app.currency,
    message: link?.thankYouMessage ?? message,
    stripeLink: link,
    revolutUsername: values[TipMethod.revolut],
    mobilepayBoxId: values[TipMethod.mobilepay],
    monzoUsername: values[TipMethod.monzo],
    suggestedAmounts: repo.readBandSettings(app.accountId).suggestedAmounts,
  );
  if (await notifier.setRelayJar(repo, app.accountId, made.jar, made.secret)) {
    return;
  }
  // A page without a band.
  await client.deleteJar(jarId: made.jar.jarId, secret: made.secret);
  throw const BandGone();
}

/// The QR code of the band of [app] in [repo], which takes cards, opens its own
/// tip page from now on. A band without one gets it, for the cards alone, and
/// true is returned: its QR code is a new one. A page it had keeps its address.
///
/// Only for a band of an account: without one no card tip is told to the page.
Future<bool> switchOnTipPage(
    WidgetRef ref, AppState app, AccountDataRepository repo) {
  final notifier = ref.read(appStateProvider.notifier);
  final client = ref.read(relayClientProvider);
  final message = app.activeAccount?.thankYouMessage ??
      ref.context.s.t('settings.account_details.default_thanks');
  return ref.read(stripeKeyProvider.notifier).changeTipPage(
      repo, app.accountId, (page, _, link) async {
    // Stripe was disconnected on another device: a page without a way to pay.
    if (page == null && link == null) throw const DetailsNotSaved();
    if (page == null) {
      await _createPage(notifier, client, repo, app,
          link: link, message: message);
    }
    await answeredSoon(
        notifier.saveQrMode(repo, app.accountId, QrMode.connected));
    return page == null;
  }, followsLink: true);
}

/// Deletes the tip page of the band of [app] in [repo], which is there for cards
/// alone and which the QR code does not open. False when another device has put
/// it to use meanwhile: it stays then. Throws [SetRuns] while a set of the band
/// runs on any device: the QR code on its stage may still open the page.
Future<bool> deleteTipPage(
    WidgetRef ref, AppState app, AccountDataRepository repo) {
  final notifier = ref.read(appStateProvider.notifier);
  final client = ref.read(relayClientProvider);
  final keys = ref.read(stripeKeyProvider.notifier);
  final copyOf = ref.read(accountCopyProvider);
  final local = ref.read(localStoreProvider);
  return keys.changeTipPage(repo, app.accountId, (page, secret, link) async {
    if (page == null) return true;
    // It was switched on, or was on and its cards came back.
    final cardsNow = link != null &&
        !local.readOffTipLinks().contains(link.paymentLinkId);
    final opensNow =
        repo.readBandSettings(app.accountId).qrMode == QrMode.connected &&
            (app.band.qrMode == QrMode.stripe || !app.takesCards && cardsNow);
    if (page.hasMethods || opensNow) return false;
    if (await _setRuns(ref, repo, app.accountId)) throw const SetRuns();
    // The account's copy goes on with a page it uses, or may use.
    if (repo is LocalStoreRepository &&
        copyOf(app.accountId).spares(page.jarId)) {
      await _leavePage(keys, ref.read(secureStoreProvider), repo,
          app.accountId, page, secret);
    } else {
      try {
        await client.deleteJar(jarId: page.jarId, secret: secret);
      } on RelayApiException catch (e) {
        if (!e.isNotFound) rethrow;
      }
    }
    await notifier.clearRelayJar(repo, app.accountId);
    return true;
  });
}

/// The tip page cannot go while a set of its band runs.
class SetRuns implements Exception {
  const SetRuns();
}

/// Whether a set of band [bandId] of [repo] runs on any device, by the server's
/// word: this device may not have heard of it. Throws without an answer.
Future<bool> _setRuns(
    WidgetRef ref, AccountDataRepository repo, String bandId) async {
  // No other band can be open while a set runs here.
  if (ref.read(liveSessionProvider) != null) return true;
  if (repo is! FirestoreRepository) return false;
  final set = await ref
      .read(setOnServerProvider)(repo.uid)
      .timeout(kTransactionPatience);
  return liveBandId(set) == bandId;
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

class _RelayMethodScreenState extends ConsumerState<_RelayMethodPage> {
  final _controller = TextEditingController();
  final _task = PageTask();
  bool _busy = false;
  bool _removing = false;
  String? _error;
  bool _nameless = false;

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
          () => _error = ref.read(newFlowProvider)
              ? wayProblemText(context, widget.method,
                  readWayValue(widget.method, raw).problem ?? WayProblem.notIt)
              : context.s.t('settings.relay_method.error_${_wire}_invalid'),
        );
        return;
      }
    }

    final retires = jar != null &&
        _noneSet(_valuesAfter(jar, widget.method, value)) &&
        !_pageStays(ref, app);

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
      _nameless = false;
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
    } on ProfileWithoutName {
      if (mounted) {
        setState(() {
          _nameless = true;
          _error = s.t('settings.account_details.error_name_required');
        });
      }
    } catch (e) {
      // What the server says is for the log.
      debugPrint('tip page not changed: $e');
      if (!mounted) return;
      final signedIn = await ensureSignedIn(context, ref);
      if (!mounted) return;
      if (signedIn) {
        setState(() => _error = s.t(e is RelayNetworkException
            ? 'stripe.error.no_connection'
            : 'settings.error_server'));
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
    // The name is saved now, and the line that asked for it goes.
    ref.listen(appStateProvider.select((app) => app.activeAccount?.name),
        (_, name) {
      if (!_nameless || (name ?? '').trim().isEmpty) return;
      setState(() {
        _nameless = false;
        _error = null;
      });
    });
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
              if (_nameless) ...[
                const NameProfileButton(),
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

/// The way to the name that [ProfileWithoutName] asks for.
class NameProfileButton extends StatelessWidget {
  const NameProfileButton({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: () => Navigator.of(context).push(
          RootBoundRoute(builder: (_) => const AccountDetailsScreen()),
        ),
        child: Text(context.s.t('settings.account_details.name_label')),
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
