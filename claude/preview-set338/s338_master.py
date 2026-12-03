# set 338 (owner: shop plate r11 0.55 = MASTER, every other shop frame gets the same border; fill = each frame's own).
# Per frame: old look rendered at S px/unit (NineFrame emulation) -> outer silhouette measured (sides + 45-degree cuts)
# -> border = master cross-section swept along that outline (same thickness everywhere, H1) -> fill = old picture with
# the old border cut away (D_OLD px) and the interior colours pushed outward, cut by the new shape (I2).
# Usage: python s338_master.py   (writes r1/<key>_{border,fill,old,new}.png)
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

from s338_common import S, G, frames

M7 = "D:/GitHub/automon-arena/claude/preview-set337/r7/shop_border.png"
OUTER = 0.55
UNDER = 2.0
D_OLD = {"odds": 6, "reroll": 8, "lock": 8, "chip": 15, "tray": 20, "socket": 22, "info": 22, "fight": 21}  # r2: past the old inner shadow
OUT = sys.argv[1] if len(sys.argv) > 1 else "r1"
os.makedirs(OUT, exist_ok=True)


def run(p):
    on = np.nonzero(p >= 128)[0]
    s = on[0]
    e = s
    while e + 1 < len(p) and p[e + 1] >= 128:
        e += 1
    return s, e + 1


# ---- master profile (= s337_sweep.py r7/shop ... 0.55) ----
b = np.asarray(Image.open(M7).convert("RGBA")).astype(np.float32)
h, w = b.shape[:2]
ba = b[..., 3]
oT, iT = run(ba[:, w // 2])
oL, iL = run(ba[h // 2])
iR, oR = [w - v for v in run(ba[h // 2, ::-1])][::-1]
iB, oB = [h - v for v in run(ba[::-1, w // 2])][::-1]
prof = np.mean([b[oT:iT, x, :3] for x in range(int(w * 0.1), int(w * 0.9), 7)], axis=0)
lum = prof.mean(1)
peak = int(np.argmax(lum))
cut = peak + int(np.argmin(lum[peak:])) + 1
prof = prof[:cut]
BAND = float(np.mean([iT - oT, iL - oL, oR - iR, oB - iB])) * cut / (iT - oT)
src_d = (np.arange(len(prof)) + 0.5) / len(prof) * BAND
dk = int(np.argmax(prof.mean(1) > 40))
dw = dk / len(prof) * BAND
src_d = np.where(src_d < dw, src_d * OUTER, src_d - dw * (1 - OUTER))
BAND -= dw * (1 - OUTER)
print("master band %.2f tex px = %.2f units" % (BAND, BAND / S))


def first(p):
    return int(np.argmax(p >= 128))


def outline(a):
    """sides + cut lines (x+y = c1 at top-left, x+y = c2 at bottom-right) of an alpha map"""
    hh, ww = a.shape
    T, _ = run(a[:, ww // 2])
    L, _ = run(a[hh // 2])
    R = ww - run(a[hh // 2, ::-1])[0]
    B = hh - run(a[::-1, ww // 2])[0]
    tl = [first(a[y]) + y for y in range(T + 1, hh // 2) if first(a[y]) > L + 1]
    br = [ww - first(a[y, ::-1]) + y for y in range(hh // 2, B - 1) if ww - first(a[y, ::-1]) < R - 1]
    c1 = float(np.median(tl)) if len(tl) >= 2 else float(L + T)
    c2 = float(np.median(br)) if len(br) >= 2 else float(R + B)
    return L, T, R, B, c1, c2


info = {}
for k, r in frames().items():
    old = np.asarray(Image.open("old/%s.png" % k).convert("RGBA")).astype(np.float32)
    hh, ww = old.shape[:2]
    L, T, R, B, c1, c2 = outline(old[..., 3])
    yy, xx = np.mgrid[0:hh, 0:ww].astype(np.float32)
    px, py = xx + 0.5, yy + 0.5
    r2 = np.float32(np.sqrt(2))
    sd = np.maximum.reduce([L - px, T - py, px - R, py - B, (c1 - px - py) / r2, (px + py - c2) / r2])
    d = -sd
    rgb = np.stack([np.interp(d, src_d, prof[:, c]) for c in range(3)], -1)
    cover = np.clip(0.5 - sd, 0, 1) * np.clip(BAND + 0.5 - d, 0, 1)
    border = np.dstack([rgb, cover * 255]).clip(0, 255).astype(np.uint8)
    # fill: keep the old interior (d > D_OLD), push it outward to the edge, cut by the new shape inset BAND - UNDER
    # r2: also drop any old gold pixel (orange: R well above B) — the fight button's old cut is not exactly 45 degrees
    gold = old[..., 0] > old[..., 2] + 20  # r3: any warm (gold / brown) pixel; navy + teal fills have B > R
    inner = (d > D_OLD[k]) & (old[..., 3] > 0) & ~gold
    _, (iy, ix) = ndimage.distance_transform_edt(~inner, return_indices=True)
    ext = old[iy, ix]
    fa = np.clip(0.5 - (sd + BAND - UNDER), 0, 1) * ext[..., 3]
    fill = np.dstack([ext[..., :3], fa]).clip(0, 255).astype(np.uint8)
    Image.fromarray(border, "RGBA").save("%s/%s_border.png" % (OUT, k))
    Image.fromarray(fill, "RGBA").save("%s/%s_fill.png" % (OUT, k))
    cutTL, cutBR = (c1 - L - T) / S, (R + B - c2) / S
    info[k] = dict(L=L, T=T, R=R, B=B, c1=c1, c2=c2, W=ww, H=hh)
    print("%-6s %4dx%-4d pads L%d T%d R%d B%d  cut TL %.2fu BR %.2fu" % (k, ww, hh, L, T, ww - R, hh - B, cutTL, cutBR))
np.save(OUT + "/info.npy", info, allow_pickle=True)
