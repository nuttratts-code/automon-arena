# set 336: tribe badge samples on the shop cards (owner: cut-corner square frame, white symbol, background colour to design)
# usage: python s336_tribe_badge.py <gui327> <out dir>
import sys, json
import numpy as np
from PIL import Image, ImageDraw
GUI, OUT = sys.argv[1], sys.argv[2]
S = 1920 / 868; D = 2
base = Image.open(GUI + '/out/s336/p1.png').convert('RGBA')
col = json.load(open(GUI + '/data/colours.json', encoding='utf-8'))
def hx(h): h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
DARK = {k: hx(v) for k, v in list(col.items()) if False}
txt = open(GUI + '/data/colours.json', encoding='utf-8').read().splitlines()
tones = {}
for ln in txt:
    if '"t-' in ln:
        k = ln.split('"')[1][2:]; tones.setdefault(k, []).append(hx(ln.split('"')[3]))
CARDS = [(278.21, 19.0, ['steel']), (381.21, 19.0, ['fire']), (484.21, 19.0, ['bolt', 'wind']), (587.21, 19.0, ['wind']), (690.21, 19.0, ['spirit'])]
GOLD = (226, 178, 84); INK = (12, 16, 22)
def sh(m, dx, dy):
    o = np.zeros_like(m); H, W = m.shape
    o[max(dy,0):H+min(dy,0), max(dx,0):W+min(dx,0)] = m[max(-dy,0):H+min(-dy,0), max(-dx,0):W+min(-dx,0)]
    return o
def mask(n, cuts, c):
    mk = Image.new('L', (n, n), 0); w = n - 1
    tl, tr, br, bl = [c if k in cuts else 0 for k in ('tl', 'tr', 'br', 'bl')]
    ImageDraw.Draw(mk).polygon([(tl, 0), (w-tr, 0), (w, tr), (w, w-br), (w-br, w), (bl, w), (0, w-bl), (0, tl)], fill=255)
    return np.array(mk) > 0
def badge(n, tribe, scheme, cuts):
    m = 2; W = n + 2*m
    M = np.zeros((W, W), bool); M[m:m+n, m:m+n] = mask(n, cuts, 3*D)
    out = np.zeros((W, W, 4))
    dk, br = tones[tribe][0], tones[tribe][1]
    ring = (sh(M,1,0)|sh(M,-1,0)|sh(M,0,1)|sh(M,0,-1)) & ~M
    inner = M & sh(M, D, 0) & sh(M, -D, 0) & sh(M, 0, D) & sh(M, 0, -D)
    rim = M & ~inner
    T = np.clip((np.arange(W)[:, None] - m) / n, 0, 1) * np.ones((1, W))
    def grad(c, a=1.25, b=0.55): return np.clip(np.array(c, float)[None, None] * (a - b*T)[..., None], 0, 255)
    if scheme == 'E1':   # tribe colour fill + gold rim
        F = grad(dk); R = np.array(GOLD, float)
    elif scheme == 'E2': # dark fill + tribe colour rim
        F = grad((30, 36, 48), 1.2, 0.4); R = np.array(br, float)
    elif scheme == 'E3': # tribe colour fill, bevel + dark outline (same depth as the stat plates)
        F = grad(tuple(v*0.85 for v in dk), 1.3, 0.6); R = None
    else:                # E4 dark fill + gold rim for every tribe (like the reference)
        F = grad((44, 34, 28), 1.2, 0.4); R = np.array(GOLD, float)
    C = F.copy()
    if R is not None:
        C[rim] = R
        top = rim & ~sh(M, 0, D*2); C[top & rim] = np.clip(R*1.15, 0, 255)
    else:
        b = np.array(tuple(v*0.85 for v in dk), float)
        top = M & ~sh(M, 0, D) | M & ~sh(M, D, 0); bot = M & ~sh(M, 0, -D) | M & ~sh(M, -D, 0)
        C[top] = b*0.5 + 127; C[bot] = b*0.5
    out[ring] = (*INK, 255); out[M, :3] = C[M]; out[M, 3] = 255
    im = Image.fromarray(out.astype(np.uint8), 'RGBA')
    g = Image.open(GUI + '/data/ui_shop/glyph_%s.png' % tribe).convert('RGBA')
    gs = round(n * 0.68); g = g.resize((gs, gs), Image.LANCZOS)
    a = np.array(g); a[..., :3] = 255; g = Image.fromarray(a)
    sd = Image.new('RGBA', g.size, (0, 0, 0, 0)); sa = np.array(g)[..., 3]
    sdn = np.zeros((gs, gs, 4), np.uint8); sdn[..., 3] = (sa * 0.6).astype(np.uint8); sd = Image.fromarray(sdn)
    o = m + (n - gs) // 2
    im.alpha_composite(sd, (o + 1, o + 1)); im.alpha_composite(g, (o, o))
    return im, m
def render(scheme, cuts, n=36):
    im = base.copy()
    for cx, cy, ts in CARDS:
        x = round((cx + 5) * S); y = round((cy + 4) * S)
        for t in ts:
            b, m = badge(n, t, scheme, cuts)
            im.alpha_composite(b, (x - m, y - m)); x += n + D*2
    return im
ROWS = [('E1', ('tl','br'), 'E1 tribe colour + gold rim'), ('E2', ('tl','br'), 'E2 dark + tribe colour rim'),
        ('E3', ('tl','br'), 'E3 tribe colour, bevel + dark outline (like the stat plates)'), ('E4', ('tl','br'), 'E4 dark + gold rim, all tribes the same (like the reference)'),
        ('E3', ('tl','tr','br','bl'), 'E3 with 4 cut corners (shape like the reference)')]
Z = Image.new('RGB', (1500, len(ROWS)*186), (10, 10, 12)); d = ImageDraw.Draw(Z)
for k, (sc, cuts, t) in enumerate(ROWS):
    r = render(sc, cuts)
    r.crop((630, 30, 1380, 120)).convert('RGB').resize((1500, 180), Image.NEAREST)
    Z.paste(r.crop((605, 34, 1355, 112)).convert('RGB').resize((1500, 156), Image.NEAREST), (0, 186*k + 26))
    d.text((8, 186*k + 6), t, fill=(255, 230, 0))
    if k == 2: r.crop((605, 0, 1770, 260)).convert('RGB').save(OUT + '/S336-tribe-E3-full.png')
Z.save(OUT + '/S336-tribe-badge-schemes.png'); print('ok')
