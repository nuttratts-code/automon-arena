# set 339m round 1: bench tray variants (PIL mock on the E4 shot). Usage: python -I s339m_bench.py <orig shot> <E4 shot> <outdir>
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps
import numpy as np
SRC, E4, OUT = sys.argv[1:4]
orig = Image.open(SRC).convert('RGB')
W, H = orig.size
base = orig.copy()
base.paste(Image.open(E4).convert('RGB').crop((0, 700, 520, H)), (0, 700))   # E4 round box (bottom-left)
font = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 22)
fontb = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 26)

# measured (1708x960): tray x 528..1233 y 768..940 · sockets gold x 555+134i .. 670+134i, y 793..914
TRAY = (528, 768, 1234, 941)
SX0, SY0, SW, SH, STEP = 553, 791, 120, 126, 134
BLACK = (6, 8, 10)

def golden(a):
    r, g, b = a[..., 0].astype(int), a[..., 1].astype(int), a[..., 2].astype(int)
    return (r > 80) & (r - b > 28)

# ---- socket piece (one crop, alpha = inside the gold border) ----
sc = orig.crop((SX0, SY0, SX0 + SW, SY0 + SH))
a = np.array(sc)
gold = golden(a)
bim = Image.fromarray((gold * 255).astype('uint8'))
for c in [(0, 0), (SW - 1, 0), (0, SH - 1), (SW - 1, SH - 1)]:
    if bim.getpixel(c) == 0:
        ImageDraw.floodfill(bim, c, 128, thresh=0)
outside = np.array(bim) == 128
alpha = np.where(outside, 0, 255).astype('uint8')
# cut corners: tray-coloured pixels near the two cut corners are outside too
tc = np.array([35, 48, 50])
near = (np.abs(a.astype(int) - tc).max(axis=2) < 10)
yy, xx = np.mgrid[0:SH, 0:SW]
corner = ((xx + yy) < 22) | (((SW - 1 - xx) + (SH - 1 - yy)) < 22)
alpha[near & corner] = 0
# plus: bright grey pixels in the middle
cy, cx = SH // 2, SW // 2
lum = a.max(axis=2)
plus = np.zeros_like(gold); plus[cy - 30:cy + 30, cx - 30:cx + 30] = (lum[cy - 30:cy + 30, cx - 30:cx + 30] > 60)
plus &= ~gold
# erase the plus: copy the fill from 34 px left on the same row
fill = a.copy()
ys, xs = np.nonzero(plus)
for y, x in zip(ys, xs):
    fill[y, x] = a[y, x - 34]
sock_gold = Image.fromarray(np.dstack([fill, alpha]))
# black-rim socket: gold ring -> black (alpha kept by goldness)
fb = fill.copy(); fb[gold] = BLACK
sock_black = Image.fromarray(np.dstack([fb, alpha]))

# new plus: original glyph, bright, smooth 1 px black outline (4x work, same as E4)
K = 4
pm = Image.fromarray((plus * 255).astype('uint8'))
pbox = pm.getbbox()
pm = pm.crop(pbox)
pg = pm.resize((pm.width * K, pm.height * K), Image.LANCZOS)
pad = 3 * K
pg = ImageOps.expand(pg, pad, 0)
glyph = Image.new('RGBA', pg.size, (236, 238, 240, 0)); glyph.putalpha(pg)
d = pg.filter(ImageFilter.GaussianBlur(K * 0.75)).point(lambda v: min(255, v * 4))
plus_img = Image.new('RGBA', pg.size, BLACK + (0,)); plus_img.putalpha(d)
plus_img.alpha_composite(glyph)
plus_img = plus_img.resize((pg.width // K, pg.height // K), Image.LANCZOS)
PLUS_AT = (pbox[0] - pad // K, pbox[1] - pad // K)

def socket(kind):
    s = (sock_gold if kind == 'gold' else sock_black).copy()
    s.alpha_composite(plus_img, PLUS_AT)
    return s

# ---- erase the tray: mirror the floor above it (mock only) ----
def erase_tray(img):
    x0, y0, x1, y1 = TRAY[0] - 40, TRAY[1] - 6, TRAY[2] + 40, H
    src = orig.crop((x0, y0 - (y1 - y0), x1, y0)).transpose(Image.FLIP_TOP_BOTTOM)
    m = Image.new('L', src.size, 255); mp = m.load()
    for x in range(src.width):
        e = min(x, src.width - 1 - x)
        if e < 26:
            for y in range(src.height):
                mp[x, y] = int(255 * e / 26)
    img.paste(src, (x0, y0), m)
    return img

def tray_mask(x0, y0, x1, y1, cut=14):
    m = Image.new('L', (W, H), 0)
    ImageDraw.Draw(m).polygon([(x0 + cut, y0), (x1, y0), (x1, y1 - cut), (x1 - cut, y1), (x0, y1), (x0, y0 + cut)], fill=255)
    return m

def bottom_fade(cx, width, height, strength):
    fw, fh = width, height
    f = np.zeros((fh, fw))
    xx = np.abs(np.arange(fw) - fw / 2) / (fw / 2)
    yy = np.arange(fh) / fh
    f = strength * np.clip(1 - xx[None, :] ** 2, 0, 1) * np.clip(1 - (1 - yy[:, None]) ** 2, 0, 1)
    L = Image.fromarray(f.astype('uint8')).filter(ImageFilter.GaussianBlur(6))
    lay = Image.new('RGBA', (fw, fh), (8, 14, 20, 0)); lay.putalpha(L)
    return lay, (int(cx - fw / 2), H - fh)

def stone_ledge(img, x0, y0, x1, y1):
    # floor stone from the middle of the arena, darkened; lighter top face blending down (gradient, no line)
    w, h = x1 - x0, y1 - y0
    st = orig.crop((520, 470, 520 + w, 470 + h)).convert('RGB')
    arr = np.array(st).astype(float)
    g = np.linspace(0.62, 0.34, h)[:, None, None]
    top = np.clip((np.arange(h) - 14) / 6, 0, 1)[:, None, None]
    shade = 0.95 * (1 - top) + g * top
    arr = np.clip(arr * shade, 0, 255).astype('uint8')
    piece = Image.fromarray(arr).convert('RGBA')
    m = tray_mask(0, 0, w - 1, h - 1, 16).crop((0, 0, w, h)).filter(ImageFilter.GaussianBlur(1.2))
    piece.putalpha(m)
    sh = Image.new('RGBA', (w + 40, h + 40), (0, 0, 0, 0))
    shm = Image.new('L', (w + 40, h + 40), 0); shm.paste(m.point(lambda v: v * 0.6), (20, 26))
    shm = shm.filter(ImageFilter.GaussianBlur(10)); sh.putalpha(shm)
    img.alpha_composite(sh, (x0 - 20, y0 - 20))
    img.alpha_composite(piece, (x0, y0))

def build(variant, dx):
    im = base.copy()
    tx0, ty0, tx1, ty1 = TRAY[0] + dx, TRAY[1], TRAY[2] + dx, TRAY[3]
    kind = 'gold'
    if variant == 'A0':          # as now + new plus (reference)
        if dx:
            tray = orig.crop(TRAY); im = erase_tray(im); im.paste(tray, (tx0, ty0))
        im = im.convert('RGBA')
    else:
        im = erase_tray(im).convert('RGBA')
        if variant in ('V1', 'V1b'):
            lay, at = bottom_fade((tx0 + tx1) / 2, (tx1 - tx0) + 300, 250, 215)
            im.alpha_composite(lay, at)
            kind = 'black' if variant == 'V1b' else 'gold'
        elif variant in ('V2', 'V2b'):
            m = tray_mask(tx0, ty0, tx1, ty1).filter(ImageFilter.GaussianBlur(7))
            lay = Image.new('RGBA', (W, H), (8, 14, 20, 0)); lay.putalpha(m.point(lambda v: int(v * 0.66)))
            im.alpha_composite(lay)
            kind = 'black' if variant == 'V2b' else 'gold'
        elif variant == 'V3':
            stone_ledge(im, tx0, ty0 + 6, tx1, ty1)
            kind = 'black'
        elif variant == 'V5':    # keep the gold tray, sockets lose their gold
            im.paste(orig.crop(TRAY), (tx0, ty0))
            kind = 'black'
    for i in range(5):
        im.alpha_composite(socket(kind), (SX0 + dx + STEP * i, SY0))
    return im.convert('RGB')

NAMES = {
    'A0': 'A0 แบบเดิม + "+" สว่างขอบดำ (ไว้เทียบ)',
    'V1': 'V1 ไม่มีถาด · ช่องขอบทอง · เงามืดจางจากขอบล่าง (เข้าชุดกล่องรอบ E4)',
    'V1b': 'V1b ไม่มีถาด · ช่องขอบดำ · เงามืดจาง (เข้าชุด E4 ที่สุด)',
    'V2': 'V2 ถาดโปร่งมืด ขอบจาง ไม่มีขอบทอง · ช่องขอบทอง (เข้าชุดแถบ Lv/อัตรา)',
    'V2b': 'V2b ถาดโปร่งมืด · ช่องขอบดำ',
    'V3': 'V3 ขอบหินของลาน (แบบ TFT) · ช่องขอบดำ',
    'V5': 'V5 ถาดขอบทองชั้นเดียว · ช่องขอบดำ (เข้าชุดแผงร้าน + ปุ่มเริ่มสู้)',
}
POS = {0: 'ตำแหน่งเดิม (กลางระหว่างกล่องรอบกับปุ่มเริ่มสู้ x 880)', -26: 'กลางจอ (x 854 = แนวกลางแผงร้าน)'}
for dx, tag in [(0, 'keep'), (-26, 'centre')]:
    rows = []
    for v in NAMES:
        im = build(v, dx)
        im.save(f'{OUT}/s339m-{v}-{tag}.png')
        rows.append((v, im.crop((0, 720, W, H))))
    rh = 240 + 44
    sheet = Image.new('RGB', (W, 60 + rh * len(rows)), (18, 20, 24))
    dr = ImageDraw.Draw(sheet)
    dr.text((16, 14), 'set 339m รอบ 1 · ' + POS[dx], font=fontb, fill=(255, 230, 120))
    for i, (v, c) in enumerate(rows):
        y = 60 + rh * i
        dr.text((16, y + 8), NAMES[v], font=font, fill=(235, 235, 235))
        sheet.paste(c, (0, y + 44))
    sheet.save(f'{OUT}/s339m-sheet1-{tag}.png')
print('ok')
