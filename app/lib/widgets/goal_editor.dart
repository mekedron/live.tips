import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/theme.dart';
import '../domain/suggested_amounts.dart';
import '../l10n/app_localizations.dart';
import 'amount_range_error.dart';
import 'lt_ui.dart';

/// Bottom-sheet editor for a money amount — tonight's goal by default, but
/// the vessel capacity and the price of a song reuse it with their own [title],
/// [saveLabel] and [bumps] (a +50 chip is absurd against an 8€ pint). The bumps
/// are in euros and become what is usual in [currency] ([likeEuros]).
/// [most] is the largest amount, [SuggestedAmounts.goalLimit] by default.
///
/// An amount that [SuggestedAmounts.parse] refuses is named at the field, and the
/// sheet stays open. Returns the new amount in minor units, or null when
/// dismissed.
Future<int?> showGoalEditorSheet(
  BuildContext context, {
  required int initialMinor,
  required String currency,
  String? title,
  String? saveLabel,
  List<int> bumps = const [50, 100, 200],
  int? most,
}) {
  final limit = most ?? SuggestedAmounts.goalLimit(currency);
  String? problem;
  final controller = TextEditingController(
    text: formatMajorPlain(initialMinor, currency),
  );
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(builder: (context, setState) {
      final c = context.lt;
      /// The amount in the field. Null when it is none, which the field says.
      int? typed() {
        final minor =
            SuggestedAmounts.parse(controller.text, currency, most: limit);
        if (minor == null) {
          setState(
              () => problem = amountRangeError(context, currency, most: limit));
        }
        return minor;
      }

      void save() {
        final minor = typed();
        if (minor != null) Navigator.of(context).pop(minor);
      }

      void typing() {
        if (problem != null) setState(() => problem = null);
      }

      void step(int Function(int now) to) {
        final now = controller.text.trim().isEmpty ? initialMinor : typed();
        if (now == null) return;
        controller.text = formatMajorPlain(to(now), currency);
        typing();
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
              onChanged: (_) => typing(),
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
                    onTap: () => step(
                        (now) => now + bump * minorUnitsPerMajor(currency)),
                  ),
                _BumpChip(label: '×2', onTap: () => step((now) => now * 2)),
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
