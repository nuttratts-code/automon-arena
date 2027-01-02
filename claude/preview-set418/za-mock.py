# set 418za: way 11 (arrow) in full size. Pictures only, nothing in the game, Thai only.
# Run: python za-mock.py [1 2 3 4 5]  -> frames za-<n>.png, then the two sheets za-1-drag and za-2-press (png = full colour, in automon-scratch/s418-food/za/out; jpg = here)
# 1 choosing · 2 just before it counts (z-11 + the button to leave) · 3 two creatures · 4, 5 the same by pressing instead of dragging
# Shots: y/out (418y) and za/out (za-base.gd.txt: Catus alone, Jellight + Firasheep with no line on the floor). Pieces: y-mock.py, z-mock.py.
import importlib.util, os, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('zmock', HERE + 'z-mock.py'); Z = importlib.util.module_from_spec(sp); sp.loader.exec_module(Z); Y, V, S = Z.Y, Z.V, Z.S
OUT = 'D:/GitHub/automon-scratch/s418-food/za/out/'
GOLD_A, SILVER_A = (250, 214, 122), (206, 216, 226)       # arrow on a creature / not on one yet (same meaning as the gold and silver edges, 339ze)
TOP, LOW = 254, 884                                       # under the shop, above the fight button: the box stands in the middle of the two, like the shelf of 418y
ONE, TWO = 410, 552                                       # width of the box: one creature (as in z-11) / a pair (longest pair of names = 464 px)

def base(n, folder=Y.SH):
    im = Image.open(folder + n + '.png').convert('RGBA'); Y.busy(im, 0); Y.dark(im, Z.FIGHT, 34); return im

def box(im, k, w, word, ready, pic=3, pad=24):            # z-11's box with "later" under the main button, 16 px between them as on the plate of 418y
    wide = w > ONE; txt = Y.ITEM[k][2] if wide else (('เมื่อใส่ให้ 1 ตัว', 'ได้พลังโจมตี +15%') if k == 'S8' else Y.ITEM[k][3]); lock = (Y.LOCK,) if wide else Z.LOCK
    ph = pic * 32 + 20; h = pad + ph + 50 + 44 * (len(txt) + len(lock)) + 16 + 80 + 16 + 80 + pad; o = Y.panel(w, h, Y.GOLD)
    g = V.ground(w, pad + ph, Y.ITEM[k][0], w / 2, (pad + ph) / 2, w * .5, ph * .75); m = np.asarray(S.shape(w, h, 27, 3)).astype(int)
    a = np.asarray(g).copy(); f = (np.linspace(1, 0, a.shape[0])[:, None] * 1.6).clip(0, 1); a[..., 3] = np.minimum(a[..., 3] * f, m[:a.shape[0]]); o.alpha_composite(Image.fromarray(a.astype('uint8')))
    y = pad + ph + 25; Y.name_line(o, 26, y, k); y += 49
    for t, c in [(t, S.INK) for t in txt] + [(t, S.MUTE) for t in lock]: S.text(o, 26, y, Y.fit(t, V.W_SUB, w - 44), V.W_SUB, c); y += 44
    o.alpha_composite(Y.btn(word, w - 48, 'main' if ready else 'wait'), (24, h - pad - 176)); o.alpha_composite(Y.btn('ไว้ทีหลัง', w - 48, 'quiet'), (24, h - pad - 80))
    x, top = 1893 - w, (TOP + LOW - h) // 2; im.alpha_composite(o, (x, top)); c = (x + w / 2, top + pad / 2 + 6 + ph / 2)
    print('  box', k, (x, top, x + w, top + h), 'gap to the shop and to the fight button', top - TOP, LOW - top - h); return c

def arrow(im, P, col, n=160):                             # the arrow of z-11: 12 px at the tail, 26 at the head, dark line of 5 round it
    P = [np.array(p, float) for p in P]; t = np.linspace(0, 1, n)[:, None]; c = (1 - t) ** 3 * P[0] + 3 * (1 - t) ** 2 * t * P[1] + 3 * (1 - t) * t * t * P[2] + t ** 3 * P[3]
    d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; q = np.stack([-d[:, 1], d[:, 0]], 1); k = 3; e, u, v = c[-1], d[-1], q[-1]; wd = np.linspace(6, 13, n)[:, None]; H = 860
    for g, rgb in ((5, (24, 18, 10)), (0, col)):
        m = Image.new('L', (im.width * k, H * k)); r = ImageDraw.Draw(m); r.polygon([tuple(p) for p in np.concatenate([c + q * (wd + g), (c - q * (wd + g))[::-1]]) * k], fill=255)
        r.polygon([tuple(p * k) for p in (e + u * (46 + g * 1.6), e + v * (34 + g * 1.4) - u * (8 + g), e - v * (34 + g * 1.4) - u * (8 + g))], fill=255)
        l = Image.new('RGBA', (im.width, H), rgb + (255,)); l.putalpha(m.resize((im.width, H), 3)); im.alpha_composite(l)
    p = e + u * 46; print('  arrow point', p.round().tolist(), 'highest', round(float((c[:, 1] - wd[:, 0]).min()) - 5)); return p

def item(im, k, c): V.put(im, V.pic(k, 3), *c)            # over the tail of the arrow

def press(im, x, y):                                      # a ring round the tip of the mouse = pressed here (only for the picture)
    k = 4; r = 30; o = Image.new('RGBA', (2 * r * k, 2 * r * k)); d = ImageDraw.Draw(o)
    for a, col, w in ((0, (12, 16, 22, 210), 9), (2, (255, 255, 255, 255), 5)): d.ellipse([a * k, a * k, (2 * r - a) * k - 1, (2 * r - a) * k - 1], outline=col, width=w * k)
    im.alpha_composite(o.resize((2 * r, 2 * r), 3), (x - r, y - r)); Y.cursor(im, x, y)

def f1():
    im = base('y-can'); c = box(im, 'S8', ONE, 'เลือกตัว', 0); p = arrow(im, ((c[0] - 46, c[1] - 8), (1560, 268), (1392, 300), (1352, 556)), SILVER_A); item(im, 'S8', c); Y.cursor(im, round(p[0]), round(p[1]) - 4); return im

def f2():
    im = base('y-ph'); c = box(im, 'S8', ONE, 'ใส่ให้ Phoecock', 1); arrow(im, ((c[0] - 46, c[1] - 8), (1540, 286), (1360, 296), (1262, 432)), GOLD_A); item(im, 'S8', c); return im

def f3():
    im = base('y-pair3', OUT)                             # the second arrow goes over the heads: the low way covered the numbers of Firasheep
    c = box(im, 'X7', TWO, 'ใส่ให้ Jellight คู่ Firasheep', 1)
    arrow(im, ((1035, 563), (1040, 250), (860, 250), (742, 372)), GOLD_A); arrow(im, ((c[0] - 46, c[1] - 4), (1300, 292), (1354, 590), (1196, 650)), GOLD_A); item(im, 'X7', c); return im

def f4():
    im = base('y-can'); c = box(im, 'S8', ONE, 'เลือกตัว', 0); item(im, 'S8', c); press(im, 392, 668); return im

def f5():
    im = base('y-ct', OUT); c = box(im, 'S8', ONE, 'ใส่ให้ Catus', 1); arrow(im, ((c[0] - 46, c[1] - 8), (1400, 260), (470, 215), (440, 530)), GOLD_A); item(im, 'S8', c); Y.cursor(im, 392, 668); return im

F = {1: (f1, 'กำลังเลือกตัว', 'ลูกศรยังไม่ถึงตัวไหนจึงเป็นสีเงิน ปุ่มใส่ยังกดไม่ได้'), 2: (f2, 'ชี้ที่ตัวแล้ว', 'ลูกศรเป็นสีทอง ชี้ตัวอื่นแทนได้จนกว่าจะกดปุ่ม ใส่ให้ Phoecock'),
     3: (f3, 'เป้าเล็ง', 'ลูกศรแรกไปหาตัวที่ใส่ ลูกศรที่สองออกจากตัวนั้นไปหาตัวคู่'), 4: (f4, 'กดที่ตัว', 'กดครั้งเดียวแทนการลาก ก่อนกดยังไม่มีลูกศร'),
     5: (f5, 'ลูกศรไปหาเอง', 'กดตัวอื่นแล้วลูกศรย้ายตาม ส่วนเป้าเล็งกดตัวที่ใส่ก่อน แล้วกดตัวคู่')}

def sheet(ns, name):
    fr = [Image.open(OUT + 'za-%d.png' % n).convert('RGBA') for n in ns]; w, h = fr[0].size; o = Image.new('RGBA', (w, len(ns) * (h + 84)), (18, 23, 30, 255))
    for i, n in enumerate(ns): V.title(o, 24, i * (h + 84) + 14, '%d %s' % (i + 1, F[n][1]), F[n][2]); o.alpha_composite(fr[i], (0, i * (h + 84) + 84))
    o = o.convert('RGB'); o.save(OUT + name + '.png', compress_level=6); o.save(HERE + name + '.jpg', quality=88); print(name, o.size, os.path.getsize(OUT + name + '.png') // 1024, 'KB')

if __name__ == '__main__':
    a = [int(x) for x in sys.argv[1:] if x.isdigit()]
    for n in a or F: print('frame', n); F[n][0]().convert('RGB').save(OUT + 'za-%d.png' % n, compress_level=1)
    if not a or 'sheet' in sys.argv: sheet((1, 2, 3), 'za-1-drag'); sheet((4, 5), 'za-2-press')
