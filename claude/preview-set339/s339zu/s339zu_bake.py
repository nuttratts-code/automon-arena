"""set 339zu sample A1 + B1: the shop's Reroll / Lock buttons.
B1 = both borders get the shop panel's line (N1 of 339zt: 2.2 px at 1920, colours L1), same size + cut corners.
A2 (owner, 22 Dec: "parallel, I did not ask for joined lines") = the Lock's light streak gets the Reroll's angle and starts at its own old
point on the top edge. A1 = same angle AND on the Reroll's line (first sample, turned down). The Reroll's fill is not touched. The Lock's own colours, streak brightness and grain stay: only the smooth light moves, the grain stays where it is.
Icon-only pair (shop with 6+ slots, m339_*_icon): fill = the wide fill squeezed to 315 px like before (still one straight line).
python s339zu_bake.py <game root> <out dir> [a2|a1] -> {reroll,lock}_{fill,border}.png + {reroll,lock}_icon_{fill,border}.png"""
import os
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter1d, map_coordinates

G, O = sys.argv[1:3]
MODE = sys.argv[3] if len(sys.argv) > 3 else 'a2'
os.makedirs(O, exist_ok=True)
UI = G + '/data/ui_shop/'
H = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
PX = 4.5                            # texture px per UI unit
DY = (65.46 - 24.35) * PX           # Lock top - Reroll top (prep_layout.tscn offset_top)

# ---- border (same recipe as ../s339zt/s339zt_line.py) ----
K = PX / 2.2110                     # texture px per 1920 px
OUT, LINE = 2.0, 2.2
LIT = H('#ffdf8c'); DIM = H('#2a2a24'); DIM = DIM + (LIT - DIM) * .8


def border(src, dst):
    im = Image.open(UI + src).convert('RGBA')
    a = np.asarray(im.getchannel('A')); W, Hh = im.size
    x0, y0, x1, y1 = im.getchannel('A').getbbox()
    cut = int(np.argmax(a[y0 + 1] > 127)) - x0
    ss = 4
    y, x = np.mgrid[0:Hh * ss, 0:W * ss].astype('float32'); x = (x + .5) / ss - x0; y = (y + .5) / ss - y0
    w, h = x1 - x0, y1 - y0; r2 = 2 ** .5
    e = np.stack([y, w - x, h - y, x, (x + y - cut) / r2, (w - x + h - y - cut) / r2])
    d = e.min(0); eid = e.argmin(0)
    o, l = OUT * K, LINE * K
    amt = np.choose(eid, [1 - .45 * x / w, 0 * x + .18, 0 * x + .12, 1 - .55 * y / h, 0 * x + 1, 0 * x + .55])
    lc = DIM + (LIT - DIM) * amt[..., None]
    hi = np.clip(1 - np.abs(d - o - l * .35) / (l * .35), 0, 1)
    c = np.where((d >= o)[..., None], lc * (1 - .28 * (1 - hi))[..., None], H('#070c11'))
    al = ((d >= 0) & (d <= o + l)) * 255.0
    q = np.dstack([c * (al[..., None] / 255), al]).reshape(Hh, ss, W, ss, 4).mean((1, 3))
    rgb = q[..., :3] / np.maximum(q[..., 3:] / 255, 1e-3)
    Image.fromarray(np.dstack([np.clip(rgb, 0, 255), q[..., 3]]).round().astype('uint8'), 'RGBA').save(f'{O}/{dst}')
    print(dst, im.size, 'cut', cut, 'line tex px %.2f' % l)


# ---- the streak's sharp edge as a straight line x = k * y + b ----
def edge(v):
    L = v[..., :3].sum(2); h, w = L.shape; ys, xs = [], []
    lo, hi = int(w * .4), int(w * .75)
    for y in range(12, h - 12):
        r = L[y, lo:hi]
        d = np.array([r[i - 3:i].mean() - r[i + 1:i + 4].mean() for i in range(3, len(r) - 4)])
        i = int(d.argmax()); s = max(i - 2, 0); q = np.clip(d[s:i + 3], 0, None)
        xs.append(lo + 3 + (np.arange(s, s + len(q)) * q).sum() / q.sum() + .5); ys.append(y + .5)
    ys, xs = np.array(ys), np.array(xs)
    k, b = np.polyfit(ys, xs, 1); ok = abs(xs - k * ys - b) < 3
    return np.polyfit(ys[ok], xs[ok], 1)


def ang(k):
    return np.degrees(np.arctan2(1, -k))


rr = np.asarray(Image.open(UI + 'm338_reroll_fill.png').convert('RGBA')).astype(float)
lk = np.asarray(Image.open(UI + 'm338_lock_fill.png').convert('RGBA')).astype(float)
kr, br = edge(rr); ko, bo = edge(lk)
TOP = 9                             # first row of the fill
kn = kr
bn = kr * DY + br if MODE == 'a1' else (ko - kr) * TOP + bo    # a1 = the Reroll's line read in the Lock's rows · a2 = the Lock's own top point
h, w = lk.shape[:2]
y, x = np.mgrid[0:h, 0:w] + .5
eo, en = ko * y + bo, kn * y + bn
KL, KR = 300., 160.                 # px left / right of the edge that move unchanged; the flat ends take up the difference
xo = np.where(x < en - KL, x * (eo - KL) / (en - KL),
              np.where(x > en + KR, w - (w - x) * (w - eo - KR) / (w - en - KR), x - en + eo))
U = 700                             # u = x - edge, as a straightened picture: the edge is one column
uu = np.arange(-U, U) + .5
new = lk.copy()
u_old = x - eo
for c in range(3):
    ch = lk[..., c]
    st = np.stack([np.interp(uu + ko * (r + .5) + bo, np.arange(w) + .5, ch[r]) for r in range(h)])
    low = gaussian_filter1d(st, 8, axis=0, mode='nearest')          # along the edge only → the edge stays sharp
    f = lambda q: map_coordinates(low, [y - .5, q + U - .5], order=1, mode='nearest')
    grain = ch - f(u_old)
    near = np.abs(u_old) < 7                                          # rest of the old edge → grain from beside it
    gx = np.where(near, x + np.where(u_old < 0, -14, 14), x)
    grain = map_coordinates(grain, [y - .5, gx - .5], order=1, mode='nearest')
    new[..., c] = f(xo - eo) + grain
Image.fromarray(new.clip(0, 255).round().astype('uint8'), 'RGBA').save(f'{O}/lock_fill.png')
Image.fromarray(rr.astype('uint8'), 'RGBA').save(f'{O}/reroll_fill.png')
k2, b2 = np.array(edge(np.pad(new, ((0, 0), (120, 0), (0, 0)), mode='edge')))  # measured back on the result (shifted into the search window)
b2 -= 120
print('Reroll %.1f deg | Lock before %.1f deg, after %.1f deg' % (ang(kr), ang(ko), ang(k2)))
m = h / 2
print('Lock streak at the top edge: before x %.1f, after %.1f' % (ko * TOP + bo, k2 * TOP + b2))
print('Lock edge at mid height: want x %.1f, got %.1f, before %.1f (tex px)' % (kn * m + bn, k2 * m + b2, ko * m + bo))

border('m338_reroll_border.png', 'reroll_border.png'); border('m338_lock_border.png', 'lock_border.png')
for n in ('reroll', 'lock'):
    old = Image.open(UI + f'm339_{n}_icon_fill.png').convert('RGBA')
    f = Image.open(f'{O}/{n}_fill.png').convert('RGB').resize(old.size, Image.LANCZOS)
    f.putalpha(old.getchannel('A')); f.save(f'{O}/{n}_icon_fill.png')
    border(f'm339_{n}_icon_border.png', f'{n}_icon_border.png')
