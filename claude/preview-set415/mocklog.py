# set 415 round 1: battle log mocks A1 / A2 / A3 on real shots of the main sample (s339zzf/g). Pictures only.
# usage: python -I mocklog.py <folder with x1/ x4/ pick/ from logshot.gd + pickshot.gd> <game root> <out>
# Every row comes from the real events of that fight. Creature pictures = hub pictures of the form in use, whole pixels (x2), never smoothed.
import json, os, re, sys
from PIL import Image, ImageDraw, ImageFont
S, G, OUT = sys.argv[1] + '/', sys.argv[2] + '/', sys.argv[3] + '/'
os.makedirs(OUT, exist_ok=True)
D = json.load(open(S + 'x1/fight.json', encoding='utf-8')); EV = D['events']; U = D['units']
HUB = json.load(open(G + 'data/unit_shadows.json', encoding='utf-8'))['units']
K = 1920 / 854
src = open(G + 'scripts/ui/px_num.gd', encoding='utf-8').read()
GLYPH = {m[0]: re.findall(r'"([.W]+)"', m[1]) for m in re.findall(r'^\t"(.)": \[(.*?)\]', src, re.M)}
ICON = {k: Image.open(G + f'data/ui_icons/px12s_{k}.png').convert('RGBA') for k in ('atk', 'burn', 'shock')}
BLUE, RED = (64, 132, 214), (206, 62, 58)


def digits(t, dot):   # px_num look: white, bottom 2 rows darker, 1-dot edge, soft shadow
    cols = [''] * 8
    for i, ch in enumerate(t):
        for y in range(8): cols[y] += ('.' if i else '') + GLYPH[ch][y]
    w = len(cols[0]); im = Image.new('RGBA', (w + 3, 11)); p = im.load()
    on = [(x + 1, y + 1) for y in range(8) for x in range(w) if cols[y][x] == 'W']
    edge = {(x + a, y + b) for x, y in on for a in (-1, 0, 1) for b in (-1, 0, 1)}
    for x, y in edge: p[x + 1, y + 1] = (0, 0, 0, 110)
    for x, y in edge: p[x, y] = (12, 16, 22, 255)
    for x, y in on: p[x, y] = (174, 178, 184, 255) if y >= 7 else (222, 226, 232, 255)
    return im.resize((im.width * dot, im.height * dot), 0)


def num(kind, t, dot):
    d = digits(t, dot)
    if kind is None: return d
    ic = ICON[kind]; ic = ic.resize((ic.width * dot, ic.height * dot), 0)
    im = Image.new('RGBA', (ic.width + dot + d.width, max(ic.height, d.height)))
    im.alpha_composite(ic, (0, (im.height - ic.height) // 2)); im.alpha_composite(d, (ic.width + dot, (im.height - d.height) // 2 + dot // 2)); return im


def pic(uid, left, dark=False):   # hub picture, x2, facing the middle of the row
    u = U[str(uid)]; f = u['id'] + ('_f3' if u['level'] == 3 else '')
    im = Image.open(G + f'data/units/{f}.png').convert('RGBA')
    if HUB[u['id']].get('mirror'): im = im.transpose(0)
    if not left: im = im.transpose(0)
    im = im.crop(im.getchannel('A').getbbox()); im = im.resize((im.width * 2, im.height * 2), 0)
    if dark:
        a = im.getchannel('A'); im = Image.blend(im.convert('RGB').convert('L').convert('RGB'), Image.new('RGB', im.size, (14, 18, 26)), .62).convert('RGBA'); im.putalpha(a)
    return im


def plate(w, h, src_name):   # the game's own silver plate, middle stretched so that the corners stay as baked
    im = Image.open(S + f'pick/{src_name}.png').convert('RGBA'); sh = im.height; m = 60
    im = im.resize((round(im.width * h / sh), h), 3); c = round(m * h / sh) + 6
    o = Image.new('RGBA', (w, h)); o.paste(im.crop((0, 0, c, h)), (0, 0)); o.paste(im.crop((im.width - c, 0, im.width, h)), (w - c, 0))
    o.paste(im.crop((c, 0, im.width - c, h)).resize((w - 2 * c, h)), (c, 0)); return o


def row(r, w=337, h=63, src_name='plate_124x28', whole=False, dot=3):
    """r = dict(frm uid|None, to uid, n [(kind, amount)], cnt, dead, side = side that strikes)"""
    o = plate(w, h, src_name); mask = o.getchannel('A'); pw = 92 if not whole else 130
    tint = Image.new('RGBA', (w, h)); q = tint.load(); col = BLUE if r['side'] == 0 else RED
    for x in range(w):
        a = max(0, 1 - x / (w * .62))
        for y in range(3, h - 3): q[x, y] = col + (round(235 * a),)
    t2 = Image.new('RGBA', (w, h)); t2.paste(tint, (0, 0), Image.composite(tint.getchannel('A'), Image.new('L', (w, h)), mask.point(lambda v: 255 if v > 150 else 0))); o.alpha_composite(t2)
    def put(im, x0):   # head part first: a picture taller than the row is cut at the bottom
        box = Image.new('RGBA', (pw, h - 8)); x = (pw - im.width) // 2; y = max(0, box.height - im.height)
        box.alpha_composite(im, (max(0, x), y), (max(0, -x), 0)) if im.width <= pw or x < 0 else None
        o.alpha_composite(box, (x0, 4))
    if r['frm'] is None:
        ic = ICON['burn']; put_im = ic.resize((ic.width * 4, ic.height * 4), 0); o.alpha_composite(put_im, (8 + (pw - put_im.width) // 2, (h - put_im.height) // 2))
    else: put(pic(r['frm'], True), 8)
    put(pic(r['to'], False, r.get('dead')), w - pw - 8)
    parts = [num(k if r['frm'] is not None else None, str(round(a)), dot) for k, a in r['n']]
    tot = sum(p.width for p in parts) + 6 * (len(parts) - 1); x = (w - tot) // 2
    if tot > w - 2 * pw - 10:
        parts = [num(k, str(round(a)), 2) for k, a in r['n']]; tot = max(p.width for p in parts); y = (h - sum(p.height for p in parts) + 4) // 2
        for p in parts: o.alpha_composite(p, ((w - tot) // 2, y)); y += p.height - 2
    else:
        for p in parts: o.alpha_composite(p, (x, (h - p.height) // 2)); x += p.width + 6
    if r.get('cnt', 1) > 1:
        c = digits('×' + str(r['cnt']), 2); o.alpha_composite(c, (w - c.width - 8, h - c.height - 4))
    return o


def rows(until, keep=lambda r: True, uid=None):   # one row = one attacker at one moment (plain + shock together, several targets = ×n)
    out = {}; last = {}
    for i, e in enumerate(EV):
        if e['t'] > until: break
        if e['k'] == 'dmg':
            last[e['to']] = e
            if e.get('from') is None: continue
            r = out.setdefault((e['t'], e['from']), {'t': e['t'], 'frm': int(e['from']), 'hit': {}, 'side': U[str(int(e['from']))]['side'], 'i': i})
            h = r['hit'].setdefault(int(e['to']), {}); k = 'shock' if e['why'] == 'shock' else 'atk'; h[k] = h.get(k, 0) + e['amount']; r['i'] = i
        elif e['k'] == 'down':
            v = int(e.get('to', e.get('who'))); b = last.get(e.get('to', e.get('who')))
            if b is None: continue
            if b.get('from') is None: out[(e['t'], 'x', v)] = {'t': e['t'], 'frm': None, 'hit': {v: {'burn': b['amount']}}, 'side': 1 - U[str(v)]['side'], 'i': i, 'dead': v}
            elif (b['t'], b['from']) in out: out[(b['t'], b['from'])]['dead'] = v
    res = []
    for r in out.values():
        to = r.get('dead') if r.get('dead') in r['hit'] else max(r['hit'], key=lambda q: sum(r['hit'][q].values()))
        r.update(to=to, n=list(r['hit'][to].items()), cnt=len(r['hit']), dead=r.get('dead') == to)
        if r['cnt'] > 1 and not r['dead']: r['n'] = [(k, v) for k, v in ((k, sum(h.get(k, 0) for h in r['hit'].values())) for k in ('atk', 'shock', 'burn')) if v]   # several targets = the sum, like the burn row
        if (uid is None or uid == r['frm'] or uid in r['hit']) and keep(r):
            if uid is not None and uid in r['hit'] and uid != r['frm']: r.update(to=uid, n=list(r['hit'][uid].items()), cnt=1)
            res.append(r)
    return sorted(res, key=lambda r: -r['i'])


def burns(until, uid=None):   # burn = one standing row per side, its number changes every second
    out = []
    for side in (0, 1):
        ts = [e['t'] for e in EV if e['k'] == 'dmg' and e['why'] == 'burn' and e['t'] <= until and U[str(int(e['to']))]['side'] == side and uid in (None, int(e['to']))]
        if not ts or until - max(ts) > 1200: continue
        es = [e for e in EV if e['k'] == 'dmg' and e['why'] == 'burn' and e['t'] == max(ts) and U[str(int(e['to']))]['side'] == side and uid in (None, int(e['to']))]
        top = max(es, key=lambda e: e['amount']); out.append({'frm': None, 'to': int(top['to']), 'n': [('burn', sum(e['amount'] for e in es))], 'cnt': len(es), 'side': 1 - side})
    return out


def feed(im, hit, burn, x=64, y=22, step=67):
    for r in hit: im.alpha_composite(row(r), (x, y)); y += step
    if hit: y += 12
    for r in burn: im.alpha_composite(row(r), (x, y)); y += step
    return y


big = lambda r: r['dead'] or sum(a for _, a in r['n']) >= 40
kill = lambda r: r['dead']
T = 14738
base = Image.open(S + 'x1/s14738.png').convert('RGBA')
a1 = base.copy(); feed(a1, rows(T)[:4], burns(T)); a1.convert('RGB').save(OUT + 'A1.jpg', quality=94, subsampling=0)
a2 = base.copy(); r = rows(T, big)[0]; c = row(r, 430, 108, 'plate_150x48', True, 4); a2.alpha_composite(c, ((1920 - 430) // 2, 26)); a2.convert('RGB').save(OUT + 'A2.jpg', quality=94, subsampling=0)

# A3: stopped, one creature tapped. Red dots = who hit it in the last 4 s; they pass under the details panel, as they would in the game
P = json.load(open(S + 'pick/picked.json')); pk = Image.open(S + 'pick/picked.png').convert('RGBA'); a3 = pk.copy(); lay = Image.new('RGBA', a3.size); d = ImageDraw.Draw(lay); me = 1
def at(u): x, y = P['pos'][str(u)][:2]; return x * K, y * K + 26
for j, r in enumerate(q for q in rows(P['t'], uid=me) if q['frm'] != me and P['t'] - q['t'] <= 4000):
    (x0, y0), (x1, y1) = at(r['frm']), at(me); x1 += 74; y1 += (-34, 34, 0)[j]; n = 40; cx, cy = (x0 + x1) / 2, min(y0, y1) - (190, -40, 70)[j]
    for i in range(n + 1):
        q = i / n; x = (1 - q) ** 2 * x0 + 2 * q * (1 - q) * cx + q * q * x1; y = (1 - q) ** 2 * y0 + 2 * q * (1 - q) * cy + q * q * y1; s = 4 + 6 * q; x, y = x // 2 * 2, y // 2 * 2
        d.rectangle((x - s / 2 - 2, y - s / 2 - 2, x + s / 2 + 2, y + s / 2 + 2), fill=(20, 8, 8, 200)); d.rectangle((x - s / 2, y - s / 2, x + s / 2, y + s / 2), fill=(255, 98, 78, 255))
a3.alpha_composite(lay); box = (1314, 262, 1890, 826); a3.paste(pk.crop(box), box[:2])
feed(a3, rows(P['t'], uid=me)[:4], burns(P['t'], me)); a3.convert('RGB').save(OUT + 'A3.jpg', quality=94, subsampling=0)

# A1 at three speeds: the same corner, what is left when it runs faster
F = ImageFont.truetype(G + 'data/fonts/Mitr-SemiBold.ttf', 30); H = 500; W = 460; sh = Image.new('RGB', (3 * W + 40, H + 66), (24, 28, 36)); dr = ImageDraw.Draw(sh)
for i, (f, t, keep, cap) in enumerate((('x1/s14738.png', 14738, lambda r: True, 'x1 ทุกการตี'), ('x4/s15595.png', 15595, big, 'x2 ถึง x4 ตีแรงกับตัวล้ม'), ('x4/s15595.png', 15595, kill, 'x8 ขึ้นไป ตัวล้ม'))):
    im = Image.open(S + f).convert('RGBA'); feed(im, rows(t, keep)[:4], burns(t)); sh.paste(im.crop((0, 0, W, H)).convert('RGB'), (10 + i * (W + 10), 56)); dr.text((10 + i * (W + 10) + W // 2, 28), cap, font=F, fill=(236, 238, 242), anchor='mm')
sh.save(OUT + 'A1-speed.jpg', quality=94, subsampling=0)
for nme, z in (('A1', [r for r in rows(T)[:4]]), ('A3', rows(P['t'], uid=me)[:4])): print(nme, [(r['t'], r['frm'], r['to'], r['n'], r['cnt'], r['dead']) for r in z])
print('burn', burns(T)); print('x4', [(r['t'], r['frm'], r['to'], r['n'], r['dead']) for r in rows(15595, big)[:4]]); print('x8', [(r['t'], r['frm'], r['to'], r['n']) for r in rows(15595, kill)[:4]])
