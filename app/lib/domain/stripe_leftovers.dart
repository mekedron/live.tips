import 'tip_jar.dart';

/// A payment link of a band that still takes money.
class StripeLeftLink {
  const StripeLeftLink(this.id, {this.song, this.inAccount = false});

  /// Its id at Stripe, `plink_…`.
  final String id;

  /// The song it was made for. Null for the tip link, empty when nobody knows
  /// the title any more.
  final String? song;

  /// The copy of the band in an account may still use it. Nobody knows, so the
  /// app has left it on.
  final bool inAccount;

  factory StripeLeftLink.fromJson(Map<String, dynamic> json) =>
      StripeLeftLink(json['id'] as String,
          song: json['song'] as String?, inAccount: json['inAccount'] == true);

  Map<String, dynamic> toJson() =>
      {'id': id, 'song': ?song, if (inAccount) 'inAccount': true};
}

/// What stays in the artist's Stripe account after a band let go of it.
class StripeLeftovers {
  const StripeLeftovers({
    required this.bandName,
    this.pageName,
    this.webhook,
    this.webhookIds = const [],
    this.links = false,
    this.songs = 0,
    this.linkList = const [],
    this.livemode = true,
  });

  /// With exactly the links of [linkList].
  StripeLeftovers.listing({
    required this.bandName,
    this.pageName,
    this.webhook,
    this.webhookIds = const [],
    required this.linkList,
    this.livemode = true,
  })  : links = linkList.isNotEmpty,
        songs = linkList.where((link) => link.song != null).length;

  final String bandName;

  /// The name on the tip page. Stripe lists the tip link under it.
  final String? pageName;

  /// The webhook's address, or its id at Stripe when that is all there is.
  final String? webhook;

  /// The ids of [webhook] at Stripe, `we_…`. Empty when not all of them are
  /// known.
  final List<String> webhookIds;

  /// The tip link, and the links of this many songs.
  final bool links;
  final int songs;

  /// The same links one by one. Empty in a list saved by a version that did not
  /// keep them.
  final List<StripeLeftLink> linkList;

  /// Where in the dashboard to look.
  final bool livemode;

  bool get isEmpty => webhook == null && !links;

  /// With the webhook [ids].
  StripeLeftovers withWebhook(String address, List<String> ids) =>
      StripeLeftovers(
        bandName: bandName,
        pageName: pageName,
        webhook: address,
        webhookIds: ids,
        links: links,
        songs: songs,
        linkList: linkList,
        livemode: livemode,
      );

  StripeLeftovers withoutWebhook() => StripeLeftovers(
        bandName: bandName,
        pageName: pageName,
        links: links,
        songs: songs,
        linkList: linkList,
        livemode: livemode,
      );

  StripeLeftovers withWebhookIds(List<String> webhookIds) => StripeLeftovers(
        bandName: bandName,
        pageName: pageName,
        webhook: webhook,
        webhookIds: webhookIds,
        links: links,
        songs: songs,
        linkList: linkList,
        livemode: livemode,
      );

  /// With the links of [linkList] and no other.
  StripeLeftovers withLinks(List<StripeLeftLink> linkList) =>
      StripeLeftovers.listing(
        bandName: bandName,
        pageName: pageName,
        webhook: webhook,
        webhookIds: webhookIds,
        linkList: linkList,
        livemode: livemode,
      );
}

/// What the bands of the open account use at Stripe right now. An artist who
/// switches that off gets no more tips.
class StripeInUse {
  const StripeInUse({
    this.links = const {},
    this.webhooks = const {},
    this.songLinks = false,
  });

  /// Tip links and song links by their id.
  final Set<String> links;

  /// Webhooks by their id and by their address.
  final Set<String> webhooks;

  /// Any band has links for its songs. Next to those, nobody can tell the old
  /// ones of a list without ids.
  final bool songLinks;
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
    this.newLink,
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

  /// Only in a note of an earlier version, about a band that had not moved. It
  /// has no [connectionId].
  final int? connectedAtMs;

  /// A disconnect stopped after the band's tip link was switched off: fans
  /// cannot pay through it, while the band still counts as connected.
  final bool tipLinkOff;

  /// The artist has gone for a key since, or pressed "Connect". The app does not
  /// finish this disconnect by itself any more, however that ended: only the
  /// artist does, on Home.
  final bool connectingAgain;

  /// The band goes on with a key of another Stripe account and this tip link. A
  /// version that does not know this takes it for a disconnect, and shows the
  /// list as soon as the band has another tip link.
  final TipJar? newLink;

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
        newLink: newLink,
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
        newLink: switch (json['newLink']) {
          final Map<String, dynamic> link => TipJar.fromJson(link),
          _ => null,
        },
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
        'newLink': ?newLink?.toJson(),
      };
}

/// Tells the lists on a device apart. An account and the profile without one can
/// have the same tip link, and each has a list of its own then.
typedef LeftoversKey = ({String? uid, String id});

/// [StripeLeftovers] this device keeps until the artist has read them. No
/// secret is among them.
class KeptLeftovers {
  const KeptLeftovers(this.id, this.left,
      {required this.uid, this.unconfirmed, this.later = false});

  /// The try to delete account [uid], whether or not a band of it has anything
  /// at Stripe. There is nothing in it to show.
  KeptLeftovers.accountTry(String this.uid, {required int atMs})
      : id = 'account:$uid',
        left = const StripeLeftovers(bandName: ''),
        later = false,
        unconfirmed =
            UnconfirmedLeaving(StripeLeaving.account, bandId: '', atMs: atMs);

  /// One id for one webhook with its links, so that a second try replaces what
  /// the first one kept.
  final String id;

  LeftoversKey get key => (uid: uid, id: id);

  /// The account they belong to. Null when that account is deleted, or when the
  /// band was in the profile without an account.
  final String? uid;
  final StripeLeftovers left;

  /// Null once it is known that the band let go of its Stripe account.
  final UnconfirmedLeaving? unconfirmed;

  /// The artist has seen the list and left it for later: it opens only when
  /// they ask for it.
  final bool later;

  /// The id of the tip link, when it is still to be switched off. A list
  /// without [StripeLeftovers.linkList] has it as its own id, unless that is
  /// something else.
  String? get tipLinkId {
    if (!left.links) return null;
    return left.linkList.isEmpty
        ? (id.startsWith('plink_') ? id : null)
        : left.linkList.where((link) => link.song == null).firstOrNull?.id;
  }

  /// Without the links the account may use, or with no others.
  KeptLeftovers get surelyOld => _where((link) => !link.inAccount);
  KeptLeftovers get maybeInAccount => left.linkList.isEmpty
      ? KeptLeftovers(id, left.withLinks(const []), uid: uid)
      : _where((link) => link.inAccount);

  KeptLeftovers _where(bool Function(StripeLeftLink link) test) =>
      left.linkList.every(test)
          ? this
          : KeptLeftovers(
              id, left.withLinks([...left.linkList.where(test)]),
              uid: uid, unconfirmed: unconfirmed, later: later);

  /// The ids of the webhook, also from a list that has them as its address.
  List<String> get webhookIds {
    if (left.webhookIds.isNotEmpty) return left.webhookIds;
    final parts = left.webhook?.split(', ') ?? const <String>[];
    return parts.every((part) => part.startsWith('we_')) ? parts : const [];
  }

  /// Without what the artist's bands work with again. It is only left out for
  /// now: what [used] says comes from this device's memory.
  KeptLeftovers without(StripeInUse used) {
    var next = left;
    final hooks = [
      for (final id in webhookIds)
        if (!used.webhooks.contains(id)) id,
    ];
    if (used.webhooks.contains(left.webhook) ||
        hooks.isEmpty && webhookIds.isNotEmpty) {
      next = next.withoutWebhook();
    } else if (hooks.length < webhookIds.length) {
      next = next.withWebhookIds(hooks);
    }
    if (next.linkList.any((link) => used.links.contains(link.id))) {
      next = next.withLinks([
        for (final link in next.linkList)
          if (!used.links.contains(link.id)) link,
      ]);
    } else if (next.links &&
        next.linkList.isEmpty &&
        used.links.contains(id)) {
      next = next.withLinks(const []);
    }
    return identical(next, left)
        ? this
        : KeptLeftovers(id, next,
            uid: uid, unconfirmed: unconfirmed, later: later);
  }

  KeptLeftovers forLater() => KeptLeftovers(id, left,
      uid: uid, unconfirmed: unconfirmed, later: true);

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

  KeptLeftovers withoutAccount() =>
      KeptLeftovers(id, left, uid: null, later: later);

  factory KeptLeftovers.fromJson(Map<String, dynamic> json) => KeptLeftovers(
        json['id'] as String,
        StripeLeftovers(
          bandName: json['bandName'] as String? ?? '',
          pageName: json['pageName'] as String?,
          webhook: json['webhook'] as String?,
          webhookIds: [
            for (final id in json['webhookIds'] as List? ?? const [])
              id as String,
          ],
          links: json['links'] == true,
          songs: (json['songs'] as num?)?.toInt() ?? 0,
          linkList: [
            for (final link in json['linkList'] as List? ?? const [])
              StripeLeftLink.fromJson(link as Map<String, dynamic>),
          ],
          livemode: json['livemode'] as bool,
        ),
        uid: json['uid'] as String?,
        unconfirmed: switch (json['unconfirmed']) {
          final Map<String, dynamic> mark => UnconfirmedLeaving.fromJson(mark),
          _ => null,
        },
        later: json['later'] == true,
      );

  /// The version before this one reads every key but the last three, and does
  /// not mind those.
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
        if (left.webhookIds.isNotEmpty) 'webhookIds': left.webhookIds,
        if (left.linkList.isNotEmpty)
          'linkList': [for (final link in left.linkList) link.toJson()],
        if (later) 'later': true,
      };
}
