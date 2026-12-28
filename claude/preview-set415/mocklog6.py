# set 415f round 6 (28 Dec): K3 = the cut corners of K1 (top left + bottom right), but the ends fade to nothing like E5. The fade line itself is slanted at the cut corners.
# usage: python -I mocklog6.py <folder with x1/ x4/ pick/> <game root> <out> <game ms of an x4 shot with a burn fall> [try]   (helpers from mocklog5.py, which needs mocklog4 / 3 / 2 / mocklog.py)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mocklog5.py'), encoding='utf-8').read().split("\none = f'x1/")[0])
CUT3, SOFT = 30, 1   # slant of the fade in px (tried 24 32 44: 24 is hard to see, 44 makes the whole end slanted) · top and bottom edge clean like K1 (7 = soft like E5: the cut gets lost)
bar_old, row_old = bar, row5


def bar(w, h, style):   # style 3: E5's colours and 56 px fade; the start of the fade moves inward at the two cut corners
    if style != 3: return bar_old(w, h, style)
    im = Image.new('RGBA', (w, h)); p = im.load(); core, reach = PAD + PW // 2, 150
    for x in range(w):
        left = x < w / 2; d = min(x, w - 1 - x); c = OWN if left else FOE; t = 1 - sm((d - core) / reach) if d > core else 1
        for y in range(h):
            cut = max(0, CUT3 - (y if left else h - 1 - y)); a = sm((d - cut) / PAD) * sm((min(y, h - 1 - y) + 1) / SOFT)
            v = (y - h * .5) / (h * .62); near_ = max(0, 1 - ((d - core) / 74) ** 2 - v * v)
            col = tuple(k + (m - k) * .62 * sm(near_) for k, m in zip(DEEP[c], c)); p[x, y] = tuple(round(n * (1 - t) + k * t) for n, k in zip((10, 14, 22), col)) + (round(208 * a),)
    return im


def row5(r, style):   # style 3 has the same room at the ends as E5
    global EDGE
    old = EDGE; EDGE = PAD if style == 3 else old
    try: return row_old(r, style)
    finally: EDGE = old


one = f'x1/s{T1}.png'; tb = int(sys.argv[4]) if len(sys.argv) > 4 else T4
fb = min(os.listdir(S + 'x4'), key=lambda f: abs(int(f[1:-4]) - tb) if f[0] == 's' else 1e9); tb = int(fb[1:-4]); print('x4 shot', fb)
if len(sys.argv) > 5:   # Claude's own check sheet: slant and edge side by side, real size
    sh = Image.new('RGB', (3 * 560, 2 * 230)); i = 0
    for SOFT in (7, 1):
        for CUT3 in (24, 32, 44):
            b = Image.open(S + one).convert('RGBA'); draw6(b, near(T1), 3); sh.paste(b.crop((680, 0, 1240, 230)).convert('RGB'), (i % 3 * 560, i // 3 * 230)); i += 1
    sh.save(sys.argv[5])
else:
    sheet([(one, near(T1), 0, 'E5 ปลายจาง'), (one, near(T1), 1, 'K1 มุมตัด ปลายคม'), (one, near(T1), 3, 'K3 มุมตัด ปลายจาง')], 'K3-compare.jpg')
    im = Image.open(S + one).convert('RGBA'); print('end y', draw6(im, near(T1), 3)); im.convert('RGB').save(OUT + 'K3.jpg', quality=94, subsampling=0)
    sheet([(one, near(T1), 3, 'x1 ทุกการตี'), ('x4/' + fb, near(tb, big), 3, 'x2 ถึง x4 ตีแรงกับตัวล้ม'), ('x4/' + fb, near(tb, kill), 3, 'x8 ขึ้นไป ตัวล้ม')], 'K3-speed.jpg', ch=640)
