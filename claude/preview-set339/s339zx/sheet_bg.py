# set 339zx: sheet of the see-through sell zone. python sheet_bg.py <dir of the shots> <out dir>
import sys
from PIL import Image, ImageDraw, ImageFont
D, O = sys.argv[1:3]
F = lambda s: ImageFont.truetype('D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-Bold.ttf', s)
BG, INK, DIM, GOLD = (24, 28, 36), (238, 234, 222), (160, 166, 178), (232, 196, 106)
B = (130, 10, 1800, 262)
rows = [('ตอนนี้', 'แผ่นทึบทับร้านทั้งแผง (ผิด หลุดมาตั้งแต่ 21 ธ.ค.)', 'dth-now-mid', INK),
        ('A1  เห็นร้านลาง ๆ + กล่องอยู่หน้าตัวละคร (แนะนำ)', 'อ่านราคาได้ตลอด', 'dth-over-mid', GOLD),
        ('A2  เห็นร้านลาง ๆ + ตัวละครอยู่หน้ากล่อง', 'เห็นตัวละครเต็มตัว แต่บังราคาตอนลากมากลางแผง', 'dth-under-mid', GOLD),
        ('ทั้งสองแบบ ตอนลากไปทางซ้าย', 'กล่องอยู่กลางเสมอ', 'dth-over-left', INK),
        ('ทั้งสองแบบ ตอนเพิ่งยก ยังไม่เข้าเขตขาย', 'มืดน้อยกว่า เส้นยังเป็นสีทอง', 'dth-over-before', INK)]
P, LAB = 26, 62
W, H = B[2] - B[0], B[3] - B[1]
S = Image.new('RGB', (W + P * 2, (LAB + H + 14) * len(rows) + P), BG)
d = ImageDraw.Draw(S)
y = 10
for t, sub, n, c in rows:
    d.text((P, y), t, font=F(34), fill=c)
    d.text((P + d.textlength(t, font=F(34)) + 24, y + 9), sub, font=F(25), fill=DIM)
    S.paste(Image.open(f'{D}/{n}.png').convert('RGB').crop(B), (P, y + LAB - 8))
    y += LAB + H + 14
S.save(f'{O}/s339zx-1-see-through.png')
print(S.size)
