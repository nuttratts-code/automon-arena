# set 415b round 2 (28 Dec): A1 top centre · ours always left + blue, foe always right + red (the screen's own colours) · arrow = who is hit. Pictures only.
# usage: python -I mocklog2.py <folder with x1/ x4/ pick/> <game root> <out>   (reads the helpers of mocklog.py, the part before "def feed")
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mocklog.py'), encoding='utf-8').read().split('\ndef feed(')[0])
OWN, FOE = (77, 143, 242), (235, 77, 87)   # battle_team.gd OWN_COL / FOE_COL
ARROW = ['...W...', '...WW..', 'WWWWWW.', 'WWWWWWW', 'WWWWWW.', '...WW..', '...W...']


def arrow(right, col, dot=3):
    w, h = 7, 7; im = Image.new('RGBA', (w + 2, h + 2)); p = im.load(); on = [(x + 1, y + 1) for y in range(h) for x in range(w) if ARROW[y][x] == 'W']
    for x, y in on:
        for a in (-1, 0, 1):
            for b in (-1, 0, 1): p[x + a, y + b] = (12, 16, 22, 255)
    lite = tuple(c + (255 - c) * 45 // 100 for c in col)
    for x, y in on: p[x, y] = (lite if y < 5 else col) + (255,)
    if not right: im = im.transpose(0)
    return im.resize((im.width * dot, im.height * dot), 0)


def clean(box):   # a picture cut by the row leaves loose bits on the last line (tips of legs): drop pieces under 40 dots that touch it
    a = box.getchannel('A').load(); w, h = box.size; seen = set(); p = box.load()
    for x0 in range(w):
        if (x0, h - 1) in seen or a[x0, h - 1] == 0: continue
        todo, piece = [(x0, h - 1)], {(x0, h - 1)}
        while todo:
            x, y = todo.pop()
            for q in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                if 0 <= q[0] < w and 0 <= q[1] < h and q not in piece and a[q]: piece.add(q); todo.append(q)
        seen |= piece
        if len(piece) < 160:
            for q in piece: p[q] = (0, 0, 0, 0)
    return box


def row2(r, w=361, h=63, pw=92, dot=3):
    o = plate(w, h, 'plate_124x28'); solid = o.getchannel('A').point(lambda v: 255 if v > 150 else 0); us = r['side'] == 0
    tint = Image.new('RGBA', (w, h)); q = tint.load()
    for x in range(w):
        col, d = (OWN, x) if x < w / 2 else (FOE, w - 1 - x); a = max(0, 1 - d / (w * .40))
        for y in range(3, h - 3): q[x, y] = col + (round(205 * a),)
    t2 = Image.new('RGBA', (w, h)); t2.paste(tint, (0, 0), Image.composite(tint.getchannel('A'), Image.new('L', (w, h)), solid)); o.alpha_composite(t2)
    def put(im, x0):
        box = Image.new('RGBA', (pw, h - 9)); x = (pw - im.width) // 2
        box.alpha_composite(im, (max(0, x), max(0, box.height - im.height)), (max(0, -x), 0)); o.alpha_composite(clean(box), (x0, 4))
    L, R = 8, w - pw - 8
    if r['frm'] is None:
        ic = ICON['burn']; ic = ic.resize((ic.width * 4, ic.height * 4), 0); o.alpha_composite(ic, ((L if us else R) + (pw - ic.width) // 2, (h - ic.height) // 2))
    else: put(pic(r['frm'], us), L if us else R)
    put(pic(r['to'], not us, r.get('dead')), R if us else L)
    ar = arrow(us, OWN if us else FOE); m0, m1 = L + pw, R   # middle zone; the arrow stands on the side of the one who is hit
    o.alpha_composite(ar, (m1 - ar.width if us else m0, (h - ar.height) // 2))
    m0 += ar.width + 1; m1 -= ar.width + 1   # the number stands on the row's centre line, whichever way the arrow points
    parts = [num(k if r['frm'] is not None else None, str(round(a)), dot) for k, a in r['n']]
    if len(parts) > 1 or parts[0].width > m1 - m0: parts = [num(k if r['frm'] is not None else None, str(round(a)), 2) for k, a in r['n']]
    tw = max(p.width for p in parts); y = (h - sum(p.height for p in parts) + 2 * (len(parts) - 1)) // 2
    for p in parts: o.alpha_composite(p, (m0 + (m1 - m0 - tw) // 2, y)); y += p.height - 2
    if r.get('cnt', 1) > 1:
        c = digits('×' + str(r['cnt']), 2); o.alpha_composite(c, (w - c.width - 8 if us else 8, h - c.height - 4))
    return o


def feed2(im, hit, burn, x=780, y=22, step=67):
    for r in hit: im.alpha_composite(row2(r), (x, y)); y += step
    if hit: y += 12
    for r in burn: im.alpha_composite(row2(r), (x, y)); y += step
    return y


big = lambda r: r['dead'] or sum(a for _, a in r['n']) >= 40
kill = lambda r: r['dead']
T1, T4 = 14673, 15504
im = Image.open(S + f'x1/s{T1}.png').convert('RGBA'); end = feed2(im, rows(T1)[:4], burns(T1)); im.convert('RGB').save(OUT + 'A1b.jpg', quality=94, subsampling=0)
F = ImageFont.truetype(G + 'data/fonts/Mitr-SemiBold.ttf', 30); W, H, X0 = 560, 720, 680
sh = Image.new('RGB', (3 * W + 40, H + 66), (24, 28, 36)); dr = ImageDraw.Draw(sh)
for i, (f, t, keep, cap) in enumerate(((f'x1/s{T1}.png', T1, lambda r: True, 'x1 ทุกการตี'), (f'x4/s{T4}.png', T4, big, 'x2 ถึง x4 ตีแรงกับตัวล้ม'), (f'x4/s{T4}.png', T4, kill, 'x8 ขึ้นไป ตัวล้ม'))):
    b = Image.open(S + f).convert('RGBA'); feed2(b, rows(t, keep)[:4], burns(t)); sh.paste(b.crop((X0, 0, X0 + W, H)).convert('RGB'), (10 + i * (W + 10), 56)); dr.text((10 + i * (W + 10) + W // 2, 28), cap, font=F, fill=(236, 238, 242), anchor='mm')
sh.save(OUT + 'A1b-speed.jpg', quality=94, subsampling=0)
im.crop((764, 0, 1157, 450)).resize((1179, 1350), 0).convert('RGB').save(sys.argv[1] + '/zoom.png')
fmt = lambda z: [(r.get('t'), ('ours' if r['side'] == 0 else 'foe') + ' strikes', r['frm'], r['to'], r['n'], r['cnt'], r.get('dead')) for r in z]
print('end y', end); print('x1', *fmt(rows(T1)[:4]), sep='\n '); print('burn', *fmt(burns(T1)), sep='\n '); print('x4', *fmt(rows(T4, big)[:4]), sep='\n '); print('x8', *fmt(rows(T4, kill)[:4]), sep='\n ')
