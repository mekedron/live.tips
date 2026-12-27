#!/usr/bin/env python3
"""Regenerate lib/domain/news_entries.g.dart from assets/news.json.

The news is part of the app build: no request, no loading state, and nothing
a live.tips server hears about. Run this after editing assets/news.json:

    python3 tool/gen_news.py

It refuses an entry that is incomplete in any language, with the same check the
website build runs (load_news in scripts/site_common.py).
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "..", "scripts"))

from site_common import BuildError, load_locales, load_news  # noqa: E402

OUT = os.path.join(ROOT, "lib/domain/news_entries.g.dart")


def dart(s):
    return json.dumps(s, ensure_ascii=False).replace("$", "\\$")


try:
    news = load_news(load_locales()[2])
except BuildError as e:
    sys.exit(str(e))

lines = [
    "// GENERATED — do not edit by hand.",
    "// Regenerate after changing assets/news.json:",
    "//   python3 tool/gen_news.py",
    "library;",
    "",
    "import 'news.dart';",
    "",
    "const List<NewsEntry> kNews = [",
]
for e in news:
    lines += ["  NewsEntry(", f"    id: {dart(e['id'])},", f"    date: {dart(e['date'])},"]
    if e.get("important"):
        lines.append("    important: true,")
    if e.get("for"):
        lines.append("    audience: {%s}," % ", ".join("NewsAudience." + a for a in e["for"]))
    if "opens" in e:
        lines.append(f"    action: NewsAction.{e['opens']},")
    if e.get("withKeyMove"):
        lines.append("    withKeyMove: true,")
    lines.append("    text: {")
    for code, t in e["text"].items():
        lines.append(f"      {dart(code)}: NewsText(")
        for key in ("title", "summary", "button"):
            if key in t:
                lines.append(f"        {key}: {dart(t[key])},")
        lines.append("        body: [")
        lines += [f"          {dart(p)}," for p in t["body"]]
        lines += ["        ],", "      ),"]
    lines += ["    },", "  ),"]
lines.append("];")
with open(OUT, "w", encoding="utf-8") as fh:
    fh.write("\n".join(lines) + "\n")
print(f"wrote {OUT} with {len(news)} entries")
