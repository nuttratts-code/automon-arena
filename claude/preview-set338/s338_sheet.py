# set 338: sample sheet — per frame: old | new on the arena background at its real spot (real 1920 size) + corner zooms
import sys
import numpy as np
from PIL import Image, ImageDraw
from s338_common import S, G, frames

R = sys.argv[1] if len(sys.argv) > 1 else "r1"
OUTP = sys.argv[2] if len(sys.argv) > 2 else "s338-r1-master.png"
fr = frames()
r0 = next(iter(fr.values()))
bgfull = Image.open(G + "/data/ui_shop/s333/s333_bg.png").convert("RGBA").resize((int(r0["vwu"] * S), int(r0["vhu"] * S)), Image.LANCZOS)
SCR = 1920 / (r0["vwu"] * S)  # tex px -> 1920 screen px
rows = []
for k, r in fr.items():
    old = Image.open("old/%s.png" % k).convert("RGBA")
    w, h = old.size
    x0, y0 = int(round(r["ux"] * S)), int(round(r["uy"] * S))
    pad = 30
    box = (x0 - pad, y0 - pad, x0 + w + pad, y0 + h + pad)
    bg = bgfull.crop(box)
    a = bg.copy(); a.alpha_composite(old, (pad, pad))
    n = bg.copy(); n.alpha_composite(Image.open("%s/%s_fill.png" % (R, k)), (pad, pad)); n.alpha_composite(Image.open("%s/%s_border.png" % (R, k)), (pad, pad))
    n.save("%s/%s_new.png" % (R, k))
    real = [im.resize((max(1, int(im.width * SCR)), max(1, int(im.height * SCR))), Image.LANCZOS) for im in (a, n)]
    zw, zh = min(130, w // 2 + pad), min(110, h // 2 + pad)
    zt = [im.crop((0, 0, zw, zh)).resize((zw * 3, zh * 3), Image.NEAREST) for im in (a, n)]
    zb = [im.crop((im.width - zw, im.height - zh, im.width, im.height)).resize((zw * 3, zh * 3), Image.NEAREST) for im in (a, n)]
    cw = max(real[0].width, zt[0].width * 2 + 10)
    H = 30 + real[0].height + 10 + zt[0].height
    row = Image.new("RGB", (cw * 2 + 40, H), (32, 32, 32))
    dr = ImageDraw.Draw(row)
    for i, lab in enumerate(("OLD", "NEW")):
        X = i * (cw + 30)
        dr.text((X + 4, 8), "%s  %s  (%.0fx%.0f units)" % (k, lab, r["uw"], r["uh"]), fill=(255, 255, 255))
        row.paste(real[i].convert("RGB"), (X, 30))
        row.paste(zt[i].convert("RGB"), (X, 40 + real[i].height))
        row.paste(zb[i].convert("RGB"), (X + zt[i].width + 10, 40 + real[i].height))
    rows.append(row)
W = max(r.width for r in rows)
sheet = Image.new("RGB", (W, sum(r.height + 12 for r in rows)), (20, 20, 20))
y = 0
for r in rows:
    sheet.paste(r, (0, y)); y += r.height + 12
sheet.save(OUTP)
print(OUTP, sheet.size)
