# set 321 note 310: measure sheet of every shop-screen frame (numbers in UI units, measured on s302_s321hud5 shots
# with S321-measure-tools: s321dump-patch.py rects + edge.py / ink.py pixel profiles). Usage: python S321-measure-sheet.py <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
OUT = sys.argv[1]
PC = 'D:/GitHub/automon-scratch/out/s302_s321space_pc/8_prepH_hybrid.png'
PH = 'D:/GitHub/automon-scratch/out/s302_s321space_ph/8_prepH_hybrid.png'
SPC, SPH = 1920 / 868, 1688 / 1038
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', n)
FB = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
RED, GRN, YEL, CYA, WHT = (255, 70, 70), (90, 230, 120), (255, 210, 60), (90, 220, 255), (240, 240, 240)
pc = Image.open(PC).convert('RGB'); ph = Image.open(PH).convert('RGB')


def panel(src, S, box, Z):
    x0, y0, x1, y1 = box
    im = src.crop((round(x0 * S), round(y0 * S), round(x1 * S), round(y1 * S)))
    im = im.resize((round((x1 - x0) * Z), round((y1 - y0) * Z)), Image.LANCZOS if Z / S < 1 else Image.NEAREST)
    d = ImageDraw.Draw(im)
    T = lambda x, y: ((x - x0) * Z, (y - y0) * Z)
    return im, d, T


def dim(d, T, a, b, txt, col, horiz, at, size=15, side=0):
    """dimension line from a to b (UI) along x (horiz) or y, at the other coordinate 'at'."""
    if horiz:
        p, q = T(a, at), T(b, at)
        d.line([p, q], fill=col, width=2)
        for e in (p, q): d.line([(e[0], e[1] - 5), (e[0], e[1] + 5)], fill=col, width=2)
        tx, ty = (p[0] + q[0]) / 2, p[1] + (8 if side else -size - 8)
    else:
        p, q = T(at, a), T(at, b)
        d.line([p, q], fill=col, width=2)
        for e in (p, q): d.line([(e[0] - 5, e[1]), (e[0] + 5, e[1])], fill=col, width=2)
        tx, ty = p[0] + (8 if side == 0 else -8), (p[1] + q[1]) / 2 - size / 2
    f = FB(size)
    w = d.textlength(txt, font=f)
    if horiz: tx -= w / 2
    elif side: tx -= w
    d.rectangle([tx - 3, ty - 1, tx + w + 3, ty + size + 3], fill=(0, 0, 0))
    d.text((tx, ty), txt, fill=col, font=f)


def vline(d, T, x, ya, yb, col):
    for y in range(int(ya), int(yb), 3):
        d.line([T(x, y), T(x, y + 1.5)], fill=col, width=1)


panels = []
im, d, T = panel(pc, SPC, (52, 6, 292, 140), 4.2)
dim(d, T, 63.7, 72.8, '9.1', YEL, True, 62, side=1)
dim(d, T, 14.0, 22.2, '8.2', GRN, False, 170)
dim(d, T, 35.3, 41.6, '6.3', GRN, False, 170)
dim(d, T, 75.5, 81.8, '6.3', GRN, False, 170)
dim(d, T, 106.7, 114.4, '7.7', GRN, False, 170)
dim(d, T, 73.2, 80.9, '7.7', GRN, True, 70, side=1)
dim(d, T, 73.2, 80.9, '7.7', GRN, True, 100, side=1)
vline(d, T, 80.9, 17, 104, CYA)
dim(d, T, 262.2, 270.3, '8.1', GRN, True, 50)
dim(d, T, 259.5, 270.3, '10.8', YEL, True, 88)
dim(d, T, 271.3, 278.9, '7.6', GRN, True, 30)
dim(d, T, 71.9, 79.1, '7.2', GRN, True, 135, side=1, size=13)
dim(d, T, 258.1, 265.8, '7.7', GRN, True, 135, side=1, size=13)
panels.append((im, '1 · แผงร้าน กลุ่มซ้าย', ['ขอบในแผงซ้าย 9.1 · แถวทอง บน 8.2 → ปุ่ม 6.3 · สุ่ม↔ล็อก 6.3 · ล็อก→ขอบล่าง 7.7',
  'ตัวหนังสือปุ่ม 7.7 · เหรียญทองตรงแนวตัวหนังสือ (ฟ้า) · ไอคอนสุ่ม 8.1 / ล็อก 10.8 (กลางคอลัมน์เดียวกัน)',
  'ปุ่ม→เส้นแบ่ง 7.6 · ป้าย Lv ซ้าย 7.2 ขวา 7.7 · สุ่มใหม่สูง 34 · ล็อกสูง 25']))
im, d, T = panel(pc, SPC, (270, 6, 816, 124), 2.4)
dim(d, T, 279.8, 288.0, '8.2', GRN, True, 98, size=14)
for a, b in ((384.7, 390.5), (487.8, 493.6), (590.9, 596.7), (693.9, 699.7)):
    dim(d, T, a, b, '5.8', GRN, True, 98, size=14)
dim(d, T, 797.9, 806.1, '8.2', GRN, True, 98, size=14)
dim(d, T, 14.5, 22.6, '8.1', GRN, False, 440, size=14)
dim(d, T, 106.7, 114.4, '7.7', GRN, False, 440, size=14)
panels.append((im, '2 · การ์ดร้าน', ['การ์ดกว้าง 96.9 สูง 84.1 (เท่าเดิม) · ห่างกัน 5.8 · เส้นแบ่ง→การ์ด 8.2 · การ์ดท้าย→ขอบแผง 8.2', 'บน 8.1 ล่าง 7.7 · แผงสูงขึ้น 6.5 แคบลง ~47 อยู่กลางจอเหมือนเดิม']))
im, d, T = panel(pc, SPC, (4, 126, 80, 330), 3.4)
dim(d, T, 13.6, 21.7, '8.1', GRN, True, 177, size=13, side=1)
dim(d, T, 52.9, 60.6, '7.7', GRN, True, 177, size=13, side=1)
dim(d, T, 131.1, 142.0, '10.9', YEL, False, 40, size=12)
dim(d, T, 171.3, 176.8, '5.5', GRN, False, 70, size=13, side=1)
dim(d, T, 252.7, 259.9, '7.2', YEL, False, 70, size=13, side=1)
dim(d, T, 287.1, 293.0, '5.9', GRN, False, 70, size=13, side=1)
panels.append((im, '3 · แถบเผ่า', ['ชิดขอบจอซ้าย 12 · ใต้ป้าย Lv 10.9 · ในแถว ซ้าย 8.1 ขวา 7.7 · เหรียญ↔ตัวเลข 5.5', 'ห่างแถว 5.5–7.2 (เส้นกรอบภาพวาดไม่คม วัดคลาด ±1) · แถวสูง 27.5']))
im, d, T = panel(pc, SPC, (6, 418, 212, 478), 4.6)
dim(d, T, 0, 12.2, '12', GRN, True, 446, size=13, side=1)
dim(d, T, 14.5, 23.1, '8.6', GRN, True, 433, size=14)
dim(d, T, 189.9, 198.0, '8.1', GRN, True, 433, size=14)
dim(d, T, 468.4, 478, '11.6', GRN, False, 150, size=13)
for a, b, t in ((68.3, 74.1, '5.8'), (75.0, 80.5, '5.5'), (144.2, 156.0, '11.8')):
    dim(d, T, a, b, t, CYA, True, 459, size=13, side=1)
panels.append((im, '4 · กล่องรอบ', ['ซ้าย 12 ล่าง 11.6 จากขอบจอ · ขอบใน 8.6 / 8.1 · ของอยู่กลางกรอบ (คลาด 0.5)', 'เส้นคั่น 5.8 | 5.5 · ถ้วย→หัวใจ 11.8']))
im, d, T = panel(pc, SPC, (194, 378, 704, 480), 2.0)
dim(d, T, 200.7, 236.9, '36.2', CYA, True, 430, size=13)
dim(d, T, 662.8, 699.8, '37.0', CYA, True, 430, size=13)
dim(d, T, 243.2, 251.4, '8.2', GRN, True, 455, size=12, side=1)
dim(d, T, 385.6, 393.8, '8.2', GRN, False, 280, size=12)
dim(d, T, 457.5, 464.7, '7.2', GRN, False, 280, size=12)
dim(d, T, 311.9, 318.3, '6.4', GRN, True, 412, size=12)
dim(d, T, 468.4, 480, '11.6', GRN, False, 450, size=12)
panels.append((im, '5 · ม้านั่ง', ['อยู่กลางระหว่างกล่องรอบกับเริ่มสู้ (36.2 | 37.0) · ถาด→ช่อง 8.2 / 8.2 / 7.2 · ช่องห่าง 6.4', 'ช่องกว้าง 61.5 สูง 63.7 (เท่าเดิม) · ล่าง 11.6 จากขอบจอ']))
im, d, T = panel(pc, SPC, (690, 392, 868, 480), 4.4)
dim(d, T, 704.3, 741.4, '37.1', GRN, True, 470, size=14)
dim(d, T, 817.4, 853.5, '36.1', GRN, True, 470, size=14)
dim(d, T, 856.7, 868, '11.3', GRN, True, 430, size=13)
dim(d, T, 468.4, 480, '11.6', GRN, False, 790, size=13)
panels.append((im, '6 · ปุ่มเริ่มสู้', ['ดาบ + คำ อยู่กลาง (37.1 | 36.1) · ขวา 11.3 ล่าง 11.6 จากขอบจอ · ขนาดปุ่มเท่าเดิม 157 × 68']))
def whole(src, S, Z, marks, title, notes):
    W = 868 if S == SPC else 1038
    im, d, T = panel(src, S, (0, 0, W, 480), Z)
    for m in marks: dim(d, T, *m)
    panels.append((im, title, notes))
whole(pc, SPC, 1.15, [
    (0, 12.2, '12', GRN, False, 300, 14),
    (0, 12.2, '12', GRN, True, 240, 14, 1),
    (0, 12.2, '12', GRN, True, 440, 14, 1),
    (856.7, 868, '11', GRN, True, 380, 14),
    (468.4, 480, '11.6', GRN, False, 120, 14),
    (468.4, 480, '11.6', GRN, False, 470, 14),
    (468.4, 480, '11.6', GRN, False, 780, 14),
], '7 · ทั้งจอ PC', ['ขอบจอ: บน 12 (แผงร้าน) · ซ้าย 12 (แถบเผ่า + กล่องรอบ) · ขวา 11.3 (เริ่มสู้) · ล่าง 11.6 (กล่องรอบ · ม้านั่ง · เริ่มสู้ เท่ากันแล้ว)',
  'แผงร้านอยู่กลางจอ (B2) · ตัวเลขทั้งหมดวัดจากเส้นกรอบที่เห็นในภาพ คลาด ±1'])
# compose: 2 columns
W = 2000
pad = 24
layout = []
y = 70
col_x = [pad, W // 2 + pad // 2]
pairs = [(0, 1), (2, 3), (4, 5), (6,)]
for pr in pairs:
    h = 0
    for k, idx in enumerate(pr):
        im, title, notes = panels[idx]
        cw = (W - 3 * pad) // 2 if len(pr) == 2 else W - 2 * pad
        sc = min(1.0, cw / im.width)
        im2 = im.resize((round(im.width * sc), round(im.height * sc)), Image.LANCZOS) if sc < 1 else im
        x = col_x[k] if len(pr) == 2 else pad
        layout.append((im2, title, notes, x, y))
        h = max(h, 34 + im2.height + 10 + 26 * len(notes) + 20)
    y += h
sheet = Image.new('RGB', (W, y + 10), (14, 16, 20))
sd = ImageDraw.Draw(sheet)
sd.text((pad, 18), 'set 321 · note 310b · ขนาดแต่ละจุดหลังปรับ (แพทเทิร์น A2: ขอบจอ 12 · ระหว่างกลุ่ม 12 · ในกลุ่ม 6 · ขอบใน 8) · หน่วย UI', fill=WHT, font=FB(30))
for im2, title, notes, x, y0 in layout:
    sd.text((x, y0), title, fill=YEL, font=FB(22))
    sheet.paste(im2, (x, y0 + 34))
    for i, n in enumerate(notes):
        sd.text((x, y0 + 34 + im2.height + 8 + 26 * i), '• ' + n, fill=WHT, font=F(18))
sheet.save(OUT)
print(sheet.size)
