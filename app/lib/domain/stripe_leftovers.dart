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

  StripeLeftovers withWebhook(String address) => StripeLeftovers(
        bandName: bandName,
        pageName: pageName,
        webhook: address,
        links: links,
        songs: songs,
        livemode: livemode,
      );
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
  /// has connected Stripe again since. Empty for one of an earlier version,
  /// null when there was none.
  final String? connectionId;

  /// What this device's key can still remove at Stripe. Empty without a key.
  final List<String> endpointIds;
  final List<String> linkIds;

  factory UnconfirmedLeaving.fromJson(Map<String, dynamic> json) =>
      UnconfirmedLeaving(
        StripeLeaving.values.byName(json['leaving'] as String),
        bandId: json['bandId'] as String,
        connectionId: json['connectionId'] as String?,
        endpointIds: (json['endpointIds'] as List).cast(),
        linkIds: (json['linkIds'] as List).cast(),
        atMs: (json['atMs'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'leaving': leaving.name,
        'bandId': bandId,
        'connectionId': ?connectionId,
        'endpointIds': endpointIds,
        'linkIds': linkIds,
        'atMs': ?atMs,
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
