# Set 323 (owner C1 + E1): the hub picture in use (form 1) of every character -> godot/data/units/<ID>.png for the
# shop cards and bench. Same pick as server.mjs usedPicS(it, 1): newest starred still/cut of form 1, else the cut made
# from the newest still, else the newest still. Cropped to its solid pixels only (no resize, no recolour, no flip:
# facing comes from godot/data/unit_shadows.json "mirror" = the hub export, applied at run time).
# usage (repo root): python -I tools/asset-hub/export_pics.py [<hub folder, default art/hub>] [<out, default godot/data/units>]
# Prints "export_pics: n pictures (hub rev R)". Writes only <ID>.png files whose bytes changed; removes none.
import io
import json
import os
import re
import sys

from PIL import Image

ID_RE = re.compile(r"^[A-Z]{2}-\d{1,2}$")
FILE_RE = re.compile(r"^hub/[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+\.png$")


def used_pic(it, form=1):
    rs = [r for r in it.get("rounds", []) if r.get("slot") in ("still", "cut") and not r.get("archived") and (r.get("form") or 1) == form]
    rs.sort(key=lambda r: str(r.get("t") or ""))
    st = [r for r in rs if r.get("star")]
    if st:
        return st[-1]
    stills = [r for r in rs if r.get("slot") == "still"]
    still = stills[-1] if stills else None
    if still:
        cuts = [r for r in rs if r.get("slot") == "cut" and r.get("from") == still.get("id")]
        return cuts[-1] if cuts else still
    return rs[-1] if rs else None


def main():
    hub = sys.argv[1] if len(sys.argv) > 1 else "art/hub"
    out = sys.argv[2] if len(sys.argv) > 2 else "godot/data/units"
    d = json.load(open(os.path.join(hub, "hub.json"), encoding="utf-8"))
    os.makedirs(out, exist_ok=True)
    n = 0
    for cid, it in sorted(d.get("items", {}).items()):
        if it.get("kind") != "character" or not ID_RE.match(cid):
            continue
        r = used_pic(it, 1)
        if r is None:
            print("WARN", cid, "no form-1 picture")
            continue
        f = str(r.get("file") or "")
        if not FILE_RE.match(f):   # external data: only hub/<folder>/<name>.png inside the hub files folder
            print("WARN", cid, "bad file path", f)
            continue
        im = Image.open(os.path.join(hub, "files", f[len("hub/"):])).convert("RGBA")
        bb = im.getchannel("A").getbbox()
        if bb:
            im = im.crop(bb)
        buf = io.BytesIO()
        im.save(buf, "PNG", optimize=True)
        dst = os.path.join(out, cid + ".png")
        if not os.path.exists(dst) or open(dst, "rb").read() != buf.getvalue():
            open(dst, "wb").write(buf.getvalue())
        n += 1
    print("export_pics: %d pictures (hub rev %s)" % (n, d.get("rev")))


if __name__ == "__main__":
    main()
