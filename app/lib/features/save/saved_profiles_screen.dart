import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/repository/account_data_repository.dart';
import '../../domain/band_account.dart';
import '../../l10n/app_localizations.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../first_start/start_widgets.dart';

Route<void> savedProfilesRoute() =>
    MaterialPageRoute<void>(builder: (_) => const SavedProfilesScreen());

/// Where the profiles on this phone are read from, whichever account is open.
AccountDataRepository phonesOwnProfiles(WidgetRef ref) => LocalStoreRepository(
    ref.read(localStoreProvider), () => ref.read(secureStoreProvider));

/// After the sign-in of "Save your profile": looks which profiles the sign-in
/// has. With none it closes by itself, and the profile of the phone is saved.
/// Otherwise the artist says which one to go on with.
class SavedProfilesScreen extends ConsumerStatefulWidget {
  const SavedProfilesScreen({super.key});

  @override
  ConsumerState<SavedProfilesScreen> createState() =>
      _SavedProfilesScreenState();
}

class _SavedProfilesScreenState extends ConsumerState<SavedProfilesScreen> {
  /// The profile that is opening.
  String? _opening;
  OpenSaved? _failure;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // The answer can be there before the page is.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_belongs(ref.read(profileSaveProvider))) _leave();
    });
  }

  /// Whether the page still has something to say.
  static bool _belongs(ProfileSave? save) =>
      save != null &&
      !save.decided &&
      switch (save.phase) {
        SavePhase.looking || SavePhase.asking || SavePhase.offline => true,
        _ => false,
      };

  void _leave() {
    if (_leaving || _opening != null || !mounted) return;
    _leaving = true;
    // It may be covered. Only this page goes.
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    if (route == null) return;
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  Future<void> _open(String id) async {
    if (_opening != null) return;
    setState(() {
      _opening = id;
      _failure = null;
    });
    final navigator = Navigator.of(context);
    final result = await ref.read(profileSaveProvider.notifier).open(id);
    if (!mounted) return;
    if (result == OpenSaved.opened) {
      return navigator.popUntil((route) => route.isFirst);
    }
    setState(() {
      _opening = null;
      _failure = result;
    });
    if (!_belongs(ref.read(profileSaveProvider))) _leave();
  }

  void _add() => unawaited(ref.read(profileSaveProvider.notifier).addToo());

  void _back() {
    if (_opening != null) return;
    if (ref.read(profileSaveProvider)?.phase == SavePhase.asking) {
      unawaited(ref.read(profileSaveProvider.notifier).undo());
    } else {
      _leave();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(profileSaveProvider, (_, save) {
      if (!_belongs(save)) _leave();
    });
    final save = ref.watch(profileSaveProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: switch (save?.phase) {
        SavePhase.asking => _question(save!),
        SavePhase.offline => _offline(),
        SavePhase.looking when _opening == null => _looking(),
        // While a profile opens, and while the page closes.
        _ => _last != null ? _question(_last!) : _looking(),
      },
    );
  }

  /// The question stays on the screen while a profile opens or the page closes.
  ProfileSave? _last;

  Widget _looking() => Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(strokeWidth: 3.5),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: BoldText(
                    context.s.t('start.have.looking'),
                    color: context.lt.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _offline() {
    final s = context.s;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const StartBadge(Icons.wifi_off_rounded),
                            const SizedBox(height: 16),
                            StartHeading(s.t('start.have.offline'),
                                centered: true),
                            StartLead(s.t('start.have.offline_body'),
                                centered: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                  StartTextButton(
                      label: s.t('start.have.later'), onPressed: _leave),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _question(ProfileSave save) {
    _last = save;
    return save.found.length == 1 ? _one(save) : _several(save);
  }

  Widget _one(ProfileSave save) {
    final s = context.s;
    final saved = save.found.single;
    final title = saved.name.isEmpty
        ? s.t('start.have.title_unnamed')
        : s.t('start.have.title_one', {'name': saved.name});
    final screen = MediaQuery.sizeOf(context);
    final small = screen.height < 600 || screen.width < 340;
    final top = [
      if (!small) ...[
        const SizedBox(height: 12),
        const StartBadge(Icons.person_rounded),
        const SizedBox(height: 16),
      ],
      StartHeading(title, centered: !small, maxLines: 4),
      StartLead(s.t('start.have.body_one'), centered: !small),
      const SizedBox(height: 18),
      _OnThisPhone(save),
    ];
    return StartPage(
      top: top,
      bottom: [
        ?_note(),
        LtPrimaryButton(
          label: s.t('start.have.open'),
          busy: _opening != null,
          onPressed: () => _open(saved.id),
        ),
        const SizedBox(height: 12),
        _addButton(save),
      ],
    );
  }

  Widget _several(ProfileSave save) {
    final s = context.s;
    final top = [
      StartHeading(s.t('start.have.title', {'count': '${save.found.length}'})),
      StartLead(s.t('start.have.body')),
      const SizedBox(height: 18),
      for (final (i, saved) in save.found.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
          child: Opacity(
            opacity: _opening == null || _opening == saved.id ? 1 : 0.45,
            child: LtCard(
              padding: const EdgeInsets.all(16),
              onTap: _opening == null ? () => _open(saved.id) : null,
              child: SavedProfileLine(
                name: saved.name,
                ways: methodNames(context, saved.ways),
                live: saved.live,
                trailing: _opening == saved.id
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(Icons.chevron_right_rounded,
                        color: context.lt.textMuted),
              ),
            ),
          ),
        ),
    ];
    return StartPage(
      // What stays in sight must leave room for the list above it.
      pinned: save.bands.length <= 2 &&
          MediaQuery.textScalerOf(context).scale(10) <= 13,
      top: top,
      bottom: [
        ?_note(),
        _OnThisPhone(save),
        const SizedBox(height: 12),
        _addButton(save),
      ],
      sideways: (
        left: top,
        right: [
          ?_note(),
          _OnThisPhone(save),
          const SizedBox(height: 12),
          _addButton(save),
        ],
      ),
    );
  }

  Widget? _note() => _failure == null
      ? null
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: StartNote(
            icon: _failure == OpenSaved.offline
                ? Icons.wifi_off_rounded
                : Icons.warning_amber_rounded,
            text: context.s.t(_failure == OpenSaved.offline
                ? 'start.have.failed_offline'
                : 'start.have.failed'),
            attention: true,
          ),
        );

  Widget _addButton(ProfileSave save) => OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: _opening == null ? _add : null,
        child: Text(context.s.t(
            save.bands.length > 1 ? 'start.have.add_all' : 'start.have.add')),
      );
}

/// The profiles that are on this phone, and what becomes of them.
class _OnThisPhone extends ConsumerStatefulWidget {
  const _OnThisPhone(this.save);

  final ProfileSave save;

  @override
  ConsumerState<_OnThisPhone> createState() => _OnThisPhoneState();
}

class _OnThisPhoneState extends ConsumerState<_OnThisPhone> {
  /// Read once: the page can still be closing when they have left the phone.
  final _ways = <String, String>{};

  @override
  Widget build(BuildContext context) {
    final save = widget.save;
    final s = context.s;
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LtSectionLabel(s.t('start.have.here')),
          for (final band in save.bands)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SavedProfileLine(
                name: band.name,
                ways: _ways[band.id] ??= _waysOf(context, ref, band),
              ),
            ),
          const SizedBox(height: 10),
          BoldText(
            s.t(save.bands.length > 1
                ? 'start.have.stay'
                : save.found.length > 1
                    ? 'start.have.stays'
                    : 'start.have.stays_other'),
            size: 13.5,
            color: context.lt.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// A profile that is on this phone only, whichever account is open.
class PhoneProfileLine extends ConsumerWidget {
  const PhoneProfileLine(this.band, {super.key});

  final BandAccount band;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SavedProfileLine(
        name: band.name,
        ways: _waysOf(context, ref, band),
      );
}

String _waysOf(BuildContext context, WidgetRef ref, BandAccount band) =>
    bandMethodsSummary(context, ref, band.id, source: phonesOwnProfiles(ref));

class SavedProfileLine extends StatelessWidget {
  const SavedProfileLine({
    super.key,
    required this.name,
    required this.ways,
    this.live = false,
    this.trailing,
  });

  final String name;
  final String ways;
  final bool live;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final unnamed = name.trim().isEmpty;
    final shown =
        unnamed ? context.s.t('widgets.profile_switcher.unnamed') : name;
    return Row(
      children: [
        InitialAvatar(name: shown, anonymous: unnamed, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      shown,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: outfitStyle(15, c.text, weight: FontWeight.w600),
                    ),
                  ),
                  if (live) ...[
                    const SizedBox(width: 8),
                    LtPill(
                      label: context.s.t('widgets.profile_switcher.live_badge'),
                      icon: Icons.sensors_rounded,
                    ),
                  ],
                ],
              ),
              Text(
                ways,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 12.5,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
