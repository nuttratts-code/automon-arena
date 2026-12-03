# set 337 r7 (owner G1 + H2): split the plate into 2 layers, sample only (no Godot).
#   border = gold + dark ring, fully opaque, hole in the middle (anti-aliased outer + inner edge)
#   fill   = painted navy from the same picture, clean cut-corner shape, alpha 0.9, reaching 2 px under the border
# Also a map of the "broken" pixels in the current one-picture texture (ring pixels that are neither opaque nor fill alpha).
# Usage: python s337_split.py <tex.png> <bg.png> <out_prefix>
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

TEX, BGP, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
FILL_A = 230.0
UNDER = 2.0  # fill reaches this many px under the border


def first(cond):
    i = np.argmax(cond)
    return int(i) if cond[i] else None


def poly_sd(w, h, L, T, R, B, C1, C2):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    px, py = xx + 0.5, yy + 0.5
    r2 = np.float32(np.sqrt(2))
    return np.maximum.reduce([L - px, T - py, px - R, py - B, (C1 - px - py) / r2, (px + py - C2) / r2])


im = Image.open(TEX).convert("RGBA")
a = np.asarray(im).astype(np.float32)
h, w = a.shape[:2]
al = a[..., 3]

# outer shape (same measure as s337_f1_edge.py, alpha 128 crossings)
def cross(p):
    i = first(p >= 128)
    return (i if i is not None else 0) + 0.0


oL, oR = cross(al[h // 2]), w - cross(al[h // 2, ::-1])
oT, oB = cross(al[:, w // 2]), h - cross(al[::-1, w // 2])

# inner edge = where the see-through fill starts (alpha drops to the fill value) scanning inward
def inner(p):
    s = first(p >= 250)  # first fully opaque border pixel, then the first see-through one after it
    i = first((p < 245) & (np.arange(len(p)) > s))
    return float(i if i is not None else 0)


iL, iR = inner(al[h // 2]), w - inner(al[h // 2, ::-1])
iT, iB = inner(al[:, w // 2]), h - inner(al[::-1, w // 2])
band = float(np.mean([iL - oL, iT - oT, oR - iR, oB - iB]))
# cuts: outer C from the outer silhouette, inner C = outer C + band*sqrt(2) (parallel ring of the same width)
c1 = [first(al[y] >= 128) + y for y in range(int(oT) + 2, h // 2) if first(al[y] >= 128) and first(al[y] >= 128) > oL + 2]
c2 = [w - first(al[y, ::-1] >= 128) + y for y in range(h // 2, int(oB) - 2) if first(al[y, ::-1] >= 128) and w - first(al[y, ::-1] >= 128) < oR - 2]
oC1, oC2 = float(np.median(c1)), float(np.median(c2))
iC1, iC2 = oC1 + band * np.sqrt(2), oC2 - band * np.sqrt(2)

sd_out = poly_sd(w, h, oL, oT, oR, oB, oC1, oC2)
sd_in = poly_sd(w, h, iL, iT, iR, iB, iC1, iC2)
cov_out = np.clip(0.5 - sd_out, 0, 1)
cov_in = np.clip(0.5 - sd_in, 0, 1)

# border layer: opaque ring, colour from the picture; inner edge anti-aliased
rgb = a[..., :3].copy()
border_a = cov_out * (1 - cov_in) * 255
border = np.dstack([rgb, border_a]).clip(0, 255).astype(np.uint8)

# fill layer: painted navy, pixels under the border replaced by the mean fill colour
inside = sd_in < -2
mean = rgb[inside].mean(axis=0)
fill_rgb = np.where((sd_in < -1)[..., None], rgb, mean)
sd_fill = poly_sd(w, h, iL - UNDER, iT - UNDER, iR + UNDER, iB + UNDER, iC1 - UNDER * np.sqrt(2), iC2 + UNDER * np.sqrt(2))
fill_a = np.clip(0.5 - sd_fill, 0, 1) * FILL_A
fill = np.dstack([fill_rgb, fill_a]).clip(0, 255).astype(np.uint8)

Image.fromarray(border, "RGBA").save(OUT + "_border.png")
Image.fromarray(fill, "RGBA").save(OUT + "_fill.png")

# broken map: pixels inside the outer shape whose alpha is neither ~255 nor ~fill, or fill-alpha pixels inside the ring
ring = (sd_out < -1) & (sd_in > 1)
odd = (sd_out < -1) & (((al > 236) & (al < 250)) | (al < 224)) | (ring & (al < 250))
print("shape", w, h, "outer", oL, oT, oR, oB, round(oC1, 1), round(oC2, 1), "inner", iL, iT, iR, iB, "band", band,
      "broken px", int(odd.sum()))

# compose on the arena background
bg = Image.open(BGP).convert("RGBA").resize((w, int(w * 1061 / 1920)))
bg = bg.crop((0, 0, w, h)) if bg.height >= h else Image.new("RGBA", (w, h), (70, 96, 60, 255))
now = bg.copy(); now.alpha_composite(im)
new = bg.copy(); new.alpha_composite(Image.fromarray(fill, "RGBA")); new.alpha_composite(Image.fromarray(border, "RGBA"))
mark = np.asarray(now.convert("RGB")).copy(); mark[odd] = (255, 0, 255)
mark = Image.fromarray(mark)
np.save(OUT + "_odd.npy", odd)
for name, img in (("now", now), ("new", new), ("mark", mark)):
    img.convert("RGB").save(OUT + "_" + name + ".png")
