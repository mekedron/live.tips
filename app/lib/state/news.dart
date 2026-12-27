import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../data/local_store.dart';
import '../domain/device_kind.dart';
import '../domain/news.dart';
import '../domain/news_entries.g.dart';
import 'auth_providers.dart';
import 'live_session_controller.dart';
import 'providers.dart';
import 'stripe_move.dart';
import 'venue_providers.dart';

/// Every entry this build ships, newest first. A seam for tests.
final shippedNewsProvider = Provider<List<NewsEntry>>((ref) => kNews);

/// The entries that are out: news of the key move waits for its switch.
final newsEntriesProvider = Provider<List<NewsEntry>>((ref) {
  final moving = ref.watch(stripeMoveEndsProvider) != null;
  return [
    for (final e in ref.watch(shippedNewsProvider))
      if (moving || !e.withKeyMove) e,
  ];
});

/// What this device remembers about the news, by entry id. It never leaves the
/// device.
///
/// A device that holds no profile and no account has nobody the past could be
/// news to, so every entry of the build is [NewsMark.skipped] there. RootGate
/// keeps this alive from the first frame: by the time a new artist has made a
/// profile, that decision has to be taken.
class NewsMarksNotifier extends Notifier<Map<String, NewsMark>> {
  @override
  Map<String, NewsMark> build() {
    final local = ref.read(localStoreProvider);
    final entries = ref.watch(newsEntriesProvider);
    final marks = local.readNewsMarks();
    if (!_nobodyHere(local)) return marks;
    final skipped = {
      for (final e in entries) e.id: NewsMark.skipped,
      ...marks,
    };
    if (skipped.length != marks.length) unawaited(_save(skipped));
    return skipped;
  }

  static bool _nobodyHere(LocalStore local) =>
      (local.readAccountsRegistry()?.accounts.isEmpty ?? true) &&
      !(local.readAccountsDirectory()?.accounts.any((a) => !a.isLocal) ??
          false);

  /// The dialog was closed with [entries] in it. Ordinary ones were complete
  /// there; an important one is read only on its own page.
  void markShown(Iterable<NewsEntry> entries) => _mark({
        for (final e in entries)
          e.id: e.important ? NewsMark.shown : NewsMark.read,
      });

  void markRead(NewsEntry entry) => _mark({entry.id: NewsMark.read});

  void _mark(Map<String, NewsMark> marks) {
    final next = {...state};
    for (final MapEntry(key: id, value: mark) in marks.entries) {
      // Never backwards: what was read or skipped stays so.
      if ((next[id]?.index ?? -1) < mark.index) next[id] = mark;
    }
    if (mapEquals(next, state)) return;
    state = next;
    unawaited(_save(next));
  }

  Future<void> _save(Map<String, NewsMark> marks) async {
    try {
      await ref.read(localStoreProvider).saveNewsMarks(marks);
    } catch (e) {
      debugPrint('news marks not saved: $e');
    }
  }
}

final newsMarksProvider =
    NotifierProvider<NewsMarksNotifier, Map<String, NewsMark>>(
        NewsMarksNotifier.new);

// The three lists below watch the base state directly, never each other or a
// shared derived provider: the shell that shows them comes and goes, and a
// chain that went stale in between would notify itself in the middle of the
// build that brings the shell back.

/// Everything that is true about the artist, for entries that address some.
Set<NewsAudience> _audience(Ref ref) {
  final (:demo, :stripe, :onServer) = ref.watch(appStateProvider.select((s) =>
      (demo: s.demo, stripe: s.hasStripe, onServer: s.stripeOnServer)));
  final account =
      ref.watch(accountsDirectoryProvider.select((d) => !d.active.isLocal));
  return {
    if (stripe && !demo) NewsAudience.stripe,
    if (account && !demo) NewsAudience.account,
    if (onServer && !demo) NewsAudience.stripeOnServer,
  };
}

/// The entries that concern the artist.
List<NewsEntry> _concerning(Ref ref) {
  final audience = _audience(ref);
  return [
    for (final e in ref.watch(newsEntriesProvider))
      if (audience.containsAll(e.audience)) e,
  ];
}

/// Whether news may come up on its own at all: an artist's own device with a
/// profile open. A shared device is in somebody else's hands, the demo has no
/// artist, and mid-switch nobody knows yet whom an entry would address.
bool _addressable(Ref ref) {
  final kind = ref.watch(deviceKindProvider);
  final open = ref.watch(appStateProvider
      .select((s) => !s.demo && !s.switching && s.accountId.isNotEmpty));
  return open && kind != DeviceKind.venue && kind != DeviceKind.demo;
}

/// What the dialog owes the artist: important entries first, then newest
/// first.
final dueNewsProvider = Provider<List<NewsEntry>>((ref) {
  if (!_addressable(ref)) return const [];
  final marks = ref.watch(newsMarksProvider);
  final due = _concerning(ref).where((e) => marks[e.id] == null);
  return [
    ...due.where((e) => e.important),
    ...due.where((e) => !e.important),
  ];
});

/// Important entries whose page the artist has not opened. They carry the dot
/// on Settings and the card at its top.
final unreadImportantNewsProvider = Provider<List<NewsEntry>>((ref) {
  if (!_addressable(ref)) return const [];
  final marks = ref.watch(newsMarksProvider);
  return [
    for (final e in _concerning(ref))
      if (e.important &&
          (marks[e.id] == null || marks[e.id] == NewsMark.shown))
        e,
  ];
});

/// The full list: what concerns the artist, and whatever they have read, also
/// when it no longer concerns them.
final newsListProvider = Provider<List<NewsEntry>>((ref) {
  final marks = ref.watch(newsMarksProvider);
  final concerning = _concerning(ref);
  return [
    for (final e in ref.watch(newsEntriesProvider))
      if (concerning.contains(e) || marks[e.id] == NewsMark.read) e,
  ];
});

/// Whether [entry]'s button has a profile to act on. It goes when the entry no
/// longer concerns the artist.
final newsActionableProvider =
    Provider.family<bool, NewsEntry>((ref, entry) {
  final open = ref.watch(
      appStateProvider.select((s) => !s.demo && s.accountId.isNotEmpty));
  return entry.action != null && open && _concerning(ref).contains(entry);
});

/// Whether a set is on: running on this device, left unfinished on it, or
/// running on another device of the account. News waits for all three. A set
/// that crashed over there is not on: see [liveBandId]. [get] is a widget's
/// `ref.watch` or `ref.read`.
bool newsWaitsForSet(T Function<T>(ProviderListenable<T>) get) {
  final here = get(liveSessionProvider.select((s) => s != null));
  final unfinished = get(storedSessionProvider.select((s) => s != null));
  // The base state, not liveBandIdProvider: see the note on the lists above.
  final elsewhere = get(activeSessionProvider
      .select((s) => s.isLoading || liveBandId(s.value) != null));
  return here || unfinished || elsewhere;
}

/// True once this start of the app has had its interruption: the terms notice
/// or the news itself. What is still unread comes with a later start, never as
/// a second dialog.
class NewsHeldNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void hold() => state = true;
}

final newsHeldProvider =
    NotifierProvider<NewsHeldNotifier, bool>(NewsHeldNotifier.new);
