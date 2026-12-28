/// What stays in the artist's Stripe account after a band let go of it.
class StripeLeftovers {
  const StripeLeftovers({
    required this.bandName,
    this.pageName,
    this.webhook,
    this.links = false,
    this.songs = 0,
    this.livemode = true,
  });

  final String bandName;

  /// The name on the tip page. Stripe lists the tip link under it.
  final String? pageName;

  /// The webhook's address, or its id at Stripe when that is all there is.
  final String? webhook;

  /// The tip link, and the links of this many songs.
  final bool links;
  final int songs;

  /// Where in the dashboard to look.
  final bool livemode;

  bool get isEmpty => webhook == null && !links;
}

/// What the artist did to let go of a band's Stripe account.
enum StripeLeaving { account, profile, disconnect }

/// Goes with a list that was saved before the server was asked, while nobody
/// knows whether it did what it was asked.
class UnconfirmedLeaving {
  const UnconfirmedLeaving(
    this.leaving, {
    required this.bandId,
    this.connectionId,
    this.endpointIds = const [],
    this.linkIds = const [],
    this.atMs,
    this.connectedAtMs,
    this.tipLinkOff = false,
    this.connectingAgain = false,
  });

  final StripeLeaving leaving;

  /// Empty for the try to delete the account as a whole, see
  /// [KeptLeftovers.accountTry].
  final String bandId;

  /// When the server was asked. Null when that was not saved.
  final int? atMs;

  /// Whether that is so long ago that a band the server still has is there to
  /// stay. The server looks every hour for deletions it has not finished.
  bool agedAt(DateTime now) =>
      atMs != null &&
      now.millisecondsSinceEpoch - atMs! >=
          const Duration(days: 1).inMilliseconds;

  /// The band's connection at that time. Another one now means that the artist
  /// has connected Stripe again since.
  final String? connectionId;

  /// Tells apart the connections of a key the server holds, which have no id.
  /// Null for every other band.
  final int? connectedAtMs;

  /// A disconnect stopped after the band's tip link was switched off: fans
  /// cannot pay through it, while the band still counts as connected.
  final bool tipLinkOff;

  /// The artist has gone for a key since, or pressed "Connect". The app does not
  /// finish this disconnect by itself any more, however that ended: only the
  /// artist does, on Home.
  final bool connectingAgain;

  /// What this device's key can still remove at Stripe. Empty without a key.
  final List<String> endpointIds;
  final List<String> linkIds;

  UnconfirmedLeaving copyWith({
    List<String>? endpointIds,
    List<String>? linkIds,
    bool? tipLinkOff,
    bool? connectingAgain,
  }) =>
      UnconfirmedLeaving(
        leaving,
        bandId: bandId,
        connectionId: connectionId,
        endpointIds: endpointIds ?? this.endpointIds,
        linkIds: linkIds ?? this.linkIds,
        atMs: atMs,
        connectedAtMs: connectedAtMs,
        tipLinkOff: tipLinkOff ?? this.tipLinkOff,
        connectingAgain: connectingAgain ?? this.connectingAgain,
      );

  factory UnconfirmedLeaving.fromJson(Map<String, dynamic> json) =>
      UnconfirmedLeaving(
        StripeLeaving.values.byName(json['leaving'] as String),
        bandId: json['bandId'] as String,
        connectionId: json['connectionId'] as String?,
        endpointIds: (json['endpointIds'] as List).cast(),
        linkIds: (json['linkIds'] as List).cast(),
        atMs: (json['atMs'] as num?)?.toInt(),
        connectedAtMs: (json['connectedAtMs'] as num?)?.toInt(),
        tipLinkOff: json['tipLinkOff'] == true,
        connectingAgain: json['connectingAgain'] == true,
      );

  Map<String, dynamic> toJson() => {
        'leaving': leaving.name,
        'bandId': bandId,
        'connectionId': ?connectionId,
        'endpointIds': endpointIds,
        'linkIds': linkIds,
        'atMs': ?atMs,
        'connectedAtMs': ?connectedAtMs,
        if (tipLinkOff) 'tipLinkOff': true,
        if (connectingAgain) 'connectingAgain': true,
      };
}

/// [StripeLeftovers] this device keeps until the artist has read them. No
/// secret is among them.
class KeptLeftovers {
  const KeptLeftovers(this.id, this.left,
      {required this.uid, this.unconfirmed});

  /// The try to delete account [uid], whether or not a band of it has anything
  /// at Stripe. There is nothing in it to show.
  KeptLeftovers.accountTry(String this.uid, {required int atMs})
      : id = 'account:$uid',
        left = const StripeLeftovers(bandName: ''),
        unconfirmed =
            UnconfirmedLeaving(StripeLeaving.account, bandId: '', atMs: atMs);

  /// One id for one webhook with its links, so that a second try replaces what
  /// the first one kept.
  final String id;

  /// The account they belong to. Null when that account is deleted.
  final String? uid;
  final StripeLeftovers left;

  /// Null once it is known that the band let go of its Stripe account.
  final UnconfirmedLeaving? unconfirmed;

  /// See [UnconfirmedLeaving.tipLinkOff]. The link is [id].
  bool get tipLinkOff => unconfirmed?.tipLinkOff ?? false;

  KeptLeftovers withTipLinkOff() => KeptLeftovers(id, left,
      uid: uid, unconfirmed: unconfirmed!.copyWith(tipLinkOff: true));

  /// [linkIds] are being switched on again, the tip link first: they stay at
  /// Stripe if the band lets go after all.
  KeptLeftovers withLinksOn(List<String> linkIds) => KeptLeftovers(
      id,
      StripeLeftovers(
        bandName: left.bandName,
        pageName: left.pageName,
        webhook: left.webhook,
        links: true,
        songs: linkIds.length - 1,
        livemode: left.livemode,
      ),
      uid: uid,
      unconfirmed: unconfirmed!.copyWith(linkIds: linkIds));

  KeptLeftovers withConnectingAgain() => KeptLeftovers(id, left,
      uid: uid, unconfirmed: unconfirmed!.copyWith(connectingAgain: true));

  bool get isAccountTry =>
      unconfirmed?.leaving == StripeLeaving.account &&
      unconfirmed!.bandId.isEmpty;

  KeptLeftovers withoutAccount() => KeptLeftovers(id, left, uid: null);

  factory KeptLeftovers.fromJson(Map<String, dynamic> json) => KeptLeftovers(
        json['id'] as String,
        StripeLeftovers(
          bandName: json['bandName'] as String? ?? '',
          pageName: json['pageName'] as String?,
          webhook: json['webhook'] as String?,
          links: json['links'] == true,
          songs: (json['songs'] as num?)?.toInt() ?? 0,
          livemode: json['livemode'] as bool,
        ),
        uid: json['uid'] as String?,
        unconfirmed: switch (json['unconfirmed']) {
          final Map<String, dynamic> mark => UnconfirmedLeaving.fromJson(mark),
          _ => null,
        },
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'uid': ?uid,
        'bandName': left.bandName,
        'pageName': ?left.pageName,
        'webhook': ?left.webhook,
        'links': left.links,
        'songs': left.songs,
        'livemode': left.livemode,
        'unconfirmed': ?unconfirmed?.toJson(),
      };
}
