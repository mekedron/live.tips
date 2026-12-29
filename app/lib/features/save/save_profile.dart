import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_providers.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../widgets/sign_in_sheet.dart';
import 'saved_profiles_screen.dart';

/// "Save your profile": the sign-in, and what follows it. On the web the page
/// goes to Apple or Google, and `RedirectSignInGate` goes on from there.
///
/// [again] shows the sheet with what went wrong the last time.
Future<void> saveProfile(BuildContext context, WidgetRef ref,
    {bool again = false}) async {
  final guest = ref.read(artistKindProvider) == ArtistKind.guest;
  final auth = ref.read(authControllerProvider.notifier);
  if (!again) auth.forgetError();
  final user = await showSaveSheet(context, link: guest);
  // The sheet has said it. The next one starts without it.
  auth.forgetError();
  if (user == null || !context.mounted) return;
  await profileSignedIn(context, ref, guest: guest);
}

/// The artist is signed in to save the profile.
Future<void> profileSignedIn(BuildContext context, WidgetRef ref,
    {required bool guest}) async {
  final save = ref.read(profileSaveProvider.notifier);
  if (guest) return save.guestSaved();
  final navigator = Navigator.of(context);
  unawaited(save.goOn());
  await navigator.push(savedProfilesRoute());
}
