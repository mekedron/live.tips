#!/usr/bin/env python3
"""Tests for check_pictures.py, against a real throwaway git repository.

    python3 scripts/test_check_pictures.py
"""
import os
import subprocess
import sys
import tempfile
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "check_pictures.py")


class CheckPictures(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.repo = tmp.name
        self.git("init", "-q", "-b", "main")
        self.commit("README.md")
        self.git("checkout", "-q", "-b", "change")

    def git(self, *args):
        subprocess.run(
            ["git", "-c", "user.name=t", "-c", "user.email=t@example.com",
             "-c", "commit.gpgsign=false", "-c", "core.hooksPath=/dev/null", *args],
            cwd=self.repo, check=True, stdout=subprocess.DEVNULL)

    def commit(self, path):
        full = os.path.join(self.repo, path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w") as f:
            f.write(path)
        self.git("add", "--", path)
        self.git("commit", "-q", "-m", path)

    def check(self):
        run = subprocess.run([sys.executable, SCRIPT, "--base", "main"], cwd=self.repo,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        self.stderr = run.stderr
        return run.returncode, run.stdout

    def test_allowed_folder_and_text_pass(self):
        self.commit("website/icon.png")
        self.commit("docs/onboarding/img/01-step.png")
        self.commit("docs/guide.md")
        self.assertEqual(self.check()[0], 0)

    def test_stray_picture_fails_and_is_named(self):
        for path in ("shot.png", "docs/onboarding/a b.PNG", "docs/ключ.pdf",
                     "docs/website/icon.png", "a.jfif", "a.apng", "a.jxl"):
            with self.subTest(path):
                self.commit(path)
                code, out = self.check()
                self.assertEqual(code, 1)
                self.assertIn(ascii(path), out)

    def test_picture_deleted_by_a_later_commit_still_fails(self):
        self.commit("shot.png")
        self.git("rm", "-q", "shot.png")
        self.git("commit", "-q", "-m", "remove")
        self.assertEqual(self.check()[0], 1)

    def test_picture_added_only_in_a_merge_commit_fails(self):
        self.commit("change.md")
        self.git("checkout", "-q", "-b", "other", "main")
        self.commit("other.md")
        self.git("checkout", "-q", "change")
        self.git("merge", "-q", "--no-commit", "other")
        self.commit("shot.png")
        self.git("rm", "-q", "shot.png")
        self.git("commit", "-q", "-m", "remove")
        self.assertEqual(self.check()[0], 1)

    def test_picture_moved_out_of_an_allowed_folder_fails(self):
        self.commit("website/icon.png")
        self.git("mv", "website/icon.png", "icon.png")
        self.git("commit", "-q", "-m", "move")
        self.assertEqual(self.check()[0], 1)

    def test_unknown_base_is_an_error(self):
        self.git("branch", "-D", "-q", "main")
        self.assertNotEqual(self.check()[0], 0)
        self.assertIn("CalledProcessError", self.stderr)


if __name__ == "__main__":
    unittest.main()
