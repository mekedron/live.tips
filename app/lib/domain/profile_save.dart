/// How far "Save your profile" has come. Kept on the phone, so that a restart
/// goes on where it stopped.
enum SaveStep {
  /// Signed in. The app does not know yet whether that account has profiles.
  look,

  /// The profiles of the phone are on their way into the account.
  move,

  /// The account has everything. Only the copies on the phone still have to go,
  /// and nothing may be sent again: the account's profile may be in use by now.
  clear,
}

/// The one "Save your profile" that is under way on this phone.
class ProfileSaveRecord {
  const ProfileSaveRecord({
    required this.uid,
    this.step = SaveStep.look,
    this.only,
    this.known = false,
    this.sent = const [],
  });

  /// The account the artist signed in to.
  final String uid;
  final SaveStep step;

  /// The profiles to move, or null for every one on the phone. "Add it" names
  /// one, and leaves the artist in the profile that is open.
  final List<String>? only;

  /// Whether this phone was signed in to [uid] before. Then "Back" must not
  /// sign it out.
  final bool known;

  /// The profiles that may be in the account already. One that is deleted on
  /// the phone meanwhile has to go from there, too.
  final List<String> sent;

  ProfileSaveRecord copyWith({SaveStep? step, List<String>? sent}) =>
      ProfileSaveRecord(
        uid: uid,
        step: step ?? this.step,
        only: only,
        known: known,
        sent: sent ?? this.sent,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'step': step.name,
        if (only != null) 'only': only,
        'known': known,
        'sent': sent,
      };

  static ProfileSaveRecord fromJson(Map<String, dynamic> json) =>
      ProfileSaveRecord(
        uid: json['uid'] as String,
        step: SaveStep.values.asNameMap()[json['step']] ?? SaveStep.look,
        only: json['only'] == null ? null : [...json['only'] as List],
        known: json['known'] == true,
        sent: [...json['sent'] as List? ?? const []],
      );
}
