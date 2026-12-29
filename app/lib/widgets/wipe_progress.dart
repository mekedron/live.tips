import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/venue_providers.dart';

/// Wipes this device ([DeviceKindNotifier.wipeDevice]) behind a spinner that
/// takes every tap: without internet it lasts some seconds, and nothing may
/// start meanwhile, a sign-in above all.
Future<void> wipeDeviceBehindProgress(
    BuildContext context, WidgetRef ref) async {
  // Taken now: the wipe can close the page that asked for it.
  final navigator = Navigator.of(context, rootNavigator: true);
  final device = ref.read(deviceKindProvider.notifier);
  final progress = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  unawaited(navigator.push(progress));
  try {
    await device.wipeDevice();
  } finally {
    if (progress.isActive) navigator.removeRoute(progress);
  }
}
