# set 339zy: sheet of the built sell box. python -I sheet_built.py <dir of the shots> <out png>
import sys
from PIL import Image, ImageDraw, ImageFont
D, O = sys.argv[1:3]
F = lambda s: ImageFont.truetype('D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-Bold.ttf', s)
BG, INK, DIM = (24, 28, 36), (238, 234, 222), (160, 166, 178)
B = (130, 10, 1800, 262)
rows = [('เพิ่งยกตัวละคร', 'ยังไม่เข้าเขตขาย มืดน้อย เส้นยังเป็นสีทอง', 'real-before'),
        ('ลากเข้าเขตขาย', 'เห็นร้านลาง ๆ ตัวละครอยู่หน้ากล่อง', 'real-mid'),
        ('ลากไปทางซ้าย', 'กล่องอยู่กลางเสมอ', 'real-left'),
        ('ปล่อยแล้ว', 'ขายเสร็จ เงิน 9 → 12 ร้านกลับมาปกติ', 'real-sold'),
        ('ภาษาอังกฤษ', '', 'den-left')]
P, LAB = 26, 62
W, H = B[2] - B[0], B[3] - B[1]
S = Image.new('RGB', (W + P * 2, (LAB + H + 14) * len(rows) + P), BG)
d = ImageDraw.Draw(S)
y = 10
for t, sub, n in rows:
    d.text((P, y), t, font=F(34), fill=INK)
    d.text((P + d.textlength(t, font=F(34)) + 24, y + 9), sub, font=F(25), fill=DIM)
    S.paste(Image.open(f'{D}/{n}.png').convert('RGB').crop(B), (P, y + LAB - 8))
    y += LAB + H + 14
S.save(O)
