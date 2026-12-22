# set 339zz: the built bought slot. python -I sheet_built.py <work dir>
import sys
from PIL import Image, ImageDraw, ImageFont
W = sys.argv[1]; S = W + '/s339zz_built/'
FB = ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', 22)
rows = [('real-bought', (420, 0, 1920, 262), 'ซื้อไป 2 ตัว (ภาพจากเกมตัวอย่าง s342h/g)'), ('real-sell', (420, 0, 1920, 262), 'ตอนลากตัวมาขาย: รอยเท้าจางลงตามร้าน'),
        ('lth-bought', (250, 0, 1366, 215), 'ธีมสว่าง จอ 1366')]
H = sum(b[3] - b[1] + 44 for _, b, _ in rows)
im = Image.new('RGB', (1500, H), (24, 26, 30)); d = ImageDraw.Draw(im); y = 0
for n, b, t in rows:
    d.text((14, y + 8), t, font=FB, fill=(255, 214, 120)); im.paste(Image.open(S + n + '.png').convert('RGB').crop(b), (0, y + 40)); y += b[3] - b[1] + 44
im.save(W + '/s339zz-3-built.png'); print(im.size)
