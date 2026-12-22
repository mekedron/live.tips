import '../l10n/app_locale.dart';

/// The version of the Terms of Use the app asks people to accept: the
/// `updated:` date of website/legal/terms/en.md. An acceptance is recorded
/// against this value, so it moves only together with that document.
const kTermsVersion = '2026-12-22';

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
