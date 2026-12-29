# set 339z spot 3b sheet: python s339z_empty_sheet.py <1920 shots> <out.png> · D2 = PIL paste of the game's own label (no red bar)
import sys
from PIL import Image, ImageDraw, ImageFont
d, out = sys.argv[1:3]
F = lambda s: ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', s)
o = lambda n: Image.open(f'{d}/{n}.png').convert('RGB')
b, n, p = o('e-th-before-D1'), o('e-th-press-now'), o('e-th-press-D1')
d2 = p.copy(); band = (0, 290, 1920, 366); d2.paste(b.crop(band), band)     # red bar away
lab = (1560, 815, 1870, 876); d2.paste(n.crop(lab), lab)
L = [('ก่อนกด · ตอนนี้', o('e-th-before-now')), ('ก่อนกด · แบบใหม่: ไม่มีป้าย ปุ่มสีเต็ม', b), ('หลังกด · D1 แถบแดงเดิมของเกม', p), ('หลังกด · D2 ป้ายเหนือปุ่ม ไม่มีแถบแดง', d2)]
w, h = 960, int(960 * b.height / 1920)
s = Image.new('RGB', (w * 2 + 30, (h + 56) * 2), (24, 28, 34)); q = ImageDraw.Draw(s)
for i, (t, im) in enumerate(L):
    x, y = (i % 2) * (w + 20) + 5, (i // 2) * (h + 56)
    q.text((x + 6, y + 8), t, font=F(26), fill=(255, 214, 110)); s.paste(im.resize((w, h), Image.LANCZOS), (x, y + 50))
s.save(out)
