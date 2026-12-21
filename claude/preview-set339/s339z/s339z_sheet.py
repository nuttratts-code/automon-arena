# set 339z sheet: python s339z_sheet.py <1920 shots> <1600 shots> <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
d, d2, out = sys.argv[1:4]
F = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf' if b else 'C:/Windows/Fonts/LeelawUI.ttf', s)
Y = [517, 433, 373, 314]; Y2 = [438, 367, 316, 266]   # emblem top per tier (shot px, from the RECT lines)
T = ['ยังไม่ครบ', 'ทองแดง (2 ตัว)', 'เงิน (4 ตัว)', 'ทอง (6 ตัว)']
GR, YL = (150, 160, 170), (255, 214, 110)
s = Image.new('RGB', (1720, 1500), (24, 28, 34)); q = ImageDraw.Draw(s)
q.text((20, 12), 'แถบเผ่าซ้ายจอ · ไอคอนโล่ (ถ่ายจากหน้าร้านจริง)', font=F(30), fill='white')
for r, (v, t) in enumerate([('now', 'ตอนนี้'), ('A', 'โล่ A')]):
    y = 92 + r * 392
    q.text((20, y + 150), t, font=F(30), fill=YL)
    for l in range(4):
        x = 150 + l * 390
        if r == 0: q.text((x, 60), T[l] + ' · ขยาย 8 เท่า', font=F(20, False), fill=GR)
        s.paste(Image.open(f'{d}/{l}-closed-{v}.png').convert('RGB').crop((5, Y[l], 53, Y[l] + 48)).resize((384, 384), 0), (x, y))
q.text((20, 884), 'ขนาดจริง จอ 1920 · แถบตอนกดเปิด', font=F(20, False), fill=GR)
q.text((20, 1226), 'ขนาดจริง จอ 1600', font=F(20, False), fill=GR)
for r, v in enumerate(['now', 'A']):
    for l in range(4):
        x = 20 + r * 850 + l * 210
        if l == 0: q.text((x, 912), ['ตอนนี้', 'โล่ A'][r], font=F(22), fill=YL)
        for im, y, box in ((Image.open(f'{d}/{l}-open-{v}.png'), 946, (0, 296, 172, 566)), (Image.open(f'{d2}/{l}-open-{v}.png'), 1256, (0, 252, 146, 480))):
            s.paste(im.convert('RGB').crop(box), (x, y))
s.save(out)
