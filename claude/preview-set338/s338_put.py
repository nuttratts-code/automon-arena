# set 338 (owner J1): put the r3 master frames into gui327 (fight button stays OLD, owner 3 Dec).
# Each frame node becomes the BORDER (mode NINE, texture = drawn size at S px/unit, corner_scale 1/S = identity) and gets a
# new <name>Fill sibling right before it (drawn behind) with the FILL picture. OddsTag / OddsTagFill exist already: retarget.
# Backups: <scene>.tscn.bak-s338. Usage: python s338_put.py r3
import math
import re
import shutil
import sys

import numpy as np

from s338_common import S, G

R = sys.argv[1]
UI = G + "/data/ui_shop/"
SC = G + "/scenes/s333_parts/"
BAND = 10.59
info = np.load(R + "/info.npy", allow_pickle=True).item()
imp = open(UI + "plate_d1_shop.png.import", encoding="utf-8").read()
imp = re.sub(r'uid="[^"]+"\n', "", imp)
imp = re.sub(r'\npath="[^"]+"', "", imp)
imp = re.sub(r'\ndest_files=\[[^\]]*\]', "", imp)
assert "mipmaps/generate=true" in imp

# (scene, old texture file, key)
JOBS = [("p1_shop", "plate_d1_odds_border.png", "odds"), ("p1_shop", "btn_reroll.png", "reroll"), ("p1_shop", "btn_lock.png", "lock"),
        ("p4_tribes", "bench_tray.png", "chip"), ("p5_bench", "bench_tray.png", "tray"), ("p5_bench", "bench_socket.png", "socket"),
        ("p6_info_fight", "bench_socket.png", "info")]


def margin(k):
    i = info[k]
    cut = max(i["c1"] - i["L"] - i["T"], i["R"] + i["B"] - i["c2"])
    pad = max(i["L"], i["T"], i["W"] - i["R"], i["H"] - i["B"])
    m = math.ceil(cut + BAND + pad + 3)
    return min(m, min(i["W"], i["H"]) // 2 - 1)


def setprops(blk, tex_id, m):
    blk = re.sub(r'texture = ExtResource\("[^"]+"\)', 'texture = ExtResource("%s")' % tex_id, blk)
    blk = re.sub(r"\nmode = \d+", "", blk)
    blk = re.sub(r"\nmargin_px = [^\n]+", "", blk)
    blk = re.sub(r"\ncorner_scale = [^\n]+", "", blk)
    blk = re.sub(r'(texture = ExtResource\("[^"]+"\))', r"\1\nmargin_px = %d.0\ncorner_scale = %.6f" % (m, 1.0 / S), blk)
    return blk


texts = {}
for scene, oldtex, k in JOBS:
    if scene not in texts:
        shutil.copy(SC + scene + ".tscn", SC + scene + ".tscn.bak-s338")
        texts[scene] = open(SC + scene + ".tscn", encoding="utf-8").read()
    t = texts[scene]
    ids = {}
    for part in ("border", "fill"):
        fn = "m338_%s_%s.png" % (k, part)
        shutil.copy("%s/%s_%s.png" % (R, k, part), UI + fn)
        open(UI + fn + ".import", "w", encoding="utf-8").write(imp.replace("plate_d1_shop.png", fn))
        ids[part] = "s338_%s_%s" % (k, part[0])
        line = '[ext_resource type="Texture2D" path="res://data/ui_shop/%s" id="%s"]\n' % (fn, ids[part])
        last = list(re.finditer(r"\[ext_resource [^\n]*\]\n", t))[-1]
        t = t[:last.end()] + line + t[last.end():]
    old_id = re.search(r'\[ext_resource [^\n]*path="res://data/ui_shop/%s" id="([^"]+)"\]' % re.escape(oldtex), t).group(1)
    m = margin(k)
    n = 0
    if k == "odds":
        fid = re.search(r'path="res://data/ui_shop/plate_d1_odds_fill.png" id="([^"]+)"', t).group(1)
        for nm, src, dst in (("OddsTagFill", fid, ids["fill"]), ("OddsTag", old_id, ids["border"])):
            mm = re.search(r'\[node name="%s"[^\n]*\n.*?(?=\n\[|\Z)' % nm, t, re.S)
            t = t[:mm.start()] + setprops(mm.group(0), dst, m) + t[mm.end():]
            n += 1
    else:
        pos = 0
        while True:
            mm = None
            for c in re.finditer(r'\[node name="([^"]+)"[^\n]*\n.*?(?=\n\[|\Z)', t[pos:], re.S):
                if 'texture = ExtResource("%s")' % old_id in c.group(0):
                    mm = c
                    break
            if mm is None:
                break
            s0, e0 = pos + mm.start(), pos + mm.end()
            blk = mm.group(0)
            border = setprops(blk, ids["border"], m)
            fill = setprops(blk, ids["fill"], m).replace('[node name="%s"' % mm.group(1), '[node name="%sFill"' % mm.group(1), 1)
            fill = re.sub(r" unique_id=\d+", "", fill, count=1)
            new = fill + "\n\n" + border
            t = t[:s0] + new + t[e0:]
            pos = s0 + len(new)
            n += 1
    texts[scene] = t
    print("%-13s %-6s margin %d tex px -> %d node(s)" % (scene, k, m, n))
for scene, t in texts.items():
    open(SC + scene + ".tscn", "w", encoding="utf-8", newline="\n").write(t)
print("backups *.tscn.bak-s338")
