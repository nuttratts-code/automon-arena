# set 336: owner "remove the background, symbol only" → white tribe symbol samples on the shop cards
# usage: python s336_tribe_glyph.py <gui327> <out dir>
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
GUI, OUT = sys.argv[1], sys.argv[2]
S = 1920 / 868; D = 2
base = Image.open(GUI + '/out/s336/p1.png').convert('RGBA')
CARDS = [(278.21, 19.0, ['steel']), (381.21, 19.0, ['fire']), (484.21, 19.0, ['bolt', 'wind']), (587.21, 19.0, ['wind']), (690.21, 19.0, ['spirit'])]
def glyph(t, n, outline, shadow):
    g = Image.open(GUI + '/data/ui_shop/glyph_%s.png' % t).convert('RGBA').resize((n, n), Image.LANCZOS)
    a = np.array(g)[..., 3]; m = 3; W = n + 2*m
    out = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    A = np.zeros((W, W), np.uint8); A[m:m+n, m:m+n] = a
    if shadow:
        sa = np.roll(np.roll(A, D, 0), D, 1)
        if outline: sa = np.array(Image.fromarray(sa).filter(ImageFilter.MaxFilter(3)))
        s = np.zeros((W, W, 4), np.uint8); s[..., 3] = (sa * 0.55).astype(np.uint8); out.alpha_composite(Image.fromarray(s))
    if outline:
        oa = np.array(Image.fromarray(A).filter(ImageFilter.MaxFilter(3)))
        o = np.zeros((W, W, 4), np.uint8); o[..., :3] = (12, 16, 22); o[..., 3] = oa; out.alpha_composite(Image.fromarray(o))
    w = np.zeros((W, W, 4), np.uint8); w[..., :3] = 255; w[..., 3] = A; out.alpha_composite(Image.fromarray(w))
    return out, m
def render(n, outline, shadow):
    im = base.copy()
    for cx, cy, ts in CARDS:
        x = round((cx + 5) * S); y = round((cy + 4) * S)
        for t in ts:
            g, m = glyph(t, n, outline, shadow); im.alpha_composite(g, (x - m, y - m)); x += n + D*2
    return im
ROWS = [(26, False, True, 'G1 white + soft shadow (size 26 px)'), (26, True, True, 'G2 white + 1-px dark outline + shadow (26 px)'),
        (34, True, True, 'G3 = G2 bigger (34 px)')]
Z = Image.new('RGB', (1500, len(ROWS)*186), (10, 10, 12)); d = ImageDraw.Draw(Z)
for k, (n, ol, sd, t) in enumerate(ROWS):
    r = render(n, ol, sd)
    Z.paste(r.crop((605, 34, 1355, 112)).convert('RGB').resize((1500, 156), Image.NEAREST), (0, 186*k + 26))
    d.text((8, 186*k + 6), t, fill=(255, 230, 0))
    r.crop((605, 0, 1770, 260)).convert('RGB').save(OUT + '/S336-tribe-glyph-G%d-full.png' % (k + 1))
Z.save(OUT + '/S336-tribe-glyph-sheet.png'); print('ok')
