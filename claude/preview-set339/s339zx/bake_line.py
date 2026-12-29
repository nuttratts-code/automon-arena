# set 339zx: line-only copy of the shop panel (outline + gold line of s339zm_panel.png, middle and shadow empty).
# python bake_line.py <game root> <out dir> -> <out>/s339zx_panel_line.png, same size as the panel picture, so the same
# NineFrame values (WHOLE + grow) put it exactly on the panel's own line. Geometry = s339zm_bake.py part 1.
import sys
import numpy as np
from PIL import Image
G, O = sys.argv[1:3]
D, U = 4.5, 2.2110
K = D / U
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
a = np.asarray(pan).copy()
a[..., 3] = np.round(a[..., 3] * full).astype('uint8')
Image.fromarray(a, 'RGBA').save(f'{O}/s339zx_panel_line.png')
c = a[pan.height // 2, pan.width // 2, 3]
print(pan.size, 'middle alpha', c, 'top line alpha', a[pad:pad + 14, pan.width // 2, 3].tolist())
