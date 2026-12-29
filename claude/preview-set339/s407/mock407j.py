# set 407h round 13: the shop's panel in a fight, two pages (owner): 1 = HP + cooldown in the place of the star tabs, skill · 2 = star tabs back, burn / shock / buffs in the place of the skill · a mark in the skill box's corner turns the page · stat cells live. Pictures only.
# usage: python -I mock407j.py <folder of shot407d.gd> <out folder>      (helpers = mock407c.py · screen = s407h-1-full.jpg beside this file)
import os, sys
HERE = os.path.dirname(os.path.abspath(sys.argv[0])); s = open(os.path.join(HERE, 'mock407c.py'), encoding='utf-8').read(); exec(compile(s[:s.index('low, tall = bands')], 'mock407c.py', 'exec')); exec(s[s.index('def sheet('):s.index("CB = (0")])
SCREEN = Image.open(os.path.join(HERE, 's407h-1-full.jpg')).convert('RGBA'); sx, sy, sw, sh = [round(v) for v in P['skill']]; tx, ty, tw, th = [round(v) for v in P['tabs']]; GRN = (120, 214, 124, 255)
LAY = {(k, t): layer(k, t) for k in ('own', 'foe') for t in ('tabs', 'bare')}; unit = lambda i: next(u for u in U if u['uid'] == i)


def arrow(im, x, cy, right, col=(240, 222, 170, 255)):   # triangle 9 x 14, drawn 4x
    a = Image.new('RGBA', (36, 56)); ImageDraw.Draw(a).polygon([(2, 2), (34, 28), (2, 54)] if right else [(34, 2), (2, 28), (34, 54)], fill=col); im.alpha_composite(a.resize((9, 14), Image.LANCZOS), (x, cy - 7))


def mark(im, u, page, m):   # in the skill box's lower right corner, 8 px from both edges, 32 high · gold line = can be pressed
    n = len(u['nums']) + len(u['eff']); on = {q[0] for q in u['nums']}; w = {1: 34, 2: 54, 3: 112}[m] if page == 1 else 34; x, y = sx + sw - 8 - w, sy + sh - 8 - 32; cy = y + 16; im.alpha_composite(poly(w, 32, 7, (26, 44, 60, 245), GOLD, 2), (x, y)); d = ImageDraw.Draw(im)
    if page == 2: arrow(im, x + 12, cy, False); return
    if m == 2: d.text((x + 12, cy), str(n), font=T18, fill=INK, anchor='lm')
    if m == 3:
        for i, k in enumerate(('burn', 'shock')): im.alpha_composite(icon(k, 20, HUE[k] if k in on else (90, 100, 110)), (x + 10 + i * 24, cy - 10))
        if u['eff']: im.alpha_composite(chip(u['eff'][0]), (x + 59, cy - 10))
    arrow(im, x + w - 21 if m > 1 else x + 13, cy, True)


def live(im, k, u, add):   # the shop's own "(+n)" behind the attack value
    f = next(f for f in (ImageFont.truetype(G + 'fonts/IBMPlexSansThai-SemiBold.ttf', z) for z in range(14, 30)) if f.getlength('(+61)') >= 49); a = LAY[k, 'bare'].getchannel('A').load(); p = LAY[k, 'bare'].load(); y = 366
    xs = [x for x in range(1755, 1850) if any(min(p[x, v][:3]) > 200 and a[x, v] > 200 for v in range(y - 8, y + 8))]; ImageDraw.Draw(im).text((max(xs) + 9, y), '(+%d)' % add, font=f, fill=GRN, anchor='lm')


def wipe(im):   # skill text off: every column of the box takes its colour from the box's empty lowest rows
    p = im.load(); y1 = sy + sh - 14
    for x in range(sx + 8, sx + sw - 8):
        for y in range(sy + 6, y1): p[x, y] = p[x, y1]


def rows(im, u):   # one thing per line, whole words, 32 apart
    d = ImageDraw.Draw(im); L = [('n', q) for q in u['nums']] + [('c', e) for e in u['eff']]; x = sx + 14; y = sy + 17 + 16
    for t, q in L:
        if t == 'n':
            im.alpha_composite(icon(q[0], 20, HUE[q[0]]), (x, y - 10)); w = 'โดนดาเมจ ' if q[0] == 'burn' else 'โดนดาเมจไม่สนเกราะ '; d.text((x + 32, y), w, font=T18, fill=INK, anchor='lm'); a = x + 32 + d.textlength(w, font=T18); d.text((a, y), q[1], font=T18, fill=HUE[q[0]], anchor='lm')
            if q[0] == 'burn': d.text((a + d.textlength(q[1], font=T18), y), ' / วิ', font=T18, fill=INK, anchor='lm')
        else: im.alpha_composite(chip(q), (x, y - 10)); d.text((x + 32, y), q[4], font=T18, fill=INK, anchor='lm')
        y += 32


def page(k, uid, n, m=3, add=0):
    u = unit(uid); im = LAY[k, 'bare' if n == 1 else 'tabs'].copy(); live(im, k, u, add)
    if n == 1: vitals(im, u, tx + 2, ty + 2, tw - 4)
    else: wipe(im); rows(im, u)
    mark(im, u, n, m); im2 = SCREEN.copy(); im2.alpha_composite(im if k == 'own' else ImageChops.offset(im, -1280, 0)); return im2


R = {(k, n): page(k, i, n, add=a) for k, i, a in (('own', 4, 16), ('foe', 10, 2)) for n in (1, 2)}
R['own', 1].convert('RGB').save(OUT + 's407i-1-page1.jpg', quality=93); R['own', 2].convert('RGB').save(OUT + 's407i-2-page2.jpg', quality=93)


def two(k):
    x = 1300 if k == 'own' else 20; o = Image.new('RGBA', (1260, 600), (24, 27, 33, 255)); o.paste(R[k, 1].crop((x, 250, x + 620, 850)), (0, 0)); o.paste(R[k, 2].crop((x, 250, x + 620, 850)), (640, 0)); return o


sheet([('กดตัวเรา', 'ซ้าย = หน้า 1 · ขวา = หน้า 2', two('own')), ('กดศัตรู', 'ซ้าย = หน้า 1 · ขวา = หน้า 2', two('foe'))], 's407i-0-panel.jpg')
c = (sx + sw - 190, sy + sh - 62, sx + sw + 30, sy + sh + 20); o = Image.new('RGB', (460 * 3 + 20, 164 + 64), (24, 27, 33)); d = ImageDraw.Draw(o)
for i, (m, t) in enumerate(((1, 'M1  ลูกศร'), (2, 'M2  จำนวน + ลูกศร'), (3, 'M3  สัญลักษณ์ + ลูกศร'))): d.text((20 + i * 460, 6), t, font=TH, fill=(255, 214, 120)); o.paste(page('own', 4, 1, m).convert('RGB').crop(c).resize((440, 164), Image.LANCZOS), (20 + i * 460, 52))
o.save(OUT + 's407i-0-mark.jpg', quality=93)
