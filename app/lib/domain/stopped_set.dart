import 'live_session.dart';

/// A set that ended on this device and is not finished in the account yet.
/// Kept on the device until it is, whatever happens to the internet or the app.
class StoppedSet {
  const StoppedSet({
    required this.uid,
    required this.bandId,
    required this.session,
    required this.led,
    required this.serverKeepsCards,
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

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'bandId': bandId,
        'session': session.toJson(),
        'led': led,
        'serverKeepsCards': serverKeepsCards,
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
      );
    } catch (_) {
      return null;
    }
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
  return LiveSession.fromJson({
    ...session.toJson(),
    'endedAt': end.millisecondsSinceEpoch,
    'tips': kept,
    // Counted again when something is missing.
    if (!all) ...{'bankedMinor': 0, 'bankedJars': 0},
  })
    ..fx = session.fx
    ..applyRollovers();
}
