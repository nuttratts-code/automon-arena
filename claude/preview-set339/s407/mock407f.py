# set 407f (rounds 7 - 9): symbol wholly outside the box, ALL digits inside; the rest = round 6 (K1 one line on the flame's edge, M2 foes mirrored). Pictures only.
# usage: python -I mock407f.py <folder of shot407e.gd> <out folder>      (reads the drawing half of mock407e.py next to it)
import os, sys
SRC = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mock407e.py'), encoding='utf-8').read()
exec(compile(SRC[:SRC.index("print('UP', UP")], 'mock407e.py', 'exec'))   # everything above its first output line = functions + data

OLDSTICK, NEW = STICK, IC + 2   # round 6: symbol + one digit outside · round 7: the symbol alone


def draw(stick):
    global STICK
    STICK = stick; im = scene()
    for u in U: chips(im, u, 9, 'flip', FLAME); marks(im, u, 'half', 'flip', 9)
    return im


R6, R7 = draw(OLDSTICK), draw(NEW)   # STICK stays = NEW from here on
BOX = R7.copy(); d = ImageDraw.Draw(BOX)   # check picture: the creature's back edge as a dashed line
for u in U:
    x, y, w, h = u['box']; ex = round(x if u['side'] == 0 else x + w)
    for yy in range(round(y) - 14, round(y + h), 8): d.line([(ex, yy), (ex, yy + 3)], fill=(255, 255, 255, 255), width=1)
R7.convert('RGB').save(OUT + 's407f-1-full.jpg', quality=93)
own, foe = (240, 505, 890, 900), (1060, 505, 1710, 900)
sheet('s407f-1-zoom.jpg', (('ฝั่งเรา', 'ไฟ/สายฟ้าอยู่นอกกรอบ · เลขอยู่ในกรอบ', R7),), (own,), 2)
sheet('s407f-1-zoom-foe.jpg', (('ฝั่งศัตรู', 'กลับด้าน · ไฟ/สายฟ้าอยู่นอกกรอบ · เลขอยู่ในกรอบ', R7),), (foe,), 2)
sheet('s407f-0-compare.jpg', (('รอบก่อน', 'เลขตัวแรกอยู่นอกกรอบ', R6), ('รอบนี้', 'เลขอยู่ในกรอบทั้งหมด · เส้นประ = ขอบกรอบตัว', BOX)), (own, foe), 1.4)

bw = lambda im: im.getchannel('A').point(lambda v: 255 if v > 100 else 0)
AREA = (200, 440, 1760, 920)   # the units' part of the screen, the check looks at nothing else
SOL = {u['uid']: solid(u).crop(AREA) for u in U}; T = Image.new('L', (W, H)); T.paste(bw(BARS).crop((0, UP, W, H)), (0, 0)); T = T.crop(AREA); LAY = {}


def parts(u):   # symbols, digits and chips as separate masks
    i = Image.new('RGBA', (W, H)); marks(i, u, 'half', 'flip', 9); m = bw(i); x, y, w, h = u['box']; own = u['side'] == 0
    e = round(x) - (STICK - IC - 2) if own else round(x + w) + (STICK - IC - 2)   # line between symbol and digits
    a, b = m.copy(), m.copy(); a.paste(0, (e, 0, W, H) if own else (0, 0, e, H)); b.paste(0, (0, 0, e, H) if own else (e, 0, W, H))
    c = Image.new('RGBA', (W, H)); chips(c, u, 9, 'flip', FLAME); return {k: v.crop(AREA) for k, v in {'symbol': a, 'digits': b, 'mark': m, 'chip': bw(c)}.items()}


def cols(im, u, hue):   # columns that carry the plain colour (no outline)
    x0, y0, x1, y1 = im.getbbox(); p = im.load(); return [x for x in range(x0, x1) if any(p[x, y][3] > 200 and all(abs(p[x, y][k] - hue[k]) < 40 for k in range(3)) for y in range(y0, y1))]


for st, name in ((NEW, 'round 7'),):
    STICK = st; LAY = {(u['uid'], k): m for u in U for k, m in parts(u).items()}; print('==', name, 'STICK', STICK)
    for u in U:
        n = u['uid']; r = []
        for k in ('symbol', 'digits', 'chip'):
            m = LAY[n, k]
            if not area(m): continue
            q = lambda o: round(100 * area(ImageChops.multiply(m, o)) / area(m))
            r.append('%s x%d..%d body %d%% other %d%% tags %d%% marks %d%%' % (k, m.getbbox()[0] + AREA[0], m.getbbox()[2] + AREA[0], q(SOL[n]), max(q(s) for i, s in SOL.items() if i != n), q(T), max([q(l) for (i, kk), l in LAY.items() if i != n and kk in ('mark', 'chip')])))
        x, y, w, h = u['box']; print(u['id'], 'foe' if u['side'] else 'own', 'edge', round(x + w if u['side'] else x), 'raised', round(y) - top(u, 9), '|', ' · '.join(r))
for u in U:   # each number alone: where its coloured digits start / end against the box's edge
    for q in u['nums']:
        i = Image.new('RGBA', (W, H)); v = dict(u, nums=[q]); marks(i, v, 'half', 'flip', 9); c = cols(i, u, HUE[q[0]]); x, y, w, h = u['box']; e = round(x + w if u['side'] else x)
        gap = [k for k in range(len(c) - 1) if c[k + 1] - c[k] > 3]; s = c[:gap[0] + 1] if u['side'] == 0 else c[gap[-1] + 1:]; g = c[gap[0] + 1:] if u['side'] == 0 else c[:gap[-1] + 1]
        print(u['id'], 'foe' if u['side'] else 'own', q[0], q[1], 'edge', e, 'symbol', s[0], s[-1], 'digits', g[0], g[-1], 'OK' if (s[-1] < e <= g[0] if u['side'] == 0 else g[-1] < e <= s[0]) else 'CROSSES')


# round 8: the front row (lower on the screen) starts its marks at the middle line between the two rows, the back row stays as round 7
def low(u): return u['foot'][1] > 780   # front row = the lower foot line
def span(u): bx, by, bw, bh = [round(v) for v in u['bar']]; q = bw_bars.crop((bx - 20, by - 45, bx + bw + 60, by + 60)).getbbox(); return by - 45 + q[1] - UP, by - 45 + q[3] - UP
bw_bars = bw(BARS); LINE = round((max(span(u)[1] for u in U if not low(u)) + min(span(u)[0] for u in U if low(u))) / 2)   # middle of the free gap: back row's bars end .. front row's tags start
print('gap', max(span(u)[1] for u in U if not low(u)), min(span(u)[0] for u in U if low(u)), 'LINE', LINE)
_top = top
def top(u, per): return LINE if low(u) else _top(u, per)
R8 = draw(NEW); G8 = R8.copy(); d = ImageDraw.Draw(G8)
for x in range(200, 1760, 14): d.line([(x, LINE), (x + 6, LINE)], fill=(255, 255, 255, 255), width=1)
R8.convert('RGB').save(OUT + 's407f-3-full.jpg', quality=93)
sheet('s407f-3-zoom.jpg', (('ฝั่งเรา', 'แถวล่างเริ่มจากเส้นกลาง', R8),), (own,), 2)
sheet('s407f-3-zoom-foe.jpg', (('ฝั่งศัตรู', 'แถวล่างเริ่มจากเส้นกลาง', R8),), (foe,), 2)
sheet('s407f-3-compare.jpg', (('รอบก่อน', 'แถวล่างเริ่มจากหัวของตัวเอง', R7), ('รอบนี้', 'แถวล่างเริ่มจากเส้นกลางระหว่างสองแถว (เส้นประ ไม่โชว์ในเกม)', G8)), (own, foe), 1.4)

# round 9: the middle line = the owner's red line (measured on the owner's picture: y 694 = 9 px under the back row's bars) · a front-row body shorter than the line keeps its own top edge
RED = 694
def top(u, per): return max(RED, _top(u, per)) if low(u) else _top(u, per)
R9 = draw(NEW); G9 = R9.copy(); d = ImageDraw.Draw(G9); d.line([(200, RED), (1760, RED)], fill=(230, 30, 40, 255), width=2)
R9.convert('RGB').save(OUT + 's407f-4-full.jpg', quality=93)
sheet('s407f-4-zoom.jpg', (('ฝั่งเรา', 'แถวล่างเริ่มจากเส้นแดง · ตัวเตี้ยยึดขอบบนของตัวเอง', R9),), (own,), 2)
sheet('s407f-4-zoom-foe.jpg', (('ฝั่งศัตรู', 'แถวล่างเริ่มจากเส้นแดง', R9),), (foe,), 2)
sheet('s407f-4-compare.jpg', (('รอบก่อน', 'เส้นกลางเดิม (เส้นประ)', G8), ('รอบนี้', 'เส้นแดงของคุณ (ไม่โชว์ในเกม) · ตัวเตี้ยยึดขอบบนของตัวเอง', G9)), (own, foe), 1.4)
for u in U:
    if low(u): print(u['id'], 'foe' if u['side'] else 'own', 'box top', round(u['box'][1]), '-> starts', top(u, 9), 'line' if top(u, 9) == RED else 'own top')
LAY = {(u['uid'], k): m for u in U for k, m in parts(u).items()}
for u in U:
    if not low(u): continue
    for k in ('symbol', 'digits', 'chip'):
        m = LAY[u['uid'], k]
        if not area(m): continue
        q = lambda o: round(100 * area(ImageChops.multiply(m, o)) / area(m)); b = m.getbbox()
        print(u['id'], 'foe' if u['side'] else 'own', k, 'x', b[0] + AREA[0], b[2] + AREA[0], 'y', b[1] + AREA[1], b[3] + AREA[1], 'body', q(SOL[u['uid']]), 'other', max(q(v) for i, v in SOL.items() if i != u['uid']), 'tags', q(T), 'marks', max(q(l) for (i, kk), l in LAY.items() if i != u['uid'] and kk in ('mark', 'chip')))
