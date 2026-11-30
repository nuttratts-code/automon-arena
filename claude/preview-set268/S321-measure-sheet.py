# set 321 note 310: measure sheet of every shop-screen frame (numbers in UI units, measured on s302_s321hud5 shots
# with S321-measure-tools: s321dump-patch.py rects + edge.py / ink.py pixel profiles). Usage: python S321-measure-sheet.py <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
OUT = sys.argv[1]
PC = 'D:/GitHub/automon-scratch/out/s302_s321hud5_pc/8_prepH_hybrid.png'
PH = 'D:/GitHub/automon-scratch/out/s302_s321hud5_ph/8_prepH_hybrid.png'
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
# 1 left shop group
im, d, T = panel(pc, SPC, (24, 6, 262, 132), 4.2)
dim(d, T, 37.1, 43.9, '6.8', RED, True, 66, side=1)
dim(d, T, 15.8, 19.0, '3.2', YEL, False, 140)
dim(d, T, 32.1, 37.5, '5.4', YEL, False, 140)
dim(d, T, 73.2, 79.6, '6.4', YEL, False, 140)
dim(d, T, 105.8, 109.4, '3.6', RED, False, 140)
dim(d, T, 44.3, 54.7, '10.4', GRN, True, 70, side=1)
dim(d, T, 44.3, 54.7, '10.4', GRN, True, 100, side=1)
vline(d, T, 54.7, 17, 104, CYA)
dim(d, T, 50.2, 54.7, '4.5', RED, True, 18)
dim(d, T, 215.2, 242.3, '27.1', YEL, True, 50)
dim(d, T, 211.6, 242.3, '30.7', YEL, True, 88)
dim(d, T, 242.3, 254.1, '11.8', YEL, True, 30)
dim(d, T, 43.9, 52.0, '8.1', GRN, True, 128, side=1, size=13)
dim(d, T, 231.0, 238.0, '7.0', GRN, True, 128, side=1, size=13)
panels.append((im, '1 · แผงร้าน กลุ่มซ้าย (ทอง · สุ่มใหม่ · ล็อก · ป้าย Lv)',
               ['แผงร้าน: ขอบในซ้าย 6.8 · ล่าง 3.6 (ขวาสุดของแผง 10.4 → ดูแผ่น 2) = ไม่เท่ากัน',
                'แถวทอง: บน 3.2 ล่าง 5.4 = เกือบกลาง (สูงไป 1) · เหรียญทองเยื้องซ้ายกว่าตัวหนังสือปุ่ม 4.5',
                'ปุ่มสุ่ม↔ล็อก ห่าง 6.4 · ตัวหนังสือปุ่มชิดซ้าย 10.4 เท่ากันทั้ง 2 ปุ่ม · ไอคอนกลางคอลัมน์ขวา (ตรงกัน)',
                'ป้าย Lv: ซ้าย 8.1 ขวา 7.0 = กลางแล้ว · ปุ่ม/ป้ายเส้นซ้ายตรงกัน (43.9)']))
# 2 cards
im, d, T = panel(pc, SPC, (240, 8, 842, 116), 2.25)
dim(d, T, 255.0, 265.8, '10.8', YEL, True, 98, size=14)
for a, b in ((363.0, 378.8), (476.0, 491.9), (589.1, 604.9), (702.1, 717.9)):
    dim(d, T, a, b, '15.8', YEL, True, 98, size=14)
dim(d, T, 816.0, 826.4, '10.4', YEL, True, 98, size=14)
dim(d, T, 15.8, 21.7, '5.9', RED, False, 430, size=14)
dim(d, T, 105.8, 109.4, '3.6', RED, False, 430, size=14)
panels.append((im, '2 · การ์ดร้าน 5 ใบในแผง',
               ['การ์ดกว้าง 97.2 · ห่างกัน 15.8 เท่ากันทุกช่อง · เส้นแบ่ง→การ์ดแรก 10.8 · การ์ดท้าย→ขอบแผง 10.4',
                'แนวตั้ง: บน 5.9 ล่าง 3.6 = การ์ดต่ำกว่ากลางแผง 1.2']))
# 3 tribe column
im, d, T = panel(pc, SPC, (8, 142, 76, 326), 3.4)
dim(d, T, 16.3, 20.8, '4.5', RED, True, 182, size=13, side=1)
dim(d, T, 54.7, 63.7, '9.0', RED, True, 182, size=13, side=1)
dim(d, T, 151.4, 154.2, '2.8', YEL, False, 44, size=12)
dim(d, T, 172.7, 176.3, '3.6', YEL, False, 44, size=12)
dim(d, T, 176.8, 183.1, '6.3', YEL, False, 70, size=13, side=1)
dim(d, T, 254.5, 259.9, '5.4', YEL, False, 70, size=13, side=1)
dim(d, T, 287.5, 293.0, '5.5', YEL, False, 70, size=13, side=1)
panels.append((im, '3 · แถบเผ่าด้านซ้าย',
               ['ในแถว: ซ้าย 4.5 ขวา 9.0 = ของชิดซ้าย 2.3 · บน 2.8 ล่าง 3.6',
                'ห่างระหว่างแถว 5.4–6.3 (แถวแรกห่างกว่า) · ตัวคั่นเผ่าที่ยังไม่ครบ 17']))
# 4 round box
im, d, T = panel(pc, SPC, (14, 418, 226, 478), 4.6)
dim(d, T, 24.9, 29.5, '4.6', YEL, True, 433, size=14)
dim(d, T, 207.1, 214.7, '7.6', YEL, True, 433, size=14)
dim(d, T, 428.1, 436.3, '8.2', RED, False, 166, size=14)
dim(d, T, 452.5, 466.6, '14.1', RED, False, 166, size=14)
for a, b, t in ((74.1, 84.1, '10'), (85.0, 94.5, '9.5'), (112.6, 119.8, '7.2'), (158.2, 173.1, '14.9'), (189.9, 198.0, '8.1')):
    dim(d, T, a, b, t, CYA, True, 459, size=13, side=1)
panels.append((im, '4 · กล่องรอบ (รอบ · ถ้วย · หัวใจ)',
               ['ของในกล่องสูงกว่ากลาง 3 (บน 8.2 ล่าง 14.1) · ซ้าย 4.6 ขวา 7.6',
                'ช่องข้างใน 10 · 9.5 · 7.2 · 14.9 · 8.1 = ไม่เป็นจังหวะเดียวกัน']))
# 5 bench
im, d, T = panel(pc, SPC, (250, 390, 694, 479), 2.25)
dim(d, T, 259.9, 267.2, '7.3', GRN, True, 455, size=13, side=1)
dim(d, T, 676.8, 684.0, '7.2', GRN, True, 455, size=13, side=1)
dim(d, T, 397.8, 402.8, '5.0', YEL, False, 300, size=13)
dim(d, T, 466.1, 471.5, '5.4', YEL, False, 300, size=13)
for a, b, t in ((327.8, 336.4, '8.6'), (397.8, 406.0, '8.2'), (467.9, 476.0, '8.1'), (536.6, 545.2, '8.6'), (606.7, 615.3, '8.6')):
    dim(d, T, a, b, t, GRN, True, 415, size=13)
panels.append((im, '5 · ม้านั่ง (ถาด + 6 ช่อง)',
               ['ถาด→ช่อง: ซ้าย 7.3 ขวา 7.2 บน 5.0 ล่าง 5.4 = เกือบเท่า · ช่องห่างกัน 8.1–8.6',
                'ถาดล่างห่างขอบจอแค่ 5.3 (กล่องรอบ 11.6 · ปุ่มเริ่มสู้ 10.3)']))
# 6 fight
im, d, T = panel(pc, SPC, (690, 394, 862, 476), 4.6)
dim(d, T, 701.2, 731.0, '29.8', RED, True, 470, size=14)
dim(d, T, 809.0, 850.4, '41.4', RED, True, 470, size=14)
panels.append((im, '6 · ปุ่มเริ่มสู้',
               ['ดาบ + คำ เยื้องซ้าย 5.8 (ซ้าย 29.8 ขวา 41.4) · แนวตั้งกลางแล้ว']))


# 7 + 8 whole screen
def whole(src, S, Z, marks, title, notes):
    W = 868 if S == SPC else 1038
    im, d, T = panel(src, S, (0, 0, W, 480), Z)
    for m in marks: dim(d, T, *m)
    panels.append((im, title, notes))


whole(pc, SPC, 1.15, [
    (0, 13.1, '13.1', YEL, False, 300, 14),
    (0, 34.4, '34', RED, True, 60, 14, 1),
    (0, 15.4, '15', RED, True, 240, 14, 1),
    (0, 21.7, '22', RED, True, 440, 14, 1),
    (831, 868, '37', RED, True, 60, 14, 1),
    (853.5, 868, '14.5', YEL, True, 380, 14),
    (469.7, 480, '10.3', YEL, False, 780, 14),
    (468.4, 480, '11.6', YEL, False, 120, 14),
    (474.7, 480, '5.3', RED, False, 470, 14),
    (125.7, 149.2, '23.5', CYA, False, 40, 14),
    (217, 256.8, '39.8', CYA, True, 447, 14),
    (687.2, 697.1, '9.9', CYA, True, 430, 14, 1),
], '7 · ทั้งจอ PC (1920×1061 · 1 หน่วย = 2.21 px)',
    ['ขอบจอซ้าย 3 ค่า: แผงร้าน 34 · แถบเผ่า 15 · กล่องรอบ 22 · ขวา: แผงร้าน 37 · ปุ่มเริ่มสู้ 14.5',
     'ขอบล่าง: ม้านั่ง 5.3 · ปุ่มเริ่มสู้ 10.3 · กล่องรอบ 11.6 · บน: แผงร้าน 13.1',
     'ระหว่างกลุ่ม: ป้าย Lv→แถบเผ่า 23.5 · กล่องรอบ→ม้านั่ง 39.8 · ม้านั่ง→เริ่มสู้ 9.9'])
whole(ph, SPH, 0.96, [
    (0, 120.5, '120', RED, True, 60, 14, 1),
    (915, 1038, '123', RED, True, 60, 14, 1),
    (217, 341.9, '125', CYA, True, 447, 14),
    (0, 15.4, '15', RED, True, 240, 14, 1),
], '8 · ทั้งจอมือถือ (1688×780 · 1 หน่วย = 1.63 px · จอกว้างกว่า 170 หน่วย)',
    ['แผงร้านอยู่กลางจอ (ซ้าย 120 ขวา 123) แต่แถบเผ่า/กล่องรอบชิดซ้าย 15/22 → เส้นซ้ายไม่ตรงกัน',
     'กล่องรอบ→ม้านั่ง 125 (ม้านั่งอยู่ใต้การ์ด) · ของอื่นในกรอบเท่า PC ทุกค่า (หน่วยเดียวกัน)'])

# patterns table
pat_rows = [
    ('', 'ตอนนี้', 'A1 แน่น', 'A2 กลาง', 'A3 โปร่ง'),
    ('M ขอบจอ (ทุกกรอบนอกสุด)', '5–37', '12', '12', '16'),
    ('G ระหว่างกลุ่ม', '9.9–40', '8', '12', '16'),
    ('S ระหว่างของกลุ่มเดียวกัน (การ์ด · ช่องม้านั่ง · แถวเผ่า · สุ่ม↔ล็อก)', '5.4–15.8', '4', '6', '8'),
    ('P ขอบในกรอบ→ของข้างใน (ทุกกรอบ)', '2.8–10.8', '6', '8', '10'),
    ('ของกลางกรอบทั้ง 2 แกน (กล่องรอบ · เริ่มสู้ · แถวเผ่า · การ์ด)', 'เยื้อง 1–6', 'ทุกแบบ', 'ทุกแบบ', 'ทุกแบบ'),
    ('แผงร้านสูงขึ้น (การ์ดสูงเท่าเดิม 84)', '—', '+2.5', '+6.5', '+10.5'),
    ('แผงร้านแคบลง (ช่องการ์ด 15.8→S + ขอบใน P)', '—', '−63', '−47', '−31'),
    ('ปุ่มสุ่ม/ล็อก (ทอง+สุ่ม+ล็อก ต้องลงในความสูงแผง)', '—', 'เท่าเดิม', 'เตี้ยลง 3', 'เตี้ยลง 7'),
]
f = F(17); fb = FB(17)
colw = [600, 130, 130, 130, 130]
tab = Image.new('RGB', (sum(colw) + 20, 34 * len(pat_rows) + 20), (22, 26, 32))
td = ImageDraw.Draw(tab)
for i, r in enumerate(pat_rows):
    x = 10
    for j, c in enumerate(r):
        td.text((x + 6, 14 + i * 34), c, fill=YEL if i == 0 or j == 0 else WHT, font=fb if i == 0 else f)
        x += colw[j]
    td.line([(10, 10 + (i + 1) * 34 - 2), (sum(colw) + 10, 10 + (i + 1) * 34 - 2)], fill=(60, 66, 76))
panels.append((tab, 'แพทเทิร์นระยะ (หน่วย UI · PC ×2.21 px · มือถือ ×1.63 px)',
               ['ทุกแบบใช้กฎเดียวกันทั้งจอ: 4 ตัวเลข M · G · S · P + ของอยู่กลางกรอบ',
                'แดง = ไม่เท่ากัน/เยื้อง · เหลือง = ค่าที่ต้องเข้าแพทเทิร์น · เขียว = เท่ากันอยู่แล้ว · ฟ้า = ช่องระหว่างกลุ่ม/ในกล่อง']))

# compose: 2 columns
W = 2000
pad = 24
layout = []
y = 70
col_x = [pad, W // 2 + pad // 2]
pairs = [(0, 1), (2, 3), (4, 5), (6,), (7,), (8,)]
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
sd.text((pad, 18), 'set 321 · แผ่นวัดหน้าร้าน (ภาพ s321hud5) · ตัวเลข = หน่วย UI', fill=WHT, font=FB(30))
for im2, title, notes, x, y0 in layout:
    sd.text((x, y0), title, fill=YEL, font=FB(22))
    sheet.paste(im2, (x, y0 + 34))
    for i, n in enumerate(notes):
        sd.text((x, y0 + 34 + im2.height + 8 + 26 * i), '• ' + n, fill=WHT, font=F(18))
sheet.save(OUT)
print(sheet.size)
