# set 339z spot 3 sheet: python s339z_fight_sheet.py <shots dir> <th|en> <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
d, lang, out = sys.argv[1:4]
F = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf' if b else 'C:/Windows/Fonts/LeelawUI.ttf', s)
ST = [('fight', 'ปกติ'), ('boss', 'รอบบอส'), ('empty', 'บอร์ดว่าง'), ('confirm', 'กดครั้งแรก รอยืนยัน'), ('xs', 'มีตัวในช่องล้น')]
V = [('now', 'ตอนนี้'), ('A', 'A · จัดกลางทั้งชุด'), ('B', 'B · ดาบอยู่ที่เดิม')]
w, h = Image.open(f'{d}/{lang}-fight-now.png').size
s = Image.new('RGB', (190 + (w + 14) * 3, 60 + (h + 14) * 5), (24, 28, 34)); q = ImageDraw.Draw(s)
for i, (v, t) in enumerate(V):
    x = 180 + i * (w + 14); q.text((x, 12), t, font=F(28), fill=(255, 214, 110))
    for r, (st, n) in enumerate(ST):
        y = 60 + r * (h + 14)
        s.paste(Image.open(f'{d}/{lang}-{st}-{v}.png').convert('RGB'), (x, y))
        if i == 0: q.multiline_text((12, y + h // 2 - 20), n.replace(' รอ', '\nรอ').replace('ช่อง', '\nช่อง'), font=F(22), fill='white')
s.save(out)
