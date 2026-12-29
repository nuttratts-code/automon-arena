# Set 323 (owner C1 + E1): the hub picture in use (form 1) of every character -> godot/data/units/<ID>.png for the
# shop cards and bench. Same pick as server.mjs usedPicS(it, 1): newest starred still/cut of form 1, else the cut made
# from the newest still, else the newest still. Cropped to its solid pixels only (no resize, no recolour, no flip:
# facing comes from godot/data/unit_shadows.json "mirror" = the hub export, applied at run time).
# usage (repo root): python -I tools/asset-hub/export_pics.py [<hub folder, default art/hub>] [<out, default godot/data/units>]
# Prints "export_pics: n pictures (hub rev R)". Writes only <ID>.png files whose bytes changed; removes none.
# Set 325 (r38 port, owner C1): also the arena picture per character -> godot/data/units_stage/<ID>.png + units_stage.json:
# the starred form-1 idle frames sheet (else the newest), else the used still UNCROPPED — the exact picture the hub shadow
# feet + team size were set on (so the game can apply them). json = {v, units: {ID: {n, ms, pingpong, fw, fh}}} (n 1 = still).
# Set 325 step 5: the starred form-1 icon (diamond crop, hub "icon" slot) -> godot/data/units_icon/<ID>.png + units_icon.json
# {v, units: {ID: {n, pad, open}}} (n = diamond size, pad = frame-gap margin, open = [[t0, t1]…] gaps, README §icon).
# Set 393 (owner D1): form 3 too -> units_stage/<ID>_f3.png + json "units_f3" (shown at 3 stars). The arena picture is picked like
# the hub shadow tab (shadowSource in app.js, CHANGE BOTH): frames older than the picture in use belong to an earlier picture.
# Characters without a starred icon get none (the battle screen then shows a crop of the arena picture).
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


def used_frames(it, form=1):
    rs = [r for r in it.get("rounds", []) if r.get("slot") == "frames" and not r.get("archived") and (r.get("form") or 1) == form and (r.get("move") or "idle") == "idle"]
    rs.sort(key=lambda r: str(r.get("t") or ""))
    st = [r for r in rs if r.get("star")]
    if st:
        return st[-1]
    sh = (it.get("shadow3" if form == 3 else "shadow") or {}).get("round")  # none starred: the sheet the shadow was set on, then the newest (= shadowSource)
    return next((r for r in rs if r.get("id") == sh), rs[-1] if rs else None)


def _write(dst, im):
    buf = io.BytesIO()
    im.save(buf, "PNG", optimize=True)
    if not os.path.exists(dst) or open(dst, "rb").read() != buf.getvalue():
        open(dst, "wb").write(buf.getvalue())


def export_stage(hub, d, out_dir, out_json):
    os.makedirs(out_dir, exist_ok=True)
    meta, meta3 = {}, {}
    frames_on = d.get("settings", {}).get("showFrames") is True  # hub switch off = the shadow tab works on the still (set 355)
    for (cid, it), form in [(x, f) for x in sorted(d.get("items", {}).items()) for f in (1, 3)]:
        if it.get("kind") != "character" or not ID_RE.match(cid):
            continue
        fr, pic = used_frames(it, form) if frames_on else None, used_pic(it, form)
        if fr is not None and pic is not None and str(fr.get("t") or "") < str(pic.get("t") or ""):
            fr = None
        r = fr or pic
        if r is None:
            continue
        f = str(r.get("file") or "")
        if not FILE_RE.match(f):
            print("WARN", cid, "bad file path", f)
            continue
        im = Image.open(os.path.join(hub, "files", f[len("hub/"):])).convert("RGBA")
        m = {"n": 1, "ms": 150, "pingpong": False, "fw": im.width, "fh": im.height}
        if fr is not None:
            fm = fr.get("meta") or {}
            n = int(fm.get("n") or 1)
            fw, fh = int(fm.get("fw") or 0), int(fm.get("fh") or 0)
            if n < 1 or n > 64 or fw <= 0 or fh <= 0 or int(fm.get("rows") or 1) != 1 or fw * n > im.width or fh > im.height:
                print("WARN", cid, "frames meta does not fit the sheet", fm)
                continue
            im = im.crop((0, 0, fw * n, fh))
            m = {"n": n, "ms": int(min(2000, max(20, int(fm.get("ms") or 150)))), "pingpong": bool(fm.get("pingpong")), "fw": fw, "fh": fh}
        _write(os.path.join(out_dir, cid + ("_f3" if form == 3 else "") + ".png"), im)
        (meta3 if form == 3 else meta)[cid] = m
    body = json.dumps({"v": 1, "note": "tools/asset-hub/export_pics.py (set 325): arena picture per character = starred idle sheet (one row, n frames of fw x fh) or the uncropped still (n 1); units_f3 = form 3, file <ID>_f3.png (set 393)", "units": meta, "units_f3": meta3}, ensure_ascii=False, indent=1, sort_keys=True) + "\n"
    if not os.path.exists(out_json) or open(out_json, encoding="utf-8").read() != body:
        open(out_json, "w", encoding="utf-8", newline="\n").write(body)
    print("export_pics: %d arena pictures (%d idle sheets) + %d form 3" % (len(meta), sum(1 for v in meta.values() if v["n"] > 1), len(meta3)))


def export_icons(hub, d, out_dir, out_json):
    os.makedirs(out_dir, exist_ok=True)
    meta = {}
    for cid, it in sorted(d.get("items", {}).items()):
        if it.get("kind") != "character" or not ID_RE.match(cid):
            continue
        rs = [r for r in it.get("rounds", []) if r.get("slot") == "icon" and r.get("star") and not r.get("archived") and (r.get("form") or 1) == 1]
        rs.sort(key=lambda r: str(r.get("t") or ""))
        if not rs:
            continue
        r = rs[-1]
        f = str(r.get("file") or "")
        if not FILE_RE.match(f):
            print("WARN", cid, "bad icon path", f)
            continue
        im = Image.open(os.path.join(hub, "files", f[len("hub/"):])).convert("RGBA")
        n = int(r.get("iconN") or im.width)
        pad = int(r.get("iconPad") or 0)
        if n < 4 or n > 256 or pad < 0 or n + 2 * pad != im.width or im.width != im.height:
            print("WARN", cid, "icon size does not match its round", im.size, n, pad)
            continue
        op = []
        for g in r.get("iconOpen") or []:
            if isinstance(g, list) and len(g) == 2 and all(isinstance(x, (int, float)) and 0 <= x <= 1 for x in g):
                op.append([round(float(g[0]), 4), round(float(g[1]), 4)])
        _write(os.path.join(out_dir, cid + ".png"), im)
        meta[cid] = {"n": n, "pad": pad, "open": op}
    body = json.dumps({"v": 1, "note": "tools/asset-hub/export_pics.py (set 325): starred form-1 hub icon per character (n = diamond px, pad = gap margin, open = frame gaps)", "units": meta}, ensure_ascii=False, indent=1, sort_keys=True) + "\n"
    if not os.path.exists(out_json) or open(out_json, encoding="utf-8").read() != body:
        open(out_json, "w", encoding="utf-8", newline="\n").write(body)
    print("export_pics: %d icons" % len(meta))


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
    gd = os.path.dirname(os.path.normpath(out))  # godot/data
    export_stage(hub, d, os.path.join(gd, "units_stage"), os.path.join(gd, "units_stage.json"))
    export_icons(hub, d, os.path.join(gd, "units_icon"), os.path.join(gd, "units_icon.json"))


if __name__ == "__main__":
    main()
