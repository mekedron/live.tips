# live_tips

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## No technical words

Artists and fans read no "webhook", "API" or "token". `.github/workflows/words.yml` checks the
app's and the website's language files, the news, the notifications, the tip page, `link.html`
and `signin.html` on every pull request. Run it yourself with
`python3 scripts/check_technical_words.py` in the root of the repository.

- **The words** are in `scripts/technical_words.json`: one list for all languages, one for each
  language, and the exceptions with their reasons.
- **The places that hold such a word today** are in `scripts/technical_words_known.json`. The list
  only shrinks. After you clean a text, run the check with `--remove-clean`.
- **A new word on a list** also finds texts of today. Clean them in the same pull request.

## The new first start

A new artist starts with two questions: the name, and how they want to get
tipped. In between, one practice tip falls on their own stage. The screens are
in `lib/features/first_start/`.

It is switched by one line, `kNewFlow` in `lib/state/new_flow.dart`:

- `off`: nobody has it, whatever a device or an account has stored. This is the
  way back.
- `link`: whoever opened `/app/?flow=new` on the web. The device keeps it, and
  so does the account that signs in there. A bar's shared tablet ignores the link.
- `everyone`.

The country is guessed from the time zone, then from the region of the phone. The
time zone is known on the web only.

To try it against the emulators, see the header of `tool/emulator_web.py` and
open `http://localhost:8090/?flow=new`. Use `localhost`, never `127.0.0.1`: there
the sign-in goes to production. The emulator needs `IP_HASH_SALT` in
its environment to make a tip page, with any value. A tip needs
`TURNSTILE_SECRET` too: Cloudflare has a test key that lets everything pass.

## News ("What's new")

[`assets/news.json`](assets/news.json) is the one list of news, newest first. It feeds the
app (a dialog after an update, and "What's new" in Settings) and the public page
<https://live.tips/changelog/>. The app ships it inside the build: reading news makes no
request, and which entries were read stays on the device.

**A change that artists or fans notice adds an entry in the same pull request:**

1. Put it at the top of `assets/news.json`:

   ```json
   {
     "id": "song-requests",
     "date": "2026-07-14",
     "text": {
       "en": { "title": "Fans can request songs", "body": ["One paragraph.", "Another."] },
       "de": { "title": "…", "body": ["…"] }
     }
   }
   ```

   Every language of the app is required. `id` never changes after the release, because the
   device remembers the entry by it.
2. Run `python3 tool/gen_news.py`. It refuses an incomplete entry and writes
   `lib/domain/news_entries.g.dart`. Commit both files.
3. Run `flutter test test/news_test.dart`. The website build makes the same check, so an
   incomplete entry also stops the deploy.

Name a row or button by its key from `assets/i18n/en.json`, for example
`{settings.requests.row_title}`. The app and the website fill in the name the app shows in
that language, which is still English where the translation is missing.

Optional fields:

| Field | Meaning |
| --- | --- |
| `"important": true` | The dialog shows only the `summary`, which every language then needs. The entry stays unread, with a dot on Settings, until the artist opens its page. Use it when the artist has to do something. |
| `"for": ["stripe", "account"]` | Only artists to whom all of these apply see it in the app. The website shows it to everybody. The groups are `NewsAudience` in `lib/domain/news.dart`. |
| `"opens": "songRequests"` | A button on the page of an important entry, with the text `button` in every language. The screens are `NewsAction` in `lib/domain/news.dart` and `NEWS_ACTIONS` in `../scripts/site_common.py`. |
| `"withKeyMove": true` | Neither the app nor the website shows the entry before artists are asked to move their Stripe key. `kStripeKeyMoveLastDay` in `lib/state/stripe_move.dart` is the one switch for that card and this news. On the day you set it, set the `date` of the entry to that day and run `gen_news.py`. |

A device without a profile and account marks every entry as skipped, so a new artist gets
no old news. To see the dialog again in the browser, delete the key
`flutter.news_marks_v1` from the site's local storage and reload.
