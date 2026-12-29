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
    this.reservedEndpoint,
    this.reservedJar,
    this.pendingJar,
    this.leavingLinks = const [],
    this.leavingSongs = const {},
    this.leavingName,
    this.oldKeyHint,
    this.taken = false,
    this.connected = false,
    this.linkSaved = false,
    this.givenUp = false,
    this.staleEndpoints = const [],
    this.leftWebhook,
    this.caughtUpToMs,
    this.sawWebhook = false,
    this.reportedTo,
    this.reportedLinks = const [],
    this.reportedAtMs,
    this.makingSongLinks = false,
    this.setupLeft = false,
    this.replacedLinks = const [],
  });

  /// The tip link (`plink_…`) the key on this device cannot see. While it is
  /// the band's tip link the app does not use the key.
  final String? unfitFor;

  /// The tip link the artist was already told about on Home, which happens
  /// once.
  final String? unfitTold;

  /// The connection id of a connect that is under way or was interrupted. Its
  /// webhook is at Stripe, unless the app never heard an answer.
  final String? reservedId;

  /// The connection that connect was going to replace.
  final String? reservedOver;

  /// The webhook made for that connect, by its id at Stripe.
  final String? reservedEndpoint;

  /// The tip link [reservedId] is for. The webhook is in the Stripe account of
  /// that link, wherever the band is now.
  final TipJar? reservedJar;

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

  /// The server took that connect. This device may still have the old key, and
  /// with it the only means to switch [leavingLinks] off.
  final bool taken;

  /// The server took that connect and this device has its key. What is left is
  /// the account's database, which has not confirmed everything yet.
  final bool connected;

  /// With [taken]: the database has confirmed [pendingJar], so the artist's
  /// other devices know that link, too.
  final bool linkSaved;

  /// This device has given that connect up. What it made at Stripe is being
  /// removed, and only the artist can go on with it, by connecting again.
  final bool givenUp;

  /// Webhook endpoints of ours that still have to be deleted at Stripe.
  final List<String> staleEndpoints;

  /// The address of the webhook the band had when this device began to leave
  /// it. When that broke off after the server let go of the connection, nobody
  /// else knows it any more.
  final String? leftWebhook;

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

  /// The artist left the setup of the tip link without making one. The app does
  /// not open it again by itself.
  final bool setupLeft;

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
    Object? reservedEndpoint = _unset,
    Object? reservedJar = _unset,
    Object? pendingJar = _unset,
    List<String>? leavingLinks,
    Map<String, String>? leavingSongs,
    Object? leavingName = _unset,
    Object? oldKeyHint = _unset,
    bool? taken,
    bool? connected,
    bool? linkSaved,
    bool? givenUp,
    List<String>? staleEndpoints,
    Object? leftWebhook = _unset,
    Object? caughtUpToMs = _unset,
    bool? sawWebhook,
    String? reportedTo,
    List<String>? reportedLinks,
    int? reportedAtMs,
    bool? makingSongLinks,
    bool? setupLeft,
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
        reservedEndpoint: reservedEndpoint == _unset
            ? this.reservedEndpoint
            : reservedEndpoint as String?,
        reservedJar:
            reservedJar == _unset ? this.reservedJar : reservedJar as TipJar?,
        pendingJar:
            pendingJar == _unset ? this.pendingJar : pendingJar as TipJar?,
        leavingLinks: leavingLinks ?? this.leavingLinks,
        leavingSongs: leavingSongs ?? this.leavingSongs,
        leavingName:
            leavingName == _unset ? this.leavingName : leavingName as String?,
        oldKeyHint:
            oldKeyHint == _unset ? this.oldKeyHint : oldKeyHint as String?,
        taken: taken ?? this.taken,
        connected: connected ?? this.connected,
        linkSaved: linkSaved ?? this.linkSaved,
        givenUp: givenUp ?? this.givenUp,
        staleEndpoints: staleEndpoints ?? this.staleEndpoints,
        leftWebhook:
            leftWebhook == _unset ? this.leftWebhook : leftWebhook as String?,
        caughtUpToMs:
            caughtUpToMs == _unset ? this.caughtUpToMs : caughtUpToMs as int?,
        sawWebhook: sawWebhook ?? this.sawWebhook,
        reportedTo: reportedTo ?? this.reportedTo,
        reportedLinks: reportedLinks ?? this.reportedLinks,
        reportedAtMs: reportedAtMs ?? this.reportedAtMs,
        makingSongLinks: makingSongLinks ?? this.makingSongLinks,
        setupLeft: setupLeft ?? this.setupLeft,
        replacedLinks: replacedLinks ?? this.replacedLinks,
      );

  factory StripeDeviceState.fromJson(Map<String, dynamic> json) =>
      StripeDeviceState(
        unfitFor: json['unfitFor'] as String?,
        unfitTold: json['unfitTold'] as String?,
        reservedId: json['reservedId'] as String?,
        reservedOver: json['reservedOver'] as String?,
        reservedEndpoint: json['reservedEndpoint'] as String?,
        reservedJar: _jar(json['reservedJar']),
        pendingJar: _jar(json['pendingJar']),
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
        taken: json['taken'] == true || json['connected'] == true,
        connected: json['connected'] == true,
        linkSaved: json['linkSaved'] == true,
        givenUp: json['givenUp'] == true,
        staleEndpoints: [
          for (final id in json['staleEndpoints'] as List? ?? const [])
            if (id is String) id,
        ],
        leftWebhook: json['leftWebhook'] as String?,
        caughtUpToMs: (json['caughtUpToMs'] as num?)?.toInt(),
        sawWebhook: json['sawWebhook'] == true,
        reportedTo: json['reportedTo'] as String?,
        reportedLinks: [
          for (final id in json['reportedLinks'] as List? ?? const [])
            if (id is String) id,
        ],
        reportedAtMs: (json['reportedAtMs'] as num?)?.toInt(),
        makingSongLinks: json['makingSongLinks'] == true,
        setupLeft: json['setupLeft'] == true,
        replacedLinks: [
          for (final id in json['replacedLinks'] as List? ?? const [])
            if (id is String) id,
        ],
      );

  static TipJar? _jar(Object? json) =>
      json is Map ? TipJar.fromJson(Map<String, dynamic>.from(json)) : null;

  Map<String, dynamic> toJson() => {
        'unfitFor': ?unfitFor,
        'unfitTold': ?unfitTold,
        'reservedId': ?reservedId,
        'reservedOver': ?reservedOver,
        'reservedEndpoint': ?reservedEndpoint,
        'reservedJar': ?reservedJar?.toJson(),
        'pendingJar': ?pendingJar?.toJson(),
        if (leavingLinks.isNotEmpty) 'leavingLinks': leavingLinks,
        if (leavingSongs.isNotEmpty) 'leavingSongs': leavingSongs,
        'leavingName': ?leavingName,
        'oldKeyHint': ?oldKeyHint,
        if (taken) 'taken': true,
        if (connected) 'connected': true,
        if (linkSaved) 'linkSaved': true,
        if (givenUp) 'givenUp': true,
        if (staleEndpoints.isNotEmpty) 'staleEndpoints': staleEndpoints,
        'leftWebhook': ?leftWebhook,
        'caughtUpToMs': ?caughtUpToMs,
        if (sawWebhook) 'sawWebhook': true,
        'reportedTo': ?reportedTo,
        if (reportedLinks.isNotEmpty) 'reportedLinks': reportedLinks,
        'reportedAtMs': ?reportedAtMs,
        if (makingSongLinks) 'makingSongLinks': true,
        if (setupLeft) 'setupLeft': true,
        if (replacedLinks.isNotEmpty) 'replacedLinks': replacedLinks,
      };
}
