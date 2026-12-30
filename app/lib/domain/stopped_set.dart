import 'live_session.dart';

/// The payment links a set took card tips through: the band's tip link, and the
/// song each other link requests.
typedef SetLinks = ({
  String paymentLinkId,
  Map<String, ({String songId, String title})> songs,
});

/// A set that ended on this device and is not finished in the account yet.
/// Kept on the device until it is, whatever happens to the internet or the app.
class StoppedSet {
  const StoppedSet({
    required this.uid,
    required this.bandId,
    required this.session,
    required this.led,
    required this.serverKeepsCards,
    this.links,
    this.discarded = false,
  });

  /// The account it belongs to. Two accounts can hold a band with the same id.
  final String uid;
  final String bandId;

  /// With its end.
  final LiveSession session;

  /// This device led the set until that end. Then an earlier end in the account
  /// is wrong: the set played on here.
  final bool led;

  /// The server is the only one to write this band's card tips.
  final bool serverKeepsCards;

  /// Null when this device did not read the set's card tips from Stripe.
  final SetLinks? links;

  /// The artist does not want the set in the history. Its tips stay there one by
  /// one.
  final bool discarded;

  /// The same end without the wish to discard the set.
  StoppedSet get kept => StoppedSet(
        uid: uid,
        bandId: bandId,
        session: session,
        led: led,
        serverKeepsCards: serverKeepsCards,
        links: links,
      );

  /// What may stay on the device after a sign-out.
  StoppedSetNote get note => StoppedSetNote(
        uid: uid,
        bandId: bandId,
        sessionId: session.id,
        startedAt: session.startedAt,
        endedAt: session.endedAt!,
        led: led,
        discarded: discarded,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'bandId': bandId,
        'session': session.toJson(),
        if (discarded) 'discarded': true,
        'led': led,
        'serverKeepsCards': serverKeepsCards,
        if (links case final links?) ...{
          'paymentLinkId': links.paymentLinkId,
          'songLinks': {
            for (final MapEntry(key: link, value: song) in links.songs.entries)
              link: {'songId': song.songId, 'title': song.title},
          },
        },
      };

  /// Null for anything unreadable or without an end.
  static StoppedSet? fromJson(Map<String, dynamic> json) {
    try {
      final session = LiveSession.fromJson(
          Map<String, dynamic>.from(json['session'] as Map));
      if (session.endedAt == null) return null;
      return StoppedSet(
        uid: json['uid'] as String,
        bandId: json['bandId'] as String,
        session: session,
        led: json['led'] == true,
        serverKeepsCards: json['serverKeepsCards'] == true,
        discarded: json['discarded'] == true,
        links: switch (json['paymentLinkId']) {
          final String link => (
              paymentLinkId: link,
              songs: {
                for (final MapEntry(:key, :value)
                    in (json['songLinks'] as Map? ?? const {}).entries)
                  if (value
                      case {
                        'songId': final String songId,
                        'title': final String title,
                      })
                    key as String: (songId: songId, title: title),
              },
            ),
          _ => null,
        },
      );
    } catch (_) {
      return null;
    }
  }
}

/// When a set ended that was stopped on this device, for an account that signed
/// out before the account had heard of it. It stays until the next sign-in, on
/// a device others may use, so it says nothing about fans, songs or the band.
class StoppedSetNote {
  const StoppedSetNote({
    required this.uid,
    required this.bandId,
    required this.sessionId,
    required this.startedAt,
    required this.endedAt,
    required this.led,
    this.discarded = false,
  });

  final String uid;
  final String bandId;
  final String sessionId;
  final DateTime startedAt;
  final DateTime endedAt;

  /// See [StoppedSet.led].
  final bool led;

  /// See [StoppedSet.discarded].
  final bool discarded;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'bandId': bandId,
        'sessionId': sessionId,
        'startedAt': startedAt.millisecondsSinceEpoch,
        'endedAt': endedAt.millisecondsSinceEpoch,
        'led': led,
        if (discarded) 'discarded': true,
      };

  /// Null for anything unreadable.
  static StoppedSetNote? fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'uid': final String uid,
          'bandId': final String bandId,
          'sessionId': final String sessionId,
          'startedAt': final int startedAt,
          'endedAt': final int endedAt,
        }) {
      return StoppedSetNote(
        uid: uid,
        bandId: bandId,
        sessionId: sessionId,
        startedAt: DateTime.fromMillisecondsSinceEpoch(startedAt),
        endedAt: DateTime.fromMillisecondsSinceEpoch(endedAt),
        led: json['led'] == true,
        discarded: json['discarded'] == true,
      );
    }
    return null;
  }
}

/// A copy of [session] that ended at [end], or at its start when that is later.
/// Tips paid after the end are not in it.
LiveSession endSession(LiveSession session, DateTime end) {
  if (end.isBefore(session.startedAt)) end = session.startedAt;
  final kept = [
    for (final tip in session.tips)
      if (!tip.createdAt.isAfter(end)) tip.toJson(),
  ];
  final all = kept.length == session.tips.length;
  final ended = LiveSession.fromJson({
    ...session.toJson(),
    'endedAt': end.millisecondsSinceEpoch,
    'tips': kept,
  })..fx = session.fx;
  all ? ended.applyRollovers() : ended.recountWithFewerTips();
  return ended;
}
