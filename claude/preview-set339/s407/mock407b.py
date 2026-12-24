# set 407b: three ideas for the bottom of the battle screen + the shop's detail panel on the other side, on a real battle shot.
# usage: python -I mock407b.py <folder of shot407b.gd (+ in0_pick.png of shot407.gd)> <out folder>
# 1 = no cards, burn / shock / buffs under each unit's bars · 2 = one row of small heads per side on a thin line · 3 = one calm band per side
import json, sys
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageEnhance
S, OUT = sys.argv[1] + '/', sys.argv[2] + '/'
G = 'D:/GitHub/automon-scratch/s339zzf/g/data/'
D = json.load(open(S + 'units.json', encoding='utf-8'))
full, clean = Image.open(S + 'full.png').convert('RGBA'), Image.open(S + 'clean.png').convert('RGBA')
W, H = full.size
base = full.copy(); base.paste(clean.crop((0, 905, W, H)), (0, 905))   # everything at the units stays, the cards are gone
MONO = ImageFont.truetype(G + 'fonts/IBMPlexMono-Medium.ttf', 18)
TH = ImageFont.truetype(G + 'fonts/IBMPlexSansThai-SemiBold.ttf', 28)
THS = ImageFont.truetype(G + 'fonts/IBMPlexSansThai-Regular.ttf', 21)
HEAD = {'HL-1_f3': (41, 17), 'PL-5': (17, 11), 'SF-3': (28, 13), 'HL-8_f3': (26, 11), 'WN-8_f3': (35, 21), 'PL-4': (25, 12), 'PL-7_f3': (33, 12),
        'HL-5': (27, 14), 'PL-1_f3': (32, 13), 'PL-2': (19, 13)}  # face centre in art px (mock407.py)
FLIP_F3 = {'WN-8_f3'}
HUE = {'burn': (255, 122, 102), 'shock': (255, 216, 74)}
SIDE = [(104, 158, 244), (237, 105, 110)]
DARK = (5, 8, 10, 255)
XPOS = {5: 130, 9: 1540}   # fallen units have no bar: where they stood
U = D['units']
for u in U:
    u['x'] = u['bar'][0] if u['bar'] else XPOS[u['uid']]
    u['nums'] = [q for q in u['row1'] if q[0] != 'armor']


def cut(w, h, k):
    return [(k, 0), (w - 1, 0), (w - 1, h - 1 - k), (w - 1 - k, h - 1), (0, h - 1), (0, k)]


def poly(w, h, k, fill, line=None, lw=1):   # cut-corner plate, drawn ×4 and reduced
    im = Image.new('RGBA', (w * 4, h * 4)); d = ImageDraw.Draw(im); p = [(x * 4, y * 4) for x, y in cut(w, h, k)]
    d.polygon(p, fill=fill)
    if line: d.line(p + p[:2], fill=line, width=lw * 8, joint='curve')
    return im.resize((w, h), Image.LANCZOS)


def icon(name, size, col):
    im = Image.open(G + 'ui_icons/r35d/%s.png' % name).convert('RGBA').resize((size, size), Image.LANCZOS)
    a = im.getchannel('A'); o = Image.new('RGBA', (size + 4, size + 4))
    ring = Image.new('RGBA', (size, size), DARK); ring.putalpha(a)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1): o.alpha_composite(ring, (2 + dx, 2 + dy))
    f = Image.new('RGBA', (size, size), col + (255,)); f.putalpha(a); o.alpha_composite(f, (2, 2))
    return o


def chip(e, s=20):
    im = poly(s, s, 3, (47, 109, 181, 245) if e[2] else (184, 52, 58, 245))
    ic = icon('n_' + e[1], s, (255, 255, 255)); im.alpha_composite(ic.crop((2, 2, s + 2, s + 2)))
    if e[5] == '+': im.alpha_composite(Image.open(G + 'ui_icons/r35d/n_plus.png').convert('RGBA').resize((s, s), Image.LANCZOS))
    return im


def num(im, q, x, cy):   # icon + number, returns the width used
    im.alpha_composite(icon(q[0], 18, HUE[q[0]]), (x - 2, cy - 11))
    d = ImageDraw.Draw(im); d.text((x + 19, cy), q[1], font=MONO, fill=HUE[q[0]], anchor='lm', stroke_width=2, stroke_fill=DARK)
    return 19 + round(d.textlength(q[1], font=MONO))


def head(u, w, h, ground):   # face of the form on the field, ×2 whole pixels
    key = u['id'] + ('_f3' if u['lv'] >= 3 else '')
    sp = Image.open(G + 'units/%s.png' % key).convert('RGBA')
    if key in FLIP_F3 or (u['mirror'] and u['lv'] < 3): sp = sp.transpose(Image.FLIP_LEFT_RIGHT)
    big = sp.resize((sp.width * 2, sp.height * 2), Image.NEAREST); hx, hy = HEAD[key]
    x = (w - big.width) // 2 if big.width <= w - 4 else min(3, max(w - 3 - big.width, w // 2 - hx * 2))
    y = h - big.height if big.height <= h - 4 else min(3, max(h - big.height, h // 2 - hy * 2))
    lay = Image.new('RGBA', (w, h)); lay.paste(big, (x, y), big)
    if u['side'] == 1: lay = lay.transpose(Image.FLIP_LEFT_RIGHT)
    pl = poly(w, h, 8, ground); m = poly(w, h, 8, (255, 255, 255, 255)).getchannel('A')
    pl.alpha_composite(lay); pl.putalpha(ImageChops.multiply(pl.getchannel('A'), m))
    if u['down']:
        a = pl.getchannel('A'); pl = ImageEnhance.Brightness(ImageEnhance.Color(pl.convert('RGB')).enhance(0)).enhance(.6).convert('RGBA'); pl.putalpha(a.point(lambda v: v * 8 // 10))
    return pl


def idea1():   # one row centred under the bars: burn, shock, chips
    im = base.copy()
    for u in U:
        if u['down'] or not (u['nums'] or u['eff']): continue
        row = Image.new('RGBA', (258, 26)); x = 4
        for q in u['nums']: x += num(row, q, x, 13) + 7
        for e in u['eff']: row.alpha_composite(chip(e), (x, 3)); x += 22
        bx, by, bw, bh = u['bar']; w = x + 1
        strip = Image.new('RGBA', (260, 26)); strip.alpha_composite(poly(w, 24, 5, (10, 16, 22, 215)), (0, 1)); strip.alpha_composite(row, (1, 0)); row = strip   # dark strip: numbers never on bare art
        im.alpha_composite(row, (min(W - w - 8, max(8, round(bx + bw / 2 - w / 2))), round(by + bh) + 4))
    return im


def shade(im, x0, x1, y0, a):   # soft dark ground up from the screen's bottom edge, fading at both ends
    g = Image.new('L', (x1 - x0, H - y0)); px = g.load()
    for y in range(g.height):
        for x in range(g.width):
            px[x, y] = int(a * min(1, y / 60) * (lambda t: t * t * (3 - 2 * t))(max(0, min(1, x / 260 if x0 > 0 else 1, (g.width - x) / 260 if x1 < W else 1))))
    l = Image.new('RGBA', g.size, (6, 11, 16, 255)); l.putalpha(g); im.alpha_composite(l, (x0, y0))


def idea2(skip=-1):   # 6 heads on a thin line per side; numbers right of the head, chips under the line
    im = base.copy(); P, HW, HH, YL = 118, 54, 48, 1006
    for s in (0, 1):
        if s == skip: continue
        L = sorted([u for u in U if u['side'] == s], key=lambda u: u['x']); x0 = 38 if s == 0 else W - 38 - 6 * P + 12
        shade(im, 0 if s == 0 else x0 - 240, x0 + 6 * P + 230 if s == 0 else W, 925, 120)
        ImageDraw.Draw(im).line([(x0, YL), (x0 + 6 * P - 12, YL)], fill=SIDE[s] + (200,), width=2)
        for i, u in enumerate(L):
            x = x0 + i * P; im.alpha_composite(head(u, HW, HH, (14, 24, 32, 150)), (x, YL - HH))
            if u['down']: continue
            ys = [YL - 24] if len(u['nums']) == 1 else [YL - 36, YL - 12]
            for q, y in zip(u['nums'], ys): num(im, q, x + HW + 4, y)
            for k, e in enumerate(u['eff']): im.alpha_composite(chip(e), (x + k * 23, YL + 8))
    return im


def idea3():   # one band per side, 3 × 2 cells, no frame inside
    im = base.copy(); CW, CH = 170, 56
    for s in (0, 1):
        bw, bh = 3 * CW + 6, 2 * CH + 10; x0 = 38 if s == 0 else W - 38 - bw; y0 = 1043 - bh
        im.alpha_composite(poly(bw, bh, 12, (13, 22, 30, 205), (196, 160, 88, 255)), (x0, y0))
        cards = [u for u in U if u['side'] == s]; cx = sorted({round(u['card'][0]) for u in cards}); cy = sorted({round(u['card'][1]) for u in cards})
        for u in cards:
            x = x0 + 8 + cx.index(round(u['card'][0])) * CW; y = y0 + 6 + cy.index(round(u['card'][1])) * CH; mid = y + 25
            im.alpha_composite(head(u, 52, 46, (255, 255, 255, 14)), (x, y + 2))
            if u['down']: continue
            for q, yy in zip(u['nums'], [mid] if len(u['nums']) == 1 else [mid - 12, mid + 13]): num(im, q, x + 57, yy)
            rows = [u['eff']] if len(u['eff']) <= 2 else [u['eff'][:2], u['eff'][2:4]]
            for r, yy in zip(rows, [mid] if len(rows) == 1 else [mid - 12, mid + 13]):
                for k, e in enumerate(r): im.alpha_composite(chip(e), (x + 117 + k * 23, yy - 10))
    return im


def panel(k):   # the shop's own detail panel: colour + alpha out of the black and the white shot
    a, b = Image.open(S + 'dp_%s_k.png' % k).convert('RGB'), Image.open(S + 'dp_%s_w.png' % k).convert('RGB')
    box = (1300, 240, W, 850); a, b = a.crop(box), b.crop(box); o = Image.new('RGBA', a.size); pa, pb, po = a.load(), b.load(), o.load()
    for y in range(a.height):
        for x in range(a.width):
            p, q = pa[x, y], pb[x, y]; al = 255 - max(0, sum(q) - sum(p)) // 3
            if al > 3: po[x, y] = tuple(min(255, c * 255 // al) for c in p) + (al,)
    return o


def mark(im, uid):   # which unit is picked: bracket corners round its bars (stand-in for the game's white outline)
    x, y, w, h = [round(v) for v in next(u for u in U if u['uid'] == uid)['bar']]; d = ImageDraw.Draw(im); x0, y0, x1, y1 = x - 12, y - 28, x + w + 26, y + h + 6
    for cx, cy, sx, sy in ((x0, y0, 1, 1), (x1, y0, -1, 1), (x0, y1, 1, -1), (x1, y1, -1, -1)):
        d.line([(cx + 14 * sx, cy), (cx, cy), (cx, cy + 12 * sy)], fill=(255, 255, 255, 255), width=3)


one, two, three = idea1(), idea2(), idea3()
for n, im in (('1-none', one), ('2-heads', two), ('3-band', three)): im.convert('RGB').save(OUT + 's407b-%s.jpg' % n, quality=93)
own, foe = panel('own'), panel('foe')
p1 = two.copy(); mark(p1, 4); p1.alpha_composite(own, (1300, 240))
p2 = two.copy(); mark(p2, 10); p2.alpha_composite(foe.crop((10, 0, 600, 610)), (30, 240))
p3 = idea2(1); mark(p3, 4)
low = Image.open(S + 'in0_pick.png').convert('RGBA').crop((565, 924, 1357, 1043)); low.putalpha(poly(low.width, low.height, 9, (255, 255, 255, 255)).getchannel('A'))
p3.alpha_composite(low, (W - 38 - low.width, 924))
for n, im in (('4-panel-own', p1), ('5-panel-foe', p2), ('6-panel-low', p3)): im.convert('RGB').save(OUT + 's407b-%s.jpg' % n, quality=93)


def sheet(rows, crop, name, tw=1900):
    k = tw / (crop[2] - crop[0]); h = round((crop[3] - crop[1]) * k); o = Image.new('RGB', (tw + 20, len(rows) * (h + 52) + 8), (24, 27, 33)); d = ImageDraw.Draw(o)
    for i, (t, s, im) in enumerate(rows):
        y = 6 + i * (h + 52); d.text((14, y), t, font=TH, fill=(255, 214, 120)); d.text((14 + d.textlength(t, font=TH) + 20, y + 7), s, font=THS, fill=(200, 208, 218))
        o.paste(im.convert('RGB').crop(crop).resize((tw, h), Image.LANCZOS), (10, y + 44))
    o.save(OUT + name, quality=93)


sheet([('ตอนนี้', 'การ์ด 12 ใบ', full), ('แบบ 1  ไม่มีการ์ด', 'ไฟ ฟ้า บัฟ อยู่ใต้หลอดของแต่ละตัว', one),
       ('แบบ 2  หัวเล็กแถวเดียว', 'ไม่มีกรอบ ป้ายขึ้นเฉพาะตอนมีผล', two), ('แบบ 3  แถบเดียวต่อฝั่ง', 'กรอบเดียวแทน 6 กรอบ', three)], (0, 560, W, H), 's407b-0-compare.jpg')
sheet([('ก  แตะตัวเรา', 'กล่องขึ้นฝั่งศัตรู (กล่องเดียวกับหน้าร้าน)', p1), ('ข  แตะตัวศัตรู', 'กล่องขึ้นฝั่งเรา', p2),
       ('ค  กล่องแบบเตี้ย', 'ฝั่งตรงข้ามเหมือนกัน แต่อยู่มุมล่าง ไม่บังตัวละคร (หัวเล็กฝั่งนั้นหลบให้ตอนเปิด)', p3)], (0, 230, W, H), 's407b-0-panel.jpg', 1500)
