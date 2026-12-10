# set 337 r9 (owner I1): border drawn from the painting's own cross-section ("sweep").
# Profile = average colour across the TOP straight edge of the r7 border (columns 10-90 % of the width), as a function of
# distance from the outer edge; resampled to the mean band width of the 4 sides, then drawn at the same distance from the
# cut-corner outline everywhere (sides + 45-degree cuts) -> no grain, same thickness, no seams. Fill keeps the painted navy.
# Usage: python s337_sweep.py <r7 prefix e.g. r7/shop> <bg.png> <out prefix e.g. r9/shop>
import sys

import numpy as np
from PIL import Image

PRE, BGP, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
FILL_A, UNDER = 230.0, 2.0
b = np.asarray(Image.open(PRE + "_border.png").convert("RGBA")).astype(np.float32)
f = np.asarray(Image.open(PRE + "_fill.png").convert("RGBA")).astype(np.float32)
h, w = b.shape[:2]
ba = b[..., 3]


def run(p):
    on = np.nonzero(p >= 128)[0]
    s = on[0]
    e = s
    while e + 1 < len(p) and p[e + 1] >= 128:
        e += 1
    return s, e + 1  # opaque run [s, e)


mid = h // 2
cols = range(int(w * 0.1), int(w * 0.9), 7)
oT, iT = run(ba[:, w // 2])
oL, iL = run(ba[mid])
iR, oR = [w - v for v in run(ba[mid, ::-1])][::-1]
iB, oB = [h - v for v in run(ba[::-1, w // 2])][::-1]
prof = np.mean([b[oT:iT, x, :3] for x in cols], axis=0)  # (iT-oT, 3) top-edge cross-section
# r10b: drop the painting's old light inner rim (grey-brown line after the inner dark line) -> end on the darkest pixel
lum = prof.mean(1)
peak = int(np.argmax(lum))
cut = peak + int(np.argmin(lum[peak:])) + 1
prof = prof[:cut]
band = float(np.mean([iT - oT, iL - oL, oR - iR, oB - iB])) * cut / (iT - oT)
src_d = (np.arange(len(prof)) + 0.5) / len(prof) * band

# outer outline: straight sides from the alpha, cuts from the outer silhouette (x + y at the 128 crossing)
def first(p):
    i = np.argmax(p >= 128)
    return int(i)


c1 = np.median([first(ba[y]) + y for y in range(oT + 2, mid) if first(ba[y]) > oL + 2])
c2 = np.median([w - first(ba[y, ::-1]) + y for y in range(mid, oB - 2) if w - first(ba[y, ::-1]) < oR - 2])
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
px, py = xx + 0.5, yy + 0.5
r2 = np.float32(np.sqrt(2))
sd = np.maximum.reduce([oL - px, oT - py, px - oR, py - oB, (c1 - px - py) / r2, (px + py - c2) / r2])
d = -sd  # distance inside from the outline
rgb = np.stack([np.interp(d, src_d, prof[:, k]) for k in range(3)], -1)
cover = np.clip(0.5 - sd, 0, 1) * np.clip(band + 0.5 - d, 0, 1)
border = np.dstack([rgb, cover * 255]).clip(0, 255).astype(np.uint8)
fill_a = np.clip(0.5 - (sd + band - UNDER), 0, 1) * FILL_A
# fill = clean inner patch of the painted navy (away from the old rim) stretched over the whole shape, then cut by
# the shape mask (owner r10 idea, like the card body ClipMask) -> no leftover rim marks under the border
IN = int(band) + 24
patch = Image.fromarray(f[IN:h - IN, IN + 60:w - IN - 60, :3].clip(0, 255).astype(np.uint8), "RGB")
fill_rgb = np.asarray(patch.resize((w, h), Image.LANCZOS)).astype(np.float32)
fill = np.dstack([fill_rgb, fill_a]).clip(0, 255).astype(np.uint8)
Image.fromarray(border, "RGBA").save(OUT + "_border.png")
Image.fromarray(fill, "RGBA").save(OUT + "_fill.png")
bg = Image.open(BGP).convert("RGBA").resize((w, int(w * 1061 / 1920))).crop((0, 0, w, h))
new = bg.copy(); new.alpha_composite(Image.fromarray(fill, "RGBA")); new.alpha_composite(Image.fromarray(border, "RGBA"))
new.convert("RGB").save(OUT + "_new.png")
print(OUT, "sides T%d L%d R%d B%d -> band %.2f" % (iT - oT, iL - oL, oR - iR, oB - iB, band), "cuts", c1, c2)
