import 'dart:math';

import 'tip_jar.dart';

/// This device's own notes about a band's Stripe key: small facts that must
/// survive a restart. None of them is a secret.
class StripeDeviceState {
  const StripeDeviceState({
    this.unfitFor,
    this.unfitTold,
    this.reservedId,
    this.reservedOver,
    this.pendingJar,
    this.leavingLinks = const [],
    this.leavingSongs = const {},
    this.leavingName,
    this.oldKeyHint,
    this.connected = false,
    this.staleEndpoints = const [],
    this.caughtUpToMs,
    this.sawWebhook = false,
    this.reportedTo,
    this.reportedLinks = const [],
    this.reportedAtMs,
    this.makingSongLinks = false,
    this.replacedLinks = const [],
  });

  /// The tip link (`plink_…`) the key on this device cannot see. While it is
  /// the band's tip link the app does not use the key.
  final String? unfitFor;

  /// The tip link the artist was already told about on Home, which happens
  /// once.
  final String? unfitTold;

  /// The connection id of a connect that is under way or was interrupted.
  final String? reservedId;

  /// The connection that connect was going to replace.
  final String? reservedOver;

  /// The tip link made for that connect, when it needed a new one.
  final TipJar? pendingJar;

  /// The links of the Stripe account that connect leaves for another one: the
  /// tip link, then those of the songs. Empty when the account stays.
  final List<String> leavingLinks;

  /// The song titles of those links by the link's id.
  final Map<String, String> leavingSongs;

  /// The name on the tip page those links belong to.
  final String? leavingName;

  /// `rk_live_…wxyz` of the key the band used before that connect.
  final String? oldKeyHint;

  /// The server took that connect and this device has its key. What is left is
  /// the account's database, which has not confirmed everything yet.
  final bool connected;

  /// Webhook endpoints of ours that still have to be deleted at Stripe.
  final List<String> staleEndpoints;

  /// Everything paid before this moment has been handed to the server.
  final int? caughtUpToMs;

  /// This device has known a webhook of the band. When the band has none any
  /// more, somebody disconnected it on purpose, and it is not made again.
  final bool sawWebhook;

  /// The connection that knows [reportedLinks], which are links of the band. A
  /// new connection may know none of them.
  final String? reportedTo;
  final List<String> reportedLinks;

  /// When this device last saw that the band's connection knew all its links.
  final int? reportedAtMs;

  /// The songs get their links after a connect, and that is not finished: the
  /// app was closed, or there was no connection.
  final bool makingSongLinks;

  /// Tip links and song links at Stripe that the band is getting rid of, or did
  /// not get after all. Each one goes off as soon as neither the band nor its
  /// fan page uses it.
  final List<String> replacedLinks;

  /// Whether connection [connectionId] knows all of [links].
  bool knows(String? connectionId, Iterable<String> links) =>
      connectionId != null &&
      reportedTo == connectionId &&
      links.every(reportedLinks.contains);

  /// Connection [connectionId] knows [links], and with [all] these are all the
  /// band has at [atMs]. When that is news, tips paid since the connection last
  /// knew all links may have been ignored, so the next catch-up starts there.
  /// It starts with the band when this device cannot tell.
  StripeDeviceState withReported(String connectionId, List<String> links,
      {required int atMs, bool all = true}) {
    final done = caughtUpToMs;
    final since = reportedAtMs;
    return copyWith(
      caughtUpToMs: knows(connectionId, links)
          ? done
          : done == null || since == null
              ? null
              : min(since, done),
      reportedTo: connectionId,
      reportedLinks: links,
      reportedAtMs: all ? atMs : null,
    );
  }

  static const _unset = Object();

  StripeDeviceState copyWith({
    Object? unfitFor = _unset,
    Object? unfitTold = _unset,
    Object? reservedId = _unset,
    Object? reservedOver = _unset,
    Object? pendingJar = _unset,
    List<String>? leavingLinks,
    Map<String, String>? leavingSongs,
    Object? leavingName = _unset,
    Object? oldKeyHint = _unset,
    bool? connected,
    List<String>? staleEndpoints,
    Object? caughtUpToMs = _unset,
    bool? sawWebhook,
    String? reportedTo,
    List<String>? reportedLinks,
    int? reportedAtMs,
    bool? makingSongLinks,
    List<String>? replacedLinks,
  }) =>
      StripeDeviceState(
        unfitFor: unfitFor == _unset ? this.unfitFor : unfitFor as String?,
        unfitTold: unfitTold == _unset ? this.unfitTold : unfitTold as String?,
        reservedId:
            reservedId == _unset ? this.reservedId : reservedId as String?,
        reservedOver: reservedOver == _unset
            ? this.reservedOver
            : reservedOver as String?,
        pendingJar:
            pendingJar == _unset ? this.pendingJar : pendingJar as TipJar?,
        leavingLinks: leavingLinks ?? this.leavingLinks,
        leavingSongs: leavingSongs ?? this.leavingSongs,
        leavingName:
            leavingName == _unset ? this.leavingName : leavingName as String?,
        oldKeyHint:
            oldKeyHint == _unset ? this.oldKeyHint : oldKeyHint as String?,
        connected: connected ?? this.connected,
        staleEndpoints: staleEndpoints ?? this.staleEndpoints,
        caughtUpToMs:
            caughtUpToMs == _unset ? this.caughtUpToMs : caughtUpToMs as int?,
        sawWebhook: sawWebhook ?? this.sawWebhook,
        reportedTo: reportedTo ?? this.reportedTo,
        reportedLinks: reportedLinks ?? this.reportedLinks,
        reportedAtMs: reportedAtMs ?? this.reportedAtMs,
        makingSongLinks: makingSongLinks ?? this.makingSongLinks,
        replacedLinks: replacedLinks ?? this.replacedLinks,
      );

  factory StripeDeviceState.fromJson(Map<String, dynamic> json) =>
      StripeDeviceState(
        unfitFor: json['unfitFor'] as String?,
        unfitTold: json['unfitTold'] as String?,
        reservedId: json['reservedId'] as String?,
        reservedOver: json['reservedOver'] as String?,
        pendingJar: json['pendingJar'] is Map
            ? TipJar.fromJson(
                Map<String, dynamic>.from(json['pendingJar'] as Map))
            : null,
        leavingLinks: [
          for (final id in json['leavingLinks'] as List? ?? const [])
            if (id is String) id,
        ],
        leavingSongs: {
          if (json['leavingSongs'] case final Map songs)
            for (final MapEntry(:key, :value) in songs.entries)
              if (key is String && value is String) key: value,
        },
        leavingName: json['leavingName'] as String?,
        oldKeyHint: json['oldKeyHint'] as String?,
        connected: json['connected'] == true,
        staleEndpoints: [
          for (final id in json['staleEndpoints'] as List? ?? const [])
            if (id is String) id,
        ],
        caughtUpToMs: (json['caughtUpToMs'] as num?)?.toInt(),
        sawWebhook: json['sawWebhook'] == true,
        reportedTo: json['reportedTo'] as String?,
        reportedLinks: [
          for (final id in json['reportedLinks'] as List? ?? const [])
            if (id is String) id,
        ],
        reportedAtMs: (json['reportedAtMs'] as num?)?.toInt(),
        makingSongLinks: json['makingSongLinks'] == true,
        replacedLinks: [
          for (final id in json['replacedLinks'] as List? ?? const [])
            if (id is String) id,
        ],
      );

  Map<String, dynamic> toJson() => {
        'unfitFor': ?unfitFor,
        'unfitTold': ?unfitTold,
        'reservedId': ?reservedId,
        'reservedOver': ?reservedOver,
        'pendingJar': ?pendingJar?.toJson(),
        if (leavingLinks.isNotEmpty) 'leavingLinks': leavingLinks,
        if (leavingSongs.isNotEmpty) 'leavingSongs': leavingSongs,
        'leavingName': ?leavingName,
        'oldKeyHint': ?oldKeyHint,
        if (connected) 'connected': true,
        if (staleEndpoints.isNotEmpty) 'staleEndpoints': staleEndpoints,
        'caughtUpToMs': ?caughtUpToMs,
        if (sawWebhook) 'sawWebhook': true,
        'reportedTo': ?reportedTo,
        if (reportedLinks.isNotEmpty) 'reportedLinks': reportedLinks,
        'reportedAtMs': ?reportedAtMs,
        if (makingSongLinks) 'makingSongLinks': true,
        if (replacedLinks.isNotEmpty) 'replacedLinks': replacedLinks,
      };
}
