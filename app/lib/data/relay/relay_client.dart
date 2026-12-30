import 'dart:async';
import 'dart:convert';

import 'package:characters/characters.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../domain/relay_jar.dart';
import '../../domain/song_request_settings.dart';
import '../../domain/suggested_amounts.dart';
import '../../domain/tip_jar.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;

import '../firebase/callables.dart';
import 'relay_auth.dart';

/// Error returned by a live.tips relay callable, mapped to something we can
/// show artists. [code] is the function's `HttpsError` code verbatim (see
/// firebase/functions/src/jars.ts).
class RelayApiException implements Exception {
  const RelayApiException({required this.code, required this.message});

  final String code;
  final String message;

  /// The jar rejected our credential. `permission-denied` counts: the
  /// update/delete/seen callables answer with it when neither the caller's
  /// uid nor the presented secret authorizes the jar.
  bool get isAuthError =>
      code == 'unauthenticated' || code == 'permission-denied';

  /// `claimJar` refused the secret. A sign-in that is refused has the same code
  /// and can pass, so only the message tells the two apart.
  bool get isWrongSecret =>
      code == 'unauthenticated' && message == 'unauthorized';

  /// `claimJar` would give the same answer for ever: the page is gone, or the
  /// secret is wrong.
  bool get losesPage => isNotFound || isWrongSecret;

  /// Too many devices read the page. An answer of `claimJar` alone: elsewhere
  /// the code means a rate limit, which passes.
  bool get isDeviceListFull => code == 'resource-exhausted';

  /// The jar is gone (or its id is malformed — the server deliberately
  /// answers both the same way, so ids can't be enumerated).
  bool get isNotFound => code == 'not-found';

  String get friendlyMessage {
    if (isAuthError) {
      return 'The relay rejected this jar\'s secret — it may have been '
          'rotated on another device. Recreate the jar to reconnect.';
    }
    if (isNotFound) {
      return 'This jar no longer exists on the relay — it may have expired '
          'or been deleted. Recreate it to reconnect.';
    }
    if (code == 'resource-exhausted') {
      // Honest only where this message is shown — the create/update flows,
      // where the code IS a transient rate limit. The claim path never
      // surfaces it: there the same code means the jar's reader list is
      // full, a PERMANENT verdict the tip channel maps to
      // [RelayHealth.deviceLimit] instead, because "try again" would be
      // a lie.
      return 'The relay is rate-limiting requests — wait a minute and '
          'try again.';
    }
    return message;
  }

  @override
  String toString() => 'RelayApiException($code): $message';
}

/// Thrown when the call never landed (offline, timeout, DNS…) or when this
/// device has no relay at all — no Firebase, or no transport identity to
/// sign the call with. Deliberately NOT an auth error: a relay we cannot
/// reach must never be mistaken for a relay that rejected us, or the seen
/// ping would recreate everyone's jar the first time they open the app in
/// a tunnel.
class RelayNetworkException implements Exception {
  const RelayNetworkException(this.message);
  final String message;

  @override
  String toString() => 'RelayNetworkException: $message';
}

/// One call to a jar callable: name in, decoded payload out. The seam the
/// tests fake — everything above it is pure request/response shaping.
typedef CallableInvoker = Future<Map<String, dynamic>> Function(
  String name,
  Map<String, dynamic> args,
);

/// What the server has of a jar, or null when it has none. A device that has not
/// claimed the jar is refused with `permission-denied`.
typedef JarReader = Future<Map<String, dynamic>?> Function(String jarId);

/// Client for the live.tips relay's jar callables (connected mode). It only
/// manages the jar's registration — the tip feed itself arrives over the
/// Firestore listener in [FirestoreTipChannel].
class RelayClient {
  RelayClient({
    required RelayAuth auth,
    FirebaseFunctions? functions,
    CallableInvoker? invoke,
    JarReader? read,
  })  : _auth = auth,
        _invoke = invoke ?? _callables(functions),
        _read = read;

  /// For a client that adds something to [other].
  RelayClient.of(RelayClient other)
      : _auth = other._auth,
        _invoke = other._invoke,
        _read = other._read;

  final RelayAuth _auth;
  final CallableInvoker _invoke;
  final JarReader? _read;

  /// The relay enforces these caps (functions `validate.ts`); mirror them here
  /// so a long Stripe display name can never be rejected on an otherwise-valid
  /// update — it's clamped rather than refused, since the relay artist name is
  /// cosmetic. The relay counts Unicode CODE POINTS and separately caps the
  /// UTF-8 BYTE length; there is no contract file shared between the Dart app
  /// and the TypeScript functions, so the numbers are duplicated verbatim
  /// (and pinned on both sides by tests).
  static const _maxArtistName = 50;
  static const _maxArtistNameBytes = 200;
  static const _maxMessage = 200;
  static const _maxMessageBytes = 800;

  static CallableInvoker _callables(FirebaseFunctions? functions) =>
      (name, args) async {
        if (functions == null) {
          throw const RelayNetworkException(
              'The relay is not available on this device.');
        }
        return callCallable(functions, name, args);
      };

  /// Clamps [s] to at most [maxCodePoints] code points and [maxBytes] UTF-8
  /// bytes — the units `validate.ts` rejects in. Clamping by grapheme cluster
  /// (what `characters.take` counts) broke the promise above: a flag emoji is
  /// one grapheme but 2 code points, a skin-toned or ZWJ emoji up to 7, so an
  /// emoji-heavy name well under 50 graphemes was still refused with
  /// `invalid-argument` — only in production, where the real validator runs.
  /// Whole graphemes are kept while both budgets hold, so an emoji is never
  /// cut in half. The relay scrubs before counting (NFC, then ZWJ and other
  /// invisibles stripped, controls collapsed, trimmed), which for anything a
  /// keyboard produces only shrinks the string — counting the raw input here
  /// can only over-clamp, never under.
  static String clampText(String s, int maxCodePoints, int maxBytes) {
    if (s.runes.length <= maxCodePoints && utf8.encode(s).length <= maxBytes) {
      return s;
    }
    final out = StringBuffer();
    var codePoints = 0;
    var bytes = 0;
    for (final grapheme in s.characters) {
      codePoints += grapheme.runes.length;
      bytes += utf8.encode(grapheme).length;
      if (codePoints > maxCodePoints || bytes > maxBytes) break;
      out.write(grapheme);
    }
    return out.toString();
  }

  static String _clampName(String s) =>
      clampText(s, _maxArtistName, _maxArtistNameBytes);

  static String? _clampMessage(String? s) =>
      s == null ? null : clampText(s, _maxMessage, _maxMessageBytes);

  static Map<String, dynamic> _profile({
    required String artistName,
    String? message,
    required String currency,
    String? stripeUrl,
    String? revolutUsername,
    String? mobilepayBoxId,
    String? monzoUsername,
  }) =>
      {
        'artistName': artistName,
        'message': ?message,
        'currency': currency,
        'methods': {
          'stripeUrl': ?stripeUrl,
          'revolutUsername': ?revolutUsername,
          'mobilepayBoxId': ?mobilepayBoxId,
          'monzoUsername': ?monzoUsername,
        },
      };

  /// Registers a new jar. The returned secret is the only credential for
  /// this jar — persist it in the secure store, never alongside the jar.
  Future<({RelayJar jar, String secret})> createJar({
    required String artistName,
    String? message,
    required String currency,
    TipJar? stripeLink,
    String? revolutUsername,
    String? mobilepayBoxId,
    String? monzoUsername,
    SuggestedAmounts? suggestedAmounts,
  }) async {
    artistName = _clampName(artistName);
    message = _clampMessage(message);
    final json = await _send('createJar', {
      'profile': _profile(
        artistName: artistName,
        message: message,
        currency: currency,
        stripeUrl: stripeLink?.url,
        revolutUsername: revolutUsername,
        mobilepayBoxId: mobilepayBoxId,
        monzoUsername: monzoUsername,
      ),
      'suggestedAmounts': ?suggestedAmounts?.toJson(),
      'stripeLinkCurrency': ?stripeLink?.currency.toLowerCase(),
      // Only an account owns its jar; the transport uid does not (see
      // [RelayAuth.ownsJars]).
      if (_auth.ownsJars) 'owned': true,
    });
    return (
      jar: RelayJar(
        jarId: json['jarId'] as String,
        tipUrl: json['tipUrl'] as String,
        artistName: artistName,
        currency: currency,
        message: (message?.trim().isEmpty ?? true) ? null : message!.trim(),
        revolutUsername: revolutUsername,
        mobilepayBoxId: mobilepayBoxId,
        monzoUsername: monzoUsername,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
      secret: json['secret'] as String,
    );
  }

  /// Links this device's uid to [jarId] so the Firestore rules let it read
  /// (and ack) the jar's pending tips. Idempotent — called once per attach,
  /// and re-calling it is how a device that was revoked by a secret rotation
  /// gets back in.
  ///
  /// [bandId] installs the jar's ROUTE (#71): a jar that carries both an
  /// `ownerUid` and a `bandId` is a cloud jar whose fan tips the server
  /// writes straight into `users/{uid}/bands/{bandId}/…` — the live
  /// session's tips subcollection during a set, the relayTips archive
  /// otherwise — instead of the consume-once pendingTips queue. Gated
  /// exactly like [createJar]'s `owned`: only an account, a guest one
  /// included, may own its jar, so a local profile's anonymous transport uid
  /// can never route one, and the pendingTips path stays local accounts'
  /// forever. Cloud jars without a route get it from their next claim.
  ///
  /// The server's claim contract, pinned: `bandId` without `owned` is an
  /// `invalid-argument`, and so is an id outside [bandIdPattern] — and a
  /// refused claim writes NOTHING, not even the reader join. So `owned` and
  /// `bandId` travel together or not at all, and an id the validator would
  /// spit out degrades to a plain reader claim instead of poisoning it.
  Future<void> claimJar({
    required String jarId,
    required String secret,
    String? bandId,
  }) async {
    final routed =
        bandId != null && bandIdPattern.hasMatch(bandId) && _auth.ownsJars;
    await _send('claimJar', {
      'jarId': jarId,
      'secret': secret,
      if (routed) ...{
        'owned': true,
        'bandId': bandId,
      },
    });
  }

  /// What the fan page of [jarId] is made of, as the server has it now.
  Future<Map<String, dynamic>> readJar({
    required String jarId,
    required String secret,
  }) async {
    final read = _read;
    if (read == null) {
      throw const RelayNetworkException(
          'The relay is not available on this device.');
    }
    // A read is signed like a call.
    await _auth.ensureRelayUid();
    Map<String, dynamic>? jar;
    try {
      try {
        jar = await read(jarId);
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') rethrow;
        try {
          await claimJar(jarId: jarId, secret: secret);
        } on RelayApiException catch (e) {
          // A wrong secret is `permission-denied` elsewhere.
          if (!e.isWrongSecret) rethrow;
          throw RelayApiException(
              code: 'permission-denied', message: e.message);
        }
        jar = await read(jarId);
      }
    } on RelayApiException {
      rethrow;
    } on RelayNetworkException {
      rethrow;
    } catch (e) {
      throw RelayNetworkException('$e');
    }
    if (jar == null) {
      throw const RelayApiException(code: 'not-found', message: 'not found');
    }
    return jar;
  }

  /// The server's `isValidBandId`, verbatim (no shared contract file between
  /// the Dart app and the TypeScript functions — duplicated and test-pinned,
  /// like the text caps above). Every real band id is `acc_<base36>` and
  /// passes; this exists so nothing else ever rides the claim.
  static final bandIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  /// Updates the jar's public details. The relay wants the full profile back,
  /// so the untouched methods are re-sent from [jar]; only the Stripe link is
  /// supplied fresh (it changes when the payment link is regenerated). Its
  /// currency goes along beside the profile: without it the card button shows
  /// no amount.
  ///
  /// [suggestedAmounts] travel beside the profile, where a server that does
  /// not know them yet ignores them. Left out, the page keeps what it has; one
  /// that returns null takes the page back to the usual amounts.
  ///
  /// Without a [secret] the server does it only for the account that owns the
  /// jar.
  ///
  /// [keepsCard] is a card link that is on the page and stays there, with the
  /// currency the page has for it, when there is no [stripeLink] to say so.
  Future<void> updateJar({
    required RelayJar jar,
    required String? secret,
    required String artistName,
    String? message,
    TipJar? stripeLink,
    ({String url, String? currency})? keepsCard,
    SuggestedAmounts? Function()? suggestedAmounts,
  }) async {
    await _send('updateJarProfile', {
      'jarId': jar.jarId,
      'secret': ?secret,
      'profile': _profile(
        artistName: _clampName(artistName),
        message: _clampMessage(message),
        currency: jar.currency,
        stripeUrl: stripeLink?.url ?? keepsCard?.url,
        revolutUsername: jar.revolutUsername,
        mobilepayBoxId: jar.mobilepayBoxId,
        monzoUsername: jar.monzoUsername,
      ),
      if (suggestedAmounts != null)
        'suggestedAmounts': suggestedAmounts()?.toJson(),
      'stripeLinkCurrency':
          ?stripeLink?.currency.toLowerCase() ?? keepsCard?.currency,
    });
  }

  /// Without a [secret] the server does it only for the account that owns the
  /// jar.
  Future<void> deleteJar({
    required String jarId,
    required String? secret,
  }) async {
    await _send('deleteJar', {'jarId': jarId, 'secret': ?secret});
  }

  /// Publishes the jar's song-request state so the server-rendered fan page
  /// can show it. Independent parts, each sent only when provided:
  /// [config] (the library + toggles, built with [requestsConfigWire]),
  /// [open] (the mid-set "taking requests right now" flag), [queue] (the
  /// live request queue, wholesale — the local-jar leader's mirror) and
  /// [statuses] (verdicts only — the routed-jar leader's half now that
  /// totals are server-computed at tip-accept time, #71 Phase 3). The
  /// server refuses queue and statuses together: a wholesale set and a
  /// field-targeted write under it cannot share one update.
  ///
  /// [resetBy] is the id of the set that [queue] belongs to. The songs of
  /// another set go from the page. For the page of an account the server counts
  /// the requests from the set's stored tips and takes the verdicts from [queue].
  ///
  /// The server refuses a [config] that is on without a song. It is told that
  /// there is none.
  ///
  /// [closeOf], with [open] false, is the id of the set that is over. The
  /// server ignores the close when a newer set has reset the page.
  Future<void> setJarRequests({
    required RelayJar jar,
    required String secret,
    Map<String, dynamic>? config,
    bool? open,
    Map<String, dynamic>? queue,
    String? resetBy,
    String? closeOf,
    Map<String, dynamic>? statuses,
  }) async {
    await _send('setJarRequests', {
      'jarId': jar.jarId,
      'secret': secret,
      'config': ?(config != null &&
              config['enabled'] == true &&
              (config['songs'] as List).isEmpty
          ? kNoSongsWire
          : config),
      'open': ?open,
      'queue': ?queue,
      'resetBy': ?resetBy,
      'closeOf': ?closeOf,
      'statuses': ?statuses,
    });
  }

  /// Tells the relay the artist has seen everything so far — keeps the jar
  /// alive and resets the unseen-tips marker.
  Future<void> markSeen({
    required String jarId,
    required String secret,
  }) async {
    await _send('jarSeen', {'jarId': jarId, 'secret': secret});
  }

  /// Invalidates the old secret and returns the replacement. Also drops every
  /// OTHER device's read access to the jar — they re-claim with the new secret
  /// or stay out.
  Future<String> rotateSecret({
    required String jarId,
    required String secret,
  }) async {
    final json =
        await _send('rotateJarSecret', {'jarId': jarId, 'secret': secret});
    return json['secret'] as String;
  }

  Future<Map<String, dynamic>> _send(
    String name,
    Map<String, dynamic> args,
  ) async {
    // Every jar callable requires a signed-in caller. In local mode that is a
    // transport-only anonymous uid, minted here and nowhere else.
    final uid = await _auth.ensureRelayUid();
    if (uid == null) {
      throw const RelayNetworkException(
          'The relay is not available on this device.');
    }
    try {
      return await _invoke(name, args);
    } on FirebaseFunctionsException catch (e) {
      // A call that never landed is a network failure, not a verdict.
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw RelayNetworkException(e.message ?? 'The relay is unreachable.');
      }
      throw RelayApiException(
        code: e.code,
        message: e.message ?? 'The relay refused the request (${e.code}).',
      );
    } on RelayApiException {
      rethrow;
    } on RelayNetworkException {
      rethrow;
    } catch (e) {
      throw RelayNetworkException('$e');
    }
  }
}

/// The `config` part of the `setJarRequests` payload, shaped for the wire:
/// methods filtered down to what [page] has and its currency can honestly offer
/// (the artist's raw ticks stay in [SongRequestSettings.methods] — a currency
/// change must not rewrite them), and each song's Stripe link record reduced
/// to the one field the fan page needs, its URL. Pure, so it can be tested
/// without a client and reused by every publish seam.
///
/// Prices that are numbers in another currency than that of [page] never reach
/// it: it gets no songs then, and no price it could refuse. Nor does a card link
/// that charges another price than the page would show beside it.
///
/// A song that nobody can pay for is not offered: by card alone that is one
/// without a link. Requests that are on without any song stay on here, which is
/// something else than off for a page that has songs of an account, too
/// (`SharedTipPageClient`). [RelayClient.setJarRequests] tells the server.
Map<String, dynamic> requestsConfigWire(
  SongRequestSettings settings, {
  required RelayJar page,
}) {
  final currency = page.currency;
  if (!settings.pricedIn(currency)) return kNoSongsWire;
  final methods = [
    for (final method in settings.methods)
      if ((method == 'stripe' || page.takes(method)) &&
          requestMethodEligible(method, currency))
        method,
  ];
  bool payable(SongEntry song) =>
      methods.any(page.takes) ||
      methods.contains('stripe') && settings.linkChargesPriceOf(song, currency);
  return {
    'enabled': settings.enabled,
    'defaultPriceMinor': settings.defaultPriceMinor,
    'methods': methods,
    'songs': [
      for (final song in settings.songs)
        if (!settings.enabled || payable(song))
          {
            'id': song.id,
            'title': song.title,
            if (song.artist != null) 'artist': song.artist,
            if (song.priceMinor != null) 'priceMinor': song.priceMinor,
            if (settings.linkChargesPriceOf(song, currency))
              'stripeUrl': song.stripe!.url,
          },
    ],
  };
}

/// The page offers no song.
const kNoSongsWire = <String, dynamic>{
  'enabled': false,
  'defaultPriceMinor': 0,
  'methods': <String>[],
  'songs': <Map<String, dynamic>>[],
};
