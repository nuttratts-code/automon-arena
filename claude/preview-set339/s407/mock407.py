# set 407: team-card mocks on a real battle shot. usage: python -I mock407.py <folder of shot407.gd> <out folder>
# rules: frame + picture on the card's centre line · numbers on the frame's right, chips on the right edge · two rows = centre ±12 px, one row = on the centre line · two rows of chips = the picture's top and bottom edge
import json, sys
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageFilter
S, OUT = sys.argv[1] + '/', sys.argv[2] + '/'
G = 'D:/GitHub/automon-scratch/s339zzf/g/data/'
D = json.load(open(S + 'cards.json'))
K = D['scale']
ground = Image.open(S + 'ground.png').convert('RGB')
now, picked299 = Image.open(S + 'in1_none.png').convert('RGB'), Image.open(S + 'in0_none.png').convert('RGB')
plate = Image.open(S + 'plate.png').convert('RGBA')
SH = json.load(open(G + 'unit_shadows.json', encoding='utf-8'))
MONO = ImageFont.truetype(G + 'fonts/IBMPlexMono-Medium.ttf', 18)
TH = ImageFont.truetype(G + 'fonts/IBMPlexSansThai-SemiBold.ttf', 26)
THS = ImageFont.truetype(G + 'fonts/IBMPlexSansThai-Regular.ttf', 20)
TRIBE = {'HL': 'steel', 'PL': 'fire', 'SF': 'bolt', 'WN': 'fiend'}
HEAD = {'HL-1_f3': (41, 17), 'PL-5': (17, 11), 'SF-3': (28, 13), 'HL-8_f3': (26, 11), 'WN-8_f3': (35, 21), 'PL-4': (25, 12), 'PL-7_f3': (33, 12),
        'HL-5': (27, 14), 'PL-1_f3': (32, 13), 'PL-2': (19, 13)}  # face centre in art px, facing right
FLIP_F3 = {'WN-8_f3'}  # drawn facing left (the arena turns it)
HUE = {'burn': (255, 122, 102), 'shock': (255, 216, 74)}
OWN, FOE = (104, 158, 244), (237, 105, 110)
FW, FH, PAD = 50, 45, 6


def cut(w, h, k):
    return [(k, 0), (w - 1, 0), (w - 1, h - 1 - k), (w - 1 - k, h - 1), (0, h - 1), (0, k)]


def icon(name, size, col):
    im = Image.open(G + 'ui_icons/r35d/%s.png' % name).convert('RGBA').resize((size, size), Image.LANCZOS)
    a = im.getchannel('A')
    o = Image.new('RGBA', (size + 4, size + 4))
    ring = Image.new('RGBA', (size, size), (5, 8, 10, 255)); ring.putalpha(a)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            o.alpha_composite(ring, (2 + dx, 2 + dy))
    f = Image.new('RGBA', (size, size), col + (255,)); f.putalpha(a)
    o.alpha_composite(f, (2, 2))
    return o


def chip(e, s=20):
    im = Image.new('RGBA', (s, s))
    d = ImageDraw.Draw(im)
    d.polygon(cut(s, s, 3), fill=(47, 109, 181, 235) if e[2] else (184, 52, 58, 235), outline=(8, 10, 14, 255))
    ic = icon('n_' + e[1], s, (255, 255, 255))
    im.alpha_composite(ic.crop((2, 2, s + 2, s + 2)))
    if e[5] == '+':
        im.alpha_composite(Image.open(G + 'ui_icons/r35d/n_plus.png').convert('RGBA').resize((s, s), Image.LANCZOS))
    return im


def portrait(c, mode):
    key = c['id'] + ('_f3' if c['lv'] >= 3 else '')
    sp = Image.open(G + 'units/%s.png' % key).convert('RGBA')
    if key in FLIP_F3 or (c['mirror'] and c['lv'] < 3):
        sp = sp.transpose(Image.FLIP_LEFT_RIGHT)
    w = Image.new('RGBA', (FW, FH), (13, 20, 26, 255))
    if mode == 'B':
        bg = Image.open(G + 'ui_shop/card_body_%s.png' % TRIBE[c['id'][:2]]).convert('RGB')
        bw, bh = bg.size
        w.paste(bg.crop((int(bw * .12), int(bh * .1), int(bw * .88), int(bh * .9))).resize((FW, FH), Image.LANCZOS))
    if mode == 'C':
        k = min((FW - 6) / sp.width, (FH - 5) / sp.height)
        big = sp.resize((sp.width * 8, sp.height * 8), Image.NEAREST).resize((round(sp.width * k), round(sp.height * k)), Image.BOX)
        pos = ((FW - big.width) // 2, (FH - big.height) // 2)
    else:
        big = sp.resize((sp.width * 2, sp.height * 2), Image.NEAREST)
        hx, hy = HEAD[key]
        x, y = FW // 2 - hx * 2, FH // 2 - hy * 2
        x = (FW - big.width) // 2 if big.width <= FW - 4 else min(3, max(FW - 3 - big.width, x))
        y = (FH - big.height) // 2 if big.height <= FH - 4 else min(3, max(FH - 3 - big.height, y))
        pos = (x, y)
    lay = Image.new('RGBA', (FW, FH)); lay.paste(big, pos, big)
    if c['side'] == 1:
        lay = lay.transpose(Image.FLIP_LEFT_RIGHT)
    w.alpha_composite(lay)
    m = Image.new('L', (FW * 4, FH * 4)); ImageDraw.Draw(m).polygon([(x * 4, y * 4) for x, y in cut(FW, FH, 7)], fill=255)
    w.putalpha(m.resize((FW, FH), Image.LANCZOS))
    ln = Image.new('RGBA', (FW * 4, FH * 4)); p = [(x * 4 + 2, y * 4 + 2) for x, y in cut(FW, FH, 7)]
    ImageDraw.Draw(ln).line(p + [p[0], p[1]], fill=(OWN if c['side'] == 0 else FOE) + (255,), width=7, joint='curve')
    w.alpha_composite(ln.resize((FW, FH), Image.LANCZOS))
    return w


def card(c, mode, W, H):
    im = plate.resize((W, H), Image.LANCZOS)
    cy = H // 2
    mir = mode.endswith('m') and c['side'] == 1  # foe card turned round: picture on the outer edge
    im.alpha_composite(portrait(c, mode[0]), (W - PAD - FW if mir else PAD, (H - FH) // 2))
    d = ImageDraw.Draw(im)
    nums = [q for q in c['row1'] if q[0] != 'armor']
    ys = [cy] if len(nums) == 1 else [cy - 12, cy + 13]
    x = PAD + 4 if mir else PAD + FW + 5
    for q, y in zip(nums, ys):
        im.alpha_composite(icon(q[0], 18, HUE[q[0]]), (x - 2, y - 11))
        d.text((x + 19, y), q[1], font=MONO, fill=HUE[q[0]], anchor='lm', stroke_width=2, stroke_fill=(5, 8, 10))
    ef = c['eff']
    rows = [ef] if len(ef) <= 2 else [ef[:2], ef[2:4]]
    for r, y in zip(rows, [cy] if len(rows) == 1 else [cy - 12, cy + 13]):
        for i, e in enumerate(r):
            x1 = W - 10 - (len(r) - i) * 23 + 3 if not mir else W - PAD - FW - 6 - (len(r) - i) * 23 + 3
            im.alpha_composite(chip(e), (x1, y - 10))
    if c['down']:
        a = im.getchannel('A')
        g = ImageEnhance.Brightness(ImageEnhance.Color(im.convert('RGB')).enhance(0.12)).enhance(0.5)
        im = g.convert('RGBA'); im.putalpha(a.point(lambda v: int(v * .82)))
    return im


def strip(mode):
    im = ground.copy().convert('RGBA')
    for c in D['cards']:
        x, y, w, h = c['r']
        im.alpha_composite(card(c, mode, round(w), round(h)), (round(x), round(y)))
    return im.convert('RGB')


BOX = (20, 908, 900, 1056)
rows = [('ตอนนี้', 'รูปเก่า ล้นกรอบ · เกราะเยอะแล้วเลขไฟกับฟ้าหาย (ใบขวาบน)', now), ('0  แบบที่คุณเคยเลือก (ชุด 299)', 'หลุดหายไปตั้งแต่ชุด 325', picked299),
        ('1  หน้าใกล้ พื้นเข้ม', 'รูปร่างจริงบนสนาม ขยาย 2 เท่า', strip('A')), ('2  หน้าใกล้ พื้นสีเผ่า', 'พื้นเดียวกับการ์ดร้านค้า', strip('B')), ('3  เต็มตัว พื้นเข้ม', 'เห็นทั้งตัว แต่เล็กกว่า', strip('C'))]
W = 1900
sheet = Image.new('RGB', (W, len(rows) * 262 + 10), (24, 27, 33))
d = ImageDraw.Draw(sheet)
for i, (t, s, im) in enumerate(rows):
    y = i * 262 + 8
    d.text((16, y), t, font=TH, fill=(255, 214, 120)); d.text((16 + d.textlength(t, font=TH) + 22, y + 6), s, font=THS, fill=(200, 208, 218))
    a = im.crop((24, 914, 556, 1052)).resize((931, 241 - 28), Image.LANCZOS)
    b = im.crop((1364, 914, 1896, 1052)).resize((931, 241 - 28), Image.LANCZOS)
    sheet.paste(a, (12, y + 40)); sheet.paste(b, (957, y + 40))
sheet.save(OUT + 's407-1-cards.png')
for m in ('A', 'B', 'C'):
    full = strip(m); band = now.copy(); band.paste(full.crop((0, 905, 1920, 1061)), (0, 905)); band.save(OUT + 's407-full-%s.png' % m)
fl = Image.new('RGB', (W, 2 * 262 + 10), (24, 27, 33)); d = ImageDraw.Draw(fl)
for i, (t, m) in enumerate([('ก  การ์ดศัตรู: รูปอยู่ซ้าย เหมือนตอนนี้', 'B'), ('ข  การ์ดศัตรู: กลับด้าน รูปอยู่ขอบนอก', 'Bm')]):
    y = i * 262 + 8; im = strip(m)
    d.text((16, y), t, font=TH, fill=(255, 214, 120))
    fl.paste(im.crop((24, 914, 556, 1052)).resize((931, 213), Image.LANCZOS), (12, y + 40))
    fl.paste(im.crop((1364, 914, 1896, 1052)).resize((931, 213), Image.LANCZOS), (957, y + 40))
fl.save(OUT + 's407-2-foe-side.png')
