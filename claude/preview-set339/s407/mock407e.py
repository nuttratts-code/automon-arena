# set 407e: burn / shock half outside the box (symbol + first digit out), chips = the next line under them, tags + bars up so the HP bar ends on the foot line. Pictures only.
# usage: python -I mock407e.py <folder of shot407e.gd> <out folder>
import json, sys
from PIL import Image, ImageChops, ImageDraw, ImageFont
S, OUT = sys.argv[1] + '/', sys.argv[2] + '/'
G = 'D:/GitHub/automon-scratch/s339zzf/g/data/'
D = json.load(open(S + 'units.json', encoding='utf-8'))
clean = Image.open(S + 'clean.png').convert('RGBA'); W, H = clean.size
F = lambda n, s: ImageFont.truetype(G + 'fonts/IBMPlexSansThai-%s.ttf' % n, s)
TH, THS = F('SemiBold', 28), F('Regular', 21)
MONO = ImageFont.truetype(G + 'fonts/IBMPlexMono-Medium.ttf', 19)
HUE = {'burn': (255, 128, 96), 'shock': (255, 216, 74)}
DARK, GOLD = (5, 8, 10, 255), (255, 214, 120)
PITCH, IC, CH = 24, 20, 20
FIELD = 900   # below = the old cards, not used
U = [u for u in D['units'] if not u['down']]
for u in D['units']: u['nums'] = [q for q in u['row1'] if q[0] != 'armor']


def layer():   # tags + bars alone (black / white pair -> colour + alpha), units' area only
    k, w = Image.open(S + 'tm_k.png').convert('RGB'), Image.open(S + 'tm_w.png').convert('RGB')
    a = ImageChops.invert(ImageChops.difference(w, k).convert('L')); o = Image.new('RGBA', (W, H)); pk, pa, po = k.load(), a.load(), o.load()
    for y in range(480, FIELD):
        for x in range(W):
            v = pa[x, y]
            if v > 3: po[x, y] = tuple(min(255, c * 255 // v) for c in pk[x, y]) + (v,)
    return o


BARS = layer()
UP = round(D['units'][0]['bar'][1] + 3 * D['scale'] - D['units'][0]['foot'][1])   # HP bar's lower edge -> the row's foot line (hub feet, same line the game uses for the bar)


def cut(w, h, k): return [(k, 0), (w - 1, 0), (w - 1, h - 1 - k), (w - 1 - k, h - 1), (0, h - 1), (0, k)]


def poly(w, h, k, fill):
    im = Image.new('RGBA', (w * 4, h * 4)); ImageDraw.Draw(im).polygon([(x * 4, y * 4) for x, y in cut(w, h, k)], fill=fill)
    return im.resize((w, h), Image.LANCZOS)


def icon(name, size, col):
    im = Image.open(G + 'ui_icons/r35d/%s.png' % name).convert('RGBA').resize((size, size), Image.LANCZOS)
    a = im.getchannel('A'); o = Image.new('RGBA', (size + 4, size + 4)); ring = Image.new('RGBA', (size, size), DARK); ring.putalpha(a)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1): o.alpha_composite(ring, (2 + dx, 2 + dy))
    f = Image.new('RGBA', (size, size), col + (255,)); f.putalpha(a); o.alpha_composite(f, (2, 2)); return o


def chip(e, s=CH):
    im = poly(s, s, 3, (47, 109, 181, 245) if e[2] else (184, 52, 58, 245)); ic = icon('n_' + e[1], s, (255, 255, 255)); im.alpha_composite(ic.crop((2, 2, s + 2, s + 2)))
    if e[5] == '+': im.alpha_composite(Image.open(G + 'ui_icons/r35d/n_plus.png').convert('RGBA').resize((s, s), Image.LANCZOS))
    return im


DIG = MONO.getlength('0'); STICK = round(IC + 2 + DIG)   # what stands outside: symbol + one digit
for u in U:   # top of the unit's tag row after the move up
    bx, by, bw, bh = [round(v) for v in u['bar']]; a = BARS.getchannel('A').crop((bx, by - 45, bx + bw, by)).point(lambda v: 255 if v > 100 else 0); u['tags'] = by - 45 + a.getbbox()[1] - UP


def top(u, per):   # first line = the box's top edge; a short body whose last chip line would run into its own tags starts higher, just enough
    n = -(-len(u['eff']) // per); end = round(u['box'][1]) + 1 + len(u['nums']) * PITCH + n * (CH + 1) if n else 0
    return round(u['box'][1]) - max(0, end + 1 - u['tags'])


def left(u, foe):   # x of the symbols and of the first chip (own, foe read) / outer end (foe flip)
    x, y, w, h = u['box']
    return round(x - STICK) if u['side'] == 0 else round(x + w - DIG) if foe == 'read' else round(x + w + STICK)


def marks(im, u, how, foe='read', per=2):   # how: in / out / half · foe side: read = symbol first as on the own side, flip = number first, symbol at the outer end
    d = ImageDraw.Draw(im); x, y, w, h = u['box']; own = u['side'] == 0; y0 = top(u, per) if how == 'half' else round(y)
    for i, q in enumerate(u['nums']):
        tw = IC + 2 + MONO.getlength(q[1]); wide = max(IC + 2 + MONO.getlength(p[1]) for p in u['nums']); cy = y0 + 11 + i * PITCH
        if how == 'in': bx = x if own else x + w - wide
        elif how == 'out': bx = x - wide - 4 if own else x + w + 4
        else: bx = left(u, foe) - (0 if own or foe == 'read' else tw)
        bx = round(bx)
        if not own and foe == 'flip':
            d.text((bx, cy), q[1], font=MONO, fill=HUE[q[0]], anchor='lm', stroke_width=3, stroke_fill=DARK); im.alpha_composite(icon(q[0], IC, HUE[q[0]]), (round(bx + tw - IC) - 2, cy - 12))
        else:
            im.alpha_composite(icon(q[0], IC, HUE[q[0]]), (bx - 2, cy - 12)); d.text((bx + IC + 2, cy), q[1], font=MONO, fill=HUE[q[0]], anchor='lm', stroke_width=3, stroke_fill=DARK)


FLAME = 4   # empty edge of the flame inside its 20 px cell, both sides (picture 4..16)


def chips(im, u, per, foe='read', edge=0):   # next line under burn / shock, first chip right under the symbols · per = chips in one line · edge = moved in so the chip's outer edge = the flame's own edge
    if not u['eff']: return
    y0 = top(u, per) + 1 + len(u['nums']) * PITCH; back = u['side'] == 1 and foe == 'flip'
    for k, e in enumerate(u['eff']):
        c, r = k % per, k // per; px = left(u, foe) + (-edge - CH - c * (CH + 1) if back else edge + c * (CH + 1)); im.alpha_composite(chip(e), (px, y0 + r * (CH + 1)))


def old_chips(im, u):   # round 4: touching the cooldown bar
    bx, by, bw, bh = u['bar']; n = len(u['eff']); x = round(bx + bw / 2 - (n * CH + n - 1) / 2)
    for k, e in enumerate(u['eff']): im.alpha_composite(chip(e), (x + k * (CH + 1), round(by + bh) + 1))


def scene(up=UP): im = clean.copy(); im.alpha_composite(BARS.crop((0, up, W, H))); return im


def solid(u):   # the creature's own pixels on the screen
    m = Image.new('L', (W, H)); s = Image.open(S + 'spr_%d.png' % u['uid']).convert('RGBA').getchannel('A').point(lambda v: 255 if v > 100 else 0)
    x, y, w, h = [round(v) for v in u['box']]; m.paste(s.resize((w, h), Image.NEAREST), (x, y)); return m


def area(m): return m.histogram()[255]


def cover():   # how much of each mark / chip block lies on: its own creature · another creature · a tag or bar
    SOL = {u['uid']: solid(u) for u in U}; T = Image.new('L', (W, H)); T.paste(BARS.getchannel('A').crop((0, UP, W, H)).point(lambda v: 255 if v > 100 else 0), (0, 0)); R = {}
    for name, fn in (('H1', lambda i, u: marks(i, u, 'in')), ('H2', lambda i, u: marks(i, u, 'out')), ('half', lambda i, u: marks(i, u, 'half')), ('half flip', lambda i, u: marks(i, u, 'half', 'flip')),
                     ('K1', lambda i, u: chips(i, u, 9)), ('K2', lambda i, u: chips(i, u, 2)), ('K2 flip', lambda i, u: chips(i, u, 2, 'flip'))):
        for u in U:
            i = Image.new('RGBA', (W, H)); fn(i, u); m = i.getchannel('A').point(lambda v: 255 if v > 100 else 0); n = area(m)
            if not n: continue
            oth = Image.new('L', (W, H))
            for k, s in SOL.items():
                if k != u['uid']: oth = ImageChops.lighter(oth, s)
            R.setdefault(name, []).append((u['id'] + ('' if u['side'] == 0 else "'"), *[round(100 * area(ImageChops.multiply(m, q)) / n) for q in (SOL[u['uid']], oth, T)]))
    for k, v in R.items(): print(k.ljust(10), 'own %d%% · other %d%% · tags %d%%' % tuple(round(sum(q[j] for q in v) / len(v)) for j in (1, 2, 3)), v)


def title(d, x, y, t, s=''):
    d.text((x, y), t, font=TH, fill=GOLD)
    if s: d.text((x + d.textlength(t, font=TH) + 18, y + 7), s, font=THS, fill=(200, 208, 218))


def make(per, foe):
    im = scene()
    for u in U: chips(im, u, per, foe); marks(im, u, 'half', foe, per)
    return im


def sheet(name, rows, crops, k):   # rows of (label, note, picture), every crop side by side, k = enlargement
    ws = [round((c[2] - c[0]) * k) for c in crops]; h = round((crops[0][3] - crops[0][1]) * k)
    o = Image.new('RGB', (sum(ws) + 10 * (len(ws) + 1), len(rows) * (h + 54)), (24, 27, 33)); d = ImageDraw.Draw(o)
    for i, (t, s, im) in enumerate(rows):
        title(d, 14, i * (h + 54) + 4, t, s); x = 10
        for c, w in zip(crops, ws): o.paste(im.crop(c).convert('RGB').resize((w, h), Image.NEAREST if isinstance(k, int) else Image.LANCZOS), (x, i * (h + 54) + 46)); x += w + 10
    o.save(OUT + name, quality=93); print(name, o.size)


print('UP', UP, 'STICK', STICK); cover()
A, B, C = make(9, 'read'), make(2, 'read'), make(2, 'flip')
A.convert('RGB').save(OUT + 's407e-1-line.jpg', quality=93); B.convert('RGB').save(OUT + 's407e-2-pair.jpg', quality=93); C.convert('RGB').save(OUT + 's407e-3-flip.jpg', quality=93)
OLD = scene(0)
for u in U: old_chips(OLD, u); marks(OLD, u, 'in')
own, foe = (240, 500, 900, 905), (1060, 500, 1720, 905)
sheet('s407e-0-chips.jpg', (('รอบก่อน', 'ไฟ/ฟ้าในกรอบ · ชิปใต้หลอด', OLD), ('K1', 'ชิปต่อใต้ไฟ/ฟ้า บรรทัดเดียว', A), ('K2', 'ชิปต่อใต้ไฟ/ฟ้า บรรทัดละ 2', B)), (own, foe), 1.4)
sheet('s407e-0-foe.jpg', (('M1', 'ฝั่งศัตรู: สัญลักษณ์นำหน้าเลข เหมือนฝั่งเรา', B), ('M2', 'ฝั่งศัตรู: กลับด้าน สัญลักษณ์อยู่นอกสุด', C)), ((1060, 500, 1720, 905),), 2)
Z = [scene(0), scene()]
for z in Z:   # foot line check: the row's foot line drawn between the units only
    d = ImageDraw.Draw(z)
    for y, r in ((round(U[0]['foot'][1]), (250, 900)), (round(U[1]['foot'][1]), (250, 900))):
        for x in range(r[0], r[1], 12): d.line([(x, y), (x + 5, y)], fill=(255, 255, 255, 255), width=1)
sheet('s407e-0-foot.jpg', (('เดิม', 'หลอดอยู่ใต้เส้นเท้า', Z[0]), ('ใหม่', 'ขอบล่างหลอดเลือด = เส้นเท้า (เส้นประ)', Z[1])), ((270, 630, 900, 895),), 2)
print('raised', {k: [(u['id'], u['side'], round(u['box'][1]) - top(u, n)) for u in U if round(u['box'][1]) != top(u, n)] for k, n in (('K1', 9), ('K2', 2))})


# round 6 = the owner's picks: K1 one line, chips' outer edge = the flame's own edge · M2 foes fully mirrored
R6 = scene()
for u in U: chips(R6, u, 9, 'flip', FLAME); marks(R6, u, 'half', 'flip', 9)
R6.convert('RGB').save(OUT + 's407e-4-full.jpg', quality=93)
sheet('s407e-4-zoom.jpg', (('ฝั่งเรา', 'ชิปบรรทัดเดียว ขอบซ้าย = ขอบไฟ', R6),), ((240, 505, 890, 900),), 2)
sheet('s407e-4-zoom-foe.jpg', (('ฝั่งศัตรู', 'กลับด้าน ขอบขวาของชิป = ขอบขวาของไฟ', R6),), ((1060, 505, 1710, 900),), 2)
SOL = {u['uid']: solid(u) for u in U}; T = Image.new('L', (W, H)); T.paste(BARS.getchannel('A').crop((0, UP, W, H)).point(lambda v: 255 if v > 100 else 0), (0, 0)); LAY = {}
for u in U:
    for k, fn in (('mark', lambda i: marks(i, u, 'half', 'flip', 9)), ('chip', lambda i: chips(i, u, 9, 'flip', FLAME))):
        i = Image.new('RGBA', (W, H)); fn(i); LAY[u['uid'], k] = i.getchannel('A').point(lambda v: 255 if v > 100 else 0)
for (n, k), m in LAY.items():
    if not area(m): continue
    q = lambda o: round(100 * area(ImageChops.multiply(m, o)) / area(m)); un = [u for u in U if u['uid'] == n][0]
    oth = max([(q(s), i) for i, s in SOL.items() if i != n]); lay = max([(q(l), i) for i, l in LAY.items() if i[0] != n and area(l)])
    print(un['id'], 'foe' if un['side'] else 'own', k, 'box', m.getbbox(), 'own body', q(SOL[n]), 'other body', oth, 'tags', q(T), 'other marks', lay)
