# set 339zzc step 1: form-3 card pictures + their dark shapes (owner B2: fill (8, 8, 14) + 1 art px light edge (214, 222, 236)).
# python -I make_pics.py <game root>  → data/units/<ID>_f3.png (cropped like tools/asset-hub/export_pics.py main(), no resize,
# no recolour, no flip) + data/units/<ID>_f3_sil.png (canvas 1 px bigger on every side). Adds / rewrites only those two kinds of
# file. Reads the owner's hub (home folder art/hub), writes nothing there. Port: the same two loops go into export_pics.py.
import importlib.util
import json
import sys
from pathlib import Path

from PIL import Image

REPO = Path("D:/GitHub/automon-arena")
GAME = Path(sys.argv[1])
FILL, EDGE = (8, 8, 14, 255), (214, 222, 236, 255)

spec = importlib.util.spec_from_file_location("export_pics", REPO / "tools/asset-hub/export_pics.py")
ep = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ep)


def shape(im):
    """dark shape + light edge on the 4 sides (no corners, so the edge stays 1 px thin like pixel-art outlines)"""
    w, h = im.size
    a = im.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    out = Image.new("RGBA", (w + 2, h + 2), (0, 0, 0, 0))
    for dx, dy in ((0, 1), (2, 1), (1, 0), (1, 2)):
        out.paste(Image.new("RGBA", (w, h), EDGE), (dx, dy), a)
    out.paste(Image.new("RGBA", (w, h), FILL), (1, 1), a)
    return out


hub = json.load(open(REPO / "art/hub/hub.json", encoding="utf-8"))
out = GAME / "data/units"
n = 0
for cid, it in sorted(hub["items"].items()):
    if it.get("kind") != "character" or not ep.ID_RE.match(cid):
        continue
    r = ep.used_pic(it, 3)
    f = str((r or {}).get("file") or "")
    if not ep.FILE_RE.match(f):
        print("WARN", cid, "no usable form-3 picture", f)
        continue
    if not r.get("star"):
        print("WARN", cid, "form-3 picture has no star, newest used")
    im = Image.open(REPO / "art/hub/files" / f[len("hub/"):]).convert("RGBA")
    im = im.crop(im.getchannel("A").getbbox())
    ep._write(str(out / (cid + "_f3.png")), im)
    ep._write(str(out / (cid + "_f3_sil.png")), shape(im))
    n += 1
print("form 3:", n, "pictures +", n, "shapes · hub rev", hub.get("rev"))
