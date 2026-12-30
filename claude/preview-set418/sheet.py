# set 418b: both dishes big, at 72 px and at 36 px (real pixels + x4 look) on the dark plate colour. python sheet.py <white.png> <pot.png> <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
W, H = 1500, 1010
bg = Image.new("RGB", (W, H), (13, 22, 31))
d = ImageDraw.Draw(bg)
f = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 26)
for n, (p, t) in enumerate(zip(sys.argv[1:3], ("ชามขาว", "หม้อดินไทย"))):
    x = 40 + n * 730
    im = Image.open(p).convert("RGBA")
    d.text((x, 20), t, font=f, fill=(230, 225, 210))
    big = im.resize((680, 680), Image.LANCZOS); bg.paste(big, (x, 65), big)
    for k, (s, dx) in enumerate(((72, 0), (36, 130))):
        sm = im.resize((s, s), Image.LANCZOS)
        bg.paste(sm, (x + dx, 830), sm)
        d.text((x + dx, 790), "%d px" % s, font=f, fill=(150, 160, 170))
    z = im.resize((36, 36), Image.LANCZOS).resize((180, 180), Image.NEAREST)
    bg.paste(z, (x + 270, 815), z)
    d.text((x + 270, 775), "36 px ขยาย 5 เท่า", font=f, fill=(150, 160, 170))
bg.save(sys.argv[3])
