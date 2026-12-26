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

  /// With the webhook [endpoints] the server names, by their ids at Stripe.
  StripeLeftovers withWebhook(List<String> endpoints) => StripeLeftovers(
        bandName: bandName,
        pageName: pageName,
        webhook: endpoints.isEmpty ? webhook : endpoints.join(', '),
        links: links,
        songs: songs,
        livemode: livemode,
      );
}

/// [StripeLeftovers] this device keeps until the artist has read them. No
/// secret is among them.
class KeptLeftovers {
  const KeptLeftovers(this.id, this.left, {required this.uid});

  /// One id for one webhook with its links, so that a second try replaces what
  /// the first one kept.
  final String id;

  /// The account they belong to. Null when that account is deleted.
  final String? uid;
  final StripeLeftovers left;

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
      };
}
