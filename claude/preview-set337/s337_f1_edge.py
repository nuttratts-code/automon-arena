# set 337 r6 (owner F1): clean cut-corner silhouette on the baked D1 textures.
# The painted source has a brown semi-transparent fringe with uneven alpha along the diagonal cut -> dashed edge.
# Fix: measure the outer shape (left/top/right/bottom + the two 45-degree cuts) from the texture alpha, then
# rebuild the edge with an exact anti-aliased convex polygon + an even dark outline (OUTLINE texture px) all round.
# Inner gold + fill stay the painting. Usage: python s337_f1_edge.py <texture.png> [<texture.png> ...]
import shutil
import sys

import numpy as np
from PIL import Image

DARK = np.array([10, 7, 4], dtype=np.float32)
OUTLINE = 2.5  # texture px (texture is 2x screen -> ~1.25 screen px)


def crossing(profile):
    """first index where alpha passes 128, sub-pixel, measured at pixel centres."""
    for i in range(1, len(profile)):
        if profile[i - 1] < 128 <= profile[i]:
            return i - 1 + (128 - profile[i - 1]) / max(1, profile[i] - profile[i - 1]) + 0.5
    return 0.5


def fix(path):
    im = Image.open(path).convert("RGBA")
    a = np.asarray(im).astype(np.float32)
    h, w = a.shape[:2]
    al = a[..., 3]
    L = crossing(al[h // 2, :])
    R = w - crossing(al[h // 2, ::-1])
    T = crossing(al[:, w // 2])
    B = h - crossing(al[::-1, w // 2])
    # 45-degree cuts: median of (x + y) at the crossing along rows inside the cut
    c1, c2 = [], []
    for y in range(int(T) + 2, h // 2):
        x = crossing(al[y, :])
        if x > L + 2:
            c1.append(x + y + 0.5)
    for y in range(h // 2, int(B) - 2):
        x = w - crossing(al[y, ::-1])
        if x < R - 2:
            c2.append(x + y + 0.5)
    C1 = float(np.median(c1)) if c1 else L + T
    C2 = float(np.median(c2)) if c2 else R + B
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    px, py = xx + 0.5, yy + 0.5
    r2 = np.float32(np.sqrt(2))
    sd = np.maximum.reduce([L - px, T - py, px - R, py - B, (C1 - px - py) / r2, (px + py - C2) / r2])
    cover = np.clip(0.5 - sd, 0, 1)
    dark = np.clip(OUTLINE + 0.5 + sd, 0, 1) * (cover > 0)
    rgb = a[..., :3]
    # fringe pixels (inside the shape but not opaque in the painting) become dark first
    fringe = (al < 250) & (sd > -(OUTLINE + 3))
    rgb = np.where(fringe[..., None], DARK, rgb)
    alpha_in = np.where(sd > -(OUTLINE + 3), 255.0, al)
    rgb = rgb * (1 - dark[..., None]) + DARK * dark[..., None]
    out = np.dstack([rgb, alpha_in * cover]).clip(0, 255).astype(np.uint8)
    bak = path.replace(".png", "_noF1.png")
    shutil.copy(path, bak)
    Image.fromarray(out, "RGBA").save(path)
    print(path, "L %.2f T %.2f R %.2f B %.2f C1 %.2f C2 %.2f" % (L, T, R, B, C1, C2), "backup", bak)


for p in sys.argv[1:]:
    if p.startswith("--outline="):
        OUTLINE = float(p.split("=")[1])
        continue
    fix(p)
