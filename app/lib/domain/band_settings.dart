import 'dart:convert';

import 'app_settings.dart';
import 'poster.dart';
import 'song_request_settings.dart';
import 'suggested_amounts.dart';

/// Per-band preferences — everything a band carries with it that isn't a
/// jar or a secret: which URL its QR encodes, its last session goal (minor
/// units of *its* currency), and its poster wording. Device-wide preferences
/// (theme, stage look, poll cadence) stay in [AppSettings].
class BandSettings {
  const BandSettings({
    this.qrMode = QrMode.connected,
    this.lastGoalMinor,
    this.poster = const PosterSettings(),
    this.songRequests = const SongRequestSettings(),
    this.suggestedAmounts,
  });

  /// Which tip URL this band's QR encodes.
  final QrMode qrMode;

  /// Last goal this band used — prefilled next time. Null means that nobody
  /// chose one and no set was played: `AppState.goalMinor` has the usual one,
  /// which is never saved. Saved settings count as a band in use.
  final int? lastGoalMinor;

  /// This band's print-poster theme, captions, and paper size.
  final PosterSettings poster;

  /// This band's song-request library and toggles (issue #64). Lives here —
  /// not on the jar — so it syncs with the profile and works for local
  /// accounts; the jar gets a published copy via `setJarRequests`.
  final SongRequestSettings songRequests;

  /// The band's own amounts for the buttons of its tip page. Null means the
  /// usual ones.
  final SuggestedAmounts? suggestedAmounts;

  static const _unset = Object();

  BandSettings copyWith({
    QrMode? qrMode,
    int? lastGoalMinor,
    PosterSettings? poster,
    SongRequestSettings? songRequests,
    Object? suggestedAmounts = _unset,
  }) =>
      BandSettings(
        qrMode: qrMode ?? this.qrMode,
        lastGoalMinor: lastGoalMinor ?? this.lastGoalMinor,
        poster: poster ?? this.poster,
        songRequests: songRequests ?? this.songRequests,
        suggestedAmounts: suggestedAmounts == _unset
            ? this.suggestedAmounts
            : suggestedAmounts as SuggestedAmounts?,
      );

  Map<String, dynamic> toJson() => {
        'qrMode': qrMode.wire,
        // This one and the amounts also when null: the account's database
        // merges, and a key left out would keep its old value there.
        'lastGoalMinor': lastGoalMinor,
        'poster': poster.toJson(),
        'songRequests': songRequests.toJson(),
        'suggestedAmounts': suggestedAmounts?.toJson(),
      };

  /// The part of [toJson] that differs from [before], for a database that merges
  /// it into what it has. All of it without [before].
  Map<String, dynamic> changesFrom(BandSettings? before) {
    if (before == null) return toJson();
    final changes = _changes(before.toJson(), toJson());
    if (changes.containsKey('songRequests')) {
      final songs = _changes(
          before.songRequests.toJson(), songRequests.toJson());
      // A price is a number in a currency, and requests are switched on for
      // prices in one. Another device may have moved the band to another.
      if (songs.keys.any((key) => key != 'methods')) {
        songs.addAll({'currency': ?songRequests.currency});
      }
      if (songs.containsKey('defaultPriceMinor')) {
        songs.addAll({
          'defaultPriceCurrency': ?songRequests.defaultPriceCurrency,
        });
      }
      changes['songRequests'] = songs;
    }
    return changes;
  }

  static Map<String, dynamic> _changes(
          Map<String, dynamic> before, Map<String, dynamic> now) =>
      {
        for (final MapEntry(:key, :value) in now.entries)
          if (jsonEncode(before[key]) != jsonEncode(value) ||
              !before.containsKey(key))
            key: value,
      };

  factory BandSettings.fromJson(Map<String, dynamic> json) => BandSettings(
        qrMode: QrMode.fromWire(json['qrMode'] as String?),
        lastGoalMinor: (json['lastGoalMinor'] as num?)?.toInt(),
        poster: json['poster'] is Map
            ? PosterSettings.fromJson(
                Map<String, dynamic>.from(json['poster'] as Map),
              )
            : const PosterSettings(),
        songRequests: json['songRequests'] is Map
            ? SongRequestSettings.fromJson(
                Map<String, dynamic>.from(json['songRequests'] as Map),
              )
            : const SongRequestSettings(),
        suggestedAmounts: SuggestedAmounts.fromJson(json['suggestedAmounts']),
      );
}
