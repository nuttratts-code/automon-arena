# set 418v: the item list (_runes) and the item window (_rune) in the colours of the rarity, three designs, not in the game.
# His answers: A1 = these two pages only, B1 = in a row the colour is the ground behind the picture, the row keeps its gold frame.
# 1 = picture field from edge to edge with a line · 2 = light behind the picture that fades to the right · 3 = tile in the row, the picked card in the window
# Run: python v-mock.py  -> v-lists.png (now, 1, 2, 3) and v-windows.png (rows = designs, columns = rarities); real pixels of 1920 x 1080
# Shots = the sample game itself (v-pages.gd.txt): automon-scratch/s418-food/v/out
import importlib.util, os
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('smock', HERE + 's-mock.py'); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
OUT = 'D:/GitHub/automon-scratch/s418-food/v/out/'
Q = 1920 / 868                                           # px per layout unit of the game
LIST, BLANK, D4 = (Image.open(OUT + n + '.png').convert('RGBA') for n in ('v-list', 'v-blank', 'v-one-D4'))
F = lambda u, b='SemiBold', fam='IBMPlexSansThai': S.font('%s-%s' % (fam, b), round(u * Q))
R_NAME, R_SUB, W_NAME, W_TEXT, W_WORD, W_SUB = F(14), F(13, 'Regular'), F(18, fam='Mitr'), F(15, 'Regular'), F(14), F(13, 'Regular')
R_WORD = F(13, 'Regular')
# id: rarity, name, count, line in the list, scope, text of the window, lines on the card, held, worn by
I = {'T6': (0, 'กำแพง', '', 'แถวหน้า'), 'S5': (2, 'กระบอกลูกธนู', '', 'ทั้งทีม'), 'X9': (2, 'กล้องส่องทางไกล', '', 'ก่อนสู้'), 'C7': (2, 'น้ำพุวิเศษ', '', 'ทั้งทีม'), 'X10': (0, 'ลูกตุ้มเหล็ก', '', 'ทีมศัตรู'),
     'S8': (0, 'ขวาน', ' ×2', 'ใส่ให้ Jellight', 'ตัวเดียว', ('เมื่อใส่ให้ 1 ตัว ได้พลังโจมตี +15%',), ('เมื่อใส่ให้ 1 ตัว ได้พลังโจมตี', '+15%'), 'มีแล้ว 2/3', 'Jellight เลเวล 1 หน้าล่าง'),
     'D4': (1, 'ว่าว', '', 'ใส่ให้ Jellight', 'ตัวเดียว', ('เมื่อใส่ให้ 1 ตัว นับเป็นเผ่าวายุด้วย',), ('เมื่อใส่ให้ 1 ตัว นับเป็นเผ่าวายุ', 'ด้วย'), 'มีแล้ว 1/2', 'Jellight เลเวล 1 หน้าล่าง'),
     'T10': (2, 'ควีน', '', 'ใส่ให้ Barvier', 'ตัวเดียว', ('เมื่อใส่ให้ 1 ตัว ถ้าเหลือรอดตัวเดียว ตีแรงขึ้น 50%', 'และคูลดาวน์ลดลง 30%'), ('เมื่อใส่ให้ 1 ตัว ถ้าเหลือรอดตัว', 'เดียว ตีแรงขึ้น 50% และ', 'คูลดาวน์ลดลง 30%'), '', 'Barvier เลเวล 1 กลางล่าง')}

def pic(k, n):                                           # whole dots only: x2 in a row, x5 as on the card, x7 in the tall field of design 1
    t = Image.open(S.G + 'items/%s.png' % k).convert('RGBA')
    return t.resize((t.width * n, t.height * n), 0)

def put(o, im, cx, cy): o.alpha_composite(im, (round(cx - im.width / 2), round(cy - im.height / 2)))

def ground(w, h, r, cx, cy, rx, ry): return S.glow(w, h, cx, cy, rx, ry, S.LIT[r], S.MID[r], S.DARK[r], 0.55)

def fade(w, h, r, cx, cy, rx, ry, x0, x1):               # the same light, clear from x1 on
    g = ground(w, h, r, cx, cy, rx, ry)
    t = ((np.arange(w) - x0) / (x1 - x0)).clip(0, 1); a = 1 - t * t * (3 - 2 * t)
    g.putalpha(Image.fromarray(np.repeat((a * 255)[None, :], h, 0).astype('uint8'))); return g

# ---------- the list ----------
RX, RY, RW, RH, STEP = 374, 142, 1172, 97, 113           # first row of the shot, gold line outside to outside

def empty_row():                                         # the row plate of the game without words and picture
    w = np.asarray(LIST.crop((RX, RY, RX + RW, RY + RH))).copy()
    w[3:-3, 16:1140] = w[3:-3, 1000:1001]; w[:3, 16:1140] = w[:3, 1000:1001]; w[-3:, 16:1140] = w[-3:, 1000:1001]
    return Image.fromarray(w)
ROW = empty_row()

def row(k, d):
    r, nm, ct, sub = I[k][:4]; c = ROW.copy(); m = S.shape(RW, RH, 14, 3); g = Image.new('RGBA', (RW, RH)); cx, tx = 50, 118
    if d == 1:
        g.paste(ground(98, RH, r, cx, 46, 72, 66), (0, 0)); ImageDraw.Draw(g).rectangle((98, 0, 100, RH), fill=S.LINE[r] + (255,))
    if d == 2: g.paste(fade(620, RH, r, cx, 46, 74, 84, 70, 600), (0, 0))
    g.putalpha(Image.fromarray(np.minimum(np.asarray(g)[..., 3], np.asarray(m)))); c.alpha_composite(g)
    if d == 3:                                           # 7 px inside the row: inner cut = outer cut less the gap
        t = ground(83, 83, r, 41, 40, 62, 58); 
        o = Image.new('RGBA', (83, 83), S.LINE[r] + (255,)); o.paste(t, (0, 0), S.shape(83, 83, 9, 3)); o.putalpha(S.shape(83, 83, 9)); c.alpha_composite(o, (8, 7));
    put(c, pic(k, 2), cx, RH / 2)
    S.text(c, tx, 31, nm + ct, R_NAME, S.INK); S.text(c, tx + R_NAME.getlength(nm + ct) + 18, 31, S.WORD[r], R_WORD, S.WCOL[r])
    S.text(c, tx, 72, sub, R_SUB, S.MUTE)
    return c

def lst(d, ids):
    im = LIST.copy()
    if d:
        for n, k in enumerate(ids): im.paste(row(k, d), (RX, RY + n * STEP))
    return im.crop((330, 14, 1594, RY + 5 * STEP - 4))

# ---------- the window ----------
WX, WY, WW, WH = 342, 354, 1238, 350                     # the empty window of the shot, line included
def window(h):
    w = np.asarray(BLANK.crop((WX, WY, WX + WW, WY + WH))).copy()
    t = np.linspace(0, 1, 60)[None, :, None]; w[40:130, 40:100] = w[40:130, 38:39] * (1 - t) + w[40:130, 101:102] * t
    p = Image.fromarray(w); o = Image.new('RGBA', (WW, h)); e = 60
    o.paste(p.crop((0, 0, WW, e)), (0, 0)); o.paste(p.crop((0, e, WW, WH - e)).resize((WW, h - 2 * e), 3), (0, e)); o.paste(p.crop((0, WH - e, WW, WH)), (0, h - e))
    m = S.shape(WW, h, 25); o.putalpha(m); return o

def word_plate(r):
    w, h = round(max(S.F_WORD.getlength(x) for x in S.WORD)) + 36, 42
    o = Image.new('RGBA', (w, h), S.LINE[r] + (255,)); o.putalpha(S.shape(w, h, 11))
    o.paste(Image.new('RGBA', (w, h), tuple(round(v * 0.72) for v in S.DARK[r]) + (255,)), (0, 0), S.shape(w, h, 11, 3))
    S.text(o, w // 2, h // 2 + 1, S.WORD[r], S.F_WORD, S.WCOL[r], 'mm'); return o

def piece(box):                                          # a real button of the shot, cut out on its own line
    c = D4.crop(box); c.putalpha(S.shape(c.width, c.height, 14)); return c
BACK, CLOSE, PICK = piece((1329, 674, 1436, 754)), piece((1457, 674, 1547, 754)), piece((442, 577, 871, 653))

def pick(who):                                           # the real list button with other words
    c = PICK.copy(); w = np.asarray(c).copy(); w[8:-8, 16:380] = w[8:-8, 385:386]; c = Image.fromarray(w)
    S.text(c, 24, c.height // 2 - 1, who, W_SUB, S.INK); return c

def wear(o, x, y, who):                                  # y = middle of the line
    S.text(o, x, y, 'ใส่ให้', W_SUB, S.MUTE); o.alpha_composite(pick(who), (x + 68, y - 38))

def buttons(o, h):
    o.alpha_composite(CLOSE, (1457 - WX, h - 111)); o.alpha_composite(BACK, (1329 - WX, h - 111))

def inside(o, g, h, at=(0, 0)):                          # painted ground under the gold line of the window
    l = Image.new('RGBA', o.size); l.paste(g, at); m = np.asarray(S.shape(WW, h, 25, 4)); a = np.asarray(l).copy()
    a[..., 3] = np.minimum(a[..., 3], m); o.alpha_composite(Image.fromarray(a))

def card(k):                                             # the card he picked in 418u, same numbers, real frame
    r, nm, ct = I[k][:3]; ls = I[k][6]; w, h = S.CW, 407 + (len(ls) - 2) * 55
    a = np.stack([np.interp(np.linspace(0, len(S.col) - 1, h), np.arange(len(S.col)), S.col[:, c]) for c in range(3)], 1)
    c = Image.fromarray(np.repeat(a[:, None, :], w, 1).clip(0, 255).astype('uint8')).convert('RGBA')
    c.paste(ground(w, 214, r, w / 2, 118, 262, 178), (0, 0)); c.alpha_composite(S.band(w, 54, S.DARK[r], S.MID[r]), (0, 214))
    for y in (211, 268): ImageDraw.Draw(c).rectangle((0, y, w, y + 3), fill=S.LINE[r])
    S.item(c, k, 202); S.text(c, w // 2, 241, nm + ct, S.F_NAME, S.INK, 'mm')
    for i, l in enumerate(ls): S.text(c, 20, 313 + i * 55, l, S.F_TEXT, S.MUTE, 'ls')
    o = Image.new('RGBA', (w, h)); o.paste(c, (0, 0), S.shape(w, h, 19, 2)); o.alpha_composite(S.frame(S.RAR[r], w, h))
    return o

def win(k, d):
    r, nm, ct, _, scope, txt, ls, held, who = I[k]; x = 372 - WX; up = 20
    if d == 1:                                           # same height and lines as now, moved right of the picture field
        h = 506; o = window(h); P = 300; g = ground(P, h, r, P / 2, h / 2, 218, 290)
        ImageDraw.Draw(g).rectangle((P - 3, 0, P, h), fill=S.LINE[r] + (255,)); inside(o, g, h); put(o, pic(k, 7), P / 2, h / 2 + 8)
        x = P + 30; S.text(o, x, 62, nm + ct, W_NAME, S.INK); S.text(o, x, 120, scope, W_SUB, S.MUTE); y = 190
        for l in txt: S.text(o, x, y, l, W_TEXT, S.INK); y += 57
        if held: S.text(o, x, y + 4, held, W_SUB, S.MUTE)
        wear(o, x, 336, who); buttons(o, h); head = word_plate(r), (P - 134) // 2
    if d == 2:
        B = 196; h = B + 358; o = window(h); g = fade(WW, B, r, 130, 100, 158, 190, 200, 1150)
        inside(o, g, h); l = fade(WW, 3, r, 0, 0, 1, 1, 300, 1230); l = Image.composite(Image.new('RGBA', l.size, S.LINE[r] + (255,)), Image.new('RGBA', l.size, S.LINE[r] + (0,)), l.getchannel('A')); inside(o, l, h, (0, B))
        put(o, pic(k, 5), 130, B / 2 + 2); x2 = 280
        S.text(o, x2, 78, nm + ct, W_NAME, S.INK); S.text(o, x2 + W_NAME.getlength(nm + ct) + 20, 81, S.WORD[r], W_WORD, S.WCOL[r]); S.text(o, x2, 134, scope, W_SUB, S.MUTE); y = B + 46
        for t in txt: S.text(o, x, y, t, W_TEXT, S.INK); y += 57
        if held: S.text(o, x, y + 4, held, W_SUB, S.MUTE)
        wear(o, x, B + 188, who); buttons(o, h); head = None
    if d == 3:
        c = card(k); h = c.height + 88; o = window(h); o.alpha_composite(c, (x, 52)); o.alpha_composite(word_plate(r), (x + (S.CW - 134) // 2, 33))
        x += S.CW + 34; y = 78; S.text(o, x, y, scope, W_SUB, S.MUTE); y += 54
        if held: S.text(o, x, y, held, W_SUB, S.MUTE); y += 54
        wear(o, x, y + 22, who); buttons(o, h); head = None
    full = Image.new('RGBA', (WW, h + up)); full.alpha_composite(o, (0, up))
    if head: full.alpha_composite(head[0], (head[1], up - 17))
    return full, up, h

def page(k, d, H=620):
    im = BLANK.copy(); w, up, h = win(k, d); im.alpha_composite(w, (WX, 529 - h // 2 - up))
    return im.crop((WX - 12, 529 - H // 2, WX + WW + 12, 529 + H // 2))

def title(o, x, y, a, b): S.text(o, x + 4, y + 30, a, S.F_LAB, S.INK); S.text(o, x + 4 + S.F_LAB.getlength(a) + 22, y + 32, b, S.F_SUB, S.MUTE)
NAMES = (('ตอนนี้', 'ไม่มีสีหลังรูป'), ('แบบ 1 ช่องรูปเต็มขอบ', 'สีเต็มช่องซ้าย มีเส้นคั่น'), ('แบบ 2 แสงจางไปทางขวา', 'ไม่มีเส้นคั่น'), ('แบบ 3 ช่องรูปมีขอบ', 'คู่กับการ์ดใบเดิมในหน้าต่าง'))

if __name__ == '__main__':
    BG = (18, 23, 30, 255); ids = ('T6', 'S8', 'D4', 'S5', 'X10')     # the same five as in the shot
    cells = [lst(d, ids) for d in range(4)]; W, H = cells[0].size
    o = Image.new('RGBA', (2 * W + 60, 2 * (H + 84) + 20), BG)
    for n, c in enumerate(cells): x, y = 20 + n % 2 * (W + 20), 20 + n // 2 * (H + 84); title(o, x, y, *NAMES[n]); o.alpha_composite(c, (x, y + 62))
    o.convert('RGB').save(HERE + 'v-lists.png'); print('v-lists.png', o.size)
    W, H = WW + 24, 620
    o = Image.new('RGBA', (3 * W + 80, 3 * (H + 84) + 20), BG)
    SUB = ('ช่องรูปด้านซ้าย', 'แสงที่หัวหน้าต่าง', 'การ์ดใบเดียวกับตอนเลือกไอเทม')
    for d in (1, 2, 3):
        for n, k in enumerate(('S8', 'D4', 'T10')):
            x, y = 20 + n * (W + 20), 20 + (d - 1) * (H + 84)
            title(o, x, y, *((NAMES[d][0].split(' ช')[0].split(' แ')[0], SUB[d - 1]) if n == 0 else ('', '')))
            o.alpha_composite(page(k, d), (x, y + 62))
    o.convert('RGB').save(HERE + 'v-windows.png'); print('v-windows.png', o.size)
