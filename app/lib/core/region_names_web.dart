import 'dart:js_interop';

@JS('Intl.DisplayNames')
extension type _DisplayNames._(JSObject _) implements JSObject {
  external _DisplayNames(JSArray<JSString> locales, _Options options);
  external String? of(String code);
}

extension type _Options._(JSObject _) implements JSObject {
  external factory _Options({String type});
}

final _cache = <String, _DisplayNames>{};

String? _name(String type, String code, String language) {
  try {
    final names = _cache['$type $language'] ??=
        _DisplayNames([language.toJS].toJS, _Options(type: type));
    final name = names.of(code);
    // An unknown code comes back as itself.
    return name == code ? null : name;
  } catch (_) {
    // An old browser without the list.
    return null;
  }
}

String? regionName(String country, String language) =>
    _name('region', country, language);

String? currencyName(String currency, String language) =>
    _name('currency', currency.toUpperCase(), language);
