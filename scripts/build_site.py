#!/usr/bin/env python3
"""Render the localized landing pages from one template + per-language strings.

The marketing site is authored ONCE as `website/i18n/template.html` with
`{{placeholder}}` slots. This script fills those slots from
`website/i18n/strings/<code>.json` (one file per language; `en.json` is the
English source of truth) and writes a static page per locale:

    _site/index.html         English  (root, canonical)
    _site/en/index.html      English  (alias, canonical -> root)
    _site/de/index.html      Deutsch
    _site/es/index.html      Español
    ... one dir per locale in website/i18n/locales.json ...

It then hands off to `build_blog.py`, which renders the localized Markdown blog
into the same tree, and merges both sets of URLs into one `sitemap.xml` (each
entry carrying its own hreflang alternates). Static assets from `website/`
(fonts, icons, og-image, robots.txt) are copied across. Every page gets a full
hreflang cluster, a per-locale <select> switcher, and the embedded data the
cross-language banner needs — all derived here, so adding a language is just a
new strings/<code>.json plus an entry in locales.json.

Shared plumbing (template engine, partial includes, locale loading, sitemap
emission) lives in `site_common.py`.

Usage (also run verbatim by .github/workflows/pages.yml):
    python3 scripts/build_site.py --out _site
    python3 scripts/build_site.py --out /tmp/lt-site --base https://live.tips
"""
import argparse
import hashlib
import os
import shutil
import sys

import build_blog
import build_changelog
import build_legal
from site_common import (STRINGS, WEB, BuildError, changelog_path, esc, font_preloads, gh_stars_badge, home_path,
                         js_literal, legal_path, load_locales, load_strings, load_template,
                         loc_url, render, sitemap_document, sitemap_url, write)

# Values that legitimately contain inline markup (<br>, <em>, <strong>) and so
# are injected verbatim; every other string is HTML-escaped.
HTML_KEYS = {"hero_h1", "hero_sub", "stage_caption", "cta_h2"}

# Runtime strings handed to the page's JS (see the chrome partial's `var I18N = …`).
JS_KEYS = ("goal_tmpl", "goal_reached_tmpl", "tip_tmpl", "theme")

# The demo HUD's initial numbers, matching the renderer boot state in the
# template's script, so localized static text doesn't flash then change.
INIT = {"total": "$58.00", "done": "$58", "goal": "$100", "pct": "58",
        "name": "Anna S.", "amount": "$5.00"}


def version(*paths):
    """A short hash of these files. It goes into their address as ?v=, so that a browser
    that kept an older file asks for the new one."""
    h = hashlib.sha256()
    for path in paths:
        with open(path, "rb") as fh:
            h.update(fh.read())
    return h.hexdigest()[:10]


def build(out_dir, base):
    base = base.rstrip("/")
    template = load_template("template.html")
    default, locales, codes, names, flags = load_locales()

    # Load every locale's strings up front (English-filled for any gaps) so the
    # banner table can carry each language's own invitation phrase.
    all_strings, warnings = load_strings(STRINGS, codes)

    look = os.path.join(WEB, "look")
    look_version = version(*(os.path.join(look, n) for n in sorted(os.listdir(look))))
    # The stage page names its scripts with their versions, so its own text is enough.
    stage_version = version(os.path.join(os.path.dirname(WEB), "app", "assets", "stage", "index.html"))

    # Resolved once, here, instead of by a fetch() in every visitor's browser.
    stars = gh_stars_badge()
    if not stars:
        warnings.append("  GitHub star count unavailable — header badge omitted")

    # Cross-language banner data (constant across pages): code, endonym, and the
    # "also available in …" phrase written IN that language.
    locales_js = js_literal([{"c": c, "n": names[c], "b": all_strings[c]["banner"], "f": flags[c]}
                             for c in codes])

    # hreflang cluster (constant): x-default + English -> site root, others -> /code/.
    hreflang = ['<link rel="alternate" hreflang="x-default" href="%s">' % (base + "/")]
    for c in codes:
        hreflang.append('<link rel="alternate" hreflang="%s" href="%s">'
                        % (c, loc_url(base, c, default)))
    hreflang_links = "\n".join(hreflang)

    def page(code):
        s = all_strings[code]
        loc = next(l for l in locales if l["code"] == code)
        canon = loc_url(base, code, default)

        subs = {}
        for k, v in s.items():
            subs[k] = v if k in HTML_KEYS else esc(v)
        # An empty line in this text starts a new paragraph.
        subs["sec_lede"] = subs["sec_lede"].replace("\n\n", '</p>\n    <p class="lede">')

        # Language <select> options (flag + endonym), current one preselected.
        # The same options feed both the desktop pill select and the mobile
        # circular-flag switcher, so the native picker always lists names.
        opts = []
        for c in codes:
            sel = " selected" if c == code else ""
            full = ("%s %s" % (flags[c], names[c])).strip()
            opts.append('<option value="%s"%s>%s</option>'
                        % (home_path(c, default), sel, esc(full)))
        # og:locale:alternate for every other locale.
        alts = "\n".join('<meta property="og:locale:alternate" content="%s">' % l["og_locale"]
                         for l in locales if l["code"] != code)
        # The header partial is shared with the blog, which anchors its logo at
        # the locale home and carries a different nav. `nav_links` is rendered
        # here rather than left as nested placeholders because the substitution
        # is a single non-rescanning pass.
        nav_links = ('<nav class="main">\n'
                     '      <a href="#jar">%s</a>\n'
                     '      <a href="#how">%s</a>\n'
                     '      <a href="#requests">%s</a>\n'
                     '      <a href="#security">%s</a>\n'
                     '    </nav>' % (esc(s["nav_jar"]), esc(s["nav_how"]), esc(s["nav_requests"]), esc(s["nav_security"])))

        subs.update({
            "logo_href": "#top",
            "nav_links": nav_links,
            "html_lang": code,
            # Carry the page's language into the app so it opens in the same
            # language the visitor is reading the landing page in.
            "app_href": "/app/?lang=%s" % code,
            "blog_href": "/blog/" if code == default else "/%s/blog/" % code,
            "privacy_href": legal_path("privacy", code, default),
            "terms_href": legal_path("terms", code, default),
            "dpa_href": legal_path("dpa", code, default),
            "changelog_href": changelog_path(code, default),
            "gh_stars_badge": stars,
            "canonical_url": canon,
            "og_url": canon,
            "og_locale": loc["og_locale"],
            "og_locale_alternates": alts,
            "hreflang_links": hreflang_links,
            "font_preloads": font_preloads(loc),
            "lang_switcher_options": "".join(opts),
            "current_flag": esc(flags[code]),
            "i18n_js": js_literal({k: s[k] for k in JS_KEYS}),
            "locales_js": locales_js,
            # The landing's per-locale twin is always the locale home, which the
            # banner already derives; only the blog needs an override table.
            "alt_urls_js": "{}",
            "code": code,
            "look_v": look_version,
            "stage_v": stage_version,
            "hud_total_static": esc(INIT["total"]),
            "hud_goal_static": esc(s["goal_tmpl"].replace("{done}", INIT["done"])
                                   .replace("{goal}", INIT["goal"]).replace("{pct}", INIT["pct"])),
            "toast_title_static": esc(s["tip_tmpl"].replace("{name}", INIT["name"])
                                      .replace("{amount}", INIT["amount"])),
        })
        return render(template, subs)

    # Emit root (English) + one directory per locale.
    write(os.path.join(out_dir, "index.html"), page(default))
    for code in codes:
        write(os.path.join(out_dir, code, "index.html"), page(code))

    # Static assets: everything under website/ except the i18n sources, the blog's
    # Markdown sources (build_blog.py renders those, and copying them here would
    # shadow the rendered tree), the internal README, and the files this build
    # (re)generates.
    skip = {"i18n", "blog", "legal", "README.md", "index.html", "sitemap.xml"}
    for name in sorted(os.listdir(WEB)):
        if name in skip:
            continue
        src = os.path.join(WEB, name)
        dst = os.path.join(out_dir, name)
        if os.path.isdir(src):
            shutil.copytree(src, dst, dirs_exist_ok=True)
        else:
            os.makedirs(out_dir, exist_ok=True)
            shutil.copy2(src, dst)

    # The blog renders into the same tree and returns its own sitemap entries.
    # It reuses this build's locale registry and landing strings — the blog pages
    # wear the same header, footer and banner, whose copy lives in strings/.
    shared_ctx = {
        "default": default, "locales": locales, "codes": codes,
        "names": names, "flags": flags, "locales_js": locales_js,
        "site_strings": all_strings, "gh_stars_badge": stars,
    }
    blog_urls, blog_warnings, blog_stats = build_blog.build(out_dir, base, shared_ctx)
    warnings += blog_warnings

    # The legal pages (privacy, terms, dpa) render from Markdown into the same chrome,
    # one page per document per locale — the footer links to them from every page,
    # so every locale must have one.
    legal_urls, legal_warnings, legal_pages = build_legal.build(out_dir, base, shared_ctx)
    warnings += legal_warnings

    # "What's new" (/changelog/), from the same list the app ships.
    changelog_urls, changelog_pages = build_changelog.build(out_dir, base, shared_ctx)

    # Sitemap: root + each /code/ (the /en/ alias and disallowed /app/, /stage/
    # are deliberately absent), every landing entry carrying the full hreflang
    # set. Blog entries bring their own — a post is only announced in the
    # languages it has actually been translated into.
    landing_alts = [("x-default", base + "/")]
    landing_alts += [(c, loc_url(base, c, default)) for c in codes]
    urls = [sitemap_url(loc_url(base, c, default), landing_alts) for c in codes]
    write(os.path.join(out_dir, "sitemap.xml"),
          sitemap_document(urls + blog_urls + changelog_urls + legal_urls))

    print("Built %d locales into %s" % (len(codes), out_dir))
    print("  pages: / (root) + " + ", ".join("/%s/" % c for c in codes))
    print("  blog:  %d post(s), %d translation(s), %d page(s), %d feed(s)"
          % (blog_stats["posts"], blog_stats["translations"],
             blog_stats["pages"], blog_stats["feeds"]))
    print("  legal: %d page(s) — /privacy/, /terms/ and /dpa/ in every locale" % legal_pages)
    print("  news:  %d page(s) — /changelog/ in every locale" % changelog_pages)
    if warnings:
        print("Warnings:")
        print("\n".join(warnings))


def main():
    ap = argparse.ArgumentParser(description="Render the localized live.tips landing pages.")
    ap.add_argument("--out", required=True, help="output directory (e.g. _site)")
    ap.add_argument("--base", default="https://live.tips", help="canonical origin")
    args = ap.parse_args()
    try:
        build(args.out, args.base)
    except BuildError as e:
        # A mistake in someone's text, not a crash. Say what to fix, and
        # don't bury it under a traceback nobody needs.
        sys.exit("Content error — %s" % e)


if __name__ == "__main__":
    main()
