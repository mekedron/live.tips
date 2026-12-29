#!/usr/bin/env python3
"""Tests for check_technical_words.py, against a small copy of the sources.

    python3 scripts/test_check_technical_words.py
"""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import check_technical_words as check

SCRIPT = Path(check.__file__).resolve()
CONFIG = json.loads((SCRIPT.parent / "technical_words.json").read_text("utf-8"))

PUSH = '''/// The webhook sends these.
const EN: PushStrings = { newTip: "New tip", testBody: "Tips reach this phone." };
const STRINGS: Record<string, PushStrings> = {
  en: EN,
  de: { newTip: "Neues Trinkgeld", testBody: "Trinkgeld kommt an." },
};
const parts = locale.split(/[-_"]/)[0] ?? "";
'''

TIP_PAGE = r'''import { x } from "./token-free";
const INLINE_SCRIPT = `(function () {
  // the server answers
  var token = field ? field.value : '';
  fetch(location.pathname.replace(/\\/+$/, '') + '/tips');
  title.textContent = 'Request sent!';
})();`;
const STYLE = `
.server { color: red; }
`;
/** Our server renders this. */
const fate = routed
  ? html`Your tip is kept.`
  : html`Your tip waits on our
    server for an hour.`;
const page = html`<!doctype html>
<main data-token="${JSON.stringify({ a: "b" })}"${open ? raw(" hidden") : ""}>
  <p>${fate} A name is <b>optional</b>.${card ? " Cards go through Stripe." : ""}</p>
  <input placeholder="Your name">
</main>`;
'''

LINK_PAGE = '''<!doctype html><html><head><title>Add this phone</title>
<!-- What the server knows: nothing. --><style>.token { margin: 0 }</style></head>
<body><h1>Adding this phone</h1><p>Open the app &amp; scan.</p>
<script>var token = 1; // the server
var TEXTS = { en: { open: 'Open here' }, de: { open: 'Hier öffnen' } };
document.title = 'Sign in';</script></body></html>
'''

SIGN_IN_PAGE = '''<!doctype html><html><body><p id="msg">Signing you in…</p>
<script type="module">
import { getAuth } from "https://example.com/server.js";
const mint = httpsCallable(functions, "mintSessionToken"); // a token
finish({ error: "auth/server-error" });
show("Nothing is waiting to sign in.");
</script></body></html>
'''


def words(text, language="en", quotes=()):
    listed = CONFIG["common"] + CONFIG["languages"].get(language, [])
    return check.technical_words(check.tidy(text), listed, quotes)


class Words(unittest.TestCase):
    def test_found_next_to_any_script(self):
        for text in ("webhook", "Webhooks", "Webhook-URL", "Stripe-Webhook", "WEBHOOK.", "„Webhooks“",
                     "このwebhookは", "请打开webhook页面", "웹webhook을", "вебwebhookи", "τοwebhookτο",
                     "webhook'u", "webhookiin", "webhook_id", "webhook2", "ｗｅｂｈｏｏｋ", "web\u00adhook",
                     "web\u200bhook"):
            self.assertEqual(words(text, "de"), {"webhook"}, text)

    def test_api_in_all_its_forms(self):
        for text in ("API", "der API-Schlüssel", "APIキー", "API密钥", "API-ключ", "ключ API.", "API'niz", "APİ"):
            self.assertEqual(words(text, "de"), {"API"}, text)

    def test_part_of_another_word_is_fine(self):
        for text in ("Papier", "napiwki", "yapılan", "chapiteau", "observer", "conserver", "asynchron",
                     "syncopated", "secretary", "éapi", "risk_"):
            self.assertEqual(words(text), set(), text)

    def test_other_spellings(self):
        for text in ("web hook", "Web-Hooks", "back end", "Back-End", "end point", "end-points"):
            self.assertEqual(len(words(text, "de")), 1, text)
        self.assertEqual(words("error-code, cloud-account", "de"), {"error code", "cloud account"})
        self.assertEqual(words("weekend points at the back, end of the web"), set())

    def test_english_words_in_other_languages(self):
        for text in ("Push-Session", "restricted", "Encryption", "cipher", "cloud account", "anonymous account",
                     "permission scope", "browser store", "error codes", "misconfigured", "unauthorized"):
            self.assertEqual(len(words(text, "de")), 1, text)

    def test_forms_of_english_words(self):
        for text in ("unencrypted", "decrypted", "synchronized", "synchronise", "unsynced", "caching", "relayed"):
            self.assertEqual(len(words(text)), 1, text)
        self.assertEqual(words("Tu peux relayer ce message à tes amis", "fr"), set())

    def test_start_of_a_key(self):
        self.assertEqual(words("It starts with rk_live_…", "fr"), {"rk_"})

    def test_harmless_in_another_language(self):
        self.assertEqual(words("Une session secrète se cache, c'est un secret.", "fr"), set())
        self.assertEqual(words("A cached session"), {"cache", "session"})

    def test_quote_covers_only_itself(self):
        quotes = ["Webhooks"]
        self.assertEqual(words("Tap “Webhooks” in Stripe", quotes=quotes), set())
        self.assertEqual(words("Tap “Webhooks”, then the webhook", quotes=quotes), {"webhook"})
        self.assertEqual(words("Tap “Webhooks” next to the token", quotes=quotes), {"token"})
        self.assertEqual(words("Tap “webhooks”", quotes=quotes), {"webhook"})
        self.assertEqual(words("MyWebhooks", quotes=quotes), {"webhook"})

    def test_listed_quotes(self):
        quotes = [e["quote"] for e in CONFIG["allowed_quotes"]]
        self.assertEqual(words("Fans tip to push it up", quotes=quotes), set())
        self.assertEqual(words("Tap “Create key”, then allow push", quotes=quotes), {"push"})
        self.assertEqual(words("Jam session tonight, two jam sessions tomorrow", quotes=quotes), set())
        self.assertEqual(words("A jam session in a new session", quotes=quotes), {"session"})

    def test_every_exception_has_a_reason(self):
        for entry in CONFIG["allowed_quotes"] + CONFIG["allowed_places"]:
            self.assertTrue(entry["reason"].strip(), entry)


class Run(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for folder in (check.APP, check.WEBSITE):
            for language in ("en", "de"):
                self.write(f"{folder}/{language}.json", {"a.title": "Hi", "a.body": "Hi {token}"})
        self.write(check.NEWS, [{"id": "one", "text": {l: {"title": "Hi", "body": ["Hi"]} for l in ("en", "de")}}])
        self.write(check.PUSH, PUSH)
        self.write(check.TIP_PAGE, TIP_PAGE)
        self.write(check.LINK_PAGE, LINK_PAGE)
        self.write(check.SIGN_IN_PAGE, SIGN_IN_PAGE)
        self.config = json.loads(json.dumps(CONFIG))
        self.write(check.WORDS, self.config)
        self.waiting = "Your tip waits on our server for an hour."
        self.known = {check.TIP_PAGE: {self.waiting: ["server"]}}
        self.write(check.KNOWN, self.known)

    def write(self, path, content):
        full = self.root / path
        full.parent.mkdir(parents=True, exist_ok=True)
        full.write_text(content if isinstance(content, str) else json.dumps(content, ensure_ascii=False), "utf-8")

    def replace(self, path, old, new):
        text = (self.root / path).read_text("utf-8")
        self.assertIn(old, text)
        self.write(path, text.replace(old, new))

    def run_check(self, *args):
        run = subprocess.run([sys.executable, str(SCRIPT), "--root", str(self.root), *args],
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, encoding="utf-8")
        self.assertEqual(run.stderr, "")
        return run.returncode, run.stdout

    def assert_red(self, *parts):
        code, out = self.run_check()
        self.assertEqual(code, 1, out)
        for part in parts:
            self.assertIn(part, out)
        return out

    def assert_green(self):
        code, out = self.run_check()
        self.assertEqual(code, 0, out)
        return out

    def test_green(self):
        self.assertIn("Known places left: 1\n  en 1", self.assert_green())

    def test_names_file_text_word_and_what_to_do(self):
        self.write(f"{check.APP}/de.json", {"a.title": "Hallo", "a.body": "Der Webhook fehlt."})
        out = self.assert_red(f"file={check.APP}/de.json::", '"a.body"', '"webhook" is new here',
                              "Der Webhook fehlt.", "Say what happens for the artist", "1 new, 0 to take off")
        self.assertNotIn("a.title", out)

    def test_every_source_is_read(self):
        cases = [
            (f"{check.APP}/de.json", '"Hi"', '"Token"', '"a.title"'),
            (f"{check.WEBSITE}/de.json", '"Hi"', '"<b>Web</b>hook"', '"a.title"'),
            (check.NEWS, '["Hi"]', '["Token"]', '"one.de.body.0"'),
            (check.PUSH, "Trinkgeld kommt an.", "Token kommt an.", '"de.testBody"'),
            (check.PUSH, "Tips reach this phone.", "The server works.", '"en.testBody"'),
            (check.TIP_PAGE, "Request sent!", "Token sent!", '"Token sent!"'),
            (check.TIP_PAGE, "Your name", "Your token", '"Your token"'),
            (check.TIP_PAGE, " Cards go", " Tokens go", '"Tokens go through Stripe."'),
            (check.TIP_PAGE, "<b>optional</b>", "<b>encrypted</b>", '"{} A name is encrypted.{}"'),
            (check.LINK_PAGE, "Open the app", "Open the PWA", '"Open the PWA & scan."'),
            (check.LINK_PAGE, "'Sign in'", "'Token'", '"Token"'),
            (check.LINK_PAGE, "Hier öffnen", "Token öffnen", '"de.open"'),
            (check.LINK_PAGE, "Add this phone", "Add this token", '"Add this token"'),
            (check.SIGN_IN_PAGE, "Signing you in", "Refreshing your token", '"Refreshing your token…"'),
            (check.SIGN_IN_PAGE, "Nothing is waiting", "No session is waiting", '"No session is waiting to sign in."'),
        ]
        for path, old, new, place in cases:
            with self.subTest(path=path, new=new):
                before = (self.root / path).read_text("utf-8")
                self.replace(path, old, new)
                self.assert_red(f"file={path}::", place, "is new here")
                self.write(path, before)
        self.assert_green()

    def test_known_place_covers_only_its_word(self):
        self.write(f"{check.APP}/de.json", {"a.body": "Der Webhook fehlt."})
        self.write(check.KNOWN, {**self.known, f"{check.APP}/de.json": {"a.body": ["webhook"]}})
        self.assert_green()
        self.write(f"{check.APP}/de.json", {"a.body": "Der Webhook und das Token fehlen."})
        out = self.assert_red('"token" is new here')
        self.assertNotIn('"webhook"', out)

    def test_known_place_covers_only_its_language(self):
        self.write(f"{check.APP}/de.json", {"a.body": "Der Webhook fehlt."})
        self.write(check.KNOWN, {**self.known, f"{check.APP}/en.json": {"a.body": ["webhook"]}})
        self.assert_red(f"{check.APP}/de.json", "1 new, 1 to take off")

    def test_clean_place_is_red_until_it_leaves_the_list(self):
        self.replace(check.TIP_PAGE, "on our\n    server for an hour", "for an hour")
        self.assert_red(self.waiting, "is no longer here", "--remove-clean", "0 new, 1 to take off")
        code, _ = self.run_check("--remove-clean")
        self.assertEqual(code, 0)
        self.assertEqual(json.loads((self.root / check.KNOWN).read_text("utf-8")), {})
        self.assert_green()

    def test_remove_clean_never_adds(self):
        self.replace(check.PUSH, "Neues Trinkgeld", "Neues Token")
        code, _ = self.run_check("--remove-clean")
        self.assertEqual(code, 1)
        self.assertEqual(json.loads((self.root / check.KNOWN).read_text("utf-8")), self.known)

    def test_deleted_text_is_red_until_it_leaves_the_list(self):
        self.write(check.KNOWN, {**self.known, f"{check.APP}/en.json": {"gone": ["API"]}})
        self.assert_red('"gone"', "is no longer here")

    def test_allowed_place(self):
        self.write(f"{check.APP}/en.json", {"a.body": "Hi", "rights.body": "What the server may do."})
        self.assert_red('"rights.body"')
        self.config["allowed_places"] = [{"file": f"{check.APP}/en.json", "place": "rights.body", "reason": "r"}]
        self.write(check.WORDS, self.config)
        self.assert_green()
        self.write(f"{check.APP}/en.json", {"a.body": "Hi"})
        self.assert_red("allowed_places names a text that does not exist")

    def test_new_key_name(self):
        self.write(f"{check.APP}/de.json", {"b.body": "Der Webhook fehlt."})
        self.write(check.KNOWN, {**self.known, f"{check.APP}/de.json": {"a.body": ["webhook"]}})
        self.assert_red("1 new, 1 to take off", "A listed text that you edit has to lose its word",
                        "move its entry to the new name")
        self.write(check.KNOWN, {**self.known, f"{check.APP}/de.json": {"b.body": ["webhook"]}})
        self.assert_green()

    def test_code_that_reads_like_a_text(self):
        self.replace(check.PUSH, "Neues Trinkgeld", "Neues Token")
        self.assertIn("allowed_places", self.assert_red())
        self.replace(check.PUSH, "Neues Token", "Neues Trinkgeld")
        self.write(f"{check.APP}/de.json", {"a.body": "Token"})
        self.assertNotIn("allowed_places", self.assert_red())
        self.write(f"{check.APP}/de.json", {"a.body": "Hi"})
        self.replace(check.TIP_PAGE, "'Request sent!'", "mode === 'push' ? 'Yes' : 'No'")
        self.assert_red('"push"', "Is it code that nobody reads", "allowed_places")
        self.config["allowed_places"] = [{"file": check.TIP_PAGE, "place": "push", "reason": "Code."}]
        self.write(check.WORDS, self.config)
        self.assert_green()

    def test_own_broken_file_is_named(self):
        conflict = '{\n<<<<<<< HEAD\n "a": {}\n=======\n "b": {}\n>>>>>>> main\n}\n'
        no_reason = {**self.config, "allowed_quotes": [{"quote": "Share"}]}
        for path, content in ((check.KNOWN, conflict), (check.KNOWN, "[]"), (check.WORDS, conflict),
                              (check.WORDS, '{"common": [],}'), (check.WORDS, {}), (check.WORDS, no_reason)):
            with self.subTest(path=path, content=content):
                before = (self.root / path).read_text("utf-8")
                self.write(path, content)
                self.assert_red(f"::error::{path}: cannot be read", "merge conflict")
                self.write(path, before)
        (self.root / check.KNOWN).unlink()
        self.assert_red(f"::error::{check.KNOWN}: cannot be read")

    def test_a_source_that_reads_as_empty_is_red(self):
        for path, content in ((check.PUSH, "export {};\n"), (check.TIP_PAGE, ""), (check.LINK_PAGE, ""), (check.SIGN_IN_PAGE, ""),
                              (check.NEWS, []), (check.TIP_PAGE, "const a = `open"), (check.NEWS, "{")):
            with self.subTest(path=path, content=content):
                before = (self.root / path).read_text("utf-8")
                self.write(path, content)
                self.assert_red(f"::error::{path}: ")
                self.write(path, before)
        (self.root / check.WEBSITE / "de.json").unlink()
        self.assert_red(f"{check.WEBSITE}: no texts found for de")


if __name__ == "__main__":
    unittest.main()
