# set 415b round 3 (28 Dec): the log without steel boxes. E1 = dark band that fades out at both ends · E2 = two small tiles + arrow (Overwatch). Burn = small tags on one line. Still pictures.
# usage: python -I mocklog3.py <folder with x1/ pick/> <game root> <out>   (helpers from mocklog2.py, which needs mocklog.py)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mocklog2.py'), encoding='utf-8').read().split('\ndef feed2(')[0])
from PIL import ImageChops
sm = lambda v: (lambda q: q * q * (3 - 2 * q))(min(1, max(0, v)))
MID, H, PW = 198, 54, 92   # number zone, row height, picture zone


def fallen(im):   # grey, but lighter than before: it must not sink into the dark band
    a = im.getchannel('A'); im = Image.blend(im.convert('RGB').convert('L').convert('RGB'), Image.new('RGB', im.size, (52, 58, 70)), .45).convert('RGBA'); im.putalpha(a); return im


def head(uid, left, dead, pw, h, soft):   # top part of the picture; soft = the last dots melt away, no hard cut
    im = pic(uid, left); im = fallen(im) if dead else im
    b = Image.new('RGBA', (pw, h)); x = (pw - im.width) // 2; b.alpha_composite(im, (max(0, x), max(0, h - im.height)), (max(0, -x), 0))
    if soft and im.height > h:
        m = Image.new('L', (pw, h)); p = m.load()
        for y in range(h):
            v = round(255 * sm((h - y // 2 * 2) / 16))
            for q in range(pw): p[q, y] = v
        b.putalpha(ImageChops.multiply(b.getchannel('A'), m))
    return b


def band(w, h, left, right, peak=178, end=.24):   # dark in the middle, a breath of the side colour behind each picture, nothing at the ends
    im = Image.new('RGBA', (w, h)); p = im.load()
    for x in range(w):
        d = min(x, w - 1 - x) / w; a = sm(d / end); c = left if x < w / 2 else right; t = .50 * (1 - sm((d - .14) / .22)) if c else 0
        col = tuple(round(n * (1 - t) + (k * t)) for n, k in zip((10, 14, 22), c or (0, 0, 0)))
        for y in range(h): p[x, y] = col + (round(peak * a * sm((min(y, h - 1 - y) + 1) / 7)),)
    return im


def tile(im_, col, w, h):   # small tile with a rim in the side colour, 2 cut corners like every box of the game
    m = Image.new('L', (w, h), 0); c = 8; ImageDraw.Draw(m).polygon([(c, 0), (w - 1, 0), (w - 1, h - 1 - c), (w - 1 - c, h - 1), (0, h - 1), (0, c)], fill=255)
    n = Image.new('L', (w, h), 0); ImageDraw.Draw(n).polygon([(c + 1, 3), (w - 4, 3), (w - 4, h - 2 - c), (w - 2 - c, h - 4), (3, h - 4), (3, c + 1)], fill=255)
    o = Image.new('RGBA', (w, h)); o.paste(col + (255,), (0, 0), m); o.paste(tuple(v * 30 // 100 + 8 for v in col) + (255,), (0, 0), n)
    t = Image.new('RGBA', (w, h)); t.alpha_composite(im_, ((w - im_.width) // 2, h - 4 - im_.height), (0, 0)) if im_.width <= w else t.alpha_composite(im_, (0, h - 4 - im_.height), ((im_.width - w) // 2, 0))
    t.putalpha(ImageChops.multiply(t.getchannel('A'), n)); o.alpha_composite(t); return o


def line(r, style):
    us = r['side'] == 0; L, R = (r['frm'], r['to']) if us else (r['to'], r['frm']); dl, dr_ = r['dead'] and not us, r['dead'] and us
    pad = 56 if style == 1 else 0; pw = PW if style == 1 else 84; w = 2 * (pad + pw) + MID; o = band(w, H, OWN, FOE) if style == 1 else Image.new('RGBA', (w, H))
    a, b = (head(L, True, dl, pw, H, 1), head(R, False, dr_, pw, H, 1)) if style == 1 else (tile(head(L, True, dl, pw, H - 8, 0), OWN, pw, H), tile(head(R, False, dr_, pw, H - 8, 0), FOE, pw, H))
    o.alpha_composite(a, (pad, 0)); o.alpha_composite(b, (w - pad - pw, 0)); ar = arrow(us, OWN if us else FOE); g = 4 if style == 1 else 8
    o.alpha_composite(ar, (w - pad - pw - ar.width - g if us else pad + pw + g, (H - ar.height) // 2))
    ps = [num(k, str(round(v)), 3) for k, v in r['n']]; tw = sum(p.width for p in ps) + 8 * (len(ps) - 1)
    if tw > MID - 2 * (ar.width + g): ps = [num(k, str(round(v)), 2) for k, v in r['n']]; tw = sum(p.width for p in ps) + 8 * (len(ps) - 1)
    x = (w - tw) // 2
    for p in ps: o.alpha_composite(p, (x, (H - p.height) // 2)); x += p.width + 8
    if r['cnt'] > 1: c = digits('×' + str(r['cnt']), 2); o.alpha_composite(c, (w - pad - c.width if us else pad, H - c.height))
    return o


def fade(im, v): im = im.copy(); im.putalpha(im.getchannel('A').point(lambda q: round(q * v))); return im


def draw(im, hit, burn, style, y=20):
    for b in burn:   # the side that burns: ours left, foe right
        us = b['side'] == 1; n = num('burn', str(round(b['n'][0][1])), 3); w = n.width + 70; o = band(w, 42, OWN if us else FOE, OWN if us else FOE, 165, .30) if style == 1 else Image.new('RGBA', (w, 42))
        o.alpha_composite(n, ((w - n.width) // 2, (42 - n.height) // 2)); im.alpha_composite(o, (960 + (-1 if us else 1) * 92 - w // 2, y))
    y += 54
    for r, v in zip(hit, (1, .88, .72)): o = fade(line(r, style), v); im.alpha_composite(o, (960 - o.width // 2, y)); y += H + 8
    return y


T = 14673; base = Image.open(S + f'x1/s{T}.png').convert('RGBA'); F = ImageFont.truetype(G + 'data/fonts/Mitr-SemiBold.ttf', 30)
sh = Image.new('RGB', (1610, 700), (24, 28, 36)); dr = ImageDraw.Draw(sh)
for i, cap in enumerate(('E1 แถบจาง', 'E2 แบบ Overwatch')):
    im = base.copy(); y = draw(im, rows(T)[:3], burns(T), i + 1); im.convert('RGB').save(OUT + f'E{i + 1}.jpg', quality=94, subsampling=0)
    sh.paste(im.crop((560, 0, 1360, 640)).convert('RGB'), (i * 810, 58)); dr.text((i * 810 + 400, 28), cap, font=F, fill=(236, 238, 242), anchor='mm'); print('end y', y)
sh.save(OUT + 'E1-E2.jpg', quality=94, subsampling=0)
