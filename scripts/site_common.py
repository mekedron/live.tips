#!/usr/bin/env python3
"""Shared plumbing for the two static-site builders.

`build_site.py` renders the localized landing pages and `build_blog.py` renders
the localized blog; both read the same locale registry, fill the same
`{{placeholder}}` templates, and splice in the same `website/i18n/partials/`
chrome. Everything they agree on lives here.
"""
import datetime
import html
import json
import os
import re
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB = os.path.join(ROOT, "website")
I18N = os.path.join(WEB, "i18n")
STRINGS = os.path.join(I18N, "strings")
PARTIALS = os.path.join(I18N, "partials")
TEMPLATES = os.path.join(I18N, "templates")
APP_I18N = os.path.join(ROOT, "app", "assets", "i18n")
NEWS = os.path.join(ROOT, "app", "assets", "news.json")

PLACEHOLDER_RE = re.compile(r"\{\{\s*([\w.\-]+)\s*\}\}")

# `{{> partials/x.html}}` splices a file in verbatim, before any {{key}} is
# substituted — so a partial can carry its own placeholders. `>` is outside
# PLACEHOLDER_RE's character class, so the two passes never see each other's
# tokens. Partials are stored without a trailing newline; the include token's
# own line break supplies it.
INCLUDE_RE = re.compile(r"\{\{>\s*([\w./\-]+)\s*\}\}")


class BuildError(Exception):
    """A content mistake the author must fix; fails the build rather than
    quietly publishing a broken page."""


def load_json(path):
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def esc(s):
    return html.escape(s, quote=True)


def js_literal(obj):
    """JSON for embedding in a <script>; neutralize any </script> break-out."""
    return json.dumps(obj, ensure_ascii=False).replace("<", "\\u003c")


def home_path(code, default):
    return "/" if code == default else "/%s/" % code


def loc_url(base, code, default):
    return base + "/" if code == default else "%s/%s/" % (base, code)


def legal_path(slug, code, default):
    """URL of a legal page (`privacy` | `terms` | `dpa`) in one language.

    Lives here rather than in build_legal.py because the shared footer links to
    every document from every page, so all three builders need it — and routing
    it through build_legal would make build_blog import it circularly.
    """
    return "/%s/" % slug if code == default else "/%s/%s/" % (code, slug)


def changelog_path(code, default):
    """URL of the "What's new" page in one language. Here for the same reason as
    `legal_path`: the shared footer links to it from every page."""
    return legal_path("changelog", code, default)


def resolve_includes(text, depth=0):
    if depth > 8:
        raise RuntimeError("include nesting too deep — cycle in {{> …}}?")

    def repl(m):
        with open(os.path.join(I18N, m.group(1)), encoding="utf-8") as fh:
            return resolve_includes(fh.read(), depth + 1)
    return INCLUDE_RE.sub(repl, text)


def render(template, subs):
    """Fill {{key}} slots. One non-rescanning pass: a value may contain markup,
    but a `{{key}}` inside a value is left alone — render it before you pass it."""
    def repl(m):
        key = m.group(1)
        if key not in subs:
            raise KeyError("template placeholder {{%s}} has no value" % key)
        return subs[key]
    return PLACEHOLDER_RE.sub(repl, template)


def load_template(name):
    """Read a template (relative to website/i18n/) with its includes expanded."""
    with open(os.path.join(I18N, name), encoding="utf-8") as fh:
        return resolve_includes(fh.read())


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


def load_locales():
    """The locale registry: (default_code, locale_dicts, codes, names, flags)."""
    reg = load_json(os.path.join(I18N, "locales.json"))
    locales = reg["locales"]
    codes = [l["code"] for l in locales]
    return (reg["default"], locales, codes,
            {l["code"]: l["name"] for l in locales},
            {l["code"]: l.get("flag", "") for l in locales})


def load_strings(directory, codes, warn_on_missing_file=True):
    """Merge each locale's strings over the English source of truth.

    Returns (all_strings, warnings). A missing key always falls back to English;
    `warn_on_missing_file` controls whether an entirely absent file is worth
    complaining about — it is for the landing (every locale is translated), it
    is not for the blog (most locales start out English-only by design).
    """
    en = load_json(os.path.join(directory, "en.json"))
    label = os.path.basename(directory)
    all_strings, warnings = {}, []
    for code in codes:
        path = os.path.join(directory, "%s.json" % code)
        exists = os.path.exists(path)
        data = load_json(path) if exists else {}
        if not exists:
            if warn_on_missing_file:
                warnings.append("  %s/%s.json missing — English fallback for all keys"
                                % (label, code))
        else:
            missing = [k for k in en if k not in data]
            if missing:
                warnings.append("  %s/%s.json missing %d key(s): %s"
                                % (label, code, len(missing), ", ".join(missing[:8])
                                   + (" …" if len(missing) > 8 else "")))
        merged = dict(en)
        merged.update({k: v for k, v in data.items() if k in en})
        all_strings[code] = merged
    return all_strings, warnings


GH_REPO = "mekedron/live.tips"


def gh_stars_badge(repo=GH_REPO, timeout=5):
    """The header's star count, resolved HERE rather than in the browser.

    The page used to `fetch()` api.github.com on every load, which handed every
    visitor's IP, User-Agent and Referer to GitHub's API — for a number that
    changes a few times a day. Baking it in at deploy time keeps the badge and
    keeps visitors away from GitHub's API, which /privacy/ does not list. A build with no network (or a rate-limited CI runner)
    silently drops the badge rather than failing the deploy.
    """
    req = urllib.request.Request(
        "https://api.github.com/repos/%s" % repo,
        headers={"User-Agent": "live.tips-site-build", "Accept": "application/vnd.github+json"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            n = json.load(resp).get("stargazers_count")
    except (urllib.error.URLError, TimeoutError, ValueError, OSError):
        return ""
    if not isinstance(n, int):
        return ""
    txt = "%sk" % ("%.1f" % (n / 1000)).rstrip("0").rstrip(".") if n >= 1000 else str(n)
    return '<span class="star-badge" aria-hidden="true">%s</span>' % esc(txt)


def font_preloads(loc):
    """Latin-1 always; plus the extra subset this locale's script needs, so its
    glyphs don't wait on lazy discovery. Every page can still render any glyph
    via the @font-face unicode-range rules — this just preloads the common case."""
    def preload(stem):
        return ('<link rel="preload" href="/fonts/%s.woff2" as="font" type="font/woff2" crossorigin>'
                % stem)
    out = [preload("outfit-latin"), preload("notosans-latin")]
    if loc["script"] == "latinext":
        out += [preload("outfit-latinext"), preload("notosans-latinext")]
    elif loc["script"] == "cyrillic":
        out.append(preload("notosans-cyrillic"))
    elif loc["script"] == "greek":
        out.append(preload("notosans-greek"))
    return "\n".join(out)


def sitemap_url(loc, alternates, lastmod=None):
    """One <url> entry carrying its OWN hreflang alternates.

    `alternates` is a list of (hreflang, href) pairs — the blog needs this to be
    per-URL, because a post is only announced in the languages it exists in.
    """
    out = ["  <url>", "    <loc>%s</loc>" % esc(loc)]
    if lastmod:
        out.append("    <lastmod>%s</lastmod>" % lastmod)
    for hreflang, href in alternates:
        out.append('    <xhtml:link rel="alternate" hreflang="%s" href="%s"/>'
                   % (hreflang, esc(href)))
    out.append("  </url>")
    return "\n".join(out)


def sitemap_document(entries):
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"\n'
            '        xmlns:xhtml="http://www.w3.org/1999/xhtml">\n'
            + "\n".join(entries) + "\n</urlset>\n")


# --- News: one list for the app and for /changelog/ -------------------------

# What an entry may say about whom it concerns, and which screen its button may
# open. The app's enums (app/lib/domain/news.dart) carry the same names.
NEWS_AUDIENCES = ("stripe", "account", "stripeOnServer")
NEWS_ACTIONS = ("songRequests", "stripeKeyMove")

NEWS_KEYS = {"id", "date", "important", "for", "opens", "withKeyMove", "text"}

# The switch of the app for the move of Stripe keys. News of the move is out
# only while it is set.
KEY_MOVE = os.path.join(ROOT, "app", "lib", "state", "stripe_move.dart")
KEY_MOVE_RE = re.compile(r"^const kStripeKeyMoveLastDay = '([^']*)';$", re.M)

# `{settings.requests.row_title}` in a news text stands for the name the app
# shows for that row or button in the reader's language.
NEWS_NAME_RE = re.compile(r"\{([\w.-]+)\}")


def load_news(codes, path=NEWS):
    """Every news entry, newest first. Raises BuildError naming every gap."""
    news, errors = load_json(path), []
    app_en = load_json(os.path.join(APP_I18N, "en.json"))
    seen = set()
    for n, entry in enumerate(news):
        where = "news.json: %s" % entry.get("id", "entry %d" % (n + 1))

        def fail(msg):
            errors.append("%s: %s" % (where, msg))

        if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", str(entry.get("id", ""))):
            fail("`id` must be lower-case words joined by dashes")
        if entry.get("id") in seen:
            fail("`id` is used twice")
        seen.add(entry.get("id"))
        try:
            if datetime.date.fromisoformat(entry["date"]).isoformat() != entry["date"]:
                raise ValueError
        except (KeyError, TypeError, ValueError):
            fail("`date` must be a day like 2026-08-06")
        for key in sorted(set(entry) - NEWS_KEYS):
            fail("unknown field `%s`" % key)
        for key in ("important", "withKeyMove"):
            if not isinstance(entry.get(key, False), bool):
                fail("`%s` must be true or false" % key)
        for audience in entry.get("for", []):
            if audience not in NEWS_AUDIENCES:
                fail("`for` knows %s, not %r" % (", ".join(NEWS_AUDIENCES), audience))
        if "opens" in entry:
            if entry["opens"] not in NEWS_ACTIONS:
                fail("`opens` knows %s, not %r" % (", ".join(NEWS_ACTIONS), entry["opens"]))
            if not entry.get("important"):
                fail("only an important entry has a page, and so a button")

        fields = {"title", "body"}
        if entry.get("important"):
            fields.add("summary")
        if "opens" in entry:
            fields.add("button")
        text = entry.get("text", {})
        for code in sorted(set(text) - set(codes)):
            fail("%s is not a language of live.tips" % code)
        names = None
        for code in codes:
            if code not in text:
                fail("no text in %s" % code)
                continue
            t = text[code]
            for key in sorted(fields - set(t)):
                fail("%s has no `%s`" % (code, key))
            for key in sorted(set(t) - fields):
                fail("%s has a `%s` this entry does not use" % (code, key))
            body = t.get("body", [])
            if not isinstance(body, list) or not body:
                fail("%s: `body` must be a list of paragraphs" % code)
                body = []
            strings = [t[k] for k in ("title", "summary", "button") if k in t] + body
            if not all(isinstance(v, str) and v.strip() for v in strings):
                fail("%s has an empty text" % code)
                continue
            used = sorted(NEWS_NAME_RE.findall(" ".join(strings)))
            for key in used:
                if key not in app_en:
                    fail("%s names {%s}, which app/assets/i18n/en.json does not have"
                         % (code, key))
            if names is None:
                names = used
            elif used != names:
                fail("%s names other rows or buttons than %s" % (code, codes[0]))
    dates = [str(e.get("date")) for e in news]
    if dates != sorted(dates, reverse=True):
        errors.append("news.json: the newest entry must come first")
    if errors:
        raise BuildError("\n".join(errors))
    return news


def key_move_ends(path=KEY_MOVE):
    """The last day of the key move, or "" while it is switched off. The
    environment variable STRIPE_KEY_MOVE_ENDS wins, to look at a build."""
    with open(path, encoding="utf-8") as fh:
        found = KEY_MOVE_RE.findall(fh.read())
    if len(found) != 1:
        raise BuildError("%s: kStripeKeyMoveLastDay not found" % path)
    day = os.environ.get("STRIPE_KEY_MOVE_ENDS", found[0])
    try:
        if day and datetime.date.fromisoformat(day).isoformat() != day:
            raise ValueError
    except ValueError:
        raise BuildError("the last day of the key move must be a day like "
                         "2027-01-31, not %r" % day) from None
    return day


def published_news(codes):
    """The entries that are out, as the app decides it (newsEntriesProvider)."""
    moving = key_move_ends()
    return [e for e in load_news(codes) if moving or not e.get("withKeyMove")]


def news_text(text, app_strings):
    """`text` with every {app.key} replaced by the name the app shows for it."""
    return NEWS_NAME_RE.sub(lambda m: app_strings[m.group(1)], text)
