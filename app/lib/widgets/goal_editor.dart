import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/theme.dart';
import '../domain/suggested_amounts.dart';
import '../l10n/app_localizations.dart';
import 'lt_ui.dart';

/// Bottom-sheet editor for a money amount — tonight's goal by default, but
/// the vessel capacity and the price of a song reuse it with their own [title],
/// [saveLabel] and [bumps] (a +50 chip is absurd against an 8€ pint). The bumps
/// are in euros and become what is usual in [currency] ([likeEuros]).
///
/// [problemOf] says what is wrong with a typed amount, or null. The sheet shows
/// it at the field and stays open. Returns the new amount in minor units, or
/// null when dismissed.
Future<int?> showGoalEditorSheet(
  BuildContext context, {
  required int initialMinor,
  required String currency,
  String? title,
  String? saveLabel,
  List<int> bumps = const [50, 100, 200],
  String? Function(String text)? problemOf,
}) {
  String? problem;
  final controller = TextEditingController(
    text: formatMajorPlain(initialMinor, currency),
  );
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(builder: (context, setState) {
      final c = context.lt;
      int current() =>
          parseMajorToMinor(controller.text, currency) ?? initialMinor;
      void save() {
        final found = problemOf?.call(controller.text);
        if (found != null) return setState(() => problem = found);
        Navigator.of(context)
            .pop(parseMajorToMinor(controller.text, currency));
      }

      // Also after a chip, which changes the text without a keystroke.
      void change([int? minor]) {
        if (minor != null) controller.text = formatMajorPlain(minor, currency);
        if (problem != null) setState(() => problem = null);
      }

      return Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title ?? context.s.t('widgets.goal_editor.default_title'),
              style: outfitStyle(18, c.text, weight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: outfitStyle(20, c.text, weight: FontWeight.w700),
              decoration: InputDecoration(
                suffixText: currency.toUpperCase(),
                suffixStyle: outfitStyle(14, c.textSecondary),
                errorText: problem,
                errorMaxLines: 3,
              ),
              onChanged: (_) => change(),
              onSubmitted: (_) => save(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final bump in likeEachOf(bumps, currency))
                  _BumpChip(
                    label: formatStep(bump),
                    onTap: () => change(
                        current() + bump * minorUnitsPerMajor(currency)),
                  ),
                _BumpChip(label: '×2', onTap: () => change(current() * 2)),
              ],
            ),
            const SizedBox(height: 20),
            LtPrimaryButton(
              label: saveLabel ?? context.s.t('widgets.goal_editor.save_goal'),
              onPressed: save,
            ),
          ],
        ),
      );
    }),
  ).whenComplete(() {
    // Dispose after the sheet's exit animation is fully done.
    Future.delayed(const Duration(seconds: 1), controller.dispose);
  });
}

/// "+50 / +100 / ×2" quick-adjust chip.
class _BumpChip extends StatelessWidget {
  const _BumpChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Material(
      color: c.chip,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(label, style: outfitStyle(13, c.textSecondary)),
        ),
      ),
    );
  }
}
