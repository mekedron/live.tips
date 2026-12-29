#!/usr/bin/env python3
"""Take the pictures of scenes, vessels and coins on the landing page (website/look/).

The chooser under the demo shows a small picture for every scene, vessel and coin, and a
still picture stands there until the 3D stage has started. All of them come from the
committed stage in app/assets/stage/. Take them again whenever the look of the stage changes:

    python3 scripts/gen_look_pictures.py              # all
    python3 scripts/gen_look_pictures.py v-hat s-pub  # only these

Then open the printed address in a browser and keep that tab in front until it says "Done".
Afterwards run gen_og_image.py: its banner shows a part of poster-wide.webp.

Requirements: Pillow, a browser with WebGL.
"""
import argparse
import http.server
import io
import json
import os
import threading

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STAGE = os.path.join(ROOT, "app", "assets", "stage")
OUT = os.path.join(ROOT, "website", "look")
PAGE = os.path.join(ROOT, "scripts", "gen_look_pictures.html")

LEVEL = 0.58  # like the start of the demo in website/i18n/template.html
HAT = {"scene": "fair", "vessel": "hat"}
VESSELS = ["hat", "chest", "cauldron", "guitar-case", "mug", "jar1", "jar3", "jar5", "bucket", "bowl", "tin", "caviar"]
SCENES = ["fair", "fair-evening", "tavern", "concert", "pub", "street", "metro", "cafe", "abstract"]


def shot(name, look, stage, size, top, bottom, crop=None, level=LEVEL, left=0, right=0):
    """`stage` is the size of the stage on the page, `crop` a part of it (left, top, right,
    bottom as fractions), `size` the size of the saved picture in pixels."""
    config = {"theme": "golden-hour", "currency": "usd", "money": "auto", "notes": False,
              "sound": False, "tipSound": False, "quality": "high", "reducedMotion": True,
              "insets": {"top": top, "bottom": bottom, "left": left, "right": right}}
    config.update(look)
    return {"name": name, "config": config, "stage": stage, "size": size, "crop": crop,
            "level": level, "settle": 2.5}


def shots():
    # The still pictures have the size and the free band of the demo, so that the stage
    # takes over without a jump.
    out = [shot("poster-phone", HAT, (304, 658), (608, 1316), 180, 145),
           shot("poster-wide", HAT, (853, 640), (1200, 900), 180, 77),
           # a phone of 844 px held sideways: amount on the left, controls on the right
           shot("poster-low", HAT, (780, 354), (1200, 545), 8, 0, left=234, right=265)]
    out += [shot("s-" + s, {"scene": s, "vessel": "hat"}, (640, 480), (192, 144), 60, 40) for s in SCENES]
    part = (.15, .19, .85, .89)
    tile = dict(stage=(420, 420), size=(168, 168), top=50, bottom=30)
    out += [shot("v-" + v, {"scene": "abstract", "vessel": v}, crop=part, **tile) for v in VESSELS]
    out += [shot("v-" + d, {"scene": "abstract", "vessel": "pint", "drink": d}, level=.8, crop=part, **tile)
            for d in ("stout", "lager")]
    out += [shot("m-" + n, {"scene": "abstract", "vessel": "hat", "money": m}, crop=(.33, .35, .67, .69), **tile)
            for n, m in (("usd", "usd"), ("gold", "gold"))]
    return out


class Handler(http.server.SimpleHTTPRequestHandler):
    todo = []

    def log_message(self, *args):
        pass

    def translate_path(self, path):
        path = path.split("?")[0]
        if path == "/":
            return PAGE
        return os.path.join(STAGE, os.path.basename(path))

    def do_GET(self):
        if self.path != "/shots.json":
            return super().do_GET()
        body = json.dumps(self.todo).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        self.send_response(204)
        self.end_headers()
        if self.path == "/done":
            threading.Thread(target=self.server.shutdown).start()
            return
        # Only a name of the list becomes a file.
        s = next(s for s in self.todo if self.path == "/picture/" + s["name"])
        img = Image.open(io.BytesIO(body)).convert("RGBA")
        img = Image.alpha_composite(Image.new("RGBA", img.size, "#0d0e12"), img).convert("RGB")
        if s["crop"]:
            w, h = img.size
            a, b, c, d = s["crop"]
            img = img.crop((round(a * w), round(b * h), round(c * w), round(d * h)))
        img = img.resize(s["size"], Image.LANCZOS)
        os.makedirs(OUT, exist_ok=True)
        path = os.path.join(OUT, s["name"] + ".webp")
        img.save(path, quality=74 if s["name"].startswith("poster") else 82, method=6)
        print("wrote website/look/%s.webp (%.1f KB)" % (s["name"], os.path.getsize(path) / 1024), flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("names", nargs="*", help="only these pictures, for example v-hat")
    ap.add_argument("--port", type=int, default=8918)
    args = ap.parse_args()
    Handler.todo = [s for s in shots() if not args.names or s["name"] in args.names]
    server = http.server.ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    print("Open http://127.0.0.1:%d/ and keep the tab in front." % args.port, flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
