# set 418z: eight MORE ways to give an item, one frame each ("just before it counts", axe for Phoecock). Pictures only, Thai only.
# Run: python z-mock.py [4 5 ...]  -> frames in automon-scratch/s418-food/z/out/z-<n>.png, then the sheet z-ways.png (no number = all).
# Numbers go on from the three of 418y (1 press, 2 drag, 3 map). Pieces and shots: y-mock.py. Rings are the real 3D ones of the stage.
import importlib.util, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('ymock', HERE + 'y-mock.py'); Y = importlib.util.module_from_spec(sp); sp.loader.exec_module(Y); V, S = Y.V, Y.S
OUT = 'D:/GitHub/automon-scratch/s418-food/z/out/'; os.makedirs(OUT, exist_ok=True)
GOLD, SILVER = Y.GOLD, Y.SILVER
PHX, PHTOP = Y.FT['PH']; RING = (1169, 525)
HEAD = {'FS': (643, 368), 'LL': (906, 368), 'CT': (340, 560), 'JL': (1035, 572)}
FIGHT = (1543, 884, 1894, 1038)
LOCK = ('ใส่แล้วย้ายไม่ได้', 'จนกว่าจะขายตัวนั้น')

def base(n, fight=True):                                  # bench cannot take an item; fight rests while an item is in the hand, so one blue button only
    im = Y.shot(n); Y.busy(im, 0)
    if fight: Y.dark(im, FIGHT, 34)
    return im

def box(w, k, more=(), buttons=(), pic=0, pad=24):   # gold edge = something to press inside, silver = words only (339ze) · picture, name, text, lock, then what to do, then buttons
    txt = ('เมื่อใส่ให้ 1 ตัว', 'ได้พลังโจมตี +15%') if k == 'S8' else Y.ITEM[k][3]; ph = pic * 32 + 20 if pic else 0
    h = pad + ph + 50 + 44 * (len(txt) + 2) + (12 + 44 * len(more) if more else 0) + (16 + 80 if buttons else 0) + pad
    o = Y.panel(w, h, GOLD if buttons else SILVER)
    if pic:
        g = V.ground(w, pad + ph, Y.ITEM[k][0], w / 2, (pad + ph) / 2, w * .5, ph * .75); m = np.asarray(S.shape(w, h, 27, 3)).astype(int)
        a = np.asarray(g).copy(); f = (np.linspace(1, 0, a.shape[0])[:, None] * 1.6).clip(0, 1); a[..., 3] = np.minimum(a[..., 3] * f, m[:a.shape[0]]); o.alpha_composite(Image.fromarray(a.astype('uint8')))
        V.put(o, V.pic(k, pic), w / 2, pad / 2 + 6 + ph / 2)
    y = pad + ph + 25; Y.name_line(o, 26, y, k); y += 25 + 24
    for t in txt: S.text(o, 26, y, Y.fit(t, V.W_SUB, w - 44), V.W_SUB, S.INK); y += 44
    for t in LOCK: S.text(o, 26, y, t, V.W_SUB, S.MUTE); y += 44
    if more:
        y += 12
        for t in more: S.text(o, 26, y, Y.fit(t, V.W_WORD, w - 44), V.W_WORD, S.INK); y += 44
    if buttons:
        x = 24; free = w - 48 - 14 * (len(buttons) - 1); tot = sum(b[2] for b in buttons)
        for word, kind, part in buttons: bw = round(free * part / tot); o.alpha_composite(Y.btn(word, bw, kind), (x, h - pad - 80)); x += bw + 14
    return o

def pointer(im, x, y, col, s=22):                         # the small corner that says "this box belongs to that creature"
    k = 4; c = Image.new('RGBA', (s * k, 2 * s * k)); d = ImageDraw.Draw(c); d.polygon([(0, s * k), (s * k, 0), (s * k, 2 * s * k)], fill=col + (255,)); d.polygon([(4 * k, s * k), (s * k, 4 * k), (s * k, 2 * s * k - 4 * k)], fill=(14, 20, 28, 255))
    im.alpha_composite(c.resize((s, 2 * s), 3), (x - s + 2, y - s))

def over(im, k='S8'): Y.floating(im, k, PHX, PHTOP - 10)

def w4():
    im = base('y-ph'); Y.shelf(im)
    for i in (1, 2):                                      # the two that are not in the hand step back
        y = Y.SY + 82 + i * (Y.TILE + Y.GAP); Y.dark(im, (Y.SX + 31, y, Y.SX + 31 + Y.TILE, y + Y.TILE), 14, .5)
    t = Y.tile(Y.TILE, Y.TILE, 0, True, (255, 222, 140), 6); im.alpha_composite(t, (Y.SX + 31, Y.SY + 82)); V.put(im, V.pic('S8', 3), Y.SX + 95, Y.SY + 82 + 64)
    b = box(396, 'S8', buttons=(('ใส่ให้ Phoecock', 'main', 1),)); im.alpha_composite(b, (Y.SX - 14 - b.width, Y.SY)); over(im); return im

def w5():
    im = base('y-ph'); b = box(430, 'S8', buttons=(('กลับ', 'quiet', 2), ('ใส่', 'main', 3))); x, y = 1316, 320
    im.alpha_composite(b, (x, y)); pointer(im, x, 460, GOLD); over(im); return im

def w6():
    im = base('y-ph'); w, rh = 560, 112; rows = (('S8', 'พลังโจมตี +15%'), ('D4', 'นับเป็นเผ่าวายุด้วย'), ('X7', 'ตีเป้าเดียวกับตัวคู่อีก 1 ฮิต'))
    h = 24 + 50 + 12 + 3 * rh + 2 * 10 + 12 + 40 + 14 + 80 + 24; o = Y.panel(w, h, GOLD); S.text(o, 26, 49, 'Phoecock', V.W_NAME, S.INK); S.text(o, 26 + V.W_NAME.getlength('Phoecock') + 20, 52, 'เลือกไอเทมที่จะใส่', V.W_SUB, S.MUTE)
    for i, (k, t) in enumerate(rows):
        y = 86 + i * (rh + 10); on = i == 0; r = Y.ITEM[k][0]; c = V.fade(w - 48, rh, r, 60, rh / 2, 150, 110, 90, 420); p = Image.new('RGBA', c.size, (20, 28, 38, 255)); p.alpha_composite(c); p.putalpha(S.shape(w - 48, rh, 14))
        p = Y.edge(p, (255, 222, 140) if on else (98, 84, 54), 14, 5 if on else 2); V.put(p, V.pic(k, 3), 62, rh / 2); S.text(p, 128, 36, Y.ITEM[k][1], V.W_WORD, S.INK); S.text(p, 128, 76, Y.fit(t, V.W_SUB, w - 48 - 140), V.W_SUB, S.MUTE if not on else S.INK); o.alpha_composite(p, (24, y))
    S.text(o, 26, h - 24 - 80 - 14 - 20, Y.fit('ใส่แล้วย้ายไม่ได้จนกว่าจะขายตัวนี้', V.W_SUB, w - 44), V.W_SUB, S.MUTE); o.alpha_composite(Y.btn('ใส่ให้ Phoecock', w - 48, 'main'), (24, h - 104))
    im.alpha_composite(o, (1316, 264)); pointer(im, 1316, 460, GOLD); return im

def w7():
    im = base('n-ph'); V.I['S8'] = V.I['S8'][:2] + ('',) + V.I['S8'][3:]; z = .64
    c = {k: (lambda q: q.resize((round(q.width * z), round(q.height * z)), 3))(V.card(k)) for k in ('S8', 'D4', 'T10')}; w, h = c['S8'].size; x0, y0 = 130, 40
    e = Image.new('RGBA', (w, h), (10, 14, 20, 120)); e.putalpha(Image.fromarray((np.asarray(S.shape(w, h, 12)) * .5).astype('uint8'))); im.alpha_composite(Y.edge(e, SILVER, 12, 2), (x0, y0))
    for i, k in ((1, 'D4'), (2, 'T10')): im.alpha_composite(c[k], (x0 + i * (w + 20), y0)); Y.dark(im, (x0 + i * (w + 20), y0, x0 + i * (w + 20) + c[k].width, y0 + c[k].height), 12, .5)
    x, y = PHX - w // 2, PHTOP + 6 - h; s = Image.new('RGBA', im.size); s.paste((0, 0, 0, 200), (x, y + 12), c['S8'].getchannel('A')); im.alpha_composite(s.filter(ImageFilter.GaussianBlur(12))); im.alpha_composite(c['S8'], (x, y)); Y.cursor(im, PHX + 40, PHTOP - 60)
    o = Y.panel(430, 24 + 44 * 4 + 8 + 24, SILVER); yy = 46
    for t, f, col in (('กดการ์ดอีกครั้งเพื่อใส่', V.W_WORD, S.INK), ('ลากออกเพื่อเปลี่ยนตัว', V.W_SUB, S.INK)) + tuple((t, V.W_SUB, S.MUTE) for t in LOCK): S.text(o, 26, yy, Y.fit(t, f, 400), f, col); yy += 44
    im.alpha_composite(o, (1340, y + 6)); im.alpha_composite(Y.btn('ไว้ทีหลัง', 430, 'quiet'), (1340, y + 6 + o.height + 14)); return im

def w8():
    im = base('y-ph', 0); w, h = 1548, 230; o = Y.panel(w, h); g = Image.new('RGBA', o.size); g.paste(V.fade(1100, h, 0, 130, 115, 158, 190, 200, 950), (0, 0)); g.putalpha(Image.fromarray(np.minimum(np.asarray(g)[..., 3], np.asarray(S.shape(w, h, 27, 4))))); o.alpha_composite(g)
    V.put(o, V.pic('S8', 5), 130, h / 2); y = h / 2 - 50; Y.name_line(o, 280, y, 'S8'); S.text(o, 280, y + 56, Y.fit(Y.ITEM['S8'][2][0], V.W_TEXT, 740), V.W_TEXT, S.INK); S.text(o, 280, y + 102, Y.fit(Y.LOCK, V.W_SUB, 740), V.W_SUB, S.MUTE)
    o.alpha_composite(Y.btn('ใส่ให้ Phoecock', 450, 'main'), (w - 486, 27)); o.alpha_composite(Y.btn('ไว้ทีหลัง', 450, 'quiet'), (w - 486, 123)); im.alpha_composite(o, (345, 1061 - 6 - h)); over(im); return im

def w9(part=.68):                                        # the gauge goes round the item over the head: a ring on the floor hides behind the feet
    im = base('y-ph'); R, k = 58, 4; cx, cy = PHX, PHTOP - 6 - R; g = Image.new('RGBA', (2 * R * k, 2 * R * k)); d = ImageDraw.Draw(g); q = (0, 0, 2 * R * k - 1, 2 * R * k - 1)
    d.ellipse(q, fill=(12, 17, 24, 225)); d.ellipse([4 * k, 4 * k, (2 * R - 4) * k, (2 * R - 4) * k], outline=(74, 84, 96, 255), width=11 * k); d.arc([4 * k, 4 * k, (2 * R - 4) * k, (2 * R - 4) * k], -90, -90 + 360 * part, fill=(250, 214, 122, 255), width=11 * k)
    im.alpha_composite(g.resize((2 * R, 2 * R), 3), (cx - R, cy - R)); V.put(im, V.pic('S8', 2), cx, cy)
    b = box(410, 'S8', more=('กดตัวค้างไว้จนวงเต็ม',)); im.alpha_composite(b, (1483, 310)); im.alpha_composite(Y.btn('ไว้ทีหลัง', 410, 'quiet'), (1483, 310 + b.height + 14)); Y.cursor(im, 1168, 455); return im

def w10():
    im = base('y-ph')
    for cx, top in HEAD.values(): im.alpha_composite(Y.btn('ใส่', 88, 'quiet', 64), (cx - 44, top - 10 - 64))
    im.alpha_composite(Y.btn('ยืนยัน', 190, 'main', 72), (PHX - 95, PHTOP - 10 - 72)); b = box(410, 'S8', more=('กดยืนยันบนหัวตัวที่เลือก',), pic=3); im.alpha_composite(b, (1483, 310)); im.alpha_composite(Y.btn('ไว้ทีหลัง', 410, 'quiet'), (1483, 310 + b.height + 14)); return im

def w11():
    im = base('y-ph'); b = box(410, 'S8', buttons=(('ใส่ให้ Phoecock', 'main', 1),), pic=4); im.alpha_composite(b, (1483, 310))
    P = [np.array(p, float) for p in ((1630, 392), (1540, 300), (1360, 300), (1262, 432))]; t = np.linspace(0, 1, 120)[:, None]; c = (1 - t) ** 3 * P[0] + 3 * (1 - t) ** 2 * t * P[1] + 3 * (1 - t) * t * t * P[2] + t ** 3 * P[3]
    d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; n = np.stack([-d[:, 1], d[:, 0]], 1); k = 3; e = c[-1]; u, v = d[-1], n[-1]; wd = np.linspace(6, 13, 120)[:, None]
    def shape(grow):
        m = Image.new('L', (im.width * k, 700 * k)); q = ImageDraw.Draw(m); z = [tuple(p) for p in np.concatenate([c + n * (wd + grow), (c - n * (wd + grow))[::-1]]) * k]; q.polygon(z, fill=255)
        q.polygon([tuple(p * k) for p in (e + u * (46 + grow * 1.6), e + v * (34 + grow * 1.4) - u * (8 + grow), e - v * (34 + grow * 1.4) - u * (8 + grow))], fill=255); return m.resize((im.width, 700), 3)
    for g, col in ((5, (24, 18, 10, 255)), (0, (250, 214, 122, 255))): l = Image.new('RGBA', (im.width, 700), col); l.putalpha(shape(g)); im.alpha_composite(l)
    V.put(im, V.pic('S8', 4), 1483 + 205, 310 + 12 + 6 + 74); return im

WAYS = {4: (w4, 'กดไอเทมบนชั้น', 'กดไอเทมที่ชั้นทางขวา กดตัวที่จะให้ แล้วกดปุ่ม'), 5: (w5, 'กล่องข้างตัว', 'กดตัวที่จะให้ กล่องเปิดข้างตัว ปุ่มใส่อยู่ในกล่อง'),
        6: (w6, 'กดตัวก่อน', 'กดตัวก่อน แล้วเลือกจากไอเทมที่ยังไม่ได้ใส่'), 7: (w7, 'วางการ์ดลงบนตัว', 'หยิบการ์ดที่เลือกไปวางบนตัว แล้วกดการ์ดอีกครั้งเพื่อใส่'),
        8: (w8, 'แผ่นด้านล่าง', 'แผ่นไอเทมมาแทนม้านั่ง ยังเห็นร้านค้าและเงิน'), 9: (w9, 'กดตัวค้างไว้', 'กดค้างจนวงสีทองเต็มรอบ ปล่อยก่อนเต็มคือยกเลิก'),
        10: (w10, 'ปุ่มบนหัวทุกตัว', 'กดปุ่มใส่บนหัวตัวที่จะให้ แล้วกดยืนยันที่เดิม'), 11: (w11, 'ลากลูกศร', 'ลากจากไอเทมไปหาตัว ชี้ตัวใหม่ได้จนกว่าจะกดปุ่ม')}

def sheet():
    W, H, T, G = 960, 530, 104, 28; o = Image.new('RGBA', (2 * W + 3 * G, 4 * (H + T) + 5 * G), (18, 23, 30, 255))
    for i, n in enumerate(WAYS):
        x, y = G + (i % 2) * (W + G), G + (i // 2) * (H + T + G); _, a, b = WAYS[n]; f = S.F_LAB
        S.text(o, x, y + 24, str(n), f, GOLD); S.text(o, x + f.getlength(str(n)) + 18, y + 24, a, f, S.INK); S.text(o, x, y + 72, Y.fit(b, S.F_SUB, W), S.F_SUB, S.MUTE)
        o.alpha_composite(Image.open(OUT + 'z-%d.png' % n).convert('RGBA').resize((W, H), 3), (x, y + T))
    o.convert('RGB').save(HERE + 'z-ways.png', optimize=True); print('z-ways.png', o.size, os.path.getsize(HERE + 'z-ways.png') // 1024, 'KB')

if __name__ == '__main__':
    a = [int(x) for x in sys.argv[1:] if x.isdigit()]
    for n in a or WAYS: WAYS[n][0]().convert('RGB').save(OUT + 'z-%d.png' % n, compress_level=1); print('frame', n)
    if not a or 'sheet' in sys.argv: sheet()
