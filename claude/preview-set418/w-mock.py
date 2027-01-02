# set 418w: design 2 (light that fades to the right) on the cases 418v did not show. Pictures only, nothing in the game yet. Thai only (he skips English for now).
# Run: python w-mock.py  -> w-list.png (now / design 2, red lines on all three colours) and w-windows.png (six windows); prints the contrast of every line
# Shots = the sample game itself (w-pages.gd.txt): automon-scratch/s418-food/w/out. All numbers of design 2 = v-mock.py; rows of the window body = the real layout
# of the game (text line 57, next line 65, held line 49, list button 80, gaps 9 and 18, buttons 84, edge 27).
import importlib.util, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('vmock', HERE + 'v-mock.py'); V = importlib.util.module_from_spec(sp); sp.loader.exec_module(V); S = V.S
OUT = 'D:/GitHub/automon-scratch/s418-food/w/out/'
LIST = Image.open(OUT + 'w-list.png').convert('RGBA')
BAD = (255, 143, 134)                                    # colours.json "bad", dark
NOT, BENCH = 'ยังไม่ได้ใส่ให้ใคร ไม่ทำงาน', 'ตัวที่ได้อยู่ม้านั่ง ไม่ทำงาน'
ROWS = [('X9', 2, 'กล้องส่องทางไกล', 'ทั้งทีม', 0), ('S8', 0, 'ขวาน ×2', NOT, 1), ('D4', 1, 'ว่าว', NOT, 1), ('T10', 2, 'ควีน', BENCH, 1),
        ('C7', 2, 'น้ำพุวิเศษ', 'ทั้งทีม', 0), ('X7', 2, 'เป้าเล็ง', 'ใส่ให้ Jellight', 0), ('T8', 0, 'ธงเผ่า ×2', 'ทั้งทีม', 0), ('X8', 0, 'ตาชั่งพ่อค้า', 'ทั้งทีม', 0)]
# id, rarity, name, scope, text lines, small lines, list buttons
WINS = [('X9', 2, 'กล้องส่องทางไกล', 'ทั้งทีม', ['ก่อนสู้ กดไอเทมนี้เพื่อดูทีมศัตรู ทั้งตำแหน่ง เลเวล และไอเทม'], [], [], 'ชื่อยาวที่สุด ไอเทมของทั้งทีม'),
        ('X7', 2, 'เป้าเล็ง', 'ตัวเดียว', ['เมื่อใส่ให้ 1 ตัว ถ้าตีโดน คู่ที่เลือกตีเป้าหมายเดียวกันอีก 1 ฮิต แรง 100%'], [], [('ใส่ให้', 'Jellight เลเวล 1 หน้าล่าง'), ('คู่', 'Phoecock เลเวล 1 หน้าบน')], 'ไอเทมที่ต้องเลือก 2 ตัว'),
        ('X8', 0, 'ตาชั่งพ่อค้า', 'ทั้งทีม', ['แลกหัวใจ 1 ดวงเป็น 25 ทอง แต่ละชิ้นใช้ได้ครั้งเดียว รอบละไม่เกิน 1 ครั้ง ต้องมีหัวใจ', 'อย่างน้อย 2 ดวง'], ['มีแล้ว 1/3'], [], 'ข้อความยาวที่สุด'),
        ('T8', 0, 'ธงเผ่า ×2', 'ทั้งทีม', ['เผ่าที่เลือกนับเพิ่ม 1 ตัว'], ['มีแล้ว 2/3', 'เผ่าที่เลือก เพลิงเผา, สายฟ้า'], [], 'ธงที่เลือกเผ่าแล้ว'),
        ('U4', 1, 'ผ้าแดง', 'ตัวเดียว', ['เมื่อใส่ให้ 1 ตัว เริ่มสู้พร้อมเกราะ 10% ของ HP สูงสุด และศัตรูต้องตีตัวนี้ก่อน'], ['มีแล้ว 1/2'], [('ใส่ให้', 'Jellight เลเวล 1 หน้าล่าง')], 'ข้อความยาวที่สุดของสีฟ้า'),
        ('D4', 1, 'ว่าว', 'ตัวเดียว', ['เมื่อใส่ให้ 1 ตัว นับเป็นเผ่าวายุด้วย'], ['มีแล้ว 1/2'], [('ใส่ให้', 'ยังไม่เลือก')], 'ยังไม่ได้ใส่ให้ใคร')]

def lum(c):
    c = np.asarray(c, float) / 255; c = np.where(c <= .03928, c / 12.92, ((c + .055) / 1.055) ** 2.4); return c @ np.array([.2126, .7152, .0722])
def contrast(ground, col, box):                          # the worst px under a line
    a = lum(np.asarray(ground.convert('RGB').crop(tuple(map(round, box))))); b = lum(col); return ((np.maximum(a, b) + .05) / (np.minimum(a, b) + .05)).min()

def row(k, r, nm, sub, bad):
    c = V.ROW.copy(); m = S.shape(V.RW, V.RH, 14, 3); g = Image.new('RGBA', (V.RW, V.RH)); g.paste(V.fade(620, V.RH, r, 50, 46, 74, 84, 70, 600), (0, 0))
    g.putalpha(Image.fromarray(np.minimum(np.asarray(g)[..., 3], np.asarray(m)))); c.alpha_composite(g); bare = c.copy()
    V.put(c, V.pic(k, 2), 50, V.RH / 2); col = BAD if bad else S.MUTE; w = V.R_NAME.getlength(nm)
    S.text(c, 118, 31, nm, V.R_NAME, S.INK); S.text(c, 118 + w + 18, 31, S.WORD[r], V.R_WORD, S.WCOL[r]); S.text(c, 118, 72, sub, V.R_SUB, col)
    print('%-3s %-9s name %.1f  word %.1f  %s %.1f' % (k, S.RAR[r], contrast(bare, S.INK, (118, 12, 118 + w, 50)), contrast(bare, S.WCOL[r], (136 + w, 12, 136 + w + 97, 50)), 'RED ' if bad else 'line', contrast(bare, col, (118, 54, 118 + V.R_SUB.getlength(sub), 90))))
    return c

def lst(on):
    im = LIST.copy(); end = 1008                         # the list scrolls: its lower edge in the shot
    if on:
        keep = im.crop((0, end, im.width, im.height))
        w = np.asarray(im).copy()                        # the marks of the old, higher names stand over the gold line: clean the gaps
        for n in range(len(ROWS)): y = V.RY + n * V.STEP; t = np.linspace(0, 1, 330)[None, :, None]; w[y - 16:y, 470:800] = w[y - 16:y, 468:469] * (1 - t) + w[y - 16:y, 801:802] * t
        im = Image.fromarray(w)
        for n, e in enumerate(ROWS): im.paste(row(*e), (V.RX, V.RY + n * V.STEP))
        im.paste(keep, (0, end))
    return im.crop((330, 14, 1594, 1042))

def win(k, r, nm, scope, txt, small, lists):
    B = 196; body = 57 + 65 * (len(txt) - 1) + sum(58 for _ in small); h = B + 18 + body + 98 * len(lists) + 18 + 84 + 27
    o = V.window(h); V.inside(o, V.fade(V.WW, B, r, 130, 100, 158, 190, 200, 1150), h)
    l = V.fade(V.WW, 3, r, 0, 0, 1, 1, 300, 1230); c = S.LINE[r]; l = Image.composite(Image.new('RGBA', l.size, c + (255,)), Image.new('RGBA', l.size, c + (0,)), l.getchannel('A')); V.inside(o, l, h, (0, B)); bare = o.copy()
    V.put(o, V.pic(k, 5), 130, B / 2 + 2); x = 30; y = B + 18 + 28
    S.text(o, 280, 78, nm, V.W_NAME, S.INK); S.text(o, 280 + V.W_NAME.getlength(nm) + 20, 81, S.WORD[r], V.W_WORD, S.WCOL[r]); S.text(o, 280, 134, scope, V.W_SUB, S.MUTE)
    for n, t in enumerate(txt): S.text(o, x, y + 65 * n, t, V.W_TEXT, S.INK)
    y += 65 * (len(txt) - 1) + 28
    for t in small: S.text(o, x, y + 9 + 25, t, V.W_SUB, S.MUTE); y += 58
    for a, who in lists:
        y += 18; S.text(o, x, y + 40, a, V.W_SUB, S.MUTE); o.alpha_composite(V.pick(who), (round(x + V.W_SUB.getlength(a) + 13), y + 2)); y += 80
    V.buttons(o, h)
    print('%-3s %-9s h %d  scope %.1f  widest text %d of 1177' % (k, S.RAR[r], h, contrast(bare, S.MUTE, (280, 112, 280 + V.W_SUB.getlength(scope), 156)), max(V.W_TEXT.getlength(t) for t in txt)))
    return o, h

if __name__ == '__main__':
    BG = (18, 23, 30, 255); a, b = lst(0), lst(1); W, H = a.size
    o = Image.new('RGBA', (2 * W + 60, H + 104), BG)
    for n, (c, t) in enumerate(((a, ('ตอนนี้', 'ในเกมตัวอย่าง')), (b, ('แบบ 2', 'แถวสีแดงครบทั้ง 3 สีพื้น')))): V.title(o, 20 + n * (W + 20), 20, *t); o.alpha_composite(c, (20 + n * (W + 20), 82))
    o.convert('RGB').save(HERE + 'w-list.png'); print('w-list.png', o.size)
    CH = 680; W = V.WW + 24; o = Image.new('RGBA', (2 * W + 60, 3 * (CH + 82) + 20), BG)
    for n, e in enumerate(WINS):
        im = V.BLANK.copy(); w, h = win(*e[:7]); im.alpha_composite(w, (V.WX, 529 - h // 2)); x, y = 20 + n % 2 * (W + 20), 20 + n // 2 * (CH + 82)
        V.title(o, x, y, e[2], e[7]); o.alpha_composite(im.crop((V.WX - 12, 529 - CH // 2, V.WX + V.WW + 12, 529 + CH // 2)), (x, y + 62))
    o.convert('RGB').save(HERE + 'w-windows.png'); print('w-windows.png', o.size)
