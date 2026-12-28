#!/usr/bin/env python3
"""Fail when a picture, PDF or video sits outside the folders meant for them.

A secret scanner reads text. It cannot see a key in a screenshot, so a picture
may only enter the repository where the product needs one. The check covers every
file in HEAD and every file added by a commit that is not in the base branch: a
picture that a later commit deletes is still public in the history.

    python3 scripts/check_pictures.py
    python3 scripts/check_pictures.py --base origin/main
"""
import argparse
import subprocess
import sys

# Open a picture at full size before you commit it, also in these folders.
ALLOWED = (
    "app/android/app/src/main/res/",
    "app/ios/Runner/Assets.xcassets/",
    "app/macos/Runner/Assets.xcassets/",
    "app/web/",
    "app/windows/runner/resources/",
    "docs/onboarding/img/",
    "firebase/hosting-public/favicon.png",  # this one file, written by gen_icons.py
    "marketing/",
    "renderer/src/stage3d/models/",
    "website/",
)

EXTENSIONS = (
    ".png", ".apng", ".jpg", ".jpeg", ".jfif", ".jxl", ".gif", ".webp", ".avif", ".heic", ".heif",
    ".bmp", ".tif", ".tiff", ".svg", ".ico", ".icns", ".psd", ".pdf",
    ".mp4", ".mov", ".m4v", ".webm", ".avi", ".mkv",
)


def stray(paths):
    return sorted({
        p for p in paths
        if p.lower().endswith(EXTENSIONS) and not p.startswith(ALLOWED)
    })


def git(*args):
    # -z keeps names with spaces or non-ASCII letters intact.
    out = subprocess.run(["git", *args], check=True, stdout=subprocess.PIPE).stdout
    return [p for p in out.decode("utf-8", "surrogateescape").split("\0") if p]


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--base", default="origin/main")
    args = parser.parse_args()

    paths = git("ls-tree", "-r", "-z", "--name-only", "--full-tree", "HEAD")
    # -m also lists what a merge commit itself added.
    paths += git("log", "-m", "-z", "--format=", "--name-only", "--no-renames",
                 "--diff-filter=A", "HEAD", "--not", args.base)

    found = stray(paths)
    for path in found:
        print(f"::error::Picture outside the allowed folders: {path!a}")
    if found:
        print("Put a screenshot on the issue, not in the repository. A picture "
              "that is part of the product goes into one of:")
        print("\n".join(f"  {folder}" for folder in ALLOWED))
        return 1
    print("No picture outside the allowed folders.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
