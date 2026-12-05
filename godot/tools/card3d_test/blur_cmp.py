# Set 342c: compare still vs flat 3D card crops from blur_shot.gd. Usage: python -I blur_cmp.py <still.png> <flat.png> <vp_flat.png>
# Prints per region: edge strength x/y (sharpness; vp opaque pixels only), mean error vs still, best 1-px shift.
# Region boxes are in card-viewport texels; ox/oy = plane top-left on screen (1600x900, shop card 0) — re-check if the layout moves.
import sys
from PIL import Image
import numpy as np
L = lambda f: np.asarray(Image.open(f).convert('RGBA')).astype(float)
a, f, V = L(sys.argv[1])[..., :3], L(sys.argv[2])[..., :3], L(sys.argv[3])
ox, oy = 497, 13
def hs(im): g = im.mean(2); return np.abs(np.diff(g, axis=1)).mean()
def vs(im): g = im.mean(2); return np.abs(np.diff(g, axis=0)).mean()
for name, (y1, y2, x1, x2) in {'chips': (122, 150, 70, 165), 'name': (165, 192, 8, 120), 'price': (165, 192, 180, 220), 'frameL': (30, 110, 0, 12), 'creature': (20, 120, 40, 200)}.items():
    S = a[oy+y1:oy+y2, ox+x1:ox+x2]; F = f[oy+y1:oy+y2, ox+x1:ox+x2]
    res = sorted((round(np.abs(S - f[oy+y1+dy:oy+y2+dy, ox+x1+dx:ox+x2+dx]).mean(), 1), dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1))
    print('%-9s edges still %.1f/%.1f 3D %.1f/%.1f | err %.1f | best shift %s' % (name, hs(S), vs(S), hs(F), vs(F), np.abs(S - F).mean(), res[0]))
