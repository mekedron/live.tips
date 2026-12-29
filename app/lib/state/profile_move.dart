import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// One move of this device's profiles into account [uid].
class ProfileMove {
  ProfileMove(this.uid, this.bandIds);

  final String uid;
  final Set<String> bandIds;

  /// The server has all of them: the ones on this device go now.
  bool confirmed = false;
}

/// The move that runs, and the sentence the artist is owed when its account
/// leaves this device before the server has confirmed everything.
///
/// Whoever says that the account is gone says the sentence, too, in the same
/// message: two messages would wait for each other or push each other away.
/// Counts up when nobody else has anything to say.
class ProfileMoveNotifier extends Notifier<int> {
  ProfileMove? _move;

  @override
  int build() => 0;

  ProfileMove begin(String uid, Set<String> bandIds) =>
      _move = ProfileMove(uid, bandIds);

  /// The move into account [uid], if one runs.
  ProfileMove? running(String uid) => _move?.uid == uid ? _move : null;

  /// Nothing is owed any more for [move].
  void end(ProfileMove move) {
    if (identical(_move, move)) _move = null;
  }

  void tell() => state++;

  /// The text key of the sentence, once. Null when no move was cut off, or none
  /// of its profiles is on this device.
  String? takeKept() {
    final move = _move;
    _move = null;
    if (move == null || move.confirmed) return null;
    final registry = ref.read(localStoreProvider).readAccountsRegistry();
    return switch (move.bandIds.where((id) => registry?.contains(id) ?? false)
        .length) {
      0 => null,
      1 => 'account.profile_upload.kept_signed_out_one',
      _ => 'account.profile_upload.kept_signed_out_many',
    };
  }
}

final profileMoveProvider =
    NotifierProvider<ProfileMoveNotifier, int>(ProfileMoveNotifier.new);
