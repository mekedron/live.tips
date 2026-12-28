#!/usr/bin/env python3
"""Render the "What's new" page in every language.

    app/assets/news.json  ->  _site/changelog/index.html
                              _site/de/changelog/index.html ...

The list is the one the app ships (see "News" in app/README.md), so the page
and the app never tell two stories. An entry that is incomplete in any language
fails the build: the footer links here from every page.

An entry with `withKeyMove` appears here together with the card in the app: one
switch, kStripeKeyMoveLastDay in app/lib/state/stripe_move.dart, turns on both.

An important entry carries its label here but no button: the button opens a
screen of the app.

Called by build_site.py, which owns the locale registry and merges the sitemap.
"""
import os

from site_common import (APP_I18N, changelog_path, esc, font_preloads, js_literal, legal_path,
                         load_strings, load_template, news_text, published_news, render,
                         sitemap_url, write)


def long_date(iso, s):
    """`2026-08-06` the way the language of the strings `s` writes a day."""
    year, month, day = (int(p) for p in iso.split("-"))
    return s["date_long"].format(d=day, m=s["date_months"].split()[month - 1], y=year)


def news_item(entry, code, s, app_strings):
    t = entry["text"][code]
    badge = ('<span class="post-badge">%s</span>' % esc(s["changelog_important"])
             if entry.get("important") else "")
    return "\n".join([
        '      <li id="%s">' % entry["id"],
        '        <div class="post-meta"><time datetime="%s">%s</time>%s</div>'
        % (entry["date"], esc(long_date(entry["date"], s)), badge),
        "        <h2>%s</h2>" % esc(news_text(t["title"], app_strings)),
        *("        <p>%s</p>" % esc(news_text(p, app_strings)) for p in t["body"]),
        "      </li>",
    ])


def build(out_dir, base, ctx):
    """Render the page in every locale. Returns (sitemap_urls, count)."""
    default, locales, codes = ctx["default"], ctx["locales"], ctx["codes"]
    names, flags = ctx["names"], ctx["flags"]
    template = load_template("templates/changelog.html")
    news = published_news(codes)
    app_strings, _ = load_strings(APP_I18N, codes)

    def abs_url(code):
        return base + changelog_path(code, default)

    alternates = [("x-default", abs_url(default))] + [(c, abs_url(c)) for c in codes]
    hreflang_links = "\n".join('<link rel="alternate" hreflang="%s" href="%s">' % pair
                               for pair in alternates)
    alt_urls = {c: changelog_path(c, default) for c in codes}

    urls_out = []
    for code in codes:
        s = ctx["site_strings"][code]
        loc = next(l for l in locales if l["code"] == code)
        subs = {k: esc(v) for k, v in s.items()}
        subs.update({
            "logo_href": "/" if code == default else "/%s/" % code,
            "nav_links": "",
            "app_href": "/app/?lang=%s" % code,
            "blog_href": "/blog/" if code == default else "/%s/blog/" % code,
            "changelog_href": changelog_path(code, default),
            "privacy_href": legal_path("privacy", code, default),
            "terms_href": legal_path("terms", code, default),
            "dpa_href": legal_path("dpa", code, default),
            "gh_stars_badge": ctx["gh_stars_badge"],
            "html_lang": code,
            "canonical_url": abs_url(code),
            "og_url": abs_url(code),
            "og_image": base + "/og-image.png",
            "og_locale": loc["og_locale"],
            "og_locale_alternates": "\n".join(
                '<meta property="og:locale:alternate" content="%s">' % l["og_locale"]
                for l in locales if l["code"] != code),
            "hreflang_links": hreflang_links,
            "font_preloads": font_preloads(loc),
            "lang_switcher_options": "".join(
                '<option value="%s"%s>%s</option>'
                % (esc(alt_urls[c]), " selected" if c == code else "",
                   esc(("%s %s" % (flags[c], names[c])).strip()))
                for c in codes),
            "current_flag": esc(flags[code]),
            "i18n_js": js_literal({"theme": s["theme"]}),
            "locales_js": ctx["locales_js"],
            "alt_urls_js": js_literal(alt_urls),
            "code": code,
            "title_suffix": " — live.tips",
            "doc_title": esc(s["foot_changelog"]),
            "doc_lede": esc(s["changelog_lede"]),
            "meta_description": esc(s["changelog_lede"]),
            "news_items": "\n".join(news_item(e, code, s, app_strings[code]) for e in news),
        })
        write(os.path.join(out_dir, changelog_path(code, default).strip("/"), "index.html"),
              render(template, subs))
        urls_out.append(sitemap_url(abs_url(code), alternates,
                                    lastmod=news[0]["date"] if news else None))
    return urls_out, len(codes)
