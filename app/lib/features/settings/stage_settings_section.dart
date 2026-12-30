import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../domain/stage_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../widgets/goal_editor.dart';
import '../../widgets/lt_ui.dart';
import '../live/stage/stage_resolver.dart';
import 'stage_preview_screen.dart';

/// One-line summary of the current stage look — "3D jar · Concert stage ·
/// Golden Hour" — for the Home quick row and settings subtitles.
String stageLookSummary(BuildContext context, StageSettings stage) {
  final parts = <String>[
    stage.style.l10nLabel(context),
    if (stage.style == StageStyle.jar3d) stage.scene.l10nLabel(context),
    if (stage.style != StageStyle.classic) stage.theme.l10nLabel(context),
  ];
  return parts.join(' · ');
}

/// Stage-look controls in a modal sheet — restyle the stage from Home or
/// mid-show without leaving for the settings tab.
Future<void> showStageLookSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        children: [
          Text(
            context.s.t('settings.stage.look_sheet_title'),
            style: outfitStyle(18, context.lt.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const StageSettingsSection(),
        ],
      ),
    ),
  );
}

/// The "Stage look" rows: style, vessel, scene, theme, notes, sounds,
/// quality — every stage preference the performer owns. Renders as a plain
/// divided column for a sheet, or as [cards] for a page of its own. The sheet
/// of today has the preview, too; the new flow has it on [StageLookScreen].
class StageSettingsSection extends ConsumerWidget {
  const StageSettingsSection({super.key, this.cards = false});

  final bool cards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final newFlow = ref.watch(newFlowProvider);
    final stage = ref.watch(appStateProvider).settings.stage;
    final webViewSupported = ref.watch(stageCapabilityProvider);
    final is3d = stage.style == StageStyle.jar3d;
    final isJar = stage.style != StageStyle.classic;

    final currency = ref.watch(appStateProvider).currency;
    final goalMinor = ref.watch(appStateProvider).goalMinor;

    // Only the change is passed on: the settings drawn here can be old.
    void update(StageSettings Function(StageSettings) change) => ref
        .read(appStateProvider.notifier)
        .updateSettings((s) => s.copyWith(stage: change(s.stage)));

    // A live set banks against the session's capacity. The vessel and its
    // amount must move it NOW, not at the next go-live. No other row does. Nor
    // does the same vessel picked again: a set can hold a size that this app
    // would not give it, for example one that an older app started.
    void updateVessel(StageSettings Function(StageSettings) change) {
      final app = ref.read(appStateProvider.notifier);
      final before = [stage, app.newestSettings.stage];
      update(change);
      final now = app.newestSettings.stage;
      if (before.every((s) =>
          s.vessel == now.vessel &&
          s.capacityOverrideMinor == now.capacityOverrideMinor)) {
        return;
      }
      ref.read(liveSessionProvider.notifier).fitVessel();
    }

    String fits(JarVessel v) =>
        formatAmount(v.capacityIn(currency), currency);

    // What fills the CURRENT vessel — the venue override when set, else the
    // vessel's rating (the goal itself under Auto).
    final resolvedCapacity = stage.resolvedCapacityMinor(
      goalMinor: goalMinor,
      currency: currency,
    );

    // What an `auto` pick means right now: resolved against the goal the
    // performer last set (the live goal editor keeps it in sync).
    String vesselValue(JarVessel v) => v == JarVessel.auto
        ? '${v.l10nLabel(context)} · '
            '${v.resolveForGoal(goalMinor, currency).l10nLabel(context)}'
        : newFlow
            // The amount stands in the row below.
            ? v.l10nLabel(context)
            : '${v.l10nLabel(context)} · ~${formatAmount(resolvedCapacity, currency)}';

    final style = [
      LtRow(
        icon: Icons.theater_comedy_rounded,
        title: context.s.t('settings.stage.style_title'),
        subtitle: !webViewSupported && isJar
            ? context.s.t('settings.stage.style_webview_note')
            : null,
        value: stage.style.l10nLabel(context),
        chevron: true,
        onTap: () async {
          final picked = await showLtPicker<StageStyle>(
            context: context,
            title: context.s.t('settings.stage.style_picker_title'),
            values: StageStyle.selectable,
            selected: stage.style,
            labelOf: (s) => s.l10nLabel(context),
          );
          if (picked != null) update((s) => s.copyWith(style: picked));
        },
      ),
    ];
    final vessel = [
      if (is3d)
        LtRow(
          icon: Icons.local_drink_rounded,
          title: context.s.t('settings.stage.vessel_title'),
          value: vesselValue(stage.vessel),
          chevron: true,
          onTap: () async {
            final picked = await showLtPicker<JarVessel>(
              context: context,
              title: context.s.t('settings.stage.vessel_picker_title'),
              values: JarVessel.selectable,
              selected: stage.vessel,
              labelOf: (v) => v.l10nLabel(context),
              detailOf: (v) => v == JarVessel.auto
                  ? context.s.t('settings.stage.vessel_auto_detail', {
                      'vessel':
                          v.resolveForGoal(goalMinor, currency).l10nLabel(context),
                    })
                  : context.s.t(
                      v.kind == VesselKind.beer
                          ? 'settings.stage.vessel_detail_drink'
                          : 'settings.stage.vessel_detail',
                      {'amount': fits(v)},
                    ),
            );
            // A new vessel means a new price tag — the old venue override
            // was for the old vessel and would silently misprice this one.
            if (picked != null) {
              updateVessel((s) => s.vessel == picked
                  ? s
                  : s.copyWith(vessel: picked, clearCapacityOverride: true));
            }
          },
        ),
    ];
    final drink = [
      if (is3d && stage.vessel.kind == VesselKind.beer)
        LtRow(
          icon: Icons.sports_bar_rounded,
          title: context.s.t('settings.stage.drink_title'),
          value: stage.drink.l10nLabel(context),
          chevron: true,
          onTap: () async {
            final picked = await showLtPicker<StageDrink>(
              context: context,
              title: context.s.t('settings.stage.drink_picker_title'),
              values: StageDrink.values,
              selected: stage.drink,
              labelOf: (d) => d.l10nLabel(context),
            );
            if (picked != null) update((s) => s.copyWith(drink: picked));
          },
        ),
    ];
    final capacity = [
      if (is3d && stage.vessel != JarVessel.auto)
        LtRow(
          icon: Icons.price_change_rounded,
          title: context.s.t(stage.vessel.kind == VesselKind.beer
              ? 'settings.stage.capacity_title_drink'
              : 'settings.stage.capacity_title'),
          subtitle:
              newFlow ? null : context.s.t('settings.stage.capacity_subtitle'),
          value: formatAmount(resolvedCapacity, currency),
          chevron: true,
          onTap: () async {
            final minor = await showGoalEditorSheet(
              context,
              initialMinor: resolvedCapacity,
              currency: currency,
              title: context.s.t('settings.stage.capacity_sheet_title'),
              saveLabel: context.s.t('settings.stage.capacity_save'),
              bumps: const [1, 5, 10],
            );
            if (minor != null && minor > 0) {
              updateVessel((s) => s.copyWith(capacityOverrideMinor: minor));
            }
          },
        ),
    ];
    final scene = [
      if (is3d)
        LtRow(
          icon: Icons.landscape_rounded,
          title: context.s.t('settings.stage.scene_title'),
          value: stage.scene.l10nLabel(context),
          chevron: true,
          onTap: () async {
            final picked = await showLtPicker<JarScene>(
              context: context,
              title: context.s.t('settings.stage.scene_title'),
              values: JarScene.values,
              selected: stage.scene,
              labelOf: (s) => s.l10nLabel(context),
            );
            if (picked != null) update((s) => s.copyWith(scene: picked));
          },
        ),
    ];
    final theme = [
      if (isJar)
        LtRow(
          icon: Icons.palette_rounded,
          title: context.s.t('settings.stage.theme_title'),
          value: stage.theme.l10nLabel(context),
          chevron: true,
          onTap: () async {
            final picked = await showLtPicker<JarTheme>(
              context: context,
              title: context.s.t('settings.stage.theme_picker_title'),
              values: JarTheme.values,
              selected: stage.theme,
              labelOf: (t) => t.l10nLabel(context),
            );
            if (picked != null) update((s) => s.copyWith(theme: picked));
          },
        ),
    ];
    final gold = [
      // A glass holds beer, so the money is not on stage there.
      if (is3d && stage.vessel.kind != VesselKind.beer)
        LtRow(
          icon: Icons.paid_rounded,
          title: context.s.t('settings.stage.gold_title'),
          subtitle:
              newFlow ? null : context.s.t('settings.stage.gold_subtitle'),
          trailing: Switch(
            value: stage.money == StageMoney.gold,
            onChanged: (v) => update((s) => s.copyWith(
                money: v ? StageMoney.gold : StageMoney.auto)),
          ),
        ),
    ];
    final notes = [
      if (isJar &&
          (!is3d ||
              stage.notesApply(currency: currency, goalMinor: goalMinor)))
        LtRow(
          icon: Icons.payments_rounded,
          title: context.s.t('settings.stage.notes_title'),
          subtitle:
              newFlow ? null : context.s.t('settings.stage.notes_subtitle'),
          trailing: Switch(
            value: stage.showNotes,
            onChanged: (v) => update((s) => s.copyWith(showNotes: v)),
          ),
        ),
    ];
    final sound = [
      if (isJar)
        LtRow(
          icon: Icons.volume_up_rounded,
          title: context.s.t('settings.stage.coin_sounds_title'),
          subtitle:
              newFlow ? null : context.s.t('settings.stage.coin_sounds_subtitle'),
          trailing: Switch(
            value: stage.soundEnabled,
            onChanged: (v) => update((s) => s.copyWith(soundEnabled: v)),
          ),
        ),
    ];
    final fanfare = [
      if (isJar)
        LtRow(
          icon: Icons.notifications_active_rounded,
          title: context.s.t('settings.stage.tip_fanfare_title'),
          subtitle:
              newFlow ? null : context.s.t('settings.stage.tip_fanfare_subtitle'),
          trailing: Switch(
            value: stage.tipSoundEnabled,
            onChanged: (v) => update((s) => s.copyWith(tipSoundEnabled: v)),
          ),
        ),
    ];
    final quality = [
      if (is3d)
        LtRow(
          icon: Icons.auto_awesome_rounded,
          title: context.s.t('settings.stage.quality_title'),
          subtitle: newFlow
              ? context.s.t('settings.stage.quality_slow',
                  {'low': StageQuality.low.l10nLabel(context)})
              : context.s.t('settings.stage.quality_subtitle'),
          value: stage.quality.l10nLabel(context),
          chevron: true,
          onTap: () async {
            final picked = await showLtPicker<StageQuality>(
              context: context,
              title: context.s.t('settings.stage.quality_title'),
              values: StageQuality.values,
              selected: stage.quality,
              labelOf: (q) => q.l10nLabel(context),
            );
            if (picked != null) update((s) => s.copyWith(quality: picked));
          },
        ),
    ];

    final preview = [
      if (isJar)
        LtRow(
          icon: Icons.play_circle_outline_rounded,
          title: context.s.t('settings.stage.preview_title'),
          subtitle: context.s.t('settings.stage.preview_subtitle'),
          chevron: true,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const StagePreviewScreen())),
        ),
    ];

    final List<List<Widget>> groups = newFlow
        ? [
            [...scene, ...vessel, ...drink, ...capacity, ...theme],
            [...gold, ...notes, ...sound, ...fanfare],
            [...style, ...quality],
          ]
        : [
            [
              ...style,
              ...vessel,
              ...drink,
              ...capacity,
              ...scene,
              ...theme,
              ...gold,
              ...notes,
              ...sound,
              ...fanfare,
              ...quality,
              ...preview,
            ],
          ];
    if (cards) {
      final shown = groups.where((group) => group.isNotEmpty);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, group) in shown.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            LtRowGroup(children: group),
          ],
        ],
      );
    }
    final rows = [for (final group in groups) ...group];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 1, color: c.divider),
          rows[i],
        ],
      ],
    );
  }
}
