# set 339y spot 1 sheet: python s339y_sheet.py <shots dir> <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
d, out = sys.argv[1:3]
F = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf' if b else 'C:/Windows/Fonts/LeelawUI.ttf', s)
CW, CH, Z = 560, 44, 2
COL = [('now', 'ตอนนี้'), ('A', 'A · แถบยาวตามเนื้อหา'), ('C', 'B · แถบยาวเท่าเดิม')]
SUB = {'now': 'ระยะไม่เท่ากัน', 'A': 'ระยะเท่ากันและคงที่ทุกรอบ ปลายแถบขยับตามเลข', 'C': 'แถบไม่ขยับ ระยะเท่ากันในแต่ละรอบ แต่กว้างแคบต่างกันข้ามรอบ'}
ROUNDS = (1, 6, 10, 14)
L, G = 110, 14
W = L + CW * Z + 30
H = 70 + len(COL) * (70 + len(ROUNDS) * (CH * Z + G)) + 10
s = Image.new('RGB', (W, H), (24, 28, 34)); q = ImageDraw.Draw(s)
q.text((24, 18), 'จุดที่ 1 · แถบโอกาสใต้ร้าน แบบ O2 (ขยาย 2 เท่า)', font=F(30), fill='white')
y = 74
for m, t in COL:
    q.text((24, y + 4), t, font=F(28), fill=(255, 214, 110)); x = 24 + q.textlength(t, font=F(28)) + 20
    q.text((x, y + 10), SUB[m], font=F(21, False), fill=(200, 208, 216)); y += 54
    for r in ROUNDS:
        q.text((24, y + 28), f'รอบ {r}', font=F(22, False), fill=(200, 208, 216))
        c = Image.open(f'{d}/{m}-r{r}.png').convert('RGB').crop((150, 246, 150 + CW, 246 + CH))
        s.paste(c.resize((CW * Z, CH * Z), Image.LANCZOS), (L, y)); y += CH * Z + G
    y += 16
s.save(out)
