# set 407h round 12: shield number, the first 3 characters centred on the shield, the 4th goes on to the right (owner: 1,000+ = 1.2K, 10,000+ = 12K) · E1 = 1 px outline everywhere · shields back · no violet mark. Pictures only.
# usage: python -I mock407i.py <folder of shot407h.gd> <out folder>      (runs mock407h.py's functions first; positions = rounds 9 + 10, untouched)
import os
SRCH = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mock407h.py'), encoding='utf-8').read()
exec(compile(SRCH[:SRCH.index("BARS = NEWNOW")], 'mock407h.py', 'exec')); exec(compile(SRCH[SRCH.index("def table("):SRCH.index("table('s407g-0-edges.jpg'")], 'mock407h.py', 'exec'))
DOT = 5   # the dot's own cell; a digit = ADV


def num3(x):   # short_num of battle_team.gd
    return str(int(x)) if x < 1000 else ('%.1f' % (int(x / 100) / 10)).removesuffix('.0') + 'K' if x < 9950 else '%dK' % (x // 1000)


def shield3(o, u, t, r=1, dot=DOT):   # returns the shield's and the characters' x ranges
    bx, by = round(u['bar'][0]), round(u['bar'][1]); cx, cy, ss = bx + 102 + 1.8 * SC, by + 1.5 * SC, round(12 * SC); x, y = round(cx - ss / 2), round(cy - ss / 2)
    sym(o, 'armor', ss, (169, 200, 238), x, y, r); b = Image.open(G + 'ui_icons/r35d/armor.png').convert('RGBA').getchannel('A').resize((ss, ss), Image.LANCZOS).point(lambda v: 255 if v > 100 else 0).getbbox(); mid = x + (b[0] + b[2]) / 2
    w = [dot if c == '.' else ADV for c in t]; px = mid - sum(w[:3]) / 2; pos = []; d = ImageDraw.Draw(o)
    for c, a in zip(t, w): pos.append((px - (ADV - a) / 2, c)); px += a
    for st in (1, 0):
        for q, c in pos: d.text((q, cy), c, font=AF, fill=DARK if st else (255, 255, 255), anchor='lm', stroke_width=r if st else 0, stroke_fill=DARK)
    return (x + b[0], x + b[2]), [(c, round(q, 1), round(q + ADV, 1)) for q, c in pos]


def layer3(vals=None):
    o = BARE.copy()
    for u in ALL:
        v = (vals or {}).get(u['uid'], u['armor'])
        if v > 0: print(u['id'], u['side'], num3(v), shield3(o, u, num3(v)))
    return o


wn, h1, p4 = [next(u for u in ALL if u['id'] == i and u['side'] == s) for i, s in (('WN-8', 0), ('HL-1', 0), ('PL-4', 1))]
L3 = layer3({p4['uid']: 125}); FULL3 = screen(1, 1, L3); FULL3.convert('RGB').save(OUT + 's407h-1-full.jpg', quality=93)
sheet('s407h-1-zoom.jpg', (('ฝั่งเรา', 'ขอบ E1 · มีโล่ · ไม่มีเครื่องหมายม่วง', FULL3),), (own,), 2); sheet('s407h-1-zoom-foe.jpg', (('ฝั่งศัตรู', 'ขอบ E1 · มีโล่ · ไม่มีเครื่องหมายม่วง', FULL3),), (foe,), 2)

# close-up: one bar, five lengths
g = 12; vals = (7, 70, 125, 1250, 12500); bx, by = round(h1['bar'][0]), round(h1['bar'][1]); c = (bx + 66, by - 28, bx + 146, by + 24)
cw, ch = (c[2] - c[0]) * 4, (c[3] - c[1]) * 4; o = Image.new('RGB', (g + (cw + g) * 3, 2 * (ch + 50) + g), (24, 27, 33)); d = ImageDraw.Draw(o)
for i, v in enumerate(vals):
    im = screen(1, 1, layer3({h1['uid']: v})); x, y = g + (i % 3) * (cw + g), 44 + (i // 3) * (ch + 50); d.text((x, y - 36), 'เกราะ {:,}'.format(v), font=THS, fill=GOLD); o.paste(im.convert('RGB').crop(c).resize((cw, ch), Image.NEAREST), (x, y))
o.save(OUT + 's407h-0-number.jpg', quality=94); print(o.size)

# checks: shield + number against marks, chips and other creatures
BARS = L3; SH = ImageChops.difference(L3.getchannel('A'), BARE.getchannel('A')).point(lambda v: 255 if v > 8 else 0)
for u in U:
    i = Image.new('RGBA', (W, H)); chips11(i, u, 1); marks11(i, u, 1); m = bw(i)
    if area(m): T = Image.new('L', (W, H)); T.paste(bw(L3).crop((0, UP, W, H)), (0, 0)); print(u['id'], u['side'], 'marks on shields', area(ImageChops.multiply(m, SH)), 'on tags / bars', area(ImageChops.multiply(m, T)), 'on others', max(area(ImageChops.multiply(m, solid(q))) for q in U if q is not u))
