# set 338: render each old frame at S px/unit and print cross-sections (top-centre column, left-middle row)
import sys
import numpy as np
from PIL import Image
from s338_common import frames, render, S, G
import os
os.makedirs("old", exist_ok=True)
for k, r in frames().items():
    W, H = int(round(r["uw"] * S)), int(round(r["uh"] * S))
    tex = r["tex"].replace("res://", G + "/")
    if k == "odds":  # current odds = r10 fill + border composite
        b = Image.open(G + "/data/ui_shop/plate_d1_odds_border.png").convert("RGBA")
        fl = Image.open(G + "/data/ui_shop/plate_d1_odds_fill.png").convert("RGBA")
        fl.alpha_composite(b)
        fl.save("old/odds_src.png")
        tex = "old/odds_src.png"
    im = render(tex, r["mode"], r["margin_px"], r["corner_scale"], r["end_frac"], W, H)
    Image.fromarray(im).save("old/%s.png" % k)
    print("==", k, "units %.1fx%.1f" % (r["uw"], r["uh"]), "tex", W, H, "mode", r["mode"])
    col = im[:min(40, H // 2), W // 2]
    row = im[H // 2, :min(40, W // 2)]
    print(" top ", " ".join("%d:%d,%d,%d/%d" % (i, *c) for i, c in enumerate(col)))
    print(" left", " ".join("%d:%d,%d,%d/%d" % (i, *c) for i, c in enumerate(row)))
