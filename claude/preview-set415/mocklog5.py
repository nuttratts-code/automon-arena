# set 415e round 5 (28 Dec): no burn tags (a row only when burn makes one fall), K1 = clean ends with 2 cut corners, K2 = the same cut, colour half faded at the ends, numbers from 1 to 90M.
# usage: python -I mocklog5.py <folder with x1/ x4/ pick/> <game root> <out>   (helpers from mocklog4.py, which needs mocklog3.py + mocklog2.py + mocklog.py)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mocklog4.py'), encoding='utf-8').read().split('\ndef draw5(')[0])
from copy import deepcopy
MID, CUT, EDGE = 208, 14, 18   # number zone 10 px wider than E5 (two 4-digit numbers), cut corner, empty end beside the picture


def short(v):   # owner D1: in full up to 9999, then 15K / 1.2M / 90M (same as nfmt in the test copy)
    v = round(v)
    if v < 10000: return str(v)
    if v < 1000000: return f'{v // 1000}K'
    if v < 10000000: return f'{v // 100000 / 10:.1f}M'.replace('.0M', 'M')
    return f'{v // 1000000}M'


def cutmask(w, h, c):   # top left + bottom right, smooth slope
    m = Image.new('L', (w * 4, h * 4), 0); c *= 4; W4, H4 = w * 4, h * 4
    ImageDraw.Draw(m).polygon([(c, 0), (W4, 0), (W4, H4 - c), (W4 - c, H4), (0, H4), (0, c)], fill=255); return m.resize((w, h), 1)


def bar(w, h, style):   # style 0 = E5, 1 = K1, 2 = K2
    if style == 0: return band(w, h, OWN, FOE)
    im = Image.new('RGBA', (w, h)); p = im.load(); core, reach = EDGE + PW // 2, 150
    for x in range(w):
        d = min(x, w - 1 - x); c = OWN if x < w / 2 else FOE; a = 1 if style == 1 else .38 + .62 * sm(d / 62)
        for y in range(h):
            v = (y - h * .5) / (h * .62); near = max(0, 1 - ((d - core) / 74) ** 2 - v * v); t = 1 - sm((d - core) / reach) if d > core else 1
            col = tuple(k + (m - k) * .62 * sm(near) for k, m in zip(DEEP[c], c)); p[x, y] = tuple(round(n * (1 - t) + k * t) for n, k in zip((10, 14, 22), col)) + (round(208 * a),)
    im.putalpha(ImageChops.multiply(im.getchannel('A'), cutmask(w, h, CUT))); return im


def flame():
    ic = ICON['burn']; ic = ic.resize((ic.width * 4, ic.height * 4), 0); b = Image.new('RGBA', (PW, H)); b.alpha_composite(ic, ((PW - ic.width) // 2, max(0, (H - ic.height) // 2))); return b


def row5(r, style):
    us = r['side'] == 0; pad = PAD if style == 0 else EDGE; w = 2 * (pad + PW) + MID; o = bar(w, H, style)
    a = flame() if r['frm'] is None else head(r['frm'], us, False, PW, H, 1); b = head(r['to'], not us, r['dead'], PW, H, 1)
    o.alpha_composite(a if us else b, (pad, 0)); o.alpha_composite(b if us else a, (w - pad - PW, 0))
    ar = arrow(us, OWN if us else FOE); o.alpha_composite(ar, (w - pad - PW - ar.width - 4 if us else pad + PW + 4, (H - ar.height) // 2)); side = ar.width + 4
    for dot in ((3, 2) if len(r['n']) == 1 else (2,)):   # two numbers = always the small size (owner), one number = big
        ps = [num(None if r['frm'] is None else k, short(v), dot) for k, v in r['n']]; tw = sum(p.width for p in ps) + 8 * (len(ps) - 1)
        if tw <= MID - 2 * (side + 4): x = (w - tw) // 2; break
    else: x = pad + PW + (0 if us else side) + (MID - side - tw) // 2
    r['room'] = MID - side - tw
    for p in ps: o.alpha_composite(p, (x, (H - p.height) // 2)); x += p.width + 8
    if r['cnt'] > 1: c = digits('×' + str(r['cnt']), 2); o.alpha_composite(c, (w - pad - c.width if us else pad, H - c.height))
    return o


def draw6(im, hit, style, y=22):
    for r, v in zip(hit, (1, .88, .72)): o = fade(row5(r, style), v); im.alpha_composite(o, (960 - o.width // 2, y)); y += H + 8
    return y


big = lambda r: r['dead'] or sum(a for _, a in r['n']) >= 40
kill = lambda r: r['dead']
near = lambda until, keep=lambda r: True: rows(until, keep)[:3]
T1, T4 = 14673, 15504; F = ImageFont.truetype(G + 'data/fonts/Mitr-SemiBold.ttf', 30)


def sheet(cells, name, cw=560, ch=420, x0=680):
    sh = Image.new('RGB', (len(cells) * cw + 10 * (len(cells) + 1), ch + 66), (24, 28, 36)); dr = ImageDraw.Draw(sh)
    for i, (f, rs, style, cap) in enumerate(cells):
        b = Image.open(S + f).convert('RGBA'); draw6(b, rs, style); x = 10 + i * (cw + 10); sh.paste(b.crop((x0, 0, x0 + cw, ch)).convert('RGB'), (x, 56)); dr.text((x + cw // 2, 28), cap, font=F, fill=(236, 238, 242), anchor='mm')
    sh.save(OUT + name, quality=94, subsampling=0)


one = f'x1/s{T1}.png'
sheet([(one, near(T1), 0, 'E5 เดิม ปลายจาง'), (one, near(T1), 1, 'K1 มุมตัด ปลายคม'), (one, near(T1), 2, 'K2 มุมตัด ปลายจางครึ่งหนึ่ง')], 'K-compare.jpg')
for s in (1, 2):
    im = Image.open(S + one).convert('RGBA'); end = draw6(im, near(T1), s); im.convert('RGB').save(OUT + f'K{s}.jpg', quality=94, subsampling=0)
print('end y', end)
if len(sys.argv) > 4: tb = int(sys.argv[4])   # game ms of an x4 shot with a burn fall in it
else: tb = T4
fb = min(os.listdir(S + 'x4'), key=lambda f: abs(int(f[1:-4]) - tb) if f[0] == 's' else 1e9); tb = int(fb[1:-4]); print('x4 shot', fb)
sheet([(one, near(T1), 1, 'x1 ทุกการตี'), ('x4/' + fb, near(tb, big), 1, 'x2 ถึง x4 ตีแรงกับตัวล้ม'), ('x4/' + fb, near(tb, kill), 1, 'x8 ขึ้นไป ตัวล้ม')], 'K-speed.jpg', ch=640)

# numbers: every form a row can have, smallest to biggest
base = near(T1); us_, foe_ = base[2], base[0]; R = []
def mk(src, n, cnt=1, dead=False, burn=False): r = deepcopy(src); r.update(n=n, cnt=cnt, dead=dead); r['frm'] = None if burn else r['frm']; R.append(r)
for v in (1, 88, 999, 9999, 15261, 1234567, 90368550): mk(us_ if len(R) % 2 else foe_, [('atk', v)])
for a, b in ((1, 1), (88, 10), (999, 999), (9999, 9999), (15261, 999999), (9999999, 90368550)): mk(us_ if len(R) % 2 else foe_, [('atk', a), ('shock', b)])
mk(foe_, [('shock', 9999)]); mk(foe_, [('atk', 9999), ('shock', 9999)], 6); mk(us_, [('atk', 9999), ('shock', 9999)], 6, True)
mk(foe_, [('burn', 1)], 1, True, True); mk(us_, [('burn', 9999)], 1, True, True)
sh = Image.open(S + one).convert('RGBA').crop((400, 40, 1480, 640)); sh = sh.resize((1500, 6 * 70 + 30), 1)
for i, r in enumerate(R):
    o = row5(r, 1); sh.alpha_composite(o, (18 + i // 6 * 496, 16 + i % 6 * 70)); print(i, r['n'], 'x', r['cnt'], 'room left', r['room'], '' if r['room'] >= 4 else 'TOO WIDE')
sh.convert('RGB').save(OUT + 'K-numbers.jpg', quality=94, subsampling=0)
fmt = lambda q: [(r['side'], r['frm'], r['to'], r['n'], r['cnt'], r['dead']) for r in q]
print('x4', fmt(near(tb, big))); print('x8', fmt(near(tb, kill)))
