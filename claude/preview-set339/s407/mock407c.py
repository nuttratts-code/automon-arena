# set 407c: idea 3 made wide (one row of 6 per side, up to the middle) + the shop's detail panel with the live info of the old middle panel.
# usage: python -I mock407c.py <folder of shot407c.gd> <out folder>   (helpers = the first part of mock407b.py beside this file)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(sys.argv[0])), 'mock407b.py'), encoding='utf-8').read().split('\ndef idea1')[0])
P = D['dp']
T18 = ImageFont.truetype(G + 'fonts/IBMPlexSansThai-SemiBold.ttf', 18)
T17 = ImageFont.truetype(G + 'fonts/IBMPlexSansThai-Regular.ttf', 17)
INK, MUTE, GOLD = (232, 238, 242, 255), (201, 211, 218, 230), (196, 160, 88, 255)
ARM = (143, 190, 236)
MID = 28   # gap between the two bands


def face(u, w, h, z):   # face of the form on the field, whole pixels ×z, no frame
    key = u['id'] + ('_f3' if u['lv'] >= 3 else '')
    sp = Image.open(G + 'units/%s.png' % key).convert('RGBA')
    if key in FLIP_F3 or (u['mirror'] and u['lv'] < 3): sp = sp.transpose(Image.FLIP_LEFT_RIGHT)
    big = sp.resize((sp.width * z, sp.height * z), Image.NEAREST); hx, hy = HEAD[key]
    x = (w - big.width) // 2 if big.width <= w else min(0, max(w - big.width, w // 2 - hx * z))
    y = h - big.height if big.height <= h else min(0, max(h - big.height, h // 2 - hy * z))
    lay = Image.new('RGBA', (w, h)); lay.paste(big, (x, y), big)
    if u['side'] == 1: lay = lay.transpose(Image.FLIP_LEFT_RIGHT)
    m = poly(w, h, 7, (255, 255, 255, 255)).getchannel('A'); o = poly(w, h, 7, (255, 255, 255, 13)); o.alpha_composite(lay)
    o.putalpha(ImageChops.multiply(o.getchannel('A'), m))
    if u['down']:
        a = o.getchannel('A'); o = ImageEnhance.Brightness(ImageEnhance.Color(o.convert('RGB')).enhance(0)).enhance(.55).convert('RGBA'); o.putalpha(a.point(lambda v: v * 7 // 10))
    return o


def bands(tall, picked=-1):
    im = base.copy(); bh = 92 if tall else 66; y0 = 1043 - bh; bw = (W - 76 - MID) // 2; cw = (bw - 14) // 6
    fw, fh, z = (64, 78, 3) if tall else (46, 52, 2)
    for s in (0, 1):
        x0 = 38 if s == 0 else W - 38 - bw
        im.alpha_composite(poly(bw, bh, 12, (13, 22, 30, 205), GOLD), (x0, y0)); cy = y0 + bh // 2
        for i, u in enumerate(sorted([u for u in U if u['side'] == s], key=lambda u: u['x'])):
            x = x0 + 9 + i * cw
            if u['uid'] == picked: im.alpha_composite(poly(cw - 2, bh - 8, 9, (120, 170, 210, 70), (232, 238, 242, 230)), (x - 3, y0 + 4))
            im.alpha_composite(face(u, fw, fh, z), (x, cy - fh // 2))
            if u['down']: continue
            tx = x + fw + (5 if tall else 4)
            if tall:   # numbers, then the chips in one line; the lines that exist stand centred on the band
                L = [('n', q) for q in u['nums']] + ([('c', u['eff'])] if u['eff'] else [])
                for k, (t, q) in enumerate(L):
                    yy = round(cy + (k - (len(L) - 1) / 2) * 25)
                    if t == 'n': num(im, q, tx, yy)
                    else:
                        for j, e in enumerate(q[:4]): im.alpha_composite(chip(e, 18), (tx + j * 19, yy - 9))
            else:
                cx = tx + max([num(im, q, tx, yy) for q, yy in zip(u['nums'], [cy] if len(u['nums']) == 1 else [cy - 13, cy + 13])] + [-4]) + 4   # chips follow their own numbers, never the next head
                rows = [u['eff']] if len(u['eff']) <= 2 else [u['eff'][:2], u['eff'][2:4]]
                for r, yy in zip(rows, [cy] if len(rows) == 1 else [cy - 13, cy + 13]):
                    for j, e in enumerate(r): im.alpha_composite(chip(e, 19), (cx + j * 20, yy - 9))
    return im


def bar(d, x, y, w, h, parts):   # dark track + coloured parts [(share, colour)]
    d.rectangle([x - 1, y - 1, x + w, y + h], fill=(8, 12, 16, 230)); cx = x
    for f, c in parts:
        if f > 0: d.rectangle([cx, y, min(x + w - 1, cx + round(w * f) - 1), y + h - 1], fill=c); cx += round(w * f)


def vitals(im, u, x, y, w):   # HP now + shield · cooldown now, side by side, 38 high
    d = ImageDraw.Draw(im); h2 = (w - 20) // 2; hp, mx, ar = u['hp'], u['maxHp'], u['armor']; tot = max(mx, hp + ar)
    d.text((x, y + 9), 'HP', font=T18, fill=(126, 224, 143), anchor='lm'); t = '%d/%d' % (hp, mx); d.text((x + 33, y + 9), t, font=T18, fill=INK, anchor='lm')
    if ar > 0:
        q = next(q for q in u['row1'] if q[0] == 'armor'); tw = round(d.textlength(q[1], font=T18))
        d.text((x + h2, y + 9), q[1], font=T18, fill=ARM, anchor='rm'); im.alpha_composite(icon('armor', 18, ARM), (x + h2 - tw - 24, y - 2))
    bar(d, x, y + 25, h2, 8, [(hp / tot, (94, 154, 69) if hp / mx > .3 else (191, 133, 48)), (ar / tot, (237, 237, 230))])
    x2 = x + h2 + 20; d.text((x2, y + 9), 'คูลดาวน์', font=T18, fill=MUTE, anchor='lm'); d.text((x2 + h2, y + 9), '%.2f วิ' % u['cd'], font=T18, fill=INK, anchor='rm')
    bar(d, x2, y + 25, h2, 8, [(u['cdf'], (79, 127, 196) if u['side'] == 0 else (192, 86, 79))])


def states(im, u, x, y1, w):   # what is on the unit now, in words; grows up from y1, returns its top
    L = [('n', q) for q in u['nums']] + [('c', e, t) for e, t in zip(u['eff'], u['short'])]
    if not L: return y1
    n = [q for q in L if q[0] == 'n']; c = [q for q in L if q[0] == 'c']; rows = ([n] if n else []) + [c[i:i + 2] for i in range(0, len(c), 2)]
    y = y1 - len(rows) * 26; d = ImageDraw.Draw(im); half = w // 2
    for r in rows:
        for k, q in enumerate(r):
            cx, cy = x + k * half, y + 13
            if q[0] == 'n':
                im.alpha_composite(icon(q[1][0], 19, HUE[q[1][0]]), (cx - 1, cy - 12)); t = 'โดนดาเมจ ' if q[1][0] == 'burn' else 'โดนดาเมจไม่สนเกราะ '
                d.text((cx + 27, cy), t, font=T17, fill=MUTE, anchor='lm'); a = cx + 27 + d.textlength(t, font=T17); d.text((a, cy), q[1][1], font=T18, fill=HUE[q[1][0]], anchor='lm')
                if q[1][0] == 'burn': d.text((a + d.textlength(q[1][1], font=T18), cy), ' / วิ', font=T17, fill=MUTE, anchor='lm')
            else: im.alpha_composite(chip(q[1]), (cx, cy - 10)); d.text((cx + 27, cy), q[2], font=T17, fill=INK, anchor='lm')
        y += 26
    return y1 - len(rows) * 26


def layer(k, t):   # the shop's own panel as colour + alpha, out of its black and white shots
    a, b = (Image.open(S + 'dp_%s_%s_%s.png' % (k, t, c)).convert('RGB') for c in 'kw'); box = (1300, 240, W, 850); a, b = a.crop(box), b.crop(box)
    o = Image.new('RGBA', a.size); pa, pb, po = a.load(), b.load(), o.load()
    for y in range(a.height):
        for x in range(a.width):
            p, q = pa[x, y], pb[x, y]; al = 255 - max(0, sum(q) - sum(p)) // 3
            if al > 3: po[x, y] = tuple(min(255, c * 255 // al) for c in p) + (al,)
    full_ = Image.new('RGBA', (W, H)); full_.paste(o, (1300, 240)); return full_


def panel(k, uid, tabs):
    u = next(u for u in U if u['uid'] == uid); im = layer(k, 'tabs' if tabs else 'bare'); sx, sy, sw, sh = [round(v) for v in P['skill']]; tx, ty, tw, th = [round(v) for v in P['tabs']]
    top = states(im, u, sx + 12, sy + sh - 9, sw - 24)
    if tabs: top -= 48; vitals(im, u, sx + 12, top + 4, sw - 24)
    else: vitals(im, u, tx + 2, ty + 2, tw - 4)
    if top < sy + sh - 9: im.alpha_composite(Image.new('RGBA', (sw - 22, 1), (255, 255, 255, 40)), (sx + 11, top - 5))
    return im


def put(im, k, uid, tabs):
    p = panel(k, uid, tabs); im = im.copy()
    im.alpha_composite(p if k == 'own' else ImageChops.offset(p, -1280, 0)); return im


low, tall = bands(False), bands(True)
for n, im in (('1-band-low', low), ('2-band-tall', tall)): im.convert('RGB').save(OUT + 's407c-%s.jpg' % n, quality=93)
a = put(bands(True, 4), 'own', 4, True); b = put(bands(True, 4), 'own', 4, False); c = put(bands(True, 10), 'foe', 10, False)
b.convert('RGB').save(OUT + 's407c-3-panel-own.jpg', quality=93); c.convert('RGB').save(OUT + 's407c-4-panel-foe.jpg', quality=93)


def sheet(rows, name, gap=44):
    w = rows[0][2].width; o = Image.new('RGB', (w + 20, sum(r[2].height + gap + 10 for r in rows) + 6), (24, 27, 33)); d = ImageDraw.Draw(o); y = 6
    for t, s, im in rows:
        d.text((14, y), t, font=TH, fill=(255, 214, 120)); d.text((14 + d.textlength(t, font=TH) + 20, y + 7), s, font=THS, fill=(200, 208, 218)); o.paste(im.convert('RGB'), (10, y + gap)); y += im.height + gap + 10
    o.save(OUT + name, quality=93)


CB = (0, 660, W, H)
sheet([('ตอนนี้', 'การ์ด 12 ใบ สองแถว + กล่องกลาง', full.crop(CB)), ('3ก  แถบเตี้ย', 'แถวเดียว 6 ตัวต่อฝั่ง ยาวถึงกลาง สูงครึ่งเดียวของเดิม', low.crop(CB)), ('3ข  แถบสูง', 'หน้าตัวละครใหญ่ขึ้น บัฟเรียงแถวเดียว', tall.crop(CB))], 's407c-0-bands.jpg')
box = (1300, 240, W, 850); flat = Image.new('RGBA', (1260, 610)); flat.paste(a.crop(box), (0, 0)); flat.paste(b.crop(box), (640, 0))
sheet([('A  เก็บปุ่มดาวไว้', 'สกิลยาวชนหลอดเลือด', flat)], 's407c-0-panel.jpg')
o = Image.open(OUT + 's407c-0-panel.jpg'); d = ImageDraw.Draw(o); d.text((654, 6), 'B  หลอดเลือดแทนปุ่มดาว', font=TH, fill=(255, 214, 120)); o.save(OUT + 's407c-0-panel.jpg', quality=93)
