# set 339zw: sheet of what was built in s342h/g + a light theme row under the sell box sheet. python sheet_built.py <scratch s339zw> <scratch s339zv> <out dir>
import sys
from PIL import Image, ImageDraw, ImageFont
W, V, O = sys.argv[1:4]
F = lambda s: ImageFont.truetype('D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-Bold.ttf', s)
BG, INK, DIM, GOLD = (24, 28, 36), (238, 234, 222), (160, 166, 178), (232, 196, 106)
op = lambda p: Image.open(p).convert('RGB')
# 1 built
a = op(f'{W}/s339zw_offer/real-dth-win2.png').crop((270, 230, 1650, 840))
b = op(f'{W}/s339zw_offer/den-win-flag.png').crop((270, 150, 1650, 930))
z = lambda p: op(p).crop((1040, 150, 1550, 245)).resize((1020, 190), 0)
c, d2 = z(f'{V}/cards/d1920-price-now.png'), z(f'{W}/s339zv_cards/real-c-price-now.png')
P = 26
S = Image.new('RGB', (P * 3 + 1380 * 2, 70 + 780 + 70 + 190 + P), BG)
d = ImageDraw.Draw(S)
d.text((P, 14), 'หน้าเลือกอาหารหลังชนะ (ใส่แล้ว)', font=F(34), fill=GOLD)
d.text((P * 2 + 1380, 14), 'อังกฤษ: การ์ดที่ต้องเลือกเผ่า กว้างเท่ากันทุกใบแล้ว', font=F(34), fill=GOLD)
S.paste(a, (P, 70)); S.paste(b, (P * 2 + 1380, 70))
d.text((P, 866), 'ราคาที่เงินไม่พอ: เดิม', font=F(30), fill=DIM)
d.text((P * 2 + 1380, 866), 'ใส่แล้ว: แดงสว่างขึ้น ราคาไม่ขยับ', font=F(30), fill=GOLD)
S.paste(c, (P, 920)); S.paste(d2, (P * 2 + 1380, 920))
S.save(f'{O}/s339zw-1-built.png'); print(S.size)
# 2 light theme row
s = op(f'{O}/s339zw-2-sell-box.png')
T = Image.new('RGB', (s.width, s.height + 330), BG); T.paste(s, (0, 0))
d = ImageDraw.Draw(T); y = s.height - 6
d.text((P, y), 'ธีมสว่าง', font=F(32), fill=INK)
d.text((P + 130, y + 8), 'ตัวหนังสือเดิมเป็นสีดำบนกล่องดำ แก้เป็นสีขาวเหมือนธีมมืด (ทุกแบบ)', font=F(23), fill=DIM)
box = (100, 14, 1000, 190)
for k, n in enumerate(('lth-now-off', 'lth-s3-mid')):
    m = op(f'{W}/s339zw_sell/{n}.png').crop(box); m = m.resize((1050, 1050 * m.height // m.width), Image.LANCZOS)
    T.paste(m, (P + k * (1050 + P), y + 54))
    d.text((P + k * (1050 + P), y + 54 + m.height + 4), 'เดิม' if k == 0 else 'แก้แล้ว', font=F(23), fill=DIM)
T.save(f'{O}/s339zw-2-sell-box.png'); print(T.size)
