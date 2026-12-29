# set 339y spot 2 sheet: python s339y_shield_sheet.py <1920 shots> <1600 shots> <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
d, d2, out = sys.argv[1:4]
F = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf' if b else 'C:/Windows/Fonts/LeelawUI.ttf', s)
V = [('real', 'ตอนนี้', 'ขอบเป็นเส้นบาง 2 เส้น'), ('A', 'A · ขอบขาวหนา', 'รวม 2 เส้นเป็นแถบเดียว'), ('B', 'B · ขอบขาวบาง', 'เส้นนอกเส้นเดียว'), ('C', 'C · โล่ขาวทึบ', 'ดาบเป็นช่องดำ')]
CW, X0 = 440, 20
s = Image.new('RGB', (X0 * 2 + CW * 4, 1120), (24, 28, 34)); q = ImageDraw.Draw(s)
q.text((X0, 14), 'จุดที่ 2 · ไอคอนเผ่ารูปโล่บนการ์ดเทา (ถ่ายจากการ์ดจริง)', font=F(30), fill='white')
for i, (v, t, sub) in enumerate(V):
    x = X0 + i * CW
    im, im2 = (Image.open(f'{p}/{v}.png').convert('RGB') for p in (d, d2))
    q.text((x, 66), t, font=F(28), fill=(255, 214, 110)); q.text((x, 104), sub, font=F(20, False), fill=(200, 208, 216))
    q.text((x, 140), 'ขยาย 8 เท่า', font=F(18, False), fill=(150, 160, 170))
    s.paste(im.crop((635, 55, 685, 103)).resize((400, 384), 0), (x, 166))
    q.text((x, 562), 'ขนาดจริง จอ 1920 (แถวร้าน + ม้านั่ง)', font=F(18, False), fill=(150, 160, 170))
    s.paste(im.crop((632, 46, 852, 236)), (x, 588)); s.paste(im.crop((863, 46, 1043, 236)), (x + 225, 588))
    s.paste(im.crop((403, 840, 607, 1018)), (x, 790)); s.paste(im.crop((632, 840, 822, 1018)), (x + 209, 790))
    q.text((x, 978), 'ขนาดจริง จอ 1600', font=F(18, False), fill=(150, 160, 170))
    s.paste(im2.crop((523, 40, 923, 140)), (x, 1004))
s.save(out)
