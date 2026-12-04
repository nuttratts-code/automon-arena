# set 339k - tribe emblem outer dark line options (owner: "ลดขอบดำของตราเผ่าลงหน่อย", picks: outer box line, 3 options)
# same emblem recipe as s339t_tribes2.py emblem(); only the outer dark line width (inset, units) changes: 1.1 (now) / 0.77 / 0.55 / 0.33
# run: python s339k_emb_border.py <gui327 dir> <out png>
import sys, os
from PIL import Image, ImageDraw, ImageFont

G, OUTP = sys.argv[1], sys.argv[2]
D = os.path.join(G, 'data')
SS = 4.5
U = lambda u: int(round(u * SS))
TIER = {1: ((214, 150, 96), (122, 70, 38)), 2: ((222, 230, 238), (120, 132, 148)), 3: ((255, 222, 120), (168, 116, 30))}
OFF = ((62, 68, 76), (34, 38, 44))
EMB, CUT = 20, 4.5

def cutpoly(w, h, c, inset=0):
    i = inset
    return [(c + i * 0.414, i), (w - i, i), (w - i, h - c - i * 0.414), (w - c - i * 0.414, h - i), (i, h - i), (i, c + i * 0.414)]

def emblem(key, lvl, line):
    k = 4; w = U(EMB) * k; c = U(CUT) * k
    top, bot = TIER[lvl] if lvl else OFF
    im = Image.new('RGBA', (w, w)); dr = ImageDraw.Draw(im)
    dr.polygon(cutpoly(w, w, c), fill=(12, 12, 14, 255))
    grad = Image.new('RGBA', (w, w))
    for y in range(w):
        t = y / w; col = tuple(int(top[j] * (1 - t) + bot[j] * t) for j in range(3))
        ImageDraw.Draw(grad).line([(0, y), (w, y)], fill=col + (255,))
    m = Image.new('L', (w, w)); ImageDraw.Draw(m).polygon(cutpoly(w, w, c, inset=U(line) * k if line >= 1 else line * SS * k), fill=255)
    im.paste(grad, (0, 0), m)
    sh = Image.new('L', (w, w)); px = sh.load(); EDGE = 1.0 * w
    for yy in range(w):
        for xx in range(w):
            d = xx + yy
            if d < EDGE: px[xx, yy] = int(20 + 95 * (d / EDGE) ** 2)
    sh = Image.composite(sh, Image.new('L', (w, w)), m)
    if not lvl: sh = sh.point(lambda v: int(v * 0.4))
    im.paste(Image.new('RGBA', (w, w), (255, 255, 255, 255)), (0, 0), sh)
    hl = Image.new('L', (w, w)); ImageDraw.Draw(hl).polygon(cutpoly(w, w, c, inset=(U(line) * k if line >= 1 else line * SS * k)), outline=255, width=max(1, int(U(0.45) * k)))
    lite = tuple(min(255, int(v * 1.15 + 25)) for v in top)
    im.paste(Image.new('RGBA', (w, w), lite + (200,)), (0, 0), hl)
    g = Image.open(os.path.join(D, 'ui_shop', 'glyphol_%s.png' % key)).convert('RGBA')
    gd = int(w * 0.70); g = g.resize((gd, gd), Image.LANCZOS)
    im.alpha_composite(g, ((w - gd) // 2, (w - gd) // 2))
    return im.resize((U(EMB), U(EMB)), Image.LANCZOS)

if __name__ == '__main__':
    # check: line 1.1 must equal the baked file
    a = emblem('steel', 3, 1.1); b = Image.open(os.path.join(D, 'ui_shop', 'r38', 'tribe_emb_steel_3.png')).convert('RGBA')
    print('orig match', a.tobytes() == b.tobytes())
    LINES = [('เดิม 1.1', 1.1), ('A 70% (0.77)', 0.77), ('B 50% (0.55)', 0.55), ('C 30% (0.33)', 0.33)]
    SET = [('steel', 3), ('fiend', 2), ('spirit', 1), ('fire', 0)]
    big = 3; cell = U(EMB) * big + 24; lab = 260
    sheet = Image.new('RGB', (lab + cell * len(SET) + 40 + 4 * (U(EMB) + 14), 30 + cell * len(LINES)), (34, 38, 46))
    dr = ImageDraw.Draw(sheet); f = ImageFont.truetype(os.path.join(D, 'fonts', 'Mitr-Medium.ttf'), 26)
    for r, (name, ln) in enumerate(LINES):
        y = 20 + r * cell
        dr.text((16, y + cell // 2 - 30), name, fill=(240, 236, 220), font=f)
        for i, (k, lv) in enumerate(SET):
            e = emblem(k, lv, ln)
            sheet.paste(e.resize((e.width * big, e.height * big), Image.NEAREST), (lab + i * cell, y), e.resize((e.width * big, e.height * big), Image.NEAREST))
            sheet.paste(e, (lab + cell * len(SET) + 40 + i * (U(EMB) + 14), y + 40), e)   # real bake size
    sheet.save(OUTP)
