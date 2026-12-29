# set 407v: the shield line in the fight panel.   python -I sheet407v.py <before shot> <shots dir (th, en)> <out jpg>
import sys
from PIL import Image, ImageDraw, ImageFont

before, src, out = sys.argv[1:4]
F = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 24)
OWN, FOE = (1330, 280, 1914, 850), (30, 280, 614, 850)
CELLS = [(before, OWN, "ก่อน"), (src + "/th/4.png", OWN, "หลัง · สถานะเต็ม (7 บรรทัด เลื่อนดูต่อ)"), (src + "/th/1.png", OWN, "หลัง · เกราะ + บัฟ + ช็อต"),
         (src + "/th/11.png", FOE, "หลัง · ศัตรูมีแค่เกราะ"), (src + "/en/4.png", OWN, "หลัง · อังกฤษ"), (src + "/en/11.png", FOE, "หลัง · อังกฤษ มีแค่เกราะ")]
w, h = 584, 570
s = Image.new("RGB", (3 * (w + 16) + 16, 2 * (h + 52) + 12), (24, 28, 34))
d = ImageDraw.Draw(s)
for i, (f, b, t) in enumerate(CELLS):
    x, y = 16 + (i % 3) * (w + 16), 6 + (i // 3) * (h + 52)
    d.text((x, y), t, font=F, fill=(240, 222, 170))
    s.paste(Image.open(f).convert("RGB").crop(b), (x, y + 42))
s.save(out, quality=94)
