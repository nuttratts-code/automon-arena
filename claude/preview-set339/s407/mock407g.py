# set 407f round 10: a 5th stat tag goes to a row above (set 326 G1: 4 per row, 1-4 at the bar) and the marks go up with it · shield number: first digit inside the shield, the rest outside, tighter. Pictures only.
# usage: python -I mock407g.py <folder of shot407e.gd> <out folder>      (runs mock407f.py up to round 9 first)
import os
SRC9 = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mock407f.py'), encoding='utf-8').read()
exec(compile(SRC9[:SRC9.index("sheet('s407f-4-zoom.jpg'")], 'mock407f.py', 'exec'))
SC = D['scale']; AF = ImageFont.truetype(G + 'fonts/IBMPlexMono-Medium.ttf', round(8 * SC)); ADV = AF.getlength('0'); ALL = [u for u in D['units'] if u['bar'] and not u['down']]
OLD = BARS; sf = [u for u in ALL if u['id'] == 'SF-3'][0]


def bar_clean(o, u):   # old shield + number off, the bar's end drawn again (empty part from SF-3's bar, filled part from the unit's own)
    bx, by = round(u['bar'][0]), round(u['bar'][1]); sx, sy = round(sf['bar'][0]), round(sf['bar'][1]); s, p = OLD.load(), o.load(); mid = round(3 * SC)
    for k in range(80, 134):
        for r in range(-2, 19):
            q = s[sx + max(k, 88), sy + r] if k < 107 else (0, 0, 0, 0)
            if 0 <= r < 13 and k < 101 and k / 102 < (u['hp'] / u['maxHp'] if r < mid else u['cdf']): q = s[bx + 20, by + r]
            p[bx + k, by + r] = q
        if u['armor'] >= 1000 and not 92 < k < 120:   # the long number also reached the tags' lowest rows
            for r in range(-6, -2): p[bx + k, by + r] = s[bx + 78, by + r] if s[bx + k, by - 14][3] > 100 else (0, 0, 0, 0)


def num(x): return ('%.1f' % (int(x / 100) / 10)).removesuffix('.0') + 'K' if x >= 1000 else str(int(x))


def shield(o, u, how):   # how: old = number centred · in = first digit in the middle, the next digit starts at the shield's edge (a dot sits in between) · tight = first digit against the edge, the rest right behind it
    bx, by = u['bar'][0], u['bar'][1]; cx, cy, ss = bx + 102 + 1.8 * SC, by + 1.5 * SC, round(12 * SC); f = Image.open(G + 'ui_icons/r35d/armor.png').convert('RGBA').resize((ss, ss), Image.LANCZOS).getchannel('A')
    x, y = round(cx - ss / 2), round(cy - ss / 2)
    for dx, dy in ((-2, 0), (2, 0), (0, -2), (0, 2), (-1, -1), (1, -1), (-1, 1), (1, 1)): i = Image.new('RGBA', (ss, ss), (5, 8, 10, 255)); i.putalpha(f); o.alpha_composite(i, (x + dx, y + dy))
    i = Image.new('RGBA', (ss, ss), (169, 200, 238, 255)); i.putalpha(f); o.alpha_composite(i, (x, y)); b = f.point(lambda v: 255 if v > 100 else 0).getbbox(); edge = x + b[2]
    t = num(u['armor']); d = ImageDraw.Draw(o); pos = []; dot = 5
    if how == 'old': pos = [(cx - ADV * len(t) / 2 + ADV * k, c) for k, c in enumerate(t)]
    else:
        px = cx - ADV / 2 if how == 'in' else edge - ADV - 1; pos.append((px, t[0])); px = edge - 1 if how == 'in' else edge - 1
        for k, c in enumerate(t[1:], 1):
            if c == '.': pos.append(((pos[0][0] + ADV - 1 if how == 'in' else px) - (ADV - dot) / 2, c)); px = max(px, pos[0][0] + ADV - 1 + dot) if how == 'in' else px + dot
            else: pos.append((px, c)); px += ADV - 1
    for st in (1, 0):
        for px, c in pos: d.text((px, cy), c, font=AF, fill=(255, 255, 255) if not st else DARK, anchor='lm', stroke_width=1 if st else 0, stroke_fill=DARK)


def bars(how):
    o = OLD.copy()
    for u in ALL:
        if u['armor'] > 0: bar_clean(o, u); shield(o, u, how)
    return o


NEWB = {k: bars(k) for k in ('in', 'tight')}
ca, pk, el, hl = [next(u for u in ALL if u['id'] == i and u['side'] == s) for i, s in (('PL-5', 1), ('PL-7', 1), ('HL-8', 0), ('HL-1', 0))]
crop = lambda u, a, b: OLD.crop((a, round(u['bar'][1]) - 24, b, round(u['bar'][1]) - 2))   # x range read off the shot
T5 = [crop(ca, 1466, 1514), crop(ca, 1515, 1552), crop(pk, 1154, 1191), crop(ca, 1553, 1591), crop(el, 398, 445)]   # atk 10 · cd 8 · multi 2 · burn 8 · armour 80
STEP = round(9.45 * SC)   # tag height + the same 1 unit gap the tags have side by side


def five(o, one):   # the foe cannon with 5 tags: one = one long row (what the fight does now) / two rows
    x0, by = round(ca['bar'][0]), round(ca['bar'][1]); o.paste((0, 0, 0, 0), (x0 - 40, by - 24, x0 + 92, by - 2)); o.paste((0, 0, 0, 0), (x0 + 92, by - 24, x0 + 140, by - 9))
    for r, row in enumerate([T5] if one else [T5[:4], T5[4:]]):
        x = round(x0 + 51 - (sum(t.width + 2 for t in row) - 2) / 2)
        for t in row: o.alpha_composite(t, (x, by - 24 - r * STEP)); x += t.width + 2
    shield(o, ca, 'in'); return o


BARS = NEWB['in']; R10 = draw(NEW); BARS = NEWB['tight']; R10T = draw(NEW)
BARS = five(NEWB['in'].copy(), True); F1 = draw(NEW); print('5 tags in one row: marks start', top(ca, 9))
BARS = five(NEWB['in'].copy(), False); F0 = draw(NEW); ca['tags'] -= STEP; F2 = draw(NEW); print('2 rows: marks start', top(ca, 9), 'up by', STEP, 'tags top', ca['tags'])
R10.convert('RGB').save(OUT + 's407f-5-full.jpg', quality=93); z = (1440, 520, 1660, 700)
sheet('s407f-5-two-rows.jpg', (('ก่อนแก้', 'ป้ายที่ 5 ขึ้นแถวสอง แต่ไฟไม่ขยับ', F0), ('หลังแก้', 'ยกไฟ สายฟ้า ชิป ขึ้น 1 บรรทัด', F2)), (z,), 4)
sheet('s407f-5-shield.jpg', (('เดิม', '', R9), ('N1', 'ตัวแรกกลางโล่ ตัวต่อไปเริ่มที่ขอบโล่', R10), ('N2', 'ตัวแรกชิดขอบโล่ เลขติดกันที่สุด', R10T)), ((780, 640, 880, 695), (400, 640, 470, 695), (1360, 640, 1430, 695)), 4)
m = Image.new('RGBA', (W, H)); marks(m, ca, 'half', 'flip', 9); chips(m, ca, 9, 'flip', FLAME); t = Image.new('L', (W, H)); t.paste(bw(BARS).crop((0, UP, W, H)), (0, 0)); print('marks on tags', area(ImageChops.multiply(bw(m), t)), 'px')
