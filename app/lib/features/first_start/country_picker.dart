import 'package:flutter/material.dart';

import '../../core/countries.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Lets the artist choose a country. Null when they leave it as it is.
Future<String?> pickCountry(BuildContext context, {String? selected}) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => _CountryPicker(selected: selected),
    ));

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
    ]..sort((a, b) => _plain(a.name).compareTo(_plain(b.name)));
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
