# set 407w: shield words on the HP line.   python -I sheet407w.py <before sheet s407v-0-shield.jpg> <shots dir (w_th, w_en)> <out jpg>
import sys
from PIL import Image, ImageDraw, ImageFont

before, src, out = sys.argv[1:4]
F = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 24)
OWN, FOE = (1330, 280, 1914, 850), (30, 280, 614, 850)
CELLS = [(before, (616, 48, 1200, 618), "ก่อน"), (src + "/w_th/4.png", OWN, "หลัง · สถานะเต็ม"), (src + "/w_th/8.png", FOE, "หลัง · HP 4 หลัก"),
         (src + "/w_th/11.png", FOE, "หลัง · มีแค่เกราะ"), (src + "/w_en/8.png", FOE, "หลัง · อังกฤษ HP 4 หลัก"), (src + "/w_th/5.png", OWN, "หลัง · ล้มแล้ว")]
w, h = 584, 570
s = Image.new("RGB", (3 * (w + 16) + 16, 2 * (h + 52) + 12), (24, 28, 34))
d = ImageDraw.Draw(s)
for i, (f, b, t) in enumerate(CELLS):
    x, y = 16 + (i % 3) * (w + 16), 6 + (i // 3) * (h + 52)
    d.text((x, y), t, font=F, fill=(240, 222, 170))
    s.paste(Image.open(f).convert("RGB").crop(b), (x, y + 42))
s.save(out, quality=94)
