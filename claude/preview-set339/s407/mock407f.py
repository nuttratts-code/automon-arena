# set 407f (round 7): symbol wholly outside the box, ALL digits inside; the rest = round 6 (K1 one line on the flame's edge, M2 foes mirrored). Pictures only.
# usage: python -I mock407f.py <folder of shot407e.gd> <out folder>      (reads the drawing half of mock407e.py next to it)
import os, sys
from PIL import ImageFilter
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

# the lion's 36 meets the shield number of the cannon in front of it: how far down does its block have to go to be 2 px clear of it
lion = [u for u in U if u['id'] == 'PL-1'][0]; hit = ImageChops.multiply(LAY[lion['uid'], 'mark'], T); print('lion on the shield number', hit.getbbox(), area(hit), 'px')
near = T.filter(ImageFilter.MaxFilter(5)); drop = next(k for k in range(40) if not area(ImageChops.multiply(ImageChops.offset(LAY[lion['uid'], 'mark'], 0, k), near))); print('drop', drop)
_top = top
def top(u, per): return _top(u, per) + (drop if u is lion else 0)
R7B = draw(NEW); sheet('s407f-2-lion.jpg', (('ตอนนี้', 'เลข 36 แตะเลขโล่ 1.2K ของตัวหน้า', R7), ('ถ้าหลบ', 'เลื่อนชุดของสิงโตลง %d พิกเซล' % drop, R7B)), ((1500, 640, 1700, 750),), 4)
