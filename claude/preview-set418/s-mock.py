# set 418s: item card designs, every rarity side by side, drawn on a fresh shot of the sample game (s-patch.py in).
# Run: python s-mock.py            -> s-cards-1.png, s-cards-2.png (real pixels of a 1920 x 1080 screen)
#      python s-mock.py hard <out> -> the hard items (gold on gold, dark, white) on every design, for Claude's own check
# Pieces = the game's own painted ones (rarity frames s339u4, gems, gold button from the shot); grounds are made here.
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
G = 'D:/GitHub/automon-scratch/s339zzf/g/data/'
SHOT = 'D:/GitHub/automon-scratch/s418-food/s/out/q-s-X10-D6-F2.png'
OUT = 'D:/GitHub/automon-arena/claude/preview-set418/'
K = 1920 / 854
X0, Y0, CW, CH, STEP = 327, 274, 413, 493, 426.4     # the card row of the shot
RAR = ('mute', 'r-rare', 'r-legend')
WORD = ('ธรรมดา', 'หายาก', 'ตำนาน')
LINE = ((189, 202, 214), (97, 151, 214), (218, 174, 88))          # frame colours of the creature cards
LIT = ((150, 163, 176), (104, 158, 224), (255, 214, 120))         # light behind the picture
MID = ((88, 100, 112), (44, 92, 160), (190, 122, 30))
DARK = ((40, 48, 57), (14, 34, 68), (66, 36, 6))
INK, MUTE = (239, 232, 220), (160, 170, 180)
WCOL = ((160, 170, 180), (127, 178, 240), (236, 196, 92))

def font(name, px): return ImageFont.truetype(G + 'fonts/' + name + '.ttf', px)
F_NAME = font('IBMPlexSansThai-SemiBold', round(14 * K))
F_WORD = font('IBMPlexSansThai-SemiBold', round(13 * K))
F_TEXT = font('IBMPlexSansThai-Regular', round(13 * K))
F_LAB = font('IBMPlexSansThai-SemiBold', 34)
F_SUB = font('IBMPlexSansThai-Regular', 27)

shot = Image.open(SHOT).convert('RGB')
BTN = (22, 395, 393, 472)                # the gold button as it is in the game
button = shot.crop((X0 + BTN[0], Y0 + BTN[1], X0 + BTN[2], Y0 + BTN[3])).convert('RGBA')
col = np.asarray(shot.crop((X0 + 8, Y0 + 20, X0 + 16, Y0 + CH - 20))).mean(axis=1)  # the card plate, top to bottom
plate_col = np.stack([np.interp(np.linspace(0, len(col) - 1, CH), np.arange(len(col)), col[:, c]) for c in range(3)], 1)

def frame(rar, w, h, cs=0.6, tint=None):
    im = Image.open(G + 'ui_shop/s339u4/frame_noband_%s.png' % rar).convert('RGBA')
    m, W, H = 60, im.width, im.height
    d = round(m * cs)
    o = Image.new('RGBA', (w, h))
    xs, ys = ((0, m, 0, d), (m, W - m, d, w - d), (W - m, W, w - d, w)), ((0, m, 0, d), (m, H - m, d, h - d), (H - m, H, h - d, h))
    for a, b, x, x2 in xs:
        for c, e, y, y2 in ys:
            o.paste(im.crop((a, c, b, e)).resize((x2 - x, y2 - y), 3), (x, y))
    return o

def shape(w, h, cut, inset=0):          # the house shape: top left and bottom right cut
    s = 4
    m = Image.new('L', (w * s, h * s))
    i, c, W, H = inset * s, cut * s, w * s - 1, h * s - 1
    ImageDraw.Draw(m).polygon([(c + i, i), (W - i, i), (W - i, H - c - i), (W - c - i, H - i), (i, H - i), (i, c + i)], fill=255)
    return m.resize((w, h), 3)

def plate(tint=None, amount=0.0):
    a = np.repeat(plate_col[:, None, :], CW, 1)
    if tint: a = a * (1 - amount) + np.array(tint) * amount
    return Image.fromarray(a.clip(0, 255).astype('uint8')).convert('RGBA')

def glow(w, h, cx, cy, rx, ry, c0, c1, c2, mid=0.5):   # soft light: c0 in the middle, c1 on the way, c2 at the edge
    y, x = np.mgrid[0:h, 0:w]
    d = np.sqrt(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2).clip(0, 1)[..., None]
    a = np.where(d < mid, np.array(c0) + (np.array(c1) - np.array(c0)) * (d / mid), np.array(c1) + (np.array(c2) - np.array(c1)) * ((d - mid) / (1 - mid)))
    n = np.random.default_rng(4).normal(0, 1.1, (h, w, 1))      # no banding
    return Image.fromarray((a + n).clip(0, 255).astype('uint8')).convert('RGBA')

NEUTRAL = ((134, 147, 160), (78, 91, 104), (34, 43, 52))          # C3: one lighter ground for dark items

def band(w, h, c0, c1):
    t = np.linspace(0, 1, w)[None, :, None]
    a = np.repeat(np.array(c0) * (1 - t) + np.array(c1) * t, h, 0)
    return Image.fromarray(a.astype('uint8')).convert('RGBA')

def item(c, k, bottom=200):
    t = Image.open(G + 'items/%s.png' % k).convert('RGBA')
    b = t.resize((t.width * 5, t.height * 5), 0)
    c.alpha_composite(b, ((CW - b.width) // 2, bottom - b.height))

def text(c, x, y, s, f, col, anchor='lm'):
    ImageDraw.Draw(c).text((x, y), s, font=f, fill=col, anchor=anchor)

def desc(c, lines, y=300, x=20):
    for i, l in enumerate(lines): text(c, x, y + i * 48, l, F_TEXT, MUTE, 'ls')

def gem(r, px): return Image.open(G + 'ui_shop/gem_%s.png' % RAR[r]).convert('RGBA').resize((px, px), 3)

def finish(c, r, fr=True, cs=0.6, cut=19):
    m = shape(CW, CH, cut, 2)
    o = Image.new('RGBA', (CW, CH))
    o.paste(c, (0, 0), m)
    b = button.copy(); b.putalpha(shape(b.width, b.height, 14)); o.alpha_composite(b, BTN[:2])
    if fr: o.alpha_composite(frame(RAR[r], CW, CH, cs))
    return o

def top(c, im, h):                       # a picture ground over the upper part
    c.paste(im.crop((0, 0, CW, h)), (0, 0))

def d1(r, k, nm, ls):                    # like the creature cards of the shop: frame + name band in the colour of the rarity
    c = plate(); top(c, glow(CW, 214, CW / 2, 120, 250, 170, *NEUTRAL), 214)
    c.alpha_composite(band(CW, 54, DARK[r], MID[r]), (0, 214))
    d = ImageDraw.Draw(c)
    for y in (211, 268): d.rectangle((0, y, CW, y + 3), fill=LINE[r])
    item(c, k); text(c, 20, 241, nm, F_NAME, INK); text(c, CW - 22, 241, WORD[r], F_WORD, INK, 'rm')
    desc(c, ls, 318); return finish(c, r), 0

def d2(r, k, nm, ls):                    # the ground behind the picture carries the rarity
    c = plate(); top(c, glow(CW, 218, CW / 2, 118, 262, 178, LIT[r], MID[r], DARK[r], 0.55), 218)
    item(c, k); text(c, 20, 247, nm, F_NAME, INK); text(c, CW - 22, 247, WORD[r], F_WORD, WCOL[r], 'rm')
    desc(c, ls, 312); return finish(c, r), 0

def d3(r, k, nm, ls):                    # gems to count on the top edge: 1, 2, 3
    c = plate(); top(c, glow(CW, 218, CW / 2, 118, 262, 178, *NEUTRAL), 218)
    item(c, k, 212); text(c, 20, 247, nm, F_NAME, INK); text(c, CW - 22, 247, WORD[r], F_WORD, WCOL[r], 'rm')
    desc(c, ls, 312); o = finish(c, r)
    s, gap, n = 50, 6, r + 1
    big = Image.new('RGBA', (CW, CH + 26)); big.alpha_composite(o, (0, 26))
    x = (CW - n * s - (n - 1) * gap) // 2
    for i in range(n): big.alpha_composite(gem(r, s), (x + i * (s + gap), 3))
    return big, 26

def d4(r, k, nm, ls):                    # one solid name plate, wider than the card
    c = plate(); top(c, glow(CW, 222, CW / 2, 118, 262, 178, *NEUTRAL), 222)
    item(c, k, 196); desc(c, ls, 326); o = finish(c, r)
    ov = 4                               # the cards are 13 px apart, two plates side by side keep 5
    big = Image.new('RGBA', (CW + 2 * ov, CH)); big.alpha_composite(o, (ov, 0))
    w, h = CW + 2 * ov, 62
    light = ((178, 190, 201), (112, 166, 232), (244, 200, 96))[r]; low = ((132, 146, 160), (62, 116, 190), (206, 148, 44))[r]
    b = Image.fromarray(np.repeat(np.linspace(light, low, h)[:, None, :], w, 1).astype('uint8')).convert('RGBA')
    e = Image.new('RGBA', (w, h), (15, 18, 24, 255)); e.putalpha(shape(w, h, 15))
    e.paste(b.crop((0, 0, w, h)), (0, 0), shape(w, h, 15, 3))
    big.alpha_composite(e, (0, 209))
    t = (18, 22, 30)
    text(big, 26, 240, nm, F_NAME, t); text(big, w - 28, 240, WORD[r], F_WORD, t, 'rm')
    return big, (0, ov)

def d5(r, k, nm, ls):                    # the frame itself grows: one line, two lines, two lines with gems
    c = plate(); top(c, glow(CW, 218, CW / 2, 118, 262, 178, *NEUTRAL), 218)
    item(c, k, 212); text(c, 24, 247, nm, F_NAME, INK); text(c, CW - 26, 247, WORD[r], F_WORD, WCOL[r], 'rm')
    desc(c, ls, 312, 24); o = finish(c, r, True, (0.42, 0.6, 0.9)[r], (14, 19, 27)[r])
    if r == 0: return o, 0
    p = (8, 11)[r - 1]                   # second line inside the first, the cards keep their gap
    o.alpha_composite(frame(RAR[r], CW - 2 * p, CH - 2 * p, (0.34, 0.42)[r - 1]), (p, p))
    if r == 1: return o, 0
    s, t, e = 44, 56, 5
    big = Image.new('RGBA', (CW + 2 * e, CH + t // 2 + e)); big.alpha_composite(o, (e, t // 2))
    for x, y in ((big.width - s, t // 2 - e), (0, big.height - s)): big.alpha_composite(gem(r, s), (x, y))
    big.alpha_composite(gem(r, t), ((big.width - t) // 2, 0))
    return big, (t // 2, e)

def d6(r, k, nm, ls):                    # the item stands in light: pool, ring, ring + rays
    h = 222; s = 3
    c = plate(); g = glow(CW, h, CW / 2, 186, 262, 190, *((96, 108, 120), (62, 74, 86), (30, 38, 46)) if r == 0 else (LIT[r], MID[r], DARK[r]))
    if r == 2:
        m = Image.new('L', (CW * s, h * s)); d = ImageDraw.Draw(m); cx, cy = CW * s / 2, 190 * s
        for i in range(-5, 6):
            a = np.radians(-90 + i * 17); b = np.radians(4.2)
            d.polygon([(cx, cy), (cx + 1500 * np.cos(a - b), cy + 1500 * np.sin(a - b)), (cx + 1500 * np.cos(a + b), cy + 1500 * np.sin(a + b))], fill=105)
        m = m.resize((CW, h), 3).filter(ImageFilter.GaussianBlur(1.6)); g.paste(Image.new('RGBA', (CW, h), (255, 236, 176, 255)), (0, 0), m)
    if r:
        m = Image.new('L', (CW * s, h * s)); d = ImageDraw.Draw(m)
        for rx, ry, w in ((168, 25, 3), (128, 17, 2)): d.ellipse([(CW / 2 - rx) * s, (192 - ry) * s, (CW / 2 + rx) * s, (192 + ry) * s], outline=230, width=w * s)
        g.paste(Image.new('RGBA', (CW, h), ((196, 224, 255), (255, 244, 205))[r - 1] + (255,)), (0, 0), m.resize((CW, h), 3))
    sh = Image.new('RGBA', (CW, h)); ImageDraw.Draw(sh).ellipse((CW / 2 - 62, 186, CW / 2 + 62, 204), fill=(8, 12, 18, 150)); g.alpha_composite(sh.filter(ImageFilter.GaussianBlur(4)))
    top(c, g, h); item(c, k, 197)
    text(c, 20, 249, nm, F_NAME, INK); text(c, CW - 22, 249, WORD[r], F_WORD, WCOL[r], 'rm')
    desc(c, ls, 314); return finish(c, r), 0

def d7(r, k, nm, ls):                    # the whole card in the colour of the rarity + one gem on the top edge
    c = plate(MID[r], (0.16, 0.34, 0.34)[r]); top(c, glow(CW, 214, CW / 2, 118, 262, 178, LIT[r], MID[r], DARK[r], 0.55), 214)
    c.alpha_composite(band(CW, 54, DARK[r], MID[r]), (0, 214)); d = ImageDraw.Draw(c)
    for y in (211, 268): d.rectangle((0, y, CW, y + 3), fill=LINE[r])
    item(c, k, 208); text(c, 20, 241, nm, F_NAME, INK); text(c, CW - 22, 241, WORD[r], F_WORD, INK, 'rm')
    for i, l in enumerate(ls): text(c, 20, 318 + i * 48, l, F_TEXT, (206, 211, 216), 'ls')
    o = finish(c, r, True, (0.6, 0.72, 0.9)[r], (19, 22, 27)[r]); s = (0, 46, 54)[r]
    if not r: return o, 0
    big = Image.new('RGBA', (CW, CH + s // 2)); big.alpha_composite(o, (0, s // 2)); big.alpha_composite(gem(r, s), ((CW - s) // 2, 0)); return big, s // 2

DES = ((None, 'ตอนนี้', 'ต่างแค่คำกับสีตัวหนังสือ'), (d1, 'แบบ 1 กรอบกับแถบชื่อ', 'ชุดเดียวกับการ์ดตัวละครในร้าน'), (d2, 'แบบ 2 พื้นหลังสี', 'สีหลังรูปบอกระดับ'),
       (d3, 'แบบ 3 นับอัญมณี', '1 เม็ด 2 เม็ด 3 เม็ด'), (d4, 'แบบ 4 แถบชื่อทึบ', 'แถบสีสว่างกว้างกว่าการ์ด'), (d5, 'แบบ 5 กรอบโตขึ้น', 'เส้นเดียว สองเส้น สองเส้นติดอัญมณี'),
       (d6, 'แบบ 6 แสงใต้ไอเทม', 'ไม่มีแสง วงแสงฟ้า ลำแสงทอง'), (d7, 'แบบ 7 รวมทุกอย่าง', 'กรอบ พื้นหลัง แถบชื่อ อัญมณี'))
ITEMS = (('X10', 'ลูกตุ้มเหล็ก', ('ศัตรูทุกตัว คูลดาวน์ช้าลง 5%',)), ('D6', 'กรงเล็บอสูร', ('เมื่อใส่ให้ 1 ตัว นับเป็นเผ่าอสูร', 'ด้วย')), ('F2', 'กระบองเพลิง', ('เผ่าเพลิงเผาทำให้ติดไฟมากขึ้น', '30%')))

def window():                            # the empty pop-up plate of the shot, the cards taken out
    w = np.asarray(shot).astype(float).copy()
    y0, y1 = Y0 - 6, Y0 + CH + 6
    L, R = w[y0:y1, 318:322].mean(1), w[y0:y1, 1597:1601].mean(1)
    t = np.linspace(0, 1, 1597 - 322)[None, :, None]
    w[y0:y1, 322:1597] = L[:, None] * (1 - t) + R[:, None] * t
    return Image.fromarray(w.astype('uint8')).convert('RGBA')

BOX = (305, 180, 1614, 788)
def cell(i, items=ITEMS):
    fn = DES[i][0]
    im = shot.convert('RGBA') if fn is None else window()
    if fn:
        for r, (k, nm, ls) in enumerate(items):
            c, off = fn(r, k, nm, ls)
            oy, ox = off if isinstance(off, tuple) else (off, 0)
            im.alpha_composite(c, (round(X0 + r * STEP) - ox, Y0 - oy))
    return im.crop(BOX)

def sheet(ids, path, items=ITEMS, scale=1.0):
    w, h = BOX[2] - BOX[0], BOX[3] - BOX[1]
    o = Image.new('RGBA', (2 * w + 60, (len(ids) + 1) // 2 * (h + 84) + 20), (18, 23, 30, 255))
    for n, i in enumerate(ids):
        x, y = 20 + n % 2 * (w + 20), 20 + n // 2 * (h + 84)
        text(o, x + 4, y + 30, DES[i][1], F_LAB, INK); text(o, x + 4 + F_LAB.getlength(DES[i][1]) + 22, y + 32, DES[i][2], F_SUB, MUTE)
        o.alpha_composite(cell(i, items), (x, y + 62))
    o = o.convert('RGB')
    if scale != 1: o = o.resize((round(o.width * scale), round(o.height * scale)), 3)
    o.save(path); print(path, o.size)

if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'hard':
        for n, it in enumerate(((('S1', 'เกราะหนัง', ('ก',)), ('X5', 'สมอ', ('ก',)), ('T10', 'ควีน', ('ก',))), (('U5', 'เทียน', ('ก',)), ('T11', 'บอลหิมะ', ('ก',)), ('X9', 'กล้องส่องทางไกล', ('ก',))))):
            sheet((1, 2, 5, 6, 7, 3), sys.argv[2] + '/hard%d.png' % (n + 1), it, 0.5)
    else:
        sheet((0, 1, 2, 3), OUT + 's-cards-1.png'); sheet((4, 5, 6, 7), OUT + 's-cards-2.png')
