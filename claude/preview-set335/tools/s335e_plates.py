# set 335e: plate style 3 (stat-colour plate per chip) x 6 sub-variants, on the board AND the shop cards (owner B1, shadow on C3)
# layers from gui327 tests/tools/s335e_layers.gd (out/s335e/*.png + rects file)
import sys
from PIL import Image, ImageDraw
GUI, OUT = sys.argv[1], sys.argv[2]
S = 1920 / 868; D = 2
L = lambda n: Image.open(GUI + '/out/s335e/%s.png' % n).convert('RGBA')
BASE = {'board': Image.open(GUI + '/data/ui_shop/s333/s333_bg.png').convert('RGBA'), 'shop': L('shop_base')}
CH = {('board', 'stat'): L('board_stat'), ('board', 'white'): L('board_white'), ('shop', 'stat'): L('shop_stat'), ('shop', 'white'): L('shop_white')}
R = []
for ln in open(GUI + '/out/s335e_rects.txt'):
    p = ln.split()
    if p[0] == 'S335C': R.append((p[1], p[2]) + tuple(float(v) for v in p[3:8]))
MID = {'hp': (84,196,98), 'atk': (232,74,80), 'armor': (110,168,226), 'heal': (70,190,150), 'burn': (240,120,40), 'shock': (240,200,50), 'multi': (185,155,255)}
DK = {'hp': (38,120,56), 'atk': (140,30,44), 'armor': (48,90,150), 'heal': (30,110,90), 'burn': (132,66,22), 'multi': (102,85,140), 'shock': (132,110,28)}
LT = {'hp': (150,232,140), 'atk': (255,170,160), 'armor': (190,225,255), 'heal': (150,240,205), 'burn': (255,190,130), 'multi': (215,200,255), 'shock': (255,235,150)}
mul = lambda c, f: tuple(int(v*f) for v in c)
def cut(d, b, fill, c=D*2):
    x0, y0, x1, y1 = b
    d.polygon([(x0+c, y0), (x1, y0), (x1, y1-c), (x1-c, y1), (x0, y1), (x0, y0+c)], fill=fill)
def box(r):  # chip In box (px) + split x between icon and number
    x, y, w, h, nx = r[2:7]
    return (round(x*S) - D*2, round(y*S) - D, round((x+w)*S) + D*3, round((y+h)*S) + D), round(nx*S) - D
VAR = {  # name: (digit layer, painter)
 '3a dark stat plate + white digits': ('white', lambda d, b, sx, k: cut(d, b, DK[k] + (235,))),
 '3b darker plate + stat digits': ('stat', lambda d, b, sx, k: cut(d, b, mul(DK[k], .5) + (240,))),
 '3c bright plate + white digits': ('white', lambda d, b, sx, k: cut(d, b, MID[k] + (245,))),
 '3d dark plate + stat edge': ('stat', lambda d, b, sx, k: (cut(d, b, MID[k] + (255,)), cut(d, (b[0]+D, b[1]+D, b[2]-D, b[3]-D), (16,22,30,235)))),
 '3e stat icon box + dark number': ('stat', lambda d, b, sx, k: (cut(d, b, (16,22,30,225)), d.polygon([(b[0], b[1]+D*2), (b[0]+D*2, b[1]), (sx, b[1]), (sx, b[3]), (b[0], b[3])], fill=MID[k] + (245,)))),
 '3f two-tone plate + white digits': ('white', lambda d, b, sx, k: (cut(d, b, DK[k] + (240,)), d.polygon([(b[0]+D*2, b[1]), (b[2], b[1]), (b[2], b[1]+D*2), (b[0], b[1]+D*2), (b[0], b[1]+D*2)], fill=MID[k] + (245,)))),
}
def render(where, name):
    im = BASE[where].copy()
    if name is None:
        im.alpha_composite(CH[(where, 'stat')]); return im
    layer, paint = VAR[name]
    lay = Image.new('RGBA', im.size, (0,0,0,0)); d = ImageDraw.Draw(lay)
    for r in R:
        if r[0] == where:
            b, sx = box(r); paint(d, b, sx, r[1])
    im.alpha_composite(lay); im.alpha_composite(CH[(where, layer)])
    return im
CB = (250, 380, 1350, 820); CS = (630, 40, 1770, 250)
tiles = []
for i, name in enumerate([None] + list(VAR)):
    b = render('board', name).crop(CB).convert('RGB'); s = render('shop', name).crop(CS).convert('RGB')
    t = Image.new('RGB', (CS[2]-CS[0], 40 + s.height + b.height), (10,10,12))
    t.paste(s, (0, 40)); t.paste(b, (20, 40 + s.height))
    ImageDraw.Draw(t).text((10, 12), name or '0 now (no plate)', fill=(255,230,0))
    tiles.append(t)
    zs = render('shop', name).crop((640, 160, 1200, 215)).resize((1680, 165), Image.NEAREST)
    zb = render('board', name).crop((560, 770, 1300, 820)).resize((1680, 113), Image.NEAREST)
    z = Image.new('RGB', (1680, 290), (10,10,12)); z.paste(zs.convert('RGB'), (0, 0)); z.paste(zb.convert('RGB'), (0, 172))
    z.save(OUT + '/S335e-%d-zoom.png' % i)
W, H = tiles[0].size
sheet = Image.new('RGB', (W*2 + 10, H*4 + 30), (0,0,0))
for i, t in enumerate(tiles): sheet.paste(t, ((i % 2)*(W+10), (i//2)*(H+10)))
sheet.save(OUT + '/S335e-plate3-sheet.png')
print('ok', len(R))
