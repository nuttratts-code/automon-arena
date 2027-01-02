# set 418y: three ways to give an item to a creature. Pictures only, nothing in the game. Thai only.
# Run: python y-mock.py [1|2|3]  -> y-1-press.png, y-2-drag.png, y-3-map.png (three frames each, real pixels of 1920 x 1061)
# Shots = the sample game itself (y-base*.gd.txt): automon-scratch/s418-food/y/out. y-* = with the shop, n-* = shop taken away, n-plate = its empty plate.
# The light-blue and gold rings and the line on the floor are the real ones of the stage. Rule (owner, 418y A1 B1 C1): an item is locked once given.
import importlib.util, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('wmock', HERE + 'w-mock.py'); W = importlib.util.module_from_spec(sp); sp.loader.exec_module(W); V, S = W.V, W.S
SH = 'D:/GitHub/automon-scratch/s418-food/y/out/'; PICS = 'D:/GitHub/automon-scratch/s418-food/x/out/pic-%s.png'
shot = lambda n: Image.open(SH + n + '.png').convert('RGBA')
GOLD, SILVER = (218, 174, 88), (122, 134, 146)
FT = {'PH': (1169, 383), 'JL': (1035, 572), 'FS': (643, 368)}        # middle of the ring, top of the creature
ITEM = {'S8': (0, 'ขวาน', ['เมื่อใส่ให้ 1 ตัว ได้พลังโจมตี +15%'], ['เมื่อใส่ให้ 1 ตัว ได้พลังโจมตี', '+15%']),
        'D4': (1, 'ว่าว', [], []),
        'X7': (2, 'เป้าเล็ง', ['เมื่อใส่ให้ 1 ตัว ถ้าตีโดน คู่ที่เลือก', 'ตีเป้าหมายเดียวกันอีก 1 ฮิต แรง 100%'], ['เมื่อใส่ให้ 1 ตัว ถ้าตีโดน', 'คู่ที่เลือกตีเป้าหมายเดียวกัน', 'อีก 1 ฮิต แรง 100%'])}
LOCK = 'ใส่แล้วย้ายไม่ได้จนกว่าจะขายตัวนั้น'; LOCK2 = 'ใส่แล้วย้ายไม่ได้จนกว่าจะขาย'
BF = S.font('IBMPlexSansThai-SemiBold', 32)

def fit(s, f, w):
    n = f.getlength(s); assert n <= w, ('TOO LONG', s, n, w); return s

# ---------- pieces ----------
PX, PY, PW, PH_ = 138, 24, 1647, 230
PLATE = shot('n-plate').crop((PX, PY, PX + PW, PY + PH_))
def nine(im, w, h, e):                                    # corners stay, edges and middle stretch
    o = Image.new('RGBA', (w, h)); a, b = im.size
    for x0, x1, u0, u1 in ((0, e, 0, e), (e, a - e, e, w - e), (a - e, a, w - e, w)):
        for y0, y1, v0, v1 in ((0, e, 0, e), (e, b - e, e, h - e), (b - e, b, h - e, h)):
            o.paste(im.crop((x0, y0, x1, y1)).resize((u1 - u0, v1 - v0), 3), (u0, v0))
    return o
def panel(w, h, line=None):                               # the plate of the shop in any size; line = colour of its edge
    o = nine(PLATE, w, h, 40); o.putalpha(S.shape(w, h, 27))
    if line: o = edge(o, line, 27, 2)
    return o
def edge(im, col, cut, t=3):                              # an even line all round
    w, h = im.size; a = np.asarray(S.shape(w, h, cut)).astype(int); b = np.asarray(S.shape(w, h, cut, t)).astype(int)
    l = Image.new('RGBA', (w, h), col + (255,)); l.putalpha(Image.fromarray((a - b).clip(0, 255).astype('uint8'))); im = im.copy(); im.alpha_composite(l); return im
def blank(c, x0):                                         # a real button without its word
    w = np.asarray(c).copy(); t = np.linspace(0, 1, w.shape[1] - 2 * x0)[None, :, None]; w[:, x0:-x0] = w[:, x0 - 1:x0] * (1 - t) + w[:, -x0:][:, :1] * t; return Image.fromarray(w)
Q_BTN = blank(V.BACK, 20)
BLUE = np.asarray(shot('y-rest').crop((1600, 898, 1612, 1024)).convert('RGB')).mean(axis=1)   # the fight button, top to bottom: the one main button of the page
def btn(word, w, kind, h=80):                             # main = the blue and gold of the fight button · quiet = กลับ / ปิด of the window · wait = nothing to press yet
    if kind == 'wait':
        o = Image.new('RGBA', (w, h), (14, 19, 26, 255)); o.putalpha(S.shape(w, h, 14)); o = edge(o, SILVER, 14, 2); col = S.MUTE
    elif kind == 'main':
        a = np.stack([np.interp(np.linspace(0, len(BLUE) - 1, h), np.arange(len(BLUE)), BLUE[:, c]) for c in range(3)], 1); o = Image.fromarray(np.repeat(a[:, None, :], w, 1).astype('uint8')).convert('RGBA')
        o.putalpha(S.shape(w, h, 14)); o = edge(o, GOLD, 14, 4); col = S.INK
    else: o = nine(Q_BTN, w, h, 20); col = S.INK
    fit(word, BF, w - 40); S.text(o, w // 2, h // 2, word, BF, col, 'mm'); return o
def dark(im, box, cut, k=0.42):                           # cannot be pressed now
    c = im.crop(box); d = Image.fromarray((np.asarray(c) * np.array([k, k, k, 1])).astype('uint8')); im.paste(d, box[:2], S.shape(c.width, c.height, cut))
def faint(im, box, k=0.45):                               # white icons and words without a plate: only their own px
    c = np.asarray(im.crop(box)).astype(float); m = ((c[..., :3].min(-1) - 95) / 70).clip(0, 1); m = np.asarray(Image.fromarray((m * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3))).astype(float)[..., None] / 255
    c[..., :3] = c[..., :3] * (1 - m * (1 - k)); im.paste(Image.fromarray(c.astype('uint8')), box[:2])
def floating(o, k, cx, bottom, n=3):                      # the item itself, whole dots, a soft shadow so it stands off the picture
    p = V.pic(k, n); x, y = round(cx - p.width / 2), bottom - p.height
    s = Image.new('RGBA', o.size); s.paste((0, 0, 0, 190), (x, y + 6), p.getchannel('A')); o.alpha_composite(s.filter(ImageFilter.GaussianBlur(7))); o.alpha_composite(p, (x, y))
def cursor(o, x, y):                                      # arrow of the mouse
    p = [(0, 0), (0, 44), (10, 35), (17, 51), (25, 47), (18, 32), (32, 32)]; s = 4; c = Image.new('RGBA', (48 * s, 64 * s)); d = ImageDraw.Draw(c); q = [((a + 4) * s, (b + 4) * s) for a, b in p]
    d.polygon(q, fill=(255, 255, 255, 255)); d.line(q + [q[0], q[1]], fill=(12, 16, 22, 255), width=3 * s, joint='curve'); o.alpha_composite(c.resize((48, 64), 3), (x - 4, y - 4))
def busy(im, all_=True):                                  # bench never takes an item; way 1 is a mode of its own, so the other buttons rest too
    dark(im, (859, 842, 1058, 1016), 14); faint(im, (900, 1018, 1020, 1056), 0.68)
    if all_:
        dark(im, (1543, 884, 1894, 1038), 34)
        for b in ((34, 32, 86, 82), (34, 114, 102, 168), (34, 200, 86, 250)): faint(im, b, 0.5)
def name_line(o, x, y, k, f=V.W_NAME, g=V.W_WORD):
    r, nm = ITEM[k][:2]; S.text(o, x, y, nm, f, S.INK); S.text(o, x + f.getlength(nm) + 20, y + 3, S.WORD[r], g, S.WCOL[r])

# ---------- way 1: press the item, then press the creature ----------
def plate1(k, word, ready):
    r, _, txt, _ = ITEM[k]; o = PLATE.copy(); o.putalpha(S.shape(PW, PH_, 27)); g = Image.new('RGBA', o.size); g.paste(V.fade(1150, PH_, r, 130, 115, 158, 190, 200, 1000), (0, 0))
    g.putalpha(Image.fromarray(np.minimum(np.asarray(g)[..., 3], np.asarray(S.shape(PW, PH_, 27, 4))))); o.alpha_composite(g); bare = o.copy()
    V.put(o, V.pic(k, 5), 130, PH_ / 2); bw = 500; n = len(txt); y = PH_ / 2 - (54 + 46 * n) / 2
    name_line(o, 280, y, k); wide = PW - 36 - bw - 40 - 280
    for i, t in enumerate(txt): S.text(o, 280, y + 56 + 46 * i, fit(t, V.W_TEXT, wide), V.W_TEXT, S.INK)
    yl = y + 56 + 46 * n; S.text(o, 280, yl, fit(LOCK, V.W_SUB, wide), V.W_SUB, S.MUTE)
    print('way 1', k, 'lock line contrast %.1f' % W.contrast(bare, S.MUTE, (280, yl - 18, 280 + V.W_SUB.getlength(LOCK), yl + 18)), 'bottom', yl + 20)
    top = (PH_ - 2 * 80 - 16) // 2; o.alpha_composite(btn(word, bw, 'main' if ready else 'wait'), (PW - 36 - bw, top)); o.alpha_composite(btn('ไว้ทีหลัง', bw, 'quiet'), (PW - 36 - bw, top + 96)); return o
def way1():
    a = shot('n-can'); busy(a); a.alpha_composite(plate1('S8', 'เลือกตัว', 0), (PX, PY))
    b = shot('n-ph'); busy(b); b.alpha_composite(plate1('S8', 'ใส่ให้ Phoecock', 1), (PX, PY)); floating(b, 'S8', FT['PH'][0], FT['PH'][1] - 10)
    c = shot('n-pair2'); busy(c); c.alpha_composite(plate1('X7', 'ใส่ให้ Jellight คู่ Firasheep', 1), (PX, PY)); floating(c, 'X7', FT['JL'][0], FT['JL'][1] - 10)
    return [(a, 'เลือกตัว', 'ตัวที่ใส่ได้มีวงสีฟ้า แผ่นไอเทมมาแทนร้านค้า'), (b, 'กดตัวแล้ว', 'ยังไม่นับจนกว่าจะกดปุ่ม ใส่ให้ Phoecock กดตัวอื่นเพื่อเปลี่ยนได้'), (c, 'เป้าเล็ง', 'กดตัวที่ใส่ก่อน แล้วกดตัวคู่ เส้นบนพื้นบอกว่าใครคู่กัน')]

# ---------- way 2: drag onto the creature ----------
TILE, GAP = 128, 14
SW, SH_ = 190, 24 + 46 + 12 + 3 * TILE + 2 * GAP + 24; SX, SY = 1893 - SW, (254 + 884 - SH_) // 2
def tile(w, h, r, lit=True, line=GOLD, t=3):
    g = V.ground(w, h, r, w / 2, h / 2, w * .52, h * .5) if lit else Image.new('RGBA', (w, h), (13, 18, 25, 255)); g.putalpha(S.shape(w, h, 14)); return edge(g, line, 14, t)
def shelf(im, gone=None):
    o = panel(SW, SH_); S.text(o, SW // 2, 24 + 23, fit('ยังไม่ได้ใส่', V.W_SUB, SW - 24), V.W_SUB, S.INK, 'mm')
    for i, k in enumerate(('S8', 'D4', 'X7')):
        y = 24 + 46 + 12 + i * (TILE + GAP); x = (SW - TILE) // 2
        if k == gone: o.alpha_composite(tile(TILE, TILE, 0, False, SILVER, 2), (x, y)); continue
        o.alpha_composite(tile(TILE, TILE, ITEM[k][0]), (x, y)); V.put(o, V.pic(k, 3), SW / 2, y + TILE / 2)
    im.alpha_composite(o, (SX, SY))
def info(im, k, extra=None):                              # what is being dragged: words only, nothing to press, so a silver edge
    txt = ITEM[k][3]; rows = len(txt) + 2 + (1 if extra else 0); w, h = 410, 22 + 52 + 44 * rows + 22; o = panel(w, h, SILVER); name_line(o, 24, 22 + 26, k)
    y = 22 + 52 + 24
    for t in txt: S.text(o, 24, y, fit(t, V.W_SUB, w - 40), V.W_SUB, S.INK); y += 44
    for t in ('ใส่แล้วย้ายไม่ได้', 'จนกว่าจะขายตัวนั้น'): S.text(o, 24, y, t, V.W_SUB, S.MUTE); y += 44
    if extra: S.text(o, 24, y, extra, V.W_WORD, S.INK)
    im.alpha_composite(o, (SX - 14 - w, SY))
def way2():
    a = shot('y-rest'); shelf(a)
    b = shot('y-ph'); busy(b, 0); shelf(b, 'S8'); info(b, 'S8'); floating(b, 'S8', FT['PH'][0], FT['PH'][1] - 10); cursor(b, 1160, 440)   # held above the pointer: the creature under it stays in sight
    c = shot('y-pair2'); busy(c, 0); shelf(c, 'X7'); info(c, 'X7', 'เลือกตัวคู่'); floating(c, 'X7', FT['JL'][0], FT['JL'][1] - 10); cursor(c, 668, 470)
    return [(a, 'ก่อนลาก', 'ไอเทมที่ยังไม่ได้ใส่รออยู่บนชั้นทางขวา ใส่ครบแล้วชั้นหายไป'), (b, 'กำลังลาก', 'ปล่อยเมาส์บนตัวไหนนับทันที ไม่มีปุ่มถามซ้ำ'), (c, 'เป้าเล็ง', 'วางบนตัวที่ใส่แล้ว ลากเส้นต่อไปหาตัวคู่')]

# ---------- way 3: a map of the six places in the window ----------
MAP = [['PL-1', 'PT-2', 'PL-7'], ['WY-1', None, 'SF-7']]  # upper lane, lower lane · back, middle, front
TW, TH = 156, 126
def behind():                                             # the page under a window, as dark as the game makes it (fit on a real shot with a window)
    a = shot('y-rest').convert('RGB'); w = Image.open('D:/GitHub/automon-scratch/s418-food/x/out/x-one-X7.png').convert('RGB'); b = (1600, 560, 1900, 850); x, y = (np.asarray(i.crop(b)).astype(float) for i in (a, w))
    o = np.asarray(a).astype(float); k = [np.polyfit(x[..., c].ravel(), y[..., c].ravel(), 1) for c in range(3)]; print('behind the window', [tuple(round(float(v), 2) for v in q) for q in k])
    return Image.fromarray(np.stack([o[..., c] * k[c][0] + k[c][1] for c in range(3)], -1).clip(0, 255).astype('uint8')).convert('RGBA')
BACK3 = behind()
def window3(k, word, ready, picked, wearer=None):
    r, _, _, _ = ITEM[k]; txt = ITEM[k][2]; B = 196; h = B + 24 + 2 * TH + 12 + 50 + 20; o = V.window(h)
    V.inside(o, V.fade(V.WW, B, r, 130, 100, 158, 190, 200, 1150), h)
    l = V.fade(V.WW, 3, r, 0, 0, 1, 1, 300, 1230); c = S.LINE[r]; l = Image.composite(Image.new('RGBA', l.size, c + (255,)), Image.new('RGBA', l.size, c + (0,)), l.getchannel('A')); V.inside(o, l, h, (0, B))
    V.put(o, V.pic(k, 5), 130, B / 2 + 2); name_line(o, 280, 78, k); S.text(o, 280, 134, 'ตัวเดียว', V.W_SUB, S.MUTE)
    y0 = B + 24
    for a, line in enumerate(MAP):
        for b, u in enumerate(line):
            x, y = 30 + b * (TW + 12), y0 + a * (TH + 12)
            if u is None: o.alpha_composite(tile(TW, TH, 0, False, (62, 72, 82), 2), (x, y)); continue
            o.alpha_composite(tile(TW, TH, 2, u in picked, GOLD, 4 if u in picked else 2), (x, y))
            p = Image.open(PICS % u).convert('RGBA'); p = p.resize((p.width * 3, p.height * 3), 0); o.alpha_composite(p, (x + (TW - p.width) // 2, y + TH - 7 - p.height))
            if u == wearer: q = V.pic(k, 1); o.alpha_composite(q, (x + TW - q.width - 8, y + 8))
    for b, t in enumerate(('หลัง', 'กลาง', 'หน้า')): S.text(o, 30 + b * (TW + 12) + TW // 2, y0 + 2 * TH + 12 + 26, t, V.W_SUB, S.MUTE, 'mm')
    x = 30 + 3 * TW + 24 + 40; y = y0 + 22; wide = V.WW - x - 30
    for t in txt: S.text(o, x, y, fit(t, V.W_TEXT, wide), V.W_TEXT, S.INK); y += 46
    S.text(o, x, y + 6, fit(LOCK, V.W_SUB, wide), V.W_SUB, S.MUTE)
    bw = 480; by = y0 + 2 * TH + 12 - 80; bk = btn('กลับ', 130, 'quiet'); m = btn(word, bw, 'main' if ready else 'wait')
    o.alpha_composite(m, (V.WW - 30 - bw, by)); o.alpha_composite(bk, (V.WW - 30 - bw - 18 - 130, by)); assert V.WW - 30 - bw - 148 > x - 1, 'buttons over the map'
    im = BACK3.copy(); im.alpha_composite(o, (V.WX, 529 - h // 2)); return im
def way3():
    return [(window3('S8', 'เลือกตัว', 0, ()), 'เลือกตัว', 'ช่องวางเหมือนบนสนาม ช่องว่างกดไม่ได้'), (window3('S8', 'ใส่ให้ Phoecock', 1, ('PL-7',)), 'กดตัวแล้ว', 'ยังไม่นับจนกว่าจะกดปุ่ม ใส่ให้ Phoecock'),
            (window3('X7', 'ใส่ให้ Jellight คู่ Firasheep', 1, ('SF-7', 'PL-1'), 'SF-7'), 'เป้าเล็ง', 'รูปไอเทมเล็กอยู่ที่ตัวที่ใส่ อีกช่องคือตัวคู่')]

def sheet(fr, name):
    w, h = fr[0][0].size; o = Image.new('RGBA', (w, 3 * (h + 84)), (18, 23, 30, 255))
    for i, (im, a, b) in enumerate(fr): V.title(o, 24, i * (h + 84) + 14, '%d %s' % (i + 1, a), b); o.alpha_composite(im, (0, i * (h + 84) + 84))
    o.convert('RGB').save(HERE + name, optimize=True); print(name, o.size, os.path.getsize(HERE + name) // 1024, 'KB')
    o.convert('RGB').resize((w // 2, o.height // 2), 3).save(SH + 'half-' + name)

def longest():                                            # the widest pair of names on the button
    import json
    n = sorted(set(json.load(open(S.G + 'unit_shadows.json', encoding='utf8'))['names'].values()), key=BF.getlength)[-2:]
    if n: t = 'ใส่ให้ %s คู่ %s' % tuple(n); print('longest button', t, round(BF.getlength(t)), 'of 460 and 440')

if __name__ == '__main__':
    if sys.argv[1:] == ['names']: longest(); sys.exit()
    for n, (f, s) in {'1': (way1, 'y-1-press.png'), '2': (way2, 'y-2-drag.png'), '3': (way3, 'y-3-map.png')}.items():
        if len(sys.argv) < 2 or n in sys.argv[1:]: sheet(f(), s)
