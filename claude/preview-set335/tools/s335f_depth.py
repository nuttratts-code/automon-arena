# set 335f: depth ideas for plate 3 (owner: "still flat, look at the shop cards") x bases 3a (dark stat + white digits) and 3c (bright stat + white digits)
# 1 bevel · 2 gradient · 3 dark outline + plate shadow · 4 metal rim · 5 gloss · 6 = 2+1+3 ; layers from gui327 tests/tools/s335e_layers.gd
import sys
import numpy as np
from PIL import Image, ImageDraw
GUI, OUT = sys.argv[1], sys.argv[2]
S = 1920 / 868; D = 2
L = lambda n: Image.open(GUI + '/out/s335e/%s.png' % n).convert('RGBA')
BASE = {'board': Image.open(GUI + '/data/ui_shop/s333/s333_bg.png').convert('RGBA'), 'shop': L('shop_base')}
WH = {'board': L('board_white'), 'shop': L('shop_white')}
R = [(p[1], p[2]) + tuple(float(v) for v in p[3:8]) for p in (ln.split() for ln in open(GUI + '/out/s335e_rects.txt')) if p[0] == 'S335C']
MID = {'hp': (84,196,98), 'atk': (232,74,80), 'armor': (110,168,226), 'heal': (70,190,150), 'burn': (240,120,40), 'shock': (240,200,50), 'multi': (185,155,255)}
DK = {'hp': (38,120,56), 'atk': (140,30,44), 'armor': (48,90,150), 'heal': (30,110,90), 'burn': (132,66,22), 'multi': (102,85,140), 'shock': (132,110,28)}
def poly(b, c=D*2):
    x0, y0, x1, y1 = b
    return [(x0+c, y0), (x1, y0), (x1, y1-c), (x1-c, y1), (x0, y1), (x0, y0+c)]
def box(r):
    x, y, w, h = r[2:6]
    return (round(x*S) - D*2, round(y*S) - D, round((x+w)*S) + D*3, round((y+h)*S) + D)
def sh(m, dx, dy):
    o = np.zeros_like(m); H, W = m.shape
    o[max(dy,0):H+min(dy,0), max(dx,0):W+min(dx,0)] = m[max(-dy,0):H+min(-dy,0), max(-dx,0):W+min(-dx,0)]
    return o
def dil(m, n):
    o = m.copy()
    for dx in range(-n, n+1):
        for dy in range(-n, n+1): o |= sh(m, dx, dy)
    return o
def render(where, base, idea):
    im = BASE[where].copy(); size = im.size
    col = Image.new('RGB', size); mk = Image.new('L', size, 0); yr = Image.new('L', size, 0)
    dc, dm, dy = ImageDraw.Draw(col), ImageDraw.Draw(mk), ImageDraw.Draw(yr)
    for r in R:
        if r[0] != where: continue
        b = box(r); p = poly(b); fill = (DK if base == '3a' else MID)[r[1]]
        dc.polygon(p, fill=fill); dm.polygon(p, fill=255)
        for y in range(b[1], b[3]+1):  # relative height 0 top .. 255 bottom, inside the plate
            dy.line([(b[0], y), (b[2], y)], fill=int(255*(y-b[1])/max(1, b[3]-b[1])))
    M = np.array(mk) > 0; C = np.array(col).astype(float); T = np.array(yr).astype(float)/255
    A = np.zeros(M.shape); A[M] = 245
    lt = C*0.5 + 255*0.5; dk = C*0.5
    ideas = [idea] if idea != 6 else [2, 1, 3]
    over = np.zeros(M.shape + (4,))  # outside-plate paint (outline, rim, shadow)
    for i in ideas:
        if i == 2:
            f = (1.3 - 0.6*T)[..., None]; C = np.where(M[..., None], np.clip(C*f, 0, 255), C)
        if i == 1:
            top = M & ~sh(M, 0, D) | M & ~sh(M, D, 0); bot = M & ~sh(M, 0, -D) | M & ~sh(M, -D, 0)
            C[top] = lt[top]; C[bot] = dk[bot]
        if i == 5:
            g = M & (T < 0.45); C[g] = C[g]*0.6 + 255*0.4
        if i == 3:
            ring = dil(M, D//2*1+1) & ~M; shd = sh(dil(M, D), D, D) & ~dil(M, D)
            over[shd] = (0, 0, 0, 120); over[ring] = (12, 16, 22, 255)
        if i == 4:
            r1 = dil(M, D) & ~M; r2 = dil(M, 2*D) & ~dil(M, D)
            tt = np.clip(T + 0.0, 0, 1)
            yy = np.tile(np.linspace(0, 1, M.shape[0])[:, None], (1, M.shape[1]))
            over[r2] = (12, 16, 22, 255)
            # rim tone by height inside each plate band: use local y via T dilated is messy; light top half, dark bottom half
            up = r1 & (sh(M, 0, D) & ~M | sh(M, D, 0) & ~M | sh(M, -D, 0) & ~M & ~sh(M, 0, -D))
            over[r1] = (120, 128, 142, 255); over[up] = (226, 232, 242, 255)
    pl = np.dstack([C, A]).astype(np.uint8)
    oi = Image.fromarray(over.astype(np.uint8), 'RGBA'); im.alpha_composite(oi)
    im.alpha_composite(Image.fromarray(pl, 'RGBA')); im.alpha_composite(WH[where])
    return im
NAMES = {1: '1 bevel', 2: '2 gradient', 3: '3 dark outline + plate shadow', 4: '4 metal rim', 5: '5 gloss', 6: '6 = 2+1+3'}
CB = (250, 380, 1350, 820); CS = (630, 40, 1770, 250)
for base in ['3a', '3c']:
    tiles = []
    for i in range(1, 7):
        s = render('shop', base, i); b = render('board', base, i)
        sc, bc = s.crop(CS).convert('RGB'), b.crop(CB).convert('RGB')
        t = Image.new('RGB', (CS[2]-CS[0], 40 + sc.height + bc.height), (10,10,12))
        t.paste(sc, (0, 40)); t.paste(bc, (20, 40 + sc.height))
        ImageDraw.Draw(t).text((10, 12), base + ' + ' + NAMES[i], fill=(255,230,0))
        tiles.append(t)
        z = Image.new('RGB', (1680, 290), (10,10,12))
        z.paste(s.crop((640, 160, 1200, 215)).resize((1680, 165), Image.NEAREST).convert('RGB'), (0, 0))
        z.paste(b.crop((560, 770, 1300, 820)).resize((1680, 113), Image.NEAREST).convert('RGB'), (0, 172))
        z.save(OUT + '/S335f-%s-%d-zoom.png' % (base, i))
    W, H = tiles[0].size
    sheet = Image.new('RGB', (W*2 + 10, H*3 + 20), (0,0,0))
    for k, t in enumerate(tiles): sheet.paste(t, ((k % 2)*(W+10), (k//2)*(H+10)))
    sheet.save(OUT + '/S335f-depth-%s-sheet.png' % base)
print('ok')
