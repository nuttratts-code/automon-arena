# set 418t: item card = frame + name band (design 1) + ground (design 2) in the colour of the rarity, no gems.
# Where the rarity word goes: A plate on the top edge, B plate in the corner of the ground, C own line under the band.
# Run: python t-mock.py        -> t-words.png (now, A, B, C) and t-boss.png (boss offer, last chance offer)
#      python t-mock.py hit    -> how many of the 53 items the plate of A and B covers, Thai and English word
# Shots = the sample game itself (t-cards.gd.txt): automon-scratch/s418-food/t/out/q-t-*.png
import glob, importlib.util, os, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('smock', HERE + 's-mock.py'); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
SH = 'D:/GitHub/automon-scratch/s418-food/t/out/q-t-%s.png'
CW, X0 = S.CW, S.X0
PH, GND, BOT, LH = 42, 214, 202, 55          # plate height, ground height, feet of the item, text line of the game
EN = ('Common', 'Rare', 'Legendary')
T = {'X10': (0, 'ลูกตุ้มเหล็ก', ('ศัตรูทุกตัว คูลดาวน์ช้าลง 5%',)),
     'D6': (1, 'กรงเล็บอสูร', ('เมื่อใส่ให้ 1 ตัว นับเป็นเผ่าอสูร', 'ด้วย')),
     'X9': (2, 'กล้องส่องทางไกล', ('ก่อนสู้ กดไอเทมนี้เพื่อดูทีมศัตรู', 'ทั้งตำแหน่ง เลเวล และไอเทม')),
     'T10': (2, 'ควีน', ('เมื่อใส่ให้ 1 ตัว ถ้าเหลือรอดตัว', 'เดียว ตีแรงขึ้น 50% และคูลดา', 'วน์ลดลง 30%')),
     'X7': (2, 'เป้าเล็ง', ('เมื่อใส่ให้ 1 ตัว ถ้าตีโดน คู่ที่เลือก', 'ตีเป้าหมายเดียวกันอีก 1 ฮิต', 'แรง 100%')),
     'F1': (2, 'ทั่งเหล็ก', ('เผ่าเหล็กกล้าได้เกราะมากขึ้น', '20%'))}   # lines = as the game breaks them

def word_w(words): return round(max(S.F_WORD.getlength(w) for w in words)) + 36    # one width for the three levels

def rect(spot, words=S.WORD):                # the plate on the card, y 0 = top edge of the frame
    w = word_w(words)
    return ((CW - w) // 2, 2 - PH // 2, w, PH) if spot == 'A' else (CW - 14 - w, 14, w, PH)

def plate(r):                                # house shape, line of the frame, dark inside
    w = word_w(S.WORD)
    o = Image.new('RGBA', (w, PH), S.LINE[r] + (255,)); o.putalpha(S.shape(w, PH, 11))
    o.paste(Image.new('RGBA', (w, PH), tuple(round(v * 0.72) for v in S.DARK[r]) + (255,)), (0, 0), S.shape(w, PH, 11, 3))
    S.text(o, w // 2, PH // 2 + 1, S.WORD[r], S.F_WORD, S.WCOL[r], 'mm')
    return o

def height(spot, n): return 493 + (n - 2) * LH + (46 if spot == 'C' else 0)        # A and B = the height of today

def card(k, spot, n):
    r, nm, ls = T[k]; h = height(spot, n)
    a = np.stack([np.interp(np.linspace(0, len(S.col) - 1, h), np.arange(len(S.col)), S.col[:, c]) for c in range(3)], 1)
    c = Image.fromarray(np.repeat(a[:, None, :], CW, 1).clip(0, 255).astype('uint8')).convert('RGBA')
    S.top(c, S.glow(CW, GND, CW / 2, 118, 262, 178, S.LIT[r], S.MID[r], S.DARK[r], 0.55), GND)
    c.alpha_composite(S.band(CW, 54, S.DARK[r], S.MID[r]), (0, GND))
    d = ImageDraw.Draw(c)
    for y in (GND - 3, GND + 54): d.rectangle((0, y, CW, y + 3), fill=S.LINE[r])
    S.item(c, k, BOT)
    if spot == 'A': S.text(c, CW // 2, 241, nm, S.F_NAME, S.INK, 'mm')
    else: S.text(c, 20, 241, nm, S.F_NAME, S.INK)
    y = 313
    if spot == 'C': S.text(c, 20, 299, S.WORD[r], S.F_WORD, S.WCOL[r]); y += 46
    for i, l in enumerate(ls): S.text(c, 20, y + i * LH, l, S.F_TEXT, S.MUTE, 'ls')
    o = Image.new('RGBA', (CW, h)); o.paste(c, (0, 0), S_shape(h))
    b = S.button.copy(); b.putalpha(S.shape(b.width, b.height, 14)); o.alpha_composite(b, (S.BTN[0], h - 98))
    o.alpha_composite(S.frame(S.RAR[r], CW, h))
    up = PH // 2
    big = Image.new('RGBA', (CW, h + up)); big.alpha_composite(o, (0, up))
    if spot != 'C': x, yy, _, _ = rect(spot); big.alpha_composite(plate(r), (x, yy + up))
    return big, up

def S_shape(h): return S.shape(CW, h, 19, 2)

def clean(im, y0, y1):                       # the cards taken out of the pop-up
    w = np.asarray(im.convert('RGB')).astype(float).copy(); a, b = y0 - 6, y1 + 6
    L, R = w[a:b, 318:322].mean(1), w[a:b, 1597:1601].mean(1); t = np.linspace(0, 1, 1597 - 322)[None, :, None]
    w[a:b, 322:1597] = L[:, None] * (1 - t) + R[:, None] * t
    return Image.fromarray(w.astype('uint8')).convert('RGBA')

def page(shot, ids, spot, y0, h0, xs=None):  # the game page with new cards in the old places; C makes the pop-up taller
    im = clean(Image.open(SH % shot), y0, y0 + h0)
    n = max(len(T[k][2]) for k in ids); n = max(n, 2); more = height(spot, n) - h0
    if more:
        mid = im.crop((0, y0, 1920, y0 + h0)).resize((1920, h0 + more), 3)
        o = Image.new('RGBA', (1920, 1080 + more)); o.paste(im.crop((0, 0, 1920, y0)), (0, 0)); o.paste(mid, (0, y0)); o.paste(im.crop((0, y0 + h0, 1920, 1080)), (0, y0 + h0 + more)); im = o
    for i, k in enumerate(ids):
        c, up = card(k, spot, n)
        im.alpha_composite(c, (xs[i] if xs else round(X0 + i * S.STEP), y0 - up))
    return im

def put(o, x, y, im, head, sub):
    S.text(o, x + 4, y + 30, head, S.F_LAB, S.INK); S.text(o, x + 4 + S.F_LAB.getlength(head) + 22, y + 32, sub, S.F_SUB, S.MUTE)
    o.alpha_composite(im, (x, y + 62))

def words():
    ids, sh = ('X10', 'D6', 'X9'), 'win-X10-D6-X9'
    W, H = 1309, 608
    cells = [(Image.open(SH % sh).convert('RGBA').crop((305, 180, 1614, 180 + H)), 'ตอนนี้', 'คำระดับอยู่ข้างชื่อ')]
    for s, a, b in (('A', 'A1 ป้ายกลางขอบบน', 'ชื่ออยู่กลางแถบ'), ('B', 'A2 ป้ายมุมขวาบนของรูป', 'ชื่อชิดซ้าย'), ('C', 'A3 บรรทัดใต้แถบชื่อ', 'การ์ดสูงขึ้น 1 บรรทัด')):
        cells.append((page(sh, ids, s, 274, 493).crop((305, 180, 1614, 180 + H + (46 if s == 'C' else 0))), a, b))
    o = Image.new('RGBA', (2 * W + 60, 2 * (H + 84) + 46 + 20), (18, 23, 30, 255))
    for n, (im, a, b) in enumerate(cells): put(o, 20 + n % 2 * (W + 20), 20 + n // 2 * (H + 84), im, a, b)
    o.convert('RGB').save(HERE + 't-words.png'); print('t-words.png', o.size)

def boss(spot='A'):
    box = (270, 110, 1650, 970); W, H = box[2] - box[0], box[3] - box[1]
    b = 'boss-X9-T10'
    im = [(page(b, ('X9', 'T10'), spot, 245, 548, (960 - 7 - CW, 960 + 6)).crop(box), 'B1 ชนะบอส 2 ใบ', 'วางกลางหน้าต่าง'),
          (page(b, ('X9', 'T10'), spot, 245, 548).crop(box), 'B2 ชนะบอส 2 ใบ', 'ชิดซ้ายเหมือนในเกมตอนนี้'),
          (page('sc-T10-X7-F1', ('T10', 'X7', 'F1'), spot, 245, 548).crop(box), 'โอกาสสุดท้าย 3 ใบ', 'หน้าที่มีตำนานพร้อมกันมากที่สุด')]
    o = Image.new('RGBA', (2 * W + 60, 2 * (H + 84) + 20), (18, 23, 30, 255))
    for n, (i, a, c) in enumerate(im): put(o, (20, 40 + W, 30 + W // 2)[n], 20 + n // 2 * (H + 84), i, a, c)
    o.convert('RGB').save(HERE + 't-boss.png'); print('t-boss.png', o.size)

def hit():
    for lang, ws in (('TH', S.WORD), ('EN', EN)):
        for spot in 'AB':
            x, y, w, h = rect(spot, ws); bad = []; near = 999
            for f in sorted(glob.glob(S.G + 'items/*.png')):
                a = np.asarray(Image.open(f).convert('RGBA'))[..., 3] > 40; a = a.repeat(5, 0).repeat(5, 1)
                ys, xs = np.nonzero(a); ys = ys + BOT - a.shape[0]; xs = xs + (CW - a.shape[1]) // 2
                n = int(((xs >= x) & (xs < x + w) & (ys >= y) & (ys < y + h)).sum())
                dx = np.maximum(np.maximum(x - xs, xs - (x + w - 1)), 0); dy = np.maximum(np.maximum(y - ys, ys - (y + h - 1)), 0)
                near = min(near, float(np.hypot(dx, dy).min()))
                if n: bad.append((n, os.path.basename(f)[:-4]))
            print(lang, spot, 'plate', w, 'x', h, '· covered items', len(bad), sorted(bad, reverse=True)[:8], '· nearest px', round(near, 1))

if __name__ == '__main__':
    if 'hit' in sys.argv: hit()
    else: words(); boss()
