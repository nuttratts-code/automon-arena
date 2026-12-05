# set 339s - tribe glyphs as smooth line art (owner C1 filled + dark edge, D1 same shapes, E1 tribe strip too)
# pixel glyph 480 px (10-px blocks) -> upsample, blur, threshold = rounded smooth contours -> antialiased downsize.
# run: python s339s_glyph_smooth.py <r38port godot/data/ui_shop dir> <out dir>
import sys, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

SRC, OUT = sys.argv[1], sys.argv[2]
TRIBES = ['steel', 'fire', 'bolt', 'wind', 'fiend', 'spirit']
UP = 3            # work at 1440 px
SIG = 9           # blur sigma at 1440 (block = 30 px)
DARK = (12, 12, 14)

def smooth_mask(m):
    m = m.resize((m.width * UP, m.height * UP), Image.BILINEAR).filter(ImageFilter.GaussianBlur(SIG))
    # soft threshold (2 px ramp) keeps the edge antialiased at this size
    return m.point(lambda v: 0 if v < 120 else 255 if v > 136 else int((v - 120) * 16))

def smooth_glyph(key):
    g = Image.open(os.path.join(SRC, 'glyphol_%s.png' % key)).convert('RGBA')
    a = g.split()[3].point(lambda v: 255 if v > 128 else 0)
    lum = g.convert('L')
    white = Image.composite(lum.point(lambda v: 255 if v > 150 else 0), Image.new('L', g.size), a)
    sa, sw = smooth_mask(a), smooth_mask(white)
    out = Image.new('RGBA', sa.size, DARK + (0,))
    out.putalpha(sa)
    out.paste(Image.new('RGBA', sa.size, (255, 255, 255, 255)), (0, 0), sw)
    return out                                   # 1440 px, smooth

def down(im, px): return im.resize((px, px), Image.LANCZOS)
def game_now(key, px): return Image.open(os.path.join(SRC, 'glyphol_%s.png' % key)).convert('RGBA').resize((px, px), Image.NEAREST)

# ---- emblem (same recipe as s339t_tribes2.emblem with the set 339k outer line 0.55) ----
SS = 4.5; U = lambda u: int(round(u * SS))
EMB, CUT, LINE = 20, 4.5, 0.55
TIER = {1: ((214, 150, 96), (122, 70, 38)), 2: ((222, 230, 238), (120, 132, 148)), 3: ((255, 222, 120), (168, 116, 30))}
OFF = ((62, 68, 76), (34, 38, 44))
def cutpoly(w, h, c, i=0):
    return [(c + i * 0.414, i), (w - i, i), (w - i, h - c - i * 0.414), (w - c - i * 0.414, h - i), (i, h - i), (i, c + i * 0.414)]
def emblem(glyph, lvl):
    k = 4; w = U(EMB) * k; c = U(CUT) * k; ins = LINE * SS * k
    top, bot = TIER[lvl] if lvl else OFF
    im = Image.new('RGBA', (w, w)); ImageDraw.Draw(im).polygon(cutpoly(w, w, c), fill=DARK + (255,))
    grad = Image.new('RGBA', (w, w)); gd_ = ImageDraw.Draw(grad)
    for y in range(w):
        t = y / w; gd_.line([(0, y), (w, y)], fill=tuple(int(top[j] * (1 - t) + bot[j] * t) for j in range(3)) + (255,))
    m = Image.new('L', (w, w)); ImageDraw.Draw(m).polygon(cutpoly(w, w, c, ins), fill=255)
    im.paste(grad, (0, 0), m)
    sh = Image.new('L', (w, w)); px = sh.load()
    for yy in range(w):
        for xx in range(w):
            if xx + yy < w: px[xx, yy] = int(20 + 95 * ((xx + yy) / w) ** 2)
    sh = Image.composite(sh, Image.new('L', (w, w)), m)
    if not lvl: sh = sh.point(lambda v: int(v * 0.4))
    im.paste(Image.new('RGBA', (w, w), (255, 255, 255, 255)), (0, 0), sh)
    hl = Image.new('L', (w, w)); ImageDraw.Draw(hl).polygon(cutpoly(w, w, c, ins), outline=255, width=max(1, int(U(0.45) * k)))
    im.paste(Image.new('RGBA', (w, w), tuple(min(255, int(v * 1.15 + 25)) for v in top) + (200,)), (0, 0), hl)
    gd = int(w * 0.70); im.alpha_composite(glyph.resize((gd, gd), Image.LANCZOS), ((w - gd) // 2, (w - gd) // 2))
    return im.resize((U(EMB), U(EMB)), Image.LANCZOS)

# ---- sheets ----
BG, CELL_BG = (30, 33, 40), (64, 70, 82)
try: F = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 15)
except Exception: F = ImageFont.load_default()
os.makedirs(OUT, exist_ok=True)
sm = {t: smooth_glyph(t) for t in TRIBES}
for t in TRIBES: sm[t].save(os.path.join(OUT, 's339s_glyph_%s_1440.png' % t))

# sheet 1: card glyph at the screen sizes it gets (base 11.75 units: window 1600x900 = 22 px, full screen 1920 = 26, 2560 = 35)
# "now" = game today (480 px picture, no mipmaps -> point samples = jagged steps); "smooth" = 1440 master, antialiased down
Z = 3; SIZES = [22, 26, 35]
cols = []
for px_ in SIZES:
    cols.append(('ตอนนี้ %d' % px_, lambda t, p=px_: game_now(t, p)))
    cols.append(('เรียบ %d' % px_, lambda t, p=px_: down(sm[t], p)))
cw, lab = 35 * Z + 16, 70
S = Image.new('RGB', (lab + len(cols) * cw + 10, 40 + len(TRIBES) * cw + 90), BG); d = ImageDraw.Draw(S)
for ci, (name, fn) in enumerate(cols):
    x0 = lab + ci * cw + 8
    d.text((x0, 12), name, fill=(255, 220, 120) if name.startswith('เรียบ') else (230, 230, 230), font=F)
    for ri, t in enumerate(TRIBES):
        y = 40 + ri * cw
        d.rectangle([x0, y, x0 + 35 * Z, y + 35 * Z], fill=CELL_BG)
        g = fn(t); big = g.resize((g.width * Z, g.height * Z), Image.NEAREST)
        o = (35 * Z - big.width) // 2; S.paste(big, (x0 + o, y + o), big)
for ri, t in enumerate(TRIBES): d.text((10, 40 + ri * cw + 45), t, fill=(230, 230, 230), font=F)
y0 = 40 + len(TRIBES) * cw + 8
d.text((10, y0 + 22), 'ขนาดจริง', fill=(230, 230, 230), font=F)
for ci, (name, fn) in enumerate(cols):
    x0 = lab + ci * cw + 8
    d.rectangle([x0, y0, x0 + 35 * Z, y0 + 70], fill=CELL_BG)
    for ri, t in enumerate(TRIBES):
        g = fn(t); S.paste(g, (x0 + 4 + (ri % 3) * 36, y0 + 2 + (ri // 3) * 36), g)
S.save(os.path.join(OUT, 's339s-glyph-smooth.png'))

# sheet 2: tribe strip emblem at its game size (20 units ~ 38 px at 1600x900), now vs smooth, x4
Z2, EP = 4, 38
S2 = Image.new('RGB', (lab + 6 * (EP * Z2 + 14) + 20, 50 + 3 * 2 * (EP * Z2 + 14) + 30), BG); d2 = ImageDraw.Draw(S2)
for ti, t in enumerate(TRIBES): d2.text((lab + ti * (EP * Z2 + 14) + 10, 15), t, fill=(230, 230, 230), font=F)
r = 0
for lvl in (0, 1, 2):
    for tag, fn in (('ตอนนี้', lambda t, l: Image.open(os.path.join(SRC, 'tribe_emb_%s_%d.png' % (t, l))).convert('RGBA')),
                    ('เรียบ', lambda t, l: emblem(sm[t], l))):
        y = 45 + r * (EP * Z2 + 14); d2.text((10, y + 60), '%s %d' % (tag, lvl), fill=(230, 230, 230), font=F)
        for ti, t in enumerate(TRIBES):
            e = fn(t, lvl).resize((EP, EP), Image.LANCZOS)
            S2.paste(e.resize((EP * Z2, EP * Z2), Image.NEAREST), (lab + ti * (EP * Z2 + 14) + 10, y), e.resize((EP * Z2, EP * Z2), Image.NEAREST))
        r += 1
S2.save(os.path.join(OUT, 's339s-emblem-smooth.png'))
print('ok')
