import 'package:flutter/material.dart';

import '../../core/countries.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/lt_ui.dart';
import 'start_widgets.dart';

/// Lets the artist choose a country. Null when they leave it as it is.
Future<String?> pickCountry(BuildContext context, {String? selected}) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => _CountryPicker(selected: selected),
    ));

/// The country of a profile, and the way to change it.
class CountryRow extends StatelessWidget {
  const CountryRow({
    super.key,
    required this.country,
    required this.onTap,
    this.withCurrency = true,
  });

  final String? country;
  final VoidCallback onTap;

  /// Whether the currency comes with the country. Not once it is a choice of
  /// its own.
  final bool withCurrency;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final language = s.locale.languageCode;
    return LtCard(
      onTap: onTap,
      child: StartRow(
        icon: Icons.public_rounded,
        soft: false,
        title: switch (country) {
          null => s.t('start.country.choose'),
          // Where nothing is paid out there is no currency.
          final country when !withCurrency || waysToGetTipped(country).isEmpty =>
            countryName(country, language),
          final country => s.t('start.country.row', {
              'country': countryName(country, language),
              'currency': currencyInWords(currencyOfCountry(country), language),
            }),
        },
        body: s.t(country == null
            ? 'start.country.choose_body'
            : 'start.country.change'),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _CountryPicker extends StatefulWidget {
  const _CountryPicker({this.selected});

  final String? selected;

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final language = s.locale.languageCode;
    final wanted = _plain(_search.text.trim());
    final found = [
      for (final code in kCountryNames.keys)
        if (countryName(code, language) case final name
            when _plain(name).contains(wanted) ||
                // The English name finds it in every language.
                _plain(kCountryNames[code]!).contains(wanted))
          (code: code, name: name),
    ]..sort((a, b) {
        final (first, second) = (_plain(a.name), _plain(b.name));
        // "fr" means France before it means Central African Republic.
        final begins = first.startsWith(wanted);
        return begins == second.startsWith(wanted)
            ? first.compareTo(second)
            : (begins ? -1 : 1);
      });
    return Scaffold(
      appBar: AppBar(title: Text(s.t('start.country.choose'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: TextField(
                    controller: _search,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: s.t('start.country.search'),
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Expanded(
                  child: found.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            s.t('start.country.none_found'),
                            style: outfitStyle(15, c.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                          itemCount: found.length,
                          itemBuilder: (context, i) {
                            final (:code, :name) = found[i];
                            final chosen = code == widget.selected;
                            return ListTile(
                              title: Text(name, style: outfitStyle(15.5, c.text)),
                              trailing: chosen
                                  ? Icon(Icons.check_rounded, color: c.accent)
                                  : null,
                              selected: chosen,
                              onTap: () => Navigator.of(context).pop(code),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// For finding and sorting: "Österreich" is found by "ost" and stands at O.
String _plain(String text) {
  const from = 'àáâãäåāăąçćčďèéêëēėęěğìíîïīįıłñńňòóôõöøōőřśšșşťțţùúûüūůűųýÿźżž';
  const to = 'aaaaaaaaacccdeeeeeeeegiiiiiiilnnnoooooooorsssstttuuuuuuuuyyzzz';
  final out = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    final at = from.indexOf(char);
    out.write(at < 0 ? char : to[at]);
  }
  return out.toString();
}
