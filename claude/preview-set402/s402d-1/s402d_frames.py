# set 402d spot 1: darker card footers. Mock only, writes PNGs next to the shots, no game file touched.
# python s402d_frames.py <s342h/g> <out folder>
# Rule: every darkened footer follows the BLUE card's footer (the calm one the owner already has): per column
#   scale = luma(blue footer) / luma(own footer) -> same dark-to-colour run, own hue kept. Border, divider line, corners untouched.
import sys, os
import numpy as np
from PIL import Image
G, O = sys.argv[1:3]
os.makedirs(O, exist_ok=True)
L = np.array([.299, .587, .114])
load = lambda n: np.asarray(Image.open(f'{G}/data/ui_shop/card_frame_{n}.png').convert('RGBA'), float)
ref = load('r-rare')
MID = 368  # a row in the middle of the footer
for n in ['mute', 'r-unc', 'r-rare', 'r-epic', 'r-legend']:
    a = load(n)
    k = (ref[MID, :, :3] @ L) / np.maximum(a[MID, :, :3] @ L, 1)
    c = np.arange(460); k = np.polyval(np.polyfit(c[14:426], k[14:426], 3), np.clip(c, 14, 425))  # smooth: per-column rounding drew stripes
    out = a.copy()
    # footer pixels = below the divider and close in hue to the footer colour of their column (border + outline are not)
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    base = a[MID, np.clip(x, 14, 425), :3]
    slope = (a[MID, 425, :3] - a[MID, 325, :3]) / 100
    base = base + np.maximum(x - 425, 0)[..., None] * slope
    m = (y >= 343) & (y <= 391) & (np.abs(a[..., :3] - base).max(-1) < 14) | ((y >= 343) & (y <= 346) & (x > 10) & (x < 449) & (a[..., 3] < 250))
    d = m.copy()  # + the soft edge pixels where the footer meets its dark outline (else a thin light line stays in the cut corner)
    for _ in range(2):
        p = np.pad(d, 1); d = p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    m |= d & (y >= 343) & (a[..., :3] @ L <= base @ L + 2)
    out[m, :3] = a[m, :3] * k[x[m]][:, None]
    out = np.clip(np.round(out), 0, 255).astype('uint8')
    if n in ('r-rare', 'r-epic'): out = a.astype('uint8')
    Image.fromarray(out, 'RGBA').save(f'{O}/card_frame_{n}.png')
    e = lambda q: [round(float(q[MID, c, :3] @ L)) for c in (20, 230, 420)]
    print(n, 'luma now', e(a), 'new', e(out.astype(float)), 'colour right', tuple(out[MID, 420, :3]), 'px', int(m.sum()))
