import 'dart:convert';

import 'package:crypto/crypto.dart';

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
    this.terms,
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

  /// The version of the terms the artist accepted with this sign-in.
  final String? terms;

  ProfileSaveRecord copyWith(
          {SaveStep? step, List<String>? sent, List<String>? only}) =>
      ProfileSaveRecord(
        uid: uid,
        step: step ?? this.step,
        only: only ?? this.only,
        known: known,
        sent: sent ?? this.sent,
        terms: terms,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'step': step.name,
        if (only != null) 'only': only,
        'known': known,
        'sent': sent,
        'terms': ?terms,
      };

  static ProfileSaveRecord fromJson(Map<String, dynamic> json) =>
      ProfileSaveRecord(
        uid: json['uid'] as String,
        step: SaveStep.values.asNameMap()[json['step']] ?? SaveStep.look,
        only: json['only'] == null ? null : [...json['only'] as List],
        known: json['known'] == true,
        sent: [...json['sent'] as List? ?? const []],
        terms: json['terms'] as String?,
      );
}

/// What this phone has sent of one of its profiles to account [uid]. It tells a
/// change made on this phone from one made on another, and something removed
/// here from something that was never here. It goes before the phone's copy
/// does, so that an emptied phone never empties the account.
class SentProfile {
  const SentProfile({
    required this.uid,
    this.arrived = false,
    this.fields = const {},
    this.changedAt = const {},
    this.items = const {},
  });

  /// More of them only matter when several tries in a row got no answer.
  static const _kept = 5;

  final String uid;

  /// Whether the account has confirmed the profile. When it is not there after
  /// that, it was deleted on another phone.
  final bool arrived;

  /// The [mark] of every value sent, by field and newest last. More than one,
  /// because the answer to a try can get lost.
  final Map<String, List<String>> fields;

  /// When a field was last changed on this phone, in ms.
  final Map<String, int> changedAt;

  /// The sets and tips the account has confirmed.
  final Set<String> items;

  /// Short, and the same for the same content whatever the order of the keys.
  /// Empty for a value that is not there.
  static String mark(Object? value) => value == null
      ? ''
      : sha256
          .convert(utf8.encode(jsonEncode(_sorted(value))))
          .toString()
          .substring(0, 16);

  static Object? _sorted(Object? value) => switch (value) {
        Map() => {
            for (final key in value.keys.cast<String>().toList()..sort())
              key: _sorted(value[key]),
          },
        List() => [for (final item in value) _sorted(item)],
        // The server may answer 5 for 5.0.
        double() when value == value.truncateToDouble() => value.toInt(),
        _ => value,
      };

  SentProfile sending(Map<String, String> marks) => _with(fields: {
        for (final MapEntry(:key, :value) in marks.entries)
          key: [
            for (final old in fields[key] ?? const <String>[])
              if (old != value) old,
            value,
          ].reversed.take(_kept).toList().reversed.toList(),
      });

  /// The older values go: whoever sets one of them again now is another phone.
  SentProfile confirmed([Iterable<String> more = const []]) => _with(
        arrived: true,
        fields: fields.map((key, marks) => MapEntry(key, [marks.last])),
        items: {...items, ...more},
      );

  SentProfile changed(Iterable<String> names, int nowMs) => _with(
      changedAt: {...changedAt, for (final name in names) name: nowMs});

  SentProfile _with({
    bool? arrived,
    Map<String, List<String>>? fields,
    Map<String, int>? changedAt,
    Set<String>? items,
  }) =>
      SentProfile(
        uid: uid,
        arrived: arrived ?? this.arrived,
        fields: fields ?? this.fields,
        changedAt: changedAt ?? this.changedAt,
        items: items ?? this.items,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'arrived': arrived,
        'fields': fields,
        'changedAt': changedAt,
        'items': [...items],
      };

  static SentProfile fromJson(Map<String, dynamic> json) => SentProfile(
        uid: json['uid'] as String,
        arrived: json['arrived'] == true,
        fields: {
          for (final MapEntry(:key, :value) in (json['fields'] as Map).entries)
            key as String: [...value as List],
        },
        changedAt: {...(json['changedAt'] as Map).cast<String, int>()},
        items: {...(json['items'] as List).cast<String>()},
      );
}
