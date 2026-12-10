# set 335h: owner: plate width follows the value (content + pad), no overlap (gap 2 dots), 1.2K for >= 1000, thinner top/bottom (env-free: 4 variants VPAD = +1, 0, -1, -2 dots)
# set 335g (old): owner picks 3c + depth 6, plate 15 % darker, every chip its own plate (own outline), left plate always over the right one,
# fixed plate width = icon + 3 digits (a 4-digit value runs past the plate). Chips re-laid out in PIL: step = plate width - overlap.
import sys
import numpy as np
from PIL import Image, ImageDraw
GUI, OUT = sys.argv[1], sys.argv[2]
S = 1920 / 868; D = 2; OVL = D * 2
L = lambda n: Image.open(GUI + '/out/s335e/%s.png' % n).convert('RGBA')
BASE = {'board': Image.open(GUI + '/data/ui_shop/s333/s333_bg.png').convert('RGBA'), 'shop': L('shop_base')}
WH = {'board': L('board_white'), 'shop': L('shop_white')}
R = [(p[1], p[2]) + tuple(float(v) for v in p[3:8]) for p in (ln.split() for ln in open(GUI + '/out/s335e_rects.txt')) if p[0] == 'S335C']
MID = {'hp': (84,196,98), 'atk': (232,74,80), 'armor': (110,168,226), 'heal': (70,190,150), 'burn': (240,120,40), 'shock': (240,200,50), 'multi': (185,155,255)}
CW3 = 24.05 * S  # content width of icon + 3 digits (px)
PW = round(CW3) + D * 6  # plate width: 3 dots left pad, 3 dots right pad
def sh(m, dx, dy):
    o = np.zeros_like(m); H, W = m.shape
    o[max(dy,0):H+min(dy,0), max(dx,0):W+min(dx,0)] = m[max(-dy,0):H+min(-dy,0), max(-dx,0):W+min(-dx,0)]
    return o
def dil(m, n):
    o = m.copy()
    for dx in range(-n, n+1):
        for dy in range(-n, n+1): o |= sh(m, dx, dy)
    return o
def plate(w, h, fill, shadow=True):  # RGBA patch with margin 3D: gradient + bevel + dark outline + plate shadow (idea 6)
    m = 3 * D; W, H = w + 2*m, h + 2*m
    mk = Image.new('L', (W, H), 0); c = D * 2
    ImageDraw.Draw(mk).polygon([(m+c, m), (m+w, m), (m+w, m+h-c), (m+w-c, m+h), (m, m+h), (m, m+c)], fill=255)
    M = np.array(mk) > 0
    T = np.clip((np.arange(H)[:, None] - m) / max(1, h), 0, 1) * np.ones((1, W))
    C = np.array(fill, float)[None, None, :] * (1.3 - 0.6*T)[..., None]; C = np.clip(C, 0, 255)
    base = np.array(fill, float)
    top = M & ~sh(M, 0, D) | M & ~sh(M, D, 0); bot = M & ~sh(M, 0, -D) | M & ~sh(M, -D, 0)
    C[top] = base*0.5 + 127; C[bot] = base*0.5
    out = np.zeros((H, W, 4))
    ring = dil(M, 1) & ~M; shd = sh(dil(M, D), D, D) & ~dil(M, 1) & ~M
    out[shd] = (0, 0, 0, 120 if shadow else 0); out[ring] = (12, 16, 22, 255)
    out[M, :3] = C[M]; out[M, 3] = 245
    return Image.fromarray(out.astype(np.uint8), 'RGBA'), m
def rows(where):
    out, cur = [], []
    for r in R:
        if r[0] != where: continue
        if cur and (abs(r[3] - cur[-1][3]) > 1 or r[2] < cur[-1][2] or r[2] - (cur[-1][2] + cur[-1][4]) > 12): out.append(cur); cur = []
        cur.append(r)
    return out + [cur]
GAP = D * 2
def render(where, vpad, shadow=True, up=0):
    im = BASE[where].copy(); chips = Image.new('RGBA', im.size, (0,0,0,0)); src = WH[where]
    for row in rows(where):
        x0 = row[0][2]*S; x1 = (row[-1][2] + row[-1][4])*S
        ws = [round(r[4]*S) + D*4 for r in row]  # content + 2 dots each side
        total = sum(ws) + GAP*(len(row)-1)
        x = round((x0 + x1) / 2 - total / 2)
        for i, r in enumerate(row):
            y0 = round(r[3]*S) - D*vpad; y1 = round((r[3]+r[5])*S) + D*vpad
            if vpad < 0: y0 += D; y1 += D  # icon sits 1 dot high in its box; keep the plate centred on the digits
            pl, m = plate(ws[i], y1 - y0, tuple(int(v*0.85) for v in MID[r[1]]), shadow)
            im.alpha_composite(pl, (x - m, y0 - m - up))
            cx0 = round(r[2]*S); cx1 = round((r[2]+r[4])*S) + D*2
            if i + 1 < len(row): cx1 = min(cx1, round(row[i+1][2]*S) - 1)
            cy0 = round(r[3]*S) - D; cy1 = round((r[3]+r[5])*S) + D*2
            chips.alpha_composite(src.crop((cx0, cy0, cx1, cy1)), (x + D*2, cy0 - up))
            x += ws[i] + GAP
    im.alpha_composite(chips)
    return im
# set 335i: owner picks pad 0; shop: no plate drop shadow + chips moved up to clear the bottom frame (name band, top at y 205 px) a little
BAND = 205  # name band top (measured on the zoom; 211 was wrong)
ybot = max(round((r[3]+r[5])*S) for r in R if r[0] == 'shop')
zs = []
for name, gap in [('clear the name band by 1 dot', 1), ('clear it by 3 dots', 3)]:
    up = ybot - BAND + D*gap + 1  # +1 = the 1-px outline ring
    s_ = render('shop', 0, False, up)
    z = Image.new('RGB', (1680, 200), (10,10,12)); ImageDraw.Draw(z).text((10, 4), 'shop · pad 0 · no plate shadow · ' + name, fill=(255,230,0))
    z.paste(s_.crop((640, 150, 1200, 215)).resize((1680, 195 - 20), Image.NEAREST).convert('RGB'), (0, 22)); zs.append(z)
    s_.crop((630, 40, 1770, 250)).convert('RGB').save(OUT + '/S335i-shop-up%d.png' % gap)
zz = Image.new('RGB', (1680, 400)); [zz.paste(z, (0, 200*k)) for k, z in enumerate(zs)]
zz.save(OUT + '/S335i-zoom.png')
print('ok up', ybot - BAND)
