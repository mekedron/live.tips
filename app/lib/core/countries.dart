import 'dart:ui' show Locale;

import '../domain/tip_method.dart';
import 'region_names.dart';
import 'time_zones.dart';

/// Countries: which ways to get tipped work there, and in which currency.
///
/// The code of a country is the ISO one in capitals, 'FI'.

/// Where an artist can open a Stripe account by themselves, with the currency
/// they are paid in. From https://stripe.com/global, read on 2026-12-28.
///
/// Left out: India and Indonesia, which Stripe opens only on request, and the
/// countries it lists for Paystack, which is not a Stripe account.
const Map<String, String> kStripeCountries = {
  'AE': 'aed', 'AT': 'eur', 'AU': 'aud', 'BE': 'eur', 'BG': 'eur',
  'BR': 'brl', 'CA': 'cad', 'CH': 'chf', 'CY': 'eur', 'CZ': 'czk',
  'DE': 'eur', 'DK': 'dkk', 'EE': 'eur', 'ES': 'eur', 'FI': 'eur',
  'FR': 'eur', 'GB': 'gbp', 'GI': 'gbp', 'GR': 'eur', 'HK': 'hkd',
  'HR': 'eur', 'HU': 'huf', 'IE': 'eur', 'IT': 'eur', 'JP': 'jpy',
  'LI': 'chf', 'LT': 'eur', 'LU': 'eur', 'LV': 'eur', 'MT': 'eur',
  'MX': 'mxn', 'MY': 'myr', 'NL': 'eur', 'NO': 'nok', 'NZ': 'nzd',
  'PL': 'pln', 'PT': 'eur', 'RO': 'ron', 'SE': 'sek', 'SG': 'sgd',
  'SI': 'eur', 'SK': 'eur', 'TH': 'thb', 'US': 'usd', //
};

/// Where fans commonly have Revolut: the EEA, the United Kingdom, Switzerland
/// and six more. The USA is left out on purpose: a fan without Revolut cannot
/// pay an artist there.
const Set<String> kRevolutCountries = {
  'AT', 'BE', 'BG', 'CY', 'CZ', 'DE', 'DK', 'EE', 'ES', 'FI', 'FR', 'GR', //
  'HR', 'HU', 'IE', 'IS', 'IT', 'LI', 'LT', 'LU', 'LV', 'MT', 'NL', 'NO', //
  'PL', 'PT', 'RO', 'SE', 'SI', 'SK', //
  'GB', 'CH', 'AU', 'NZ', 'JP', 'SG', 'BR', 'MX', //
};

/// A part of a country with a region code of its own, which its phones report.
const Map<String, String> _partOf = {
  'AX': 'FI', 'SJ': 'NO', 'IC': 'ES', 'EA': 'ES', 'PR': 'US', //
  'BL': 'FR', 'GF': 'FR', 'GP': 'FR', 'MF': 'FR', 'MQ': 'FR', //
  'PM': 'FR', 'RE': 'FR', 'YT': 'FR', //
};

/// The ways to get tipped that work in [country], in the order they are
/// offered: the ones that need no new account first. Empty where nothing
/// works. All of them where the country is not known, as for a profile made
/// before it was asked.
List<TipMethod> waysToGetTipped(String? country) => [
      if (country == null || kRevolutCountries.contains(country))
        TipMethod.revolut,
      // Only Finland: a tip page builds a Finnish link in euro for every Box.
      if (country == null || country == 'FI') TipMethod.mobilepay,
      if (country == null || country == 'GB') TipMethod.monzo,
      if (country == null || kStripeCountries.containsKey(country))
        TipMethod.stripe,
    ];

/// What an artist in [country] is paid in. Euro where nothing works yet: it is
/// only the practice tip's then.
String currencyOfCountry(String? country) =>
    kStripeCountries[country] ?? 'eur';

/// The country the phone is set to, or null when it names none we know. The
/// languages come in the artist's order, and not every one has a region.
String? countryFromLocales(Iterable<Locale> locales) {
  for (final locale in locales) {
    final region = locale.countryCode?.toUpperCase();
    final country = _partOf[region] ?? region;
    if (kCountryNames.containsKey(country)) return country;
  }
  return null;
}

/// The country the artist is in, as far as the phone tells: many a phone is set
/// to "English (US)" far from the USA, so where its clock is counts more than
/// its region. Null when neither names a country we know.
String? countryOfPhone(Iterable<Locale> locales, String? timeZone) {
  final region = countryFromLocales(locales);
  // Kosovo has no time zone of its own.
  if (region == 'XK' && timeZone == 'Europe/Belgrade') return region;
  return kCountryOfTimeZone[timeZone] ?? region;
}

/// [country] in the language of the app.
String countryName(String country, String language) =>
    (language == 'en' ? null : regionName(country, language)) ??
    kCountryNames[country] ??
    country;

/// [country] after "in": English says "in the Netherlands".
String countryInSentence(String country, String language) {
  final name = countryName(country, language);
  return language == 'en' && _withArticle.contains(country)
      ? 'the $name'
      : name;
}

/// "euro", in the language of the app.
String currencyInWords(String currency, String language) =>
    (language == 'en' ? null : currencyName(currency, language)) ??
    _currencyWords[currency] ??
    currency.toUpperCase();

const _currencyWords = {
  'aed': 'UAE dirham',
  'aud': 'Australian dollar',
  'brl': 'Brazilian real',
  'cad': 'Canadian dollar',
  'chf': 'Swiss franc',
  'czk': 'Czech koruna',
  'dkk': 'Danish krone',
  'eur': 'euro',
  'gbp': 'British pound',
  'hkd': 'Hong Kong dollar',
  'huf': 'Hungarian forint',
  'jpy': 'Japanese yen',
  'mxn': 'Mexican peso',
  'myr': 'Malaysian ringgit',
  'nok': 'Norwegian krone',
  'nzd': 'New Zealand dollar',
  'pln': 'Polish złoty',
  'ron': 'Romanian leu',
  'sek': 'Swedish krona',
  'sgd': 'Singapore dollar',
  'thb': 'Thai baht',
  'usd': 'US dollar',
};

const _withArticle = {
  'AE', 'BQ', 'BS', 'CF', 'CK', 'DO', 'FK', 'FO', 'GB', 'GM', 'IM', 'KM', //
  'KY', 'MH', 'MP', 'MV', 'NL', 'PH', 'PN', 'PS', 'SB', 'SC', 'TC', 'US', //
  'VG', 'VI', //
};

/// Every country an artist can choose, by code, in English.
const Map<String, String> kCountryNames = {
  'AD': 'Andorra',
  'AE': 'United Arab Emirates',
  'AF': 'Afghanistan',
  'AG': 'Antigua & Barbuda',
  'AI': 'Anguilla',
  'AL': 'Albania',
  'AM': 'Armenia',
  'AO': 'Angola',
  'AR': 'Argentina',
  'AS': 'American Samoa',
  'AT': 'Austria',
  'AU': 'Australia',
  'AW': 'Aruba',
  'AZ': 'Azerbaijan',
  'BA': 'Bosnia & Herzegovina',
  'BB': 'Barbados',
  'BD': 'Bangladesh',
  'BE': 'Belgium',
  'BF': 'Burkina Faso',
  'BG': 'Bulgaria',
  'BH': 'Bahrain',
  'BI': 'Burundi',
  'BJ': 'Benin',
  'BM': 'Bermuda',
  'BN': 'Brunei',
  'BO': 'Bolivia',
  'BQ': 'Caribbean Netherlands',
  'BR': 'Brazil',
  'BS': 'Bahamas',
  'BT': 'Bhutan',
  'BW': 'Botswana',
  'BY': 'Belarus',
  'BZ': 'Belize',
  'CA': 'Canada',
  'CD': 'Congo (Kinshasa)',
  'CF': 'Central African Republic',
  'CG': 'Congo (Brazzaville)',
  'CH': 'Switzerland',
  'CI': 'Côte d’Ivoire',
  'CK': 'Cook Islands',
  'CL': 'Chile',
  'CM': 'Cameroon',
  'CN': 'China',
  'CO': 'Colombia',
  'CR': 'Costa Rica',
  'CU': 'Cuba',
  'CV': 'Cape Verde',
  'CW': 'Curaçao',
  'CY': 'Cyprus',
  'CZ': 'Czechia',
  'DE': 'Germany',
  'DJ': 'Djibouti',
  'DK': 'Denmark',
  'DM': 'Dominica',
  'DO': 'Dominican Republic',
  'DZ': 'Algeria',
  'EC': 'Ecuador',
  'EE': 'Estonia',
  'EG': 'Egypt',
  'EH': 'Western Sahara',
  'ER': 'Eritrea',
  'ES': 'Spain',
  'ET': 'Ethiopia',
  'FI': 'Finland',
  'FJ': 'Fiji',
  'FK': 'Falkland Islands',
  'FM': 'Micronesia',
  'FO': 'Faroe Islands',
  'FR': 'France',
  'GA': 'Gabon',
  'GB': 'United Kingdom',
  'GD': 'Grenada',
  'GE': 'Georgia',
  'GG': 'Guernsey',
  'GH': 'Ghana',
  'GI': 'Gibraltar',
  'GL': 'Greenland',
  'GM': 'Gambia',
  'GN': 'Guinea',
  'GQ': 'Equatorial Guinea',
  'GR': 'Greece',
  'GT': 'Guatemala',
  'GU': 'Guam',
  'GW': 'Guinea-Bissau',
  'GY': 'Guyana',
  'HK': 'Hong Kong',
  'HN': 'Honduras',
  'HR': 'Croatia',
  'HT': 'Haiti',
  'HU': 'Hungary',
  'ID': 'Indonesia',
  'IE': 'Ireland',
  'IL': 'Israel',
  'IM': 'Isle of Man',
  'IN': 'India',
  'IQ': 'Iraq',
  'IR': 'Iran',
  'IS': 'Iceland',
  'IT': 'Italy',
  'JE': 'Jersey',
  'JM': 'Jamaica',
  'JO': 'Jordan',
  'JP': 'Japan',
  'KE': 'Kenya',
  'KG': 'Kyrgyzstan',
  'KH': 'Cambodia',
  'KI': 'Kiribati',
  'KM': 'Comoros',
  'KN': 'St. Kitts & Nevis',
  'KP': 'North Korea',
  'KR': 'South Korea',
  'KW': 'Kuwait',
  'KY': 'Cayman Islands',
  'KZ': 'Kazakhstan',
  'LA': 'Laos',
  'LB': 'Lebanon',
  'LC': 'St. Lucia',
  'LI': 'Liechtenstein',
  'LK': 'Sri Lanka',
  'LR': 'Liberia',
  'LS': 'Lesotho',
  'LT': 'Lithuania',
  'LU': 'Luxembourg',
  'LV': 'Latvia',
  'LY': 'Libya',
  'MA': 'Morocco',
  'MC': 'Monaco',
  'MD': 'Moldova',
  'ME': 'Montenegro',
  'MG': 'Madagascar',
  'MH': 'Marshall Islands',
  'MK': 'North Macedonia',
  'ML': 'Mali',
  'MM': 'Myanmar',
  'MN': 'Mongolia',
  'MO': 'Macao',
  'MP': 'Northern Mariana Islands',
  'MR': 'Mauritania',
  'MS': 'Montserrat',
  'MT': 'Malta',
  'MU': 'Mauritius',
  'MV': 'Maldives',
  'MW': 'Malawi',
  'MX': 'Mexico',
  'MY': 'Malaysia',
  'MZ': 'Mozambique',
  'NA': 'Namibia',
  'NC': 'New Caledonia',
  'NE': 'Niger',
  'NG': 'Nigeria',
  'NI': 'Nicaragua',
  'NL': 'Netherlands',
  'NO': 'Norway',
  'NP': 'Nepal',
  'NR': 'Nauru',
  'NU': 'Niue',
  'NZ': 'New Zealand',
  'OM': 'Oman',
  'PA': 'Panama',
  'PE': 'Peru',
  'PF': 'French Polynesia',
  'PG': 'Papua New Guinea',
  'PH': 'Philippines',
  'PK': 'Pakistan',
  'PL': 'Poland',
  'PN': 'Pitcairn Islands',
  'PS': 'Palestinian Territories',
  'PT': 'Portugal',
  'PW': 'Palau',
  'PY': 'Paraguay',
  'QA': 'Qatar',
  'RO': 'Romania',
  'RS': 'Serbia',
  'RU': 'Russia',
  'RW': 'Rwanda',
  'SA': 'Saudi Arabia',
  'SB': 'Solomon Islands',
  'SC': 'Seychelles',
  'SD': 'Sudan',
  'SE': 'Sweden',
  'SG': 'Singapore',
  'SH': 'St. Helena',
  'SI': 'Slovenia',
  'SK': 'Slovakia',
  'SL': 'Sierra Leone',
  'SM': 'San Marino',
  'SN': 'Senegal',
  'SO': 'Somalia',
  'SR': 'Suriname',
  'SS': 'South Sudan',
  'ST': 'São Tomé & Príncipe',
  'SV': 'El Salvador',
  'SX': 'Sint Maarten',
  'SY': 'Syria',
  'SZ': 'Eswatini',
  'TC': 'Turks & Caicos Islands',
  'TD': 'Chad',
  'TG': 'Togo',
  'TH': 'Thailand',
  'TJ': 'Tajikistan',
  'TK': 'Tokelau',
  'TL': 'Timor-Leste',
  'TM': 'Turkmenistan',
  'TN': 'Tunisia',
  'TO': 'Tonga',
  'TR': 'Turkey',
  'TT': 'Trinidad & Tobago',
  'TV': 'Tuvalu',
  'TW': 'Taiwan',
  'TZ': 'Tanzania',
  'UA': 'Ukraine',
  'UG': 'Uganda',
  'US': 'United States',
  'UY': 'Uruguay',
  'UZ': 'Uzbekistan',
  'VA': 'Vatican City',
  'VC': 'St. Vincent & Grenadines',
  'VE': 'Venezuela',
  'VG': 'British Virgin Islands',
  'VI': 'U.S. Virgin Islands',
  'VN': 'Vietnam',
  'VU': 'Vanuatu',
  'WF': 'Wallis & Futuna',
  'WS': 'Samoa',
  'XK': 'Kosovo',
  'YE': 'Yemen',
  'ZA': 'South Africa',
  'ZM': 'Zambia',
  'ZW': 'Zimbabwe',
};
