import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/relay/relay_client.dart';
import '../../data/repository/account_data_repository.dart' show answeredSoon;
import '../../domain/app_settings.dart';
import '../../domain/suggested_amounts.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../account/signed_out.dart';

/// The currency the band's own amounts are in.
String suggestedAmountsCurrency(AppState app) =>
    app.relayJar?.currency ?? app.currency;

/// What the buttons of the band's tip page say: its own amounts, or the usual
/// ones when it has none in its present currency.
SuggestedAmounts shownAmounts(AppState app) {
  final currency = suggestedAmountsCurrency(app);
  final own = app.band.suggestedAmounts;
  return own?.currency == currency ? own! : SuggestedAmounts.usual(currency);
}

/// "€2 · €5 · €10"
String formatSuggestedAmounts(SuggestedAmounts amounts) => [
      for (final a in amounts.amounts) formatAmount(a, amounts.currency),
    ].join(' · ');

/// The smallest and the largest amount in [currency], as the texts name them.
Map<String, String> _limits(String currency) {
  final (:min, :max) = SuggestedAmounts.limits(currency);
  // "€10,000" reads like ten euros where a comma marks the cents.
  String plain(int amount) =>
      formatAmount(amount, currency).replaceAll(',', '');
  return {'min': plain(min), 'max': plain(max)};
}

/// An amount that is usual in [currency]: 2.50 euro, 1000 forint.
String _example(AppLocalizations s, String currency) {
  final half = formatMajorPlain(smallTip(currency) ~/ 2, currency);
  return s.locale.languageCode == 'en' ? half : half.replaceAll('.', ',');
}

/// What an artist reads who typed an amount that [SuggestedAmounts.parse]
/// refuses.
String amountRangeError(BuildContext context, String currency) => context.s.t(
      minorUnitsPerMajor(currency) == 1
          ? 'settings.amounts.error_whole'
          : 'settings.amounts.error_range',
      {..._limits(currency), 'example': _example(context.s, currency)},
    );

/// The three amounts fans can tap on the tip page of the open band.
///
/// The tip page is changed first and the band only when that worked, so the
/// app never shows amounts that fans do not see.
class SuggestedAmountsScreen extends StatelessWidget {
  const SuggestedAmountsScreen({super.key});

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('settings.amounts.title'),
        child: const _SuggestedAmountsPage(),
      );
}

class _SuggestedAmountsPage extends ConsumerStatefulWidget {
  const _SuggestedAmountsPage();

  @override
  ConsumerState<_SuggestedAmountsPage> createState() => _SuggestedAmountsScreenState();
}

class _SuggestedAmountsScreenState
    extends ConsumerState<_SuggestedAmountsPage> {
  /// The band and the currency the fields are about.
  late final String _bandId;
  late final String _currency;
  late final List<TextEditingController> _fields;
  final _errors = <String?>[null, null, null];
  final _task = PageTask();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _bandId = app.accountId;
    _currency = suggestedAmountsCurrency(app);
    _fields = [
      for (final a in shownAmounts(app).amounts)
        TextEditingController(text: formatMajorPlain(a, _currency)),
    ];
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final s = context.s;
    final amounts = [
      for (final field in _fields)
        SuggestedAmounts.parse(field.text, _currency),
    ];
    setState(() {
      _error = null;
      for (var i = 0; i < 3; i++) {
        final amount = amounts[i];
        _errors[i] = amount == null
            ? amountRangeError(context, _currency)
            : amounts.indexOf(amount) < i
                ? s.t('settings.amounts.error_same')
                : null;
      }
    });
    if (_errors.any((e) => e != null)) return;
    await _save(
      SuggestedAmounts(currency: _currency, amounts: amounts.nonNulls.toList()),
    );
  }

  Future<void> _save(SuggestedAmounts amounts) async {
    final s = context.s;
    // Taken now: another band can be open when the server has answered.
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    final notifier = ref.read(appStateProvider.notifier);
    if (app.accountId != _bandId || suggestedAmountsCurrency(app) != _currency) {
      // Changed on another device while the screen was open: what is in the
      // fields belongs to another band or currency.
      Navigator.of(context).pop();
      return;
    }
    final own = amounts == SuggestedAmounts.usual(_currency) ? null : amounts;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final keys = ref.read(stripeKeyProvider.notifier);
      await keys.changeTipPage(repo, _bandId, (
        page,
        secret,
        link,
      ) async {
        if (page != null) {
          await keys.pageClient(repo, _bandId).updateJar(
            jar: page,
            secret: secret!,
            artistName: page.artistName,
            message: page.message,
            stripeLink: link,
            suggestedAmounts: () => own,
          );
        }
        await answeredSoon(notifier.saveSuggestedAmounts(repo, _bandId, own));
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('settings.amounts.saved_snack'))),
      );
      Navigator.of(context).pop();
    } on BandGone {
      // Deleted meanwhile, and its page with it.
    } on RelayNetworkException {
      if (mounted) {
        setState(() => _error = s.t('stripe.error.no_connection'));
      }
    } catch (_) {
      if (mounted) setState(() => _error = s.t('settings.error_server'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Why fans do not see these amounts, or see others with one method.
  List<String> _notes(AppState app) {
    final s = context.s;
    final page = app.relayJar;
    return [
      if (ref.watch(newFlowProvider)) ...[
        if (app.effectiveQrMode == QrMode.stripe)
          if (page?.hasMethods ?? false)
            s.t('settings.amounts.note_cards_only',
                {'choose': QrMode.connected.l10nLabel(context)})
          else if (app.tipJar != null)
            s.t('settings.amounts.note_own_page', {'own': s.t('tip_page.own')})
          else
            s.t('settings.amounts.note_no_way'),
      ] else if (page == null)
        s.t(app.tipJar != null
            ? 'settings.amounts.note_stripe_link'
            : 'settings.amounts.note_no_page')
      else if (app.effectiveQrMode == QrMode.stripe)
        s.t('settings.amounts.note_stripe_only', {
          'now': QrMode.stripe.l10nLabel(context),
          'choose': QrMode.connected.l10nLabel(context),
          'home': s.t('shell.tab_home'),
        }),
      for (final (method, offered, currency) in [
        (TipMethod.mobilepay, page?.hasMobilePay ?? false, 'eur'),
        (TipMethod.monzo, page?.hasMonzo ?? false, 'gbp'),
      ])
        if (offered && currency != _currency)
          s.t('settings.amounts.note_other_currency', {
            'method': method.l10nLabel(context),
            'currency': currency.toUpperCase(),
            'amounts': formatSuggestedAmounts(SuggestedAmounts.usual(currency)),
          }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final usual = SuggestedAmounts.usual(_currency);
    final muted = TextStyle(
      fontFamily: kFontBody,
      fontSize: 13,
      height: 1.45,
      color: c.textSecondary,
    );
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.amounts.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                s.t('settings.amounts.intro'),
                style: muted.copyWith(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 20),
              for (final note in _notes(app)) ...[
                LtCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: c.onWarningContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(note, style: muted)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              LtCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, name) in const [
                      'small',
                      'middle',
                      'large',
                    ].indexed) ...[
                      TextField(
                        controller: _fields[i],
                        enabled: !_busy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: s.t('settings.amounts.$name'),
                          suffixText: _currency.toUpperCase(),
                          helperText: i == 1
                              ? s.t('settings.amounts.middle_help')
                              : null,
                          helperMaxLines: 3,
                          errorText: _errors[i],
                          errorMaxLines: 3,
                        ),
                        onChanged: (_) {
                          if (_errors[i] != null) {
                            setState(() => _errors[i] = null);
                          }
                        },
                        onSubmitted: (_) => _task.run(context, _submit),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      s.t('settings.amounts.limits', _limits(_currency)),
                      style: muted,
                    ),
                    if (_error case final error?) ...[
                      const SizedBox(height: 12),
                      Text(error, style: muted.copyWith(color: c.danger)),
                    ],
                    const SizedBox(height: 16),
                    LtPrimaryButton(
                      label: s.t('settings.amounts.save'),
                      busy: _busy,
                      onPressed:
                          _busy ? null : () => _task.run(context, _submit),
                    ),
                  ],
                ),
              ),
              if (shownAmounts(app) != usual) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _task.run(context, () => _save(usual)),
                  child: Text(
                    s.t('settings.amounts.reset', {
                      'amounts': formatSuggestedAmounts(usual),
                    }),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
