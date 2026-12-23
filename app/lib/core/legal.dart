import '../l10n/app_locale.dart';

/// The version of the Terms of Use the app asks people to accept: the
/// `updated:` date of website/legal/terms/en.md. An acceptance is recorded
/// against this value, so it moves only together with that document.
///
/// Raising it is what shows every existing user the "terms changed" notice
/// (lib/state/terms_notice.dart). A change of the terms needs exactly three
/// edits, and no other code:
///
/// 1. the legal documents in website/legal/, with their `updated:` date;
/// 2. this constant, to the same date as `YYYY-MM-DD` (versions are compared
///    as text, and the notice shows the date);
/// 3. the "what changed" list in assets/i18n/en.json: `terms_notice.change_1`,
///    `_2`, and so on without a gap, as many as the change needs. Then run
///    `python3 tool/gen_en_strings.py`. Rewrite the same keys in every other
///    locale file or delete them there, which falls back to English: a
///    translation left behind tells people about the wrong change.
const kTermsVersion = '2026-12-23';

/// Whether [version], as stored beside an acceptance or a shown notice, covers
/// the terms this build knows. A NEWER one does too: another device of the
/// same account may run a newer build, and this one must neither ask again nor
/// replace that record with its own older version.
bool isCurrentTermsVersion(Object? version) =>
    version is String && version.compareTo(kTermsVersion) >= 0;

/// Where a person reports a problem — the contact point the terms name.
const kSupportEmailUrl = 'mailto:contact@live.tips';

/// The legal documents, by their path on the website.
enum LegalDoc { terms, dpa, privacy }

/// The public page of [doc] in the UI language. English lives at the site
/// root, every other language under its own locale directory.
String legalUrl(LegalDoc doc, String languageCode) =>
    languageCode == kFallbackLocaleCode
        ? 'https://live.tips/${doc.name}/'
        : 'https://live.tips/$languageCode/${doc.name}/';
