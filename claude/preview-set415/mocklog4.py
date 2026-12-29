# set 415d round 4 (28 Dec): E5 = the soft band of E1 (no frame) + a strong side colour behind each creature. Still pictures + speed strip.
# usage: python -I mocklog4.py <folder with x1/ x4/ pick/> <game root> <out>   (helpers from mocklog3.py, which needs mocklog2.py + mocklog.py)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mocklog3.py'), encoding='utf-8').read().split('\nT = 14673;')[0])
DEEP = {OWN: (16, 62, 190), FOE: (176, 22, 40)}   # the side colour, deeper: the plain blue is as light as the sky and gets lost on it
PAD = 56


def band(w, h, left, right, peak=208, end=PAD, core=PAD + PW // 2, reach=150):   # px from the end: full by `end`, brightest behind the picture (`core`), pure dark after `core + reach`
    im = Image.new('RGBA', (w, h)); p = im.load()
    for x in range(w):
        d = min(x, w - 1 - x); c = left if x < w / 2 else right; a = sm(d / end)
        for y in range(h):
            v = (y - h * .5) / (h * .62); near = max(0, 1 - ((d - core) / 74) ** 2 - v * v); t = 1 - sm((d - core) / reach) if d > core else 1
            col = tuple(k + (m - k) * .62 * sm(near) for k, m in zip(DEEP[c], c)); col = tuple(round(n * (1 - t) + k * t) for n, k in zip((10, 14, 22), col))
            p[x, y] = col + (round(peak * a * sm((min(y, h - 1 - y) + 1) / 7)),)
    return im


def line5(r):   # line() of mocklog3 in style 1; two long numbers move to the middle of the space the arrow leaves, so the sword never touches it
    us = r['side'] == 0; L, R = (r['frm'], r['to']) if us else (r['to'], r['frm']); w = 2 * (PAD + PW) + MID; o = band(w, H, OWN, FOE)
    o.alpha_composite(head(L, True, r['dead'] and not us, PW, H, 1), (PAD, 0)); o.alpha_composite(head(R, False, r['dead'] and us, PW, H, 1), (w - PAD - PW, 0))
    ar = arrow(us, OWN if us else FOE); o.alpha_composite(ar, (w - PAD - PW - ar.width - 4 if us else PAD + PW + 4, (H - ar.height) // 2)); side = ar.width + 4
    for dot in (3, 2):
        ps = [num(k, str(round(v)), dot) for k, v in r['n']]; tw = sum(p.width for p in ps) + 8 * (len(ps) - 1)
        if tw <= MID - 2 * (side + 4): x = (w - tw) // 2; break
    else: x = PAD + PW + (0 if us else side) + (MID - side - tw) // 2
    for p in ps: o.alpha_composite(p, (x, (H - p.height) // 2)); x += p.width + 8
    if r['cnt'] > 1: c = digits('×' + str(r['cnt']), 2); o.alpha_composite(c, (w - PAD - c.width if us else PAD, H - c.height))
    return o


def draw5(im, hit, burn, y=20):
    for b in burn:   # the side that burns: ours left, foe right
        us = b['side'] == 1; c = OWN if us else FOE; n = num('burn', str(round(b['n'][0][1])), 3); w = n.width + 76; o = band(w, 42, c, c, 208, 34, 30, 60)
        o.alpha_composite(n, ((w - n.width) // 2, (42 - n.height) // 2)); im.alpha_composite(o, (960 + (-1 if us else 1) * 92 - w // 2, y))
    y += 54
    for r, v in zip(hit, (1, .88, .72)): o = fade(line5(r), v); im.alpha_composite(o, (960 - o.width // 2, y)); y += H + 8
    return y


big = lambda r: r['dead'] or sum(a for _, a in r['n']) >= 40
kill = lambda r: r['dead']
T1, T4 = 14673, 15504; F = ImageFont.truetype(G + 'data/fonts/Mitr-SemiBold.ttf', 30)
im = Image.open(S + f'x1/s{T1}.png').convert('RGBA'); end = draw5(im, rows(T1)[:3], burns(T1)); im.convert('RGB').save(OUT + 'E5.jpg', quality=94, subsampling=0)
CW, CH, X0 = 560, 640, 680; sh = Image.new('RGB', (3 * CW + 40, CH + 66), (24, 28, 36)); dr = ImageDraw.Draw(sh)
for i, (f, t, keep, cap) in enumerate(((f'x1/s{T1}.png', T1, lambda r: True, 'x1 ทุกการตี'), (f'x4/s{T4}.png', T4, big, 'x2 ถึง x4 ตีแรงกับตัวล้ม'), (f'x4/s{T4}.png', T4, kill, 'x8 ขึ้นไป ตัวล้ม'))):
    b = Image.open(S + f).convert('RGBA'); draw5(b, rows(t, keep)[:3], burns(t)); sh.paste(b.crop((X0, 0, X0 + CW, CH)).convert('RGB'), (10 + i * (CW + 10), 56)); dr.text((10 + i * (CW + 10) + CW // 2, 28), cap, font=F, fill=(236, 238, 242), anchor='mm')
sh.save(OUT + 'E5-speed.jpg', quality=94, subsampling=0)

# Claude's own check sheet (not for the owner): E1 beside E5 at x2, a row with big numbers, a fallen one on each side
from copy import deepcopy
z = Image.new('RGB', (1160, 1180), (24, 28, 36)); e1 = Image.open(os.path.dirname(os.path.abspath(__file__)) + '/E1.jpg')
z.paste(e1.crop((690, 0, 1230, 280)), (10, 10)); z.paste(im.crop((690, 0, 1230, 280)).convert('RGB'), (600, 10))
t = Image.open(S + f'x1/s{T1}.png').convert('RGBA'); rs = [deepcopy(r) for r in rows(T1)[:3]]
rs[0]['n'] = [('atk', 188)]; rs[1]['n'] = [('atk', 134), ('shock', 126)]; rs[1]['cnt'] = 5; rs[2]['dead'] = True
draw5(t, rs, burns(T1)); z.paste(t.crop((690, 0, 1230, 280)).resize((1080, 560), 0).convert('RGB'), (10, 300))
z.paste(im.crop((690, 80, 1230, 220)).resize((1080, 280), 0).convert('RGB'), (10, 880)); z.save(S + 'zoom5.png')
print('end y', end); fmt = lambda q: [(r['side'], r['frm'], r['to'], r['n'], r['cnt'], r['dead']) for r in q]
print('x1', fmt(rows(T1)[:3]), burns(T1)); print('x4', fmt(rows(T4, big)[:3])); print('x8', fmt(rows(T4, kill)[:3]))
