"""set 339zt sample K: Reroll / Lock border = the shop panel's line (2.2 px at 1920, colours L1). Only the border picture changes, the fill stays.
python s339zt_line.py <preview-set339> <game root> <out dir>  -> btn_reroll.png, btn_lock.png (same size + cuts as m338_*_border.png)"""
import os, sys
PV, G, O = sys.argv[1:4]
os.makedirs(O, exist_ok=True)
import numpy as np
from PIL import Image

H = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
K = 4.5 / 2.2110            # texture px per 1920 px (4.5 per UI unit)
OUT, LINE = 2.0, 2.2        # px at 1920 = DS['win'] of s339zc (the panel, s339zm_panel.png)
LIT = H('#ffdf8c'); DIM = H('#2a2a24'); DIM = DIM + (LIT - DIM) * .8   # L1 = EVEN 0.8 (owner, 339zj r1b)

for n in ('reroll', 'lock'):
    src = Image.open(f'{G}/data/ui_shop/m338_{n}_border.png').convert('RGBA')
    a = np.asarray(src.getchannel('A')); W, Hh = src.size
    x0, y0, x1, y1 = src.getchannel('A').getbbox()
    cut = int(np.argmax(a[y0 + 1] > 127)) - x0          # the owner's cut corner, read from the picture in use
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
    im = np.dstack([c * (al[..., None] / 255), al]).reshape(Hh, ss, W, ss, 4).mean((1, 3))
    rgb = im[..., :3] / np.maximum(im[..., 3:] / 255, 1e-3)
    Image.fromarray(np.dstack([np.clip(rgb, 0, 255), im[..., 3]]).round().astype('uint8'), 'RGBA').save(f'{O}/btn_{n}.png')
    print(n, src.size, 'cut', cut, 'line tex px', round(l, 2))
