import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/deep_links.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// The web bug: `DeepLinks` read `Uri.base` lazily, long after Flutter's URL
/// strategy had normalized the address bar and dropped the `#c=…` fragment the
/// add-device code rides in. Every scanned QR opened the app and did nothing.
///
/// main() now captures the launch URL before anything can touch it and hands
/// it in — this is the seam that makes that testable.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a boot URL with the code in the fragment yields the code', () async {
    const url = 'https://tip.live.tips/link#c=abcdefghijklmnopqrstuv';
    final codes =
        await DeepLinks(bootUrl: url).codes().take(1).toList();

    expect(codes, ['abcdefghijklmnopqrstuv']);
  });

  test('no boot URL yields nothing at all', () async {
    expect(await DeepLinks().codes().isEmpty, isTrue);
  });

  test('a boot URL that is not one of ours yields nothing', () async {
    final codes = await DeepLinks(
      bootUrl: 'https://example.com/link#c=abcdefghijklmnopqrstuv',
    ).codes().toList();

    expect(codes, isEmpty);
  });

  test('a code is handed out once, however often the account changes',
      () async {
    final store = await seededStore();
    var slots = <String, String>{};
    final sessions = AccountSessions(
      defaultHandles: SessionHandles(auth: MockFirebaseAuth()),
      readSlots: () => slots,
      saveSlots: (next) async => slots = next,
      openApp: (_) async => SessionHandles(
          auth: MockFirebaseAuth(mockUser: MockUser(uid: 'uid_1'))),
      closeApp: (_) async {},
    );
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      accountSessionsProvider.overrideWithValue(sessions),
      bootLinkUrlProvider.overrideWithValue(
          'https://tip.live.tips/link#c=abcdefghijklmnopqrstuv'),
    ]);
    addTearDown(container.dispose);
    final codes = <String>[];
    container.listen(deepLinkCodesProvider, (_, next) {
      if (!next.isLoading && next.value != null) codes.add(next.value!);
    });
    await pumpEventQueue();
    expect(codes, ['abcdefghijklmnopqrstuv']);

    final auth = container.read(authControllerProvider.notifier);
    expect(await auth.signInWithCustomToken('token'), isNotNull);
    await pumpEventQueue();
    await auth.signOut();
    await pumpEventQueue();
    expect(codes, hasLength(1));
  });
}
