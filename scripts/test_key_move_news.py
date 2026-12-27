#!/usr/bin/env python3
"""Tests that /changelog/ tells of the Stripe key move only while the app does.

    python3 scripts/test_key_move_news.py
"""
import os
import tempfile
import unittest
from unittest import mock

import site_common
from site_common import BuildError, key_move_ends, load_locales, load_news, published_news

CODES = load_locales()[2]


def switched(day):
    return mock.patch.dict(os.environ, {"STRIPE_KEY_MOVE_ENDS": day})


class KeyMoveNews(unittest.TestCase):
    def waiting(self):
        return [e["id"] for e in load_news(CODES) if e.get("withKeyMove")]

    def test_off_hides_the_entry_and_nothing_else(self):
        with switched(""):
            shown = [e["id"] for e in published_news(CODES)]
        self.assertTrue(self.waiting())
        self.assertEqual(shown, [e["id"] for e in load_news(CODES)
                                 if e["id"] not in self.waiting()])

    def test_on_shows_everything(self):
        with switched("2099-01-31"):
            self.assertEqual(published_news(CODES), load_news(CODES))

    def test_the_line_in_the_app_is_the_switch(self):
        env = {k: v for k, v in os.environ.items() if k != "STRIPE_KEY_MOVE_ENDS"}
        with open(site_common.KEY_MOVE, encoding="utf-8") as fh:
            source = fh.read()
        line = "const kStripeKeyMoveLastDay = '%s';"
        with mock.patch.dict(os.environ, env, clear=True):
            now = key_move_ends()
            self.assertIn(line % now, source)
            for day, valid in (("", True), ("2099-01-31", True), ("31.1.2099", False)):
                with tempfile.NamedTemporaryFile("w+", suffix=".dart") as fh:
                    fh.write(source.replace(line % now, line % day))
                    fh.flush()
                    if valid:
                        self.assertEqual(key_move_ends(fh.name), day)
                    else:
                        self.assertRaises(BuildError, key_move_ends, fh.name)
            # A renamed constant must stop the build, not hide the news.
            with tempfile.NamedTemporaryFile("w+", suffix=".dart") as fh:
                self.assertRaises(BuildError, key_move_ends, fh.name)


if __name__ == "__main__":
    unittest.main()
