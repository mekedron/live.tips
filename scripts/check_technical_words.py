#!/usr/bin/env python3
"""Fail when a text that artists or fans read holds a technical word.

technical_words.json has the words: "common" for every language, "languages" for
the words of one language. A word stands alone unless it carries a star: "API"
finds "API-Schlüssel" but not "Papier", "token*" also finds "tokens". A space also
finds a hyphen: "web hook" is "web-hook" too.

technical_words_known.json has the places that hold such a word today. Each entry
covers only the words it names. An entry whose word is gone fails the check too,
so that the list shrinks with every text that gets better.

Legal texts and blog posts are not read. The check cannot tell whether a sentence
is simple. That is left to people.

    python3 scripts/check_technical_words.py
    python3 scripts/check_technical_words.py --remove-clean
"""
import argparse
import json
import re
import sys
import unicodedata
from html.parser import HTMLParser
from pathlib import Path
from typing import NamedTuple

WORDS = "scripts/technical_words.json"
KNOWN = "scripts/technical_words_known.json"

APP = "app/assets/i18n"
WEBSITE = "website/i18n/strings"
NEWS = "app/assets/news.json"
PUSH = "firebase/functions/src/push-strings.ts"
TIP_PAGE = "firebase/functions/src/tip-page.ts"
LINK_PAGE = "firebase/hosting-public/link.html"
SIGN_IN_PAGE = "firebase/hosting-public/signin.html"

# Stands for a value that is filled in later, such as {amount}. It is no letter.
HOLE = "\ufffc"


class Text(NamedTuple):
    file: str
    place: str  # the key, or the text itself where the file has no keys
    language: str
    value: str


class Problem(Exception):
    """The check cannot do its work, for example because a file has a new form."""


# ---------------------------------------------------------------- HTML

INLINE = {"a", "abbr", "b", "code", "em", "i", "small", "span", "strong", "sub", "sup", "u", "wbr"}
READ_ATTRIBUTES = {"alt", "aria-label", "label", "placeholder", "title", "value"}


class _Page(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.texts, self.scripts, self.current, self.inside = [], [], "", None

    def end_text(self):
        self.texts.append(self.current)
        self.current = ""

    def handle_starttag(self, tag, attrs):
        if tag not in INLINE:
            self.end_text()
        if tag in ("script", "style"):
            self.inside = tag
        attributes = dict(attrs)
        self.texts += [v for k, v in attrs if k in READ_ATTRIBUTES and v]
        if tag == "meta" and re.search("description|title", attributes.get("name") or attributes.get("property") or ""):
            self.texts.append(attributes.get("content") or "")

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        self.inside = None

    def handle_endtag(self, tag):
        self.inside = None
        if tag not in INLINE:
            self.end_text()

    def handle_data(self, data):
        if self.inside == "script":
            self.scripts.append(data)
        elif self.inside is None:
            self.current += data


def html_texts(source):
    """The visible texts of a page or a piece of one, and its scripts."""
    page = _Page()
    page.feed(source)
    page.close()
    page.end_text()
    return page.texts, page.scripts


# ---------------------------------------------------- TypeScript, JavaScript

ESCAPE = re.compile(r"\\(?:u\{([0-9a-fA-F]+)\}|u([0-9a-fA-F]{4})|x([0-9a-fA-F]{2})|(\r\n|.))", re.S)
SIMPLE = {"n": "\n", "t": "\t", "r": "\r", "b": "\b", "f": "\f", "v": "\v", "0": "\0", "\n": "", "\r\n": ""}


def unescape(literal):
    def one(m):
        code = m[1] or m[2] or m[3]
        return chr(int(code, 16)) if code else SIMPLE.get(m[4], m[4])
    # A pair of \u escapes is one character, for example an emoji.
    return ESCAPE.sub(one, literal).encode("utf-16", "surrogatepass").decode("utf-16", "replace")


def is_code(string):
    """A path, an attribute or a name such as "./server", "data-token" and "mintToken"."""
    return re.fullmatch(r"[a-z0-9]+(?:[A-Z][a-z0-9]*)+", string) is not None or re.fullmatch(r"[a-z0-9_./:#=\[\]\"-]*[_./:#=\[\]-][a-z0-9_./:#=\[\]\"-]*", string) is not None


def code_strings(source):
    """Every string in the code as (start, value). Comments are left out."""
    found = []

    def code(i, closing):
        last = ""  # the last character that is neither space nor comment
        while i < len(source):
            c = source[i]
            if source.startswith("//", i):
                i = source.find("\n", i)
                if i < 0:
                    break
            elif source.startswith("/*", i):
                end = source.find("*/", i + 2)
                if end < 0:
                    raise Problem("a comment without an end")
                i = end + 2
            elif c in "\"'":
                m = re.compile(r"(?:\\.|[^\\\n%s])*" % c, re.S).match(source, i + 1)
                if source[m.end():m.end() + 1] != c:
                    raise Problem(f"a string without an end: {source[i:i + 40]!r}")
                found.append((i, unescape(m[0])))
                i, last = m.end() + 1, c
            elif c == "`":
                i, last = template(i), c
            elif c == "/" and (last in "" or last in "(,=:[!&|?{};+>" or re.search(r"\breturn\s*$", source[:i])):
                m = re.compile(r"/(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\[\n])+/").match(source, i)
                if not m:
                    raise Problem(f"a pattern without an end: {source[i:i + 40]!r}")
                i, last = m.end(), "/"
            elif c == closing:
                return i + 1
            elif c == "{":
                i, last = code(i + 1, "}"), "}"
            else:
                if not c.isspace():
                    last = c
                i += 1
        if closing:
            raise Problem(f"a missing {closing}")
        return i

    def template(start):
        i, parts, piece = start + 1, "", ""
        while i < len(source):
            if source[i] == "\\":
                piece += source[i:i + 2]
                i += 2
            elif source[i] == "`":
                found.append((start, parts + unescape(piece)))
                return i + 1
            elif source.startswith("${", i):
                parts, piece = parts + unescape(piece) + HOLE, ""
                i = code(i + 2, "}")
            else:
                piece += source[i]
                i += 1
        raise Problem(f"a template without an end: {source[start:start + 40]!r}")

    code(0, None)
    return sorted(found)


# ------------------------------------------------------------- the sources


def tidy(text, form="NFKC"):
    """One line, without invisible characters, in the usual form of each letter."""
    text = "".join(c for c in unicodedata.normalize(form, text) if unicodedata.category(c) != "Cf")
    return " ".join(text.split())


def flat(value, path=""):
    """The texts in nested JSON, as (path, text)."""
    if isinstance(value, str):
        yield path, value
    elif isinstance(value, (dict, list)):
        for key, inner in value.items() if isinstance(value, dict) else enumerate(value):
            yield from flat(inner, f"{path}.{key}" if path else str(key))


def fill_in(text):
    return re.sub(r"\{[\w.-]+\}", HOLE, text)


def read_language_files(root, folder):
    for path in sorted((root / folder).glob("*.json")):
        for key, value in flat(json.loads(path.read_text("utf-8"))):
            if folder == WEBSITE:
                value = " ".join(html_texts(value)[0])
            yield Text(f"{folder}/{path.name}", key, path.stem, fill_in(value))


def read_news(root):
    for entry in json.loads((root / NEWS).read_text("utf-8")):
        for language, texts in entry["text"].items():
            for key, value in flat(texts, f"{entry['id']}.{language}"):
                yield Text(NEWS, key, language, fill_in(value))


def read_code(file, source):
    """The strings of a script. Those in a block of a language, as `de: {title: "…"}`, go by their key."""
    for start, value in code_strings(source):
        before = source[:start]
        key = re.search(r"(\w+)\s*:\s*$", before)
        languages = re.findall(r"(?:^|[{,])\s*['\"]?([a-z]{2})['\"]?\s*:\s*\{|\bconst (EN)\b", before, re.M)
        language = "".join(languages[-1]).lower() if key and languages else "en"
        yield Text(file, f"{language}.{key[1]}" if key else value, language, value)


def read_push(root):
    yield from read_code(PUSH, (root / PUSH).read_text("utf-8"))


def read_tip_page(root):
    source = (root / TIP_PAGE).read_text("utf-8")
    for start, value in code_strings(source):
        name = re.search(r"const (\w+) = $", source[:start])
        if name and name[1] == "STYLE":
            continue
        if name and name[1] == "INLINE_SCRIPT":
            strings = [inner for _, inner in code_strings(value)]
        else:
            strings = [value]
        for text in strings:
            if is_code(text):
                continue
            for visible in html_texts(text)[0] if "<" in text else [text]:
                yield Text(TIP_PAGE, visible, "en", visible)


def read_page(root, file):
    texts, scripts = html_texts((root / file).read_text("utf-8"))
    for text in texts:
        yield Text(file, text, "en", text)
    for script in scripts:
        yield from (text for text in read_code(file, script) if not is_code(text.value))


def read_texts(root):
    """Every text, or a Problem: a source that reads as empty must not pass."""
    languages = {p.stem for p in (root / APP).glob("*.json")}
    if "en" not in languages:
        raise Problem(f"{APP}: no en.json found")
    texts = []
    for name, read in (
        (APP, lambda: read_language_files(root, APP)),
        (WEBSITE, lambda: read_language_files(root, WEBSITE)),
        (NEWS, lambda: read_news(root)),
        (PUSH, lambda: read_push(root)),
        (TIP_PAGE, lambda: read_tip_page(root)),
        (LINK_PAGE, lambda: read_page(root, LINK_PAGE)),
        (SIGN_IN_PAGE, lambda: read_page(root, SIGN_IN_PAGE)),
    ):
        try:
            found = [t._replace(place=tidy(t.place, "NFC").replace(HOLE, "{}"), value=tidy(t.value)) for t in read()]
        except (Problem, OSError, ValueError, KeyError, TypeError, AttributeError) as error:
            raise Problem(f"{name}: cannot be read: {error!r}") from error
        found = [t for t in found if t.value]
        expected = {"en"} if name in (TIP_PAGE, LINK_PAGE, SIGN_IN_PAGE) else languages
        missing = expected - {t.language for t in found}
        if missing:
            raise Problem(f"{name}: no texts found for {', '.join(sorted(missing))}")
        texts += found
    return texts


# --------------------------------------------------------------- the words


def is_border(inside, outside):
    """True when a word can end between these two characters.

    Python's \\b sees no border between "webhook" and a Japanese or Russian
    letter. Here letters belong together only when they are of the same script.
    """
    if not outside or not inside.isalpha() or not outside.isalpha():
        return True
    return unicodedata.name(inside, "?").split()[0] != unicodedata.name(outside, "?").split()[0]


def spans(pattern, text, flags=0, open_start=False, open_end=False):
    for m in re.finditer(pattern, text, flags):
        start, end = m.span()
        if (open_start or is_border(text[start], text[start - 1:start])) and \
                (open_end or is_border(text[end - 1], text[end:end + 1])):
            yield start, end


def technical_words(text, words, quotes):
    """The listed words in this text, without those inside an allowed quote."""
    allowed = [span for quote in quotes for span in spans(re.escape(quote), text)]
    return {
        word.strip("*") for word in words
        if any(not any(a <= start and end <= b for a, b in allowed)
               for start, end in spans(re.escape(word.strip("*")).replace(r"\ ", "[ -]"), text, re.IGNORECASE,
                                       word.startswith("*"), word.endswith("*")))
    }


def find(texts, config):
    """{file: {place: {word}}}, and the language and value of each such place."""
    quotes = [e["quote"] for e in config["allowed_quotes"]]
    places = {(e["file"], e["place"]) for e in config["allowed_places"]}
    gone = places - {(t.file, t.place) for t in texts}
    if gone:
        raise Problem(f"{WORDS}: allowed_places names a text that does not exist: {sorted(gone)}")
    found, about = {}, {}
    for t in texts:
        if (t.file, t.place) in places:
            continue
        words = technical_words(t.value, config["common"] + config["languages"].get(t.language, []), quotes)
        if words:
            found.setdefault(t.file, {}).setdefault(t.place, set()).update(words)
            about[t.file, t.place] = t
    return found, about


def entries(places):
    return {(file, place, word) for file, inside in places.items()
            for place, words in inside.items() for word in words}


def load(root, name, read):
    """One of the check's own two files, or a Problem that names it."""
    try:
        return read(json.loads((root / name).read_text("utf-8")))
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
        raise Problem(f"{name}: cannot be read: {error!r}. Look for a missing or extra comma "
                      "and for the marks of a merge conflict.") from error


def read_config(config):
    return {
        "common": list(config["common"]),
        "languages": dict(config["languages"]),
        "allowed_quotes": [{"quote": e["quote"], "reason": e["reason"]} for e in config["allowed_quotes"]],
        "allowed_places": [{"file": e["file"], "place": e["place"], "reason": e["reason"]}
                           for e in config["allowed_places"]],
    }


def write_known(path, places):
    nested = {}
    for file, place, word in sorted(places):
        nested.setdefault(file, {}).setdefault(place, []).append(word)
    path.write_text(json.dumps(nested, ensure_ascii=False, indent=1) + "\n", "utf-8")


def error(file, place, word, what):
    print(f'::error file={file}::{file}: "{place}": {what.format(word=word)}')


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--remove-clean", action="store_true",
                        help="take the entries whose word is gone off the list of known places")
    args = parser.parse_args()

    try:
        config = load(args.root, WORDS, read_config)
        known = load(args.root, KNOWN, entries)
        texts = read_texts(args.root)
        found, about = find(texts, config)
    except Problem as problem:
        print(f"::error::{problem}")
        return 1
    now = entries(found)
    new, clean = sorted(now - known), sorted(known - now)

    if clean and args.remove_clean:
        write_known(args.root / KNOWN, known & now)
        print(f"Taken off the list: {len(clean)}")
        clean = []

    for file, place, word in new:
        error(file, place, word, 'the technical word "{word}" is new here.')
        value = about[file, place].value.replace(HOLE, "{}")
        if value != tidy(place):  # the place is a key
            print(f"    {value}")
    if new:
        print(f"\nSay what happens for the artist or the fan instead, without the word. Do not add the\n"
              f"place to {KNOWN}. If the word is a quote of a button on\n"
              f"somebody else's page, name that quote and the reason in {WORDS}.\n"
              f"A listed text that you edit has to lose its word too. Only when nothing but its key\n"
              f"got a new name, move its entry to the new name.\n")
    if any(not file.endswith(".json") for file, _, _ in new):
        print(f"Is it code that nobody reads, not a text? Then name it with the reason under\n"
              f"\"allowed_places\" in {WORDS}.\n")
    for file, place, word in clean:
        error(file, place, word, '"{word}" is no longer here, but the list of known places still names it.')
    if clean:
        print(f"\nGood, the text is clean or gone. Take it off {KNOWN}:\n"
              f"    python3 scripts/check_technical_words.py --remove-clean\n")
    if new or clean:
        print(f"Failed: {len(new)} new, {len(clean)} to take off the list.")
        return 1

    count = {}
    for t in about.values():
        count[t.language] = count.get(t.language, 0) + 1
    print(f"No new technical words in {len(texts)} texts. Known places left: {len(about)}")
    if count:
        print("  " + ", ".join(f"{language} {n}" for language, n in sorted(count.items())))
    return 0


if __name__ == "__main__":
    sys.exit(main())
