import 'package:cloud_functions/cloud_functions.dart';

import '../../domain/song_request_settings.dart';
import 'stripe_client.dart';
import 'stripe_hook_api.dart';
import 'stripe_problem.dart';
import 'stripe_requests.dart';

/// What one editor save did to the band's Stripe song links.
class SongLinkSyncOutcome {
  const SongLinkSyncOutcome({
    required this.songs,
    required this.failures,
    required this.capReached,
    this.tooCheap = const [],
    this.offline = false,
    this.keyProblem,
  });

  /// The library with fresh link records stamped on, and without the records
  /// of links that no new one can replace — what the caller persists via
  /// updateBand, and what the jar publish then reduces to `stripeUrl`s. A song
  /// whose new link failed for now keeps its old record.
  final List<SongEntry> songs;

  /// How many songs could not get their link this pass. Non-zero
  /// is a SnackBar, not an error state: the next save diffs the library
  /// against its records again and retries exactly what is still wrong.
  final int failures;

  /// The lifetime song-link cap said no. Every further create would fail
  /// the same way, so the sync stopped asking; the songs left without a
  /// record simply take no card requests. Deserves its own message — this
  /// is not transient, and saving again will not fix it.
  final bool capReached;

  /// The titles of songs whose price Stripe does not take, because it is too
  /// low. Saving again does not help, a higher price does. They are not among
  /// the [failures].
  final List<String> tooCheap;

  /// Stripe or live.tips could not be reached, so nothing more was asked.
  final bool offline;

  /// A failure that saving again does not repair: Stripe did not accept the
  /// key, or the key lacks a permission.
  final StripeProblem? keyProblem;
}

/// Diffs the song library against its own [SongEntry.stripe] records and
/// makes the links that are missing at Stripe: no record → create; effective
/// price, title or currency drifted → create another one (Stripe prices are
/// immutable, so "same link, new price" does not exist as an operation — and the
/// record's title is what attribution was minted for, so a rename that should
/// reach the stage is the same surgery). A record that does not say its currency
/// is asked about at Stripe, and replaced only when it is wrong: an account gets
/// a limited number of links in its lifetime.
///
/// It switches off no link that anybody may use. The old one stays on until the
/// band and its fan page have the new one, which is the caller's to see to.
///
/// Per-song and non-blocking throughout: one song's failure never stops the
/// others, and a failed mint just leaves that song as it was for the next save to
/// retry. There are two exceptions. [isCapError] is a refusal that would repeat
/// for every song, so it stops further creates (the songs still lose their stale
/// records: such a link must not keep selling at the wrong price). And once
/// there is no connection nothing more is asked: every song would wait for its
/// own timeout, and everything else of the account waits for this.
class StripeSongLinkSync {
  StripeSongLinkSync(this._requests, {this.announce, this.capReached = false});

  final StripeRequests _requests;

  /// The cap said no to another song before: no new link is asked for.
  final bool capReached;

  /// Tells the server about a fresh link before anybody can pay through it.
  /// Null when there is nobody to tell. A link the server did not accept is
  /// retired again.
  final Future<void> Function(StripeSongLinks links)? announce;

  /// The server's lifetime song-link cap refusing a create — the
  /// `failed-precondition` the stripeProxy `createSongLink` op throws once a
  /// connection tracks its 200th link (deactivated ones included), and
  /// `stripeLinksSync` for a key on the device. A profile without an account
  /// has no cap.
  static bool isCapError(Object error) =>
      error is StripeHookRefusal && error.reason == 'song-link-cap' ||
      error is FirebaseFunctionsException &&
          error.details is Map &&
          (error.details as Map)['reason'] == 'song-link-cap';

  /// Whether [sync] would have anything to do at Stripe for [song].
  static bool concerns(
          SongEntry song, SongRequestSettings next, String currency) =>
      !fits(song, next, currency) || song.stripe!.currency == null;

  /// Whether the link of [song] sells exactly this song at its price in
  /// [currency], as far as its record says.
  static bool fits(
          SongEntry song, SongRequestSettings next, String currency) =>
      next.linkChargesPriceOf(song, currency) &&
      song.stripe!.title == song.title;

  /// Makes the links that [next] lacks at Stripe.
  Future<SongLinkSyncOutcome> sync({
    required SongRequestSettings next,
    required String currency,
  }) async {
    var failures = 0;
    var capReached = this.capReached;
    final tooCheap = <String>[];
    var offline = false;
    StripeProblem? keyProblem;
    void failed(Object e) {
      failures++;
      final problem = stripeProblemOf(e);
      if (problem == StripeProblem.offline) offline = true;
      if (problem.needsNewKey) keyProblem = problem;
    }

    final songs = <SongEntry>[];
    for (var song in next.songs) {
      final priceMinor = song.priceMinor ?? next.defaultPriceMinor;
      var stands = fits(song, next, currency);
      if (stands && song.stripe!.currency == null && !offline) {
        try {
          final asked =
              await _requests.linkCurrency(song.stripe!.paymentLinkId);
          if (asked != null) {
            song = song.copyWith(stripe: song.stripe!.inCurrency(asked));
            stands = fits(song, next, currency);
          }
        } catch (e) {
          failed(e);
          songs.add(song);
          continue;
        }
      }
      if (stands) {
        // Not asked about a link without a currency: the next save does.
        if (song.stripe!.currency == null && offline) failures++;
        songs.add(song);
        continue;
      }
      if (offline) {
        failures++;
        songs.add(song);
        continue;
      }
      if (capReached) {
        songs.add(song.copyWith(stripe: null));
        continue;
      }
      try {
        final minted = await _requests.createSongLink(
          songId: song.id,
          title: song.title,
          priceMinor: priceMinor,
          currency: currency,
        );
        try {
          await announce?.call({
            minted.paymentLinkId: (songId: song.id, title: minted.title),
          });
        } catch (_) {
          try {
            await _requests.deactivateSongLink(minted.paymentLinkId);
          } catch (_) {}
          rethrow;
        }
        songs.add(song.copyWith(stripe: minted));
      } catch (e) {
        if (isCapError(e)) {
          capReached = true;
        } else if (e is StripeApiException && e.code == 'amount_too_small') {
          tooCheap.add(song.title);
        } else {
          failed(e);
          songs.add(song);
          continue;
        }
        songs.add(song.copyWith(stripe: null));
      }
    }

    return SongLinkSyncOutcome(
      songs: songs,
      failures: failures,
      capReached: capReached,
      tooCheap: tooCheap,
      offline: offline,
      keyProblem: keyProblem,
    );
  }
}
