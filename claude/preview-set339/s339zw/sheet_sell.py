# set 339zw: sheet of the sell text box samples. python sheet_sell.py <dir of the shots> <out dir>
import sys
from PIL import Image, ImageDraw, ImageFont
D, O = sys.argv[1:3]
F = lambda s: ImageFont.truetype('D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-Bold.ttf', s)
BG, INK, DIM, GOLD = (24, 28, 36), (238, 234, 222), (160, 166, 178), (232, 196, 106)
B = (140, 24, 1190, 262)           # left 2/3 of the shop panel at 1920
W, H = B[2] - B[0], B[3] - B[1]
im = lambda n: Image.open(f'{D}/dth-{n}.png').convert('RGB')
rows = [('ตอนนี้', 'ตัวละครทับกล่อง อ่านราคาไม่ได้', 'now-mid', None),
        ('S1  กล่องอยู่ซ้าย', 'กลางกล่องตรงกับกลางปุ่มสุ่มใหม่ / ล็อก', 's1-mid', 's1-left'),
        ('S2  กล่องอยู่กลาง วาดทับตัวละคร', 'อ่านได้ตลอด แต่บังตัวละครที่กำลังขาย', 's2-mid', 's2-left'),
        ('S3  กล่องอยู่ซ้าย + วาดทับตัวละคร (แนะนำ)', 'ลากขึ้นตรงๆ ไม่บังกัน ลากไปซ้ายก็ยังอ่านได้', 's3-mid', 's3-left')]
P, LAB = 26, 78
S = Image.new('RGB', (P * 3 + W * 2, 64 + (LAB + H + 14) * 4 + 10), BG)
d = ImageDraw.Draw(S)
d.text((P, 14), 'ลากตัวละครขึ้นตรงๆ (กลางแผง)', font=F(26), fill=DIM)
d.text((P * 2 + W, 14), 'ลากตัวละครไปทางซ้าย', font=F(26), fill=DIM)
y = 64
for t, sub, a, b in rows:
    d.text((P, y + 4), t, font=F(32), fill=GOLD if t != 'ตอนนี้' else INK)
    x = P + d.textlength(t, font=F(32)) + 22
    d.text((x, y + 12), sub, font=F(23), fill=DIM)
    y += LAB - 22
    S.paste(im(a).crop(B), (P, y))
    if b:
        S.paste(im(b).crop(B), (P * 2 + W, y))
    else:                          # the off-centre text, x2
        z = 2
        for k, (n, box, cap) in enumerate([(None, None, 'กล่องเดิม: ซ้าย 19 px ขวา 12 px'), ('s3-mid', None, 'แก้แล้ว (ทุกแบบ): ซ้ายขวาเท่ากัน')]):
            src = Image.open(f'{D}/box-old.png').convert('RGB') if k == 0 else im('s3-mid').crop((240, 70, 510, 200))
            src = src.resize((src.width * 19 // 10, src.height * 19 // 10), Image.LANCZOS)
            px = P * 2 + W + k * (src.width + 24)
            S.paste(src, (px, y - 8))
            d.text((px, y + H - 6), cap, font=F(21), fill=DIM)
    y += H + 22 + 14
S.save(f'{O}/s339zw-2-sell-box.png')
print(S.size)
