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

  /// The end of the move that goes on after a restart. A new one waits for it.
  Future<void> resumed = Future.value();

  /// Nothing is owed any more for [move].
  void end(ProfileMove move) {
    if (identical(_move, move)) _move = null;
  }

  /// Nobody says that account [uid] is gone, because another one is open.
  void endInto(String uid) {
    if (_move?.uid == uid) _move = null;
  }

  void tell() => state++;

  /// The text key of the sentence, once. Null when no move was cut off, or none
  /// of its profiles is on this device. After another device signed this one
  /// out ([revoked]), a sign-in alone ends at once: "Add device" comes first,
  /// and the message it stands in says so.
  String? takeKept({bool revoked = false}) {
    final move = _move;
    _move = null;
    if (move == null || move.confirmed) return null;
    final registry = ref.read(localStoreProvider).readAccountsRegistry();
    final why = revoked ? 'revoked' : 'signed_out';
    return switch (move.bandIds.where((id) => registry?.contains(id) ?? false)
        .length) {
      0 => null,
      1 => 'account.profile_upload.kept_${why}_one',
      _ => 'account.profile_upload.kept_${why}_many',
    };
  }
}

final profileMoveProvider =
    NotifierProvider<ProfileMoveNotifier, int>(ProfileMoveNotifier.new);

/// The account that a move with its window on the screen goes into, or null.
/// Its first profile may arrive during the move, and that alone must not close
/// the pages under the window.
class ProfileMoveWindowNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String uid) => state = uid;

  void close() => state = null;
}

final profileMoveWindowProvider =
    NotifierProvider<ProfileMoveWindowNotifier, String?>(
        ProfileMoveWindowNotifier.new);
