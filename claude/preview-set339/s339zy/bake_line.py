# set 339zy: line-only copy of the shop panel, small enough to ship (339zx sample = 3516x636, ~12 MB in memory).
# python -I bake_line.py <game root> <out png>
# 1 same line mask as ../s339zx/bake_line.py (outline + gold line of s339zm_panel.png; middle and shadow empty)
# 2 columns 0..150 + middle resized to 256 + last 150 = 556 wide → NineFrame NINE, margin_px 150, corner_scale 1/4.5
import sys
import numpy as np
from PIL import Image
G, OUT = sys.argv[1:3]
D, U = 4.5, 2.2110
K = D / U
M, MID = 150, 256
pan = Image.open(f'{G}/data/ui_shop/s339zm_panel.png').convert('RGBA')
pad = round(40 * K)
cut = 54 * .22128 * U          # 1920 px
EDGE = 2 + 2.2                 # WIN out + line, 1920 px
W, H = pan.width - 2 * pad, pan.height - 2 * pad
y, x = np.mgrid[0:H, 0:W].astype('float32')
x = (x + .5) / K
y = (y + .5) / K
w, h = W / K, H / K
r2 = 2 ** .5
d = np.minimum.reduce([y, w - x, h - y, x, (x + y - cut) / r2, (w - x + h - y - cut) / r2])
m = np.clip(d * K + .5, 0, 1) * np.clip((EDGE - d) * K + .5, 0, 1)
full = np.zeros((pan.height, pan.width), 'float32')
full[pad:pad + H, pad:pad + W] = m
a = np.asarray(pan).astype('float32').copy()
a[..., 3] *= full
# squeeze the middle with premultiplied alpha (no dark fringe)
al = a[:, M:-M, 3:4] / 255
pre = np.concatenate([a[:, M:-M, :3] * al, a[:, M:-M, 3:4]], 2)
ch = [np.asarray(Image.fromarray(pre[..., i], 'F').resize((MID, pan.height), Image.BOX)) for i in range(4)]
mid = np.stack(ch, 2)
ma = np.maximum(mid[..., 3:4] / 255, 1e-6)
mid[..., :3] = np.where(mid[..., 3:4] > .5, mid[..., :3] / ma, 0)
o = np.concatenate([a[:, :M], mid, a[:, -M:]], 1)
im = Image.fromarray(np.clip(np.round(o), 0, 255).astype('uint8'), 'RGBA')
im.save(OUT)
o = np.asarray(im)
print(im.size, 'middle alpha', o[im.height // 2, im.width // 2, 3], '· top line alpha', o[pad:pad + 12, im.width // 2, 3].tolist(),
      '· cut must end inside the corner:', round(pad + cut * K + EDGE * K * r2 / 2, 1), '<', M)
