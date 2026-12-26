import 'package:flutter/foundation.dart';

import '../../domain/stripe_connection.dart';
import '../../domain/stripe_device_state.dart';
import '../../domain/tip_jar.dart';
import '../local_store.dart';
import '../repository/firestore_repository.dart';
import 'stripe_client.dart';
import 'stripe_hook_api.dart';
import 'stripe_requests.dart';

/// Why a key was not connected. Nothing is saved then, except after [offline]
/// and [server], where the next start of the app finishes what it can.
enum StripeConnectFailure {
  /// A permission is missing; [StripeConnectException.checks] names it.
  permissions,

  /// Stripe does not accept the key at all.
  invalid,

  /// The key cannot see the band's tip link: another Stripe account.
  account,

  /// Test against live.
  mode,

  /// Stripe could not be reached.
  offline,

  /// live.tips could not be reached, or refused.
  server,

  /// Another device connected the band a moment ago.
  elsewhere,
}

class StripeConnectException implements Exception {
  const StripeConnectException(this.failure, {this.checks, this.needsLive});

  final StripeConnectFailure failure;

  /// With [StripeConnectFailure.mode]: the mode the key has to be in.
  final bool? needsLive;
  final KeyCheckResult? checks;

  @override
  String toString() => 'StripeConnectException(${failure.name})';
}

/// The words and the currency for a tip link that has to be created.
typedef TipPageDraft = ({
  String currency,
  String displayName,
  String thankYouMessage,
});

class StripeConnectResult {
  const StripeConnectResult({
    required this.jar,
    required this.hadTipLink,
    required this.newTipLink,
    required this.oldKeyTail,
    this.oldKeyLive,
  });

  /// The band's tip link now.
  final TipJar jar;

  /// The band had a tip link before, and whether it has another one now.
  final bool hadTipLink;
  final bool newTipLink;

  /// The last four characters of the key the band used until now. Null when
  /// there was none, or when it is this same key.
  final String? oldKeyTail;

  /// The mode of the key the band used until now. Null when there was none.
  final bool? oldKeyLive;

  bool get changedAccount => hadTipLink && newTipLink;
}

enum StripeCheckVerdict {
  /// Nothing to check: no key here, no tip link, or the server has the key.
  nothing,

  /// The key works, and Stripe reports to the server.
  healthy,

  /// The key belongs to another Stripe account or mode. It stays on the
  /// device and is not used.
  unfit,

  /// The key works but may not create the webhook.
  needsPermission,
}

/// Connects a band's Stripe key that lives on this device, and keeps that
/// connection working. The key goes to Stripe and into the keychain; the
/// server gets the webhook's signing secret and never the key.
class StripeConnector {
  StripeConnector({
    required this.repo,
    required this.local,
    required this.api,
    required this.clientFor,
    required this.guest,
    this.repairDelay = Duration.zero,
  });

  final FirestoreRepository repo;
  final LocalStore local;
  final StripeHookApi api;
  final StripeClient Function(String key) clientFor;

  /// A guest has one device, so there is nobody for the server to tell: no
  /// webhook, and the device asks Stripe itself.
  final bool guest;

  /// How long a broken connection is watched before it is repaired.
  final Duration repairDelay;

  StripeDeviceState _notes(String bandId) =>
      local.readStripeDeviceState(bandId);

  Future<void> _note(String bandId,
          StripeDeviceState Function(StripeDeviceState) change) =>
      local.saveStripeDeviceState(bandId, change(_notes(bandId)));

  // --- Connecting ---

  /// Makes [key] this band's key on this device.
  ///
  /// The band's tip link is kept when the key can see it. When it cannot, only
  /// [changeAccount] goes on, with a new link; that is the artist's decision.
  Future<StripeConnectResult> connect(
    String bandId,
    String key, {
    required TipPageDraft draft,
    bool changeAccount = false,
  }) async {
    final band = await _fetch(bandId);
    final oldJar = band.tipJar;
    if (oldJar != null &&
        !changeAccount &&
        stripeKeyIsLive(key) != oldJar.livemode) {
      // The key itself says so: nothing to ask Stripe.
      throw StripeConnectException(StripeConnectFailure.mode,
          needsLive: oldJar.livemode);
    }
    final requests = StripeRequests(clientFor(key));
    try {
      final checks = await _atStripe(
          () => requests.checkKeyPermissions(webhook: !guest));
      if (!checks.allOk) {
        throw StripeConnectException(StripeConnectFailure.permissions,
            checks: checks);
      }
      final misfit = oldJar == null
          ? null
          : await _atStripe(() => _misfit(requests, key, oldJar));
      if (misfit != null && !changeAccount) throw StripeConnectException(misfit);

      final fits = oldJar != null && misfit == null;
      final jar = fits
          ? oldJar
          : await _newJar(bandId, key, requests, draft);
      final oldKey =
          band.connection?.keyHint ?? await repo.readApiKey(bandId) ?? '';
      final oldTail = stripeKeyTail(oldKey);
      await _connect(bandId, key, requests, band, jar: jar, kept: fits);
      return StripeConnectResult(
        jar: jar,
        hadTipLink: oldJar != null,
        newTipLink: !fits,
        oldKeyTail:
            oldTail.isEmpty || oldTail == stripeKeyTail(key) ? null : oldTail,
        oldKeyLive: oldTail.isEmpty
            ? null
            : band.connection?.livemode ?? stripeKeyIsLive(oldKey),
      );
    } finally {
      requests.close();
    }
  }

  /// From "the key and the link fit together" to "the key is saved".
  Future<void> _connect(
    String bandId,
    String key,
    StripeRequests requests,
    StripeBand band, {
    required TipJar jar,
    required bool kept,
  }) async {
    await repo.writePendingKey(bandId, key);
    try {
      if (guest) {
        // The server lets go of the key it held, if it did. It keeps the tip
        // page: only the notifier's disconnect clears that.
        if (band.connection != null) {
          await _atServer(() => repo.disconnectStripe(bandId));
        }
        await _confirm(bandId, key);
      } else {
        await _register(bandId, key, requests, band, jar: jar, kept: kept);
      }
    } catch (e) {
      // After these two nobody can say how far this got: the notes stay, and
      // resuming sorts it out. Every other failure is final.
      final unknown = e is StripeConnectException &&
          (e.failure == StripeConnectFailure.offline ||
              e.failure == StripeConnectFailure.server);
      if (!unknown) await _forgetAttempt(bandId, requests);
      rethrow;
    }
    if (!kept) await repo.saveTipJar(bandId, jar);
    await _note(bandId, (n) => n.copyWith(pendingJar: null));
    if (!guest) await _deleteStale(bandId, requests);
  }

  /// A link for a band that has none this key can see. The one an interrupted
  /// attempt already made is used again.
  Future<TipJar> _newJar(String bandId, String key, StripeRequests requests,
      TipPageDraft draft) async {
    final made = _notes(bandId).pendingJar;
    if (made != null &&
        made.currency == draft.currency &&
        made.displayName == draft.displayName &&
        await _atStripe(() async => await _misfit(requests, key, made) == null)) {
      return made;
    }
    final jar = await _atStripe(() => requests.createTipJar(
          currency: draft.currency,
          displayName: draft.displayName,
          thankYouMessage: draft.thankYouMessage,
        ));
    await _note(bandId, (n) => n.copyWith(pendingJar: jar));
    return jar;
  }

  /// Why the key and the link do not belong together, or null when they do.
  static Future<StripeConnectFailure?> _misfit(
      StripeRequests requests, String key, TipJar jar) async {
    if (stripeKeyIsLive(key) != jar.livemode) return StripeConnectFailure.mode;
    return await requests.linkVisible(jar.paymentLinkId)
        ? null
        : StripeConnectFailure.account;
  }

  /// Creates the webhook endpoint and has the server listen to it.
  ///
  /// [expected], from a repair, is the connection that was found broken. When
  /// the band has another one by now, somebody else already repaired it.
  Future<void> _register(
    String bandId,
    String key,
    StripeRequests requests,
    StripeBand band, {
    required TipJar jar,
    required bool kept,
    ({String? connectionId})? expected,
  }) async {
    for (var attempt = 0;; attempt++) {
      final reservation = await _atServer(() => api.reserve(bandId));
      if (expected != null && reservation.replaces != expected.connectionId) {
        throw const StripeConnectException(StripeConnectFailure.elsewhere);
      }
      await _sweepReserved(bandId, requests, active: reservation.activeId);
      await _note(
          bandId,
          (n) => n.copyWith(
              reservedId: reservation.connectionId,
              reservedOver: reservation.replaces));

      final endpoint = await _atStripe(
          () => requests.createWebhookEndpoint(reservation.url));
      final outcome = await _activate(
        bandId,
        key,
        reservation,
        endpoint,
        jar: jar,
        links: kept ? band.settings.songRequests.stripeLinkTargets : const {},
        sharesAccountWith: await _bandsOnThisAccount(bandId, key, requests),
      );
      switch (outcome) {
        case _Activated(:final replacedEndpointId):
          repo.noteStripeConnection(
            bandId,
            StripeConnection(
              livemode: stripeKeyIsLive(key),
              keyHint: stripeKeyHint(key),
              connectedAtMs: DateTime.now().millisecondsSinceEpoch,
              custody: StripeConnection.kDeviceCustody,
              connectionId: reservation.connectionId,
              endpointId: endpoint.id,
            ),
          );
          await _confirm(bandId, key);
          await _note(
              bandId,
              (n) => n.copyWith(
                    staleEndpoints: {
                      ...n.staleEndpoints,
                      ?replacedEndpointId,
                    }.toList(),
                    // A band's first tip link has no past to catch up with.
                    caughtUpToMs: kept
                        ? n.caughtUpToMs
                        : DateTime.now().millisecondsSinceEpoch,
                  ));
          return;
        case _Refused(:final reason):
          // The server does not listen to this endpoint and never will.
          await _bestEffort(() => requests.deleteWebhookEndpoint(endpoint.id));
          await _note(bandId, (n) => n.copyWith(reservedId: null));
          if (reason == 'reservation-gone' && attempt == 0) continue;
          throw StripeConnectException(reason == 'replaced'
              ? StripeConnectFailure.elsewhere
              : StripeConnectFailure.server);
      }
    }
  }

  Future<_Activation> _activate(
    String bandId,
    String key,
    HookReservation reservation,
    ({String id, String secret}) endpoint, {
    required TipJar jar,
    required StripeSongLinks links,
    required List<String> sharesAccountWith,
  }) async {
    Future<_Activation> call() async {
      try {
        return _Activated(await api.activate(
          bandId: bandId,
          connectionId: reservation.connectionId,
          replaces: reservation.replaces,
          endpointId: endpoint.id,
          signingSecret: endpoint.secret,
          livemode: stripeKeyIsLive(key),
          keyHint: stripeKeyHint(key),
          paymentLinkId: jar.paymentLinkId,
          requestLinks: links,
          sharesAccountWith: sharesAccountWith,
        ));
      } on StripeHookRefusal catch (e) {
        return _Refused(e.reason);
      }
    }

    try {
      return await call();
    } on StripeNetworkException {
      // The answer is lost, not necessarily the call. Repeating it is allowed
      // and tells.
      return _atServer(call);
    }
  }

  /// The key becomes the band's key on this device.
  Future<void> _confirm(String bandId, String key) async {
    await repo.writeApiKey(bandId, key);
    await repo.deletePendingKey(bandId);
    await _note(bandId, (n) => n.copyWith(
            unfitFor: null, reservedId: null, sawWebhook: !guest));
  }

  /// Drops an attempt that failed for good: its endpoint, its link, its key.
  Future<void> _forgetAttempt(String bandId, StripeRequests requests) async {
    await repo.deletePendingKey(bandId);
    final jar = _notes(bandId).pendingJar;
    if (jar != null) await requests.retireOrphan(jar);
    await _note(bandId, (n) => n.copyWith(pendingJar: null, reservedId: null));
  }

  /// Deletes the endpoint an interrupted attempt may have left at Stripe. It
  /// is found by its address: the attempt never learned its id. [active] is
  /// the connection the server uses, and that one is never touched.
  Future<void> _sweepReserved(String bandId, StripeRequests requests,
      {required String? active}) async {
    final reserved = _notes(bandId).reservedId;
    if (reserved == null || reserved == active) return;
    for (final endpoint in await _atStripe(requests.listWebhookEndpoints)) {
      if (!endpoint.reportsTo(reserved)) continue;
      await _atStripe(() => requests.deleteWebhookEndpoint(endpoint.id));
    }
    await _note(bandId, (n) => n.copyWith(reservedId: null));
  }

  Future<void> _deleteStale(String bandId, StripeRequests requests) async {
    for (final id in _notes(bandId).staleEndpoints) {
      await _bestEffort(() async {
        await requests.deleteWebhookEndpoint(id);
        await _note(
            bandId,
            (n) => n.copyWith(
                staleEndpoints: [...n.staleEndpoints]..remove(id)));
      });
    }
  }

  /// The account's other bands whose tip link this key can see. Stripe reports
  /// a tapped card to all of them, and the server has to know that.
  Future<List<String>> _bandsOnThisAccount(
      String bandId, String key, StripeRequests requests) async {
    final shared = <String>[];
    for (final band in repo.listBands()) {
      final jar = repo.readTipJar(band.id);
      if (band.id == bandId || jar == null) continue;
      await _bestEffort(() async {
        if (await _misfit(requests, key, jar) == null) shared.add(band.id);
      });
    }
    return shared;
  }

  // --- Checking and repairing ---

  /// Finishes an interrupted connect, then makes sure that Stripe still
  /// reports to the server. Works only from what the server says now: a device
  /// that was offline must not repair from memory. Throws, with nothing
  /// changed, when Stripe or the server cannot be asked.
  Future<StripeCheckVerdict> check(String bandId) async {
    await _resume(bandId);
    final key = await repo.readApiKey(bandId);
    if (key == null) return StripeCheckVerdict.nothing;
    final band = await _fetch(bandId);
    final jar = band.tipJar;
    final connection = band.connection;
    if (connection != null && !connection.onDevices) {
      return StripeCheckVerdict.nothing;
    }
    if (connection != null) {
      await _note(bandId, (n) => n.copyWith(sawWebhook: true));
    }
    if (jar == null) return StripeCheckVerdict.nothing;
    if (connection == null && _notes(bandId).sawWebhook) {
      // Another device is disconnecting the band; the tip link goes next.
      return StripeCheckVerdict.nothing;
    }

    final requests = StripeRequests(clientFor(key));
    try {
      if (await _atStripe(() => _misfit(requests, key, jar)) != null) {
        await _note(bandId, (n) => n.copyWith(unfitFor: jar.paymentLinkId));
        return StripeCheckVerdict.unfit;
      }
      await _note(bandId, (n) => n.copyWith(unfitFor: null));
      if (guest) return StripeCheckVerdict.healthy;

      try {
        if (connection == null) {
          // Asked before anything is reserved: a key without the permission is
          // asked again at every start.
          await _atStripe(requests.listWebhookEndpoints);
        }
        if (!await _reports(requests, connection)) {
          // Another device may be in the middle of connecting or leaving, which
          // takes it two writes. Only what stays broken is repaired.
          await Future<void>.delayed(repairDelay);
          final now = await _fetch(bandId);
          if (now.connection?.connectionId != connection?.connectionId ||
              now.tipJar?.paymentLinkId != jar.paymentLinkId) {
            return await check(bandId);
          }
          await _register(bandId, key, requests, band,
              jar: jar,
              kept: true,
              expected: (connectionId: connection?.connectionId));
        }
      } on StripeConnectException catch (e) {
        if (e.failure != StripeConnectFailure.permissions) rethrow;
        await _note(bandId, (n) => n.copyWith(reservedId: null));
        return StripeCheckVerdict.needsPermission;
      }
      await _deleteStale(bandId, requests);
      return StripeCheckVerdict.healthy;
    } finally {
      requests.close();
    }
  }

  Future<bool> _reports(
      StripeRequests requests, StripeConnection? connection) async {
    final id = connection?.endpointId;
    final connectionId = connection?.connectionId;
    if (id == null || connectionId == null) return false;
    try {
      final endpoint = await _atStripe(() => requests.getWebhookEndpoint(id));
      return endpoint != null &&
          endpoint.enabled &&
          endpoint.hearsTips &&
          endpoint.reportsTo(connectionId);
    } on StripeConnectException catch (e) {
      // This key may not look. Another device's key made the endpoint.
      if (e.failure == StripeConnectFailure.permissions) return true;
      rethrow;
    }
  }

  /// A connect that did not get to its end: the app was killed, or an answer
  /// never came.
  Future<void> _resume(String bandId) async {
    final key = await repo.readPendingKey(bandId);
    if (key == null) return;
    final band = await _fetch(bandId);
    final requests = StripeRequests(clientFor(key));
    try {
      final made = _notes(bandId).pendingJar;
      final jar = made ?? band.tipJar;
      final StripeConnectFailure? misfit;
      try {
        misfit = jar == null
            ? StripeConnectFailure.account
            : await _atStripe(() => _misfit(requests, key, jar));
      } on StripeConnectException catch (e) {
        if (e.failure != StripeConnectFailure.offline) {
          await _forgetAttempt(bandId, requests);
        }
        rethrow;
      }
      if (misfit != null) return await _forgetAttempt(bandId, requests);

      final reserved = _notes(bandId).reservedId;
      if (reserved != null && band.connection?.connectionId == reserved) {
        // It did succeed; only this device never heard.
        final reservation = await _atServer(() => api.reserve(bandId));
        await _confirm(bandId, key);
        await _note(
            bandId,
            (n) => n.copyWith(
                  staleEndpoints: {
                    ...n.staleEndpoints,
                    if (reservation.activeId == reserved)
                      ?reservation.activeReplacedEndpointId,
                  }.toList(),
                  pendingJar: null,
                  caughtUpToMs: made == null
                      ? n.caughtUpToMs
                      : DateTime.now().millisecondsSinceEpoch,
                ));
        if (made != null) await repo.saveTipJar(bandId, made);
        return;
      }
      final now = band.connection;
      if (now != null &&
          now.onDevices &&
          now.connectionId != _notes(bandId).reservedOver) {
        // Meanwhile another device connected the band. That connection stays,
        // and this key is good for everything else if it sees the same link.
        await _sweepReserved(bandId, requests, active: now.connectionId);
        if (made != null) return await _forgetAttempt(bandId, requests);
        await _confirm(bandId, key);
        return;
      }
      await _connect(bandId, key, requests, band,
          jar: jar!, kept: made == null);
    } finally {
      requests.close();
    }
  }

  // --- The connection test ---

  /// Causes the event that makes the server note "Stripe reaches us".
  Future<void> ping(String bandId) => _withKey(bandId, (requests) async {
        final band = await _fetch(bandId);
        final endpointId = band.connection?.endpointId;
        final jar = band.tipJar;
        if (endpointId == null || jar == null) return;
        await _atStripe(() async {
          final endpoint = await requests.getWebhookEndpoint(endpointId);
          if (endpoint == null) return;
          if (!endpoint.hearsPing) {
            await requests.setWebhookEvents(endpointId, testing: true);
          }
          await requests.ping(jar.paymentLinkId);
        });
      });

  /// After the test the webhook hears of tips and of nothing else.
  Future<void> settle(String bandId) => _withKey(bandId, (requests) async {
        final connection = repo.readStripeConnection(bandId);
        final endpointId = connection?.endpointId;
        if (endpointId == null || !connection!.verified) return;
        await _atStripe(() async {
          final endpoint = await requests.getWebhookEndpoint(endpointId);
          if (endpoint == null || !endpoint.hearsPing) return;
          await requests.setWebhookEvents(endpointId, testing: false);
        });
      });

  Future<void> _withKey(
      String bandId, Future<void> Function(StripeRequests) use) async {
    final key = await repo.readApiKey(bandId);
    if (key == null) return;
    final requests = StripeRequests(clientFor(key));
    try {
      await use(requests);
    } finally {
      requests.close();
    }
  }

  // --- Failures ---

  Future<StripeBand> _fetch(String bandId) => _atServer(() async {
        final band = await repo.fetchStripeBand(bandId);
        if (band == null) throw const StripeHookRefusal('no-band');
        return band;
      });

  Future<T> _atServer<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on StripeConnectException {
      rethrow;
    } catch (e) {
      debugPrint('stripe connect, live.tips: ${e.runtimeType}');
      throw const StripeConnectException(StripeConnectFailure.server);
    }
  }

  Future<T> _atStripe<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on StripeConnectException {
      rethrow;
    } on StripeApiException catch (e) {
      if (e.isAuthError) {
        throw const StripeConnectException(StripeConnectFailure.invalid);
      }
      if (e.isPermissionError) {
        throw StripeConnectException(StripeConnectFailure.permissions,
            checks: StripeRequests.permissionsWithout(e.resource,
                webhook: !guest));
      }
      // An outage and a rate limit pass; anything else Stripe explains.
      if (e.statusCode >= 500 || e.isRateLimited) {
        throw const StripeConnectException(StripeConnectFailure.offline);
      }
      rethrow;
    } catch (e) {
      debugPrint('stripe connect, stripe: ${e.runtimeType}');
      throw const StripeConnectException(StripeConnectFailure.offline);
    }
  }

  static Future<void> _bestEffort(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }
}

sealed class _Activation {
  const _Activation();
}

class _Activated extends _Activation {
  const _Activated(this.replacedEndpointId);
  final String? replacedEndpointId;
}

class _Refused extends _Activation {
  const _Refused(this.reason);
  final String reason;
}
