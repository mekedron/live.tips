#!/usr/bin/env python3
"""Tests that no table of a legal page can widen the page on a phone.

    python3 scripts/test_legal_tables.py
"""
import os
import re
import subprocess
import sys
import tempfile
import unittest

from site_common import ROOT


class LegalTables(unittest.TestCase):
    def test_every_table_scrolls_in_its_own_box(self):
        with tempfile.TemporaryDirectory() as out:
            subprocess.run([sys.executable, os.path.join(ROOT, "scripts", "build_site.py"), "--out", out],
                           check=True, capture_output=True)
            tables = 0
            for folder, _, _ in os.walk(out):
                if os.path.basename(folder) not in ("privacy", "terms", "dpa"):
                    continue
                with open(os.path.join(folder, "index.html"), encoding="utf-8") as fh:
                    html = fh.read()
                found = len(re.findall(r"<table\b", html))
                boxed = len(re.findall(r'<div class="table-scroll"><table>.*?</table></div>', html, re.S))
                self.assertEqual(boxed, found, folder)
                tables += found
            self.assertTrue(tables)


if __name__ == "__main__":
    unittest.main()
