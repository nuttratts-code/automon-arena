# set 407u: before / after of the state lines + the gap over the food button.   python -I sheet407u.py <s407t shots dir> <out dir>
import sys
from PIL import Image, ImageDraw, ImageFont

src, out = sys.argv[1], sys.argv[2]
BOX = (1330, 600, 1890, 880)   # lower part of the own panel
F = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 26)
im = lambda f: Image.open(f"{src}/{f}.png").convert("RGB")


def gap(f):   # button's gold top line, then the last flame pixel above it (icon column)
    p = im(f)
    gold = lambda c: all(abs(a - b) < 12 for a, b in zip(c, (196, 160, 88)))
    top = next(y for y in range(740, 790) if sum(gold(p.getpixel((x, y))) for x in range(1356, 1410)) > 40)
    hot = [y for y in range(top - 30, top - 1) if any(p.getpixel((x, y))[0] > 190 and p.getpixel((x, y))[2] < 110 for x in range(1346, 1372))]
    return top, hot[-1], top - hot[-1] - 1


for f in ["th/4", "u_th/4", "u_en/4", "u_real/4"]:
    try: print(f, "button top, last flame row, gap:", gap(f))
    except Exception as e: print(f, "not measured", repr(e))

cells = [("th/4", "ก่อน"), ("u_th/4", "หลัง"), ("u_en/4", "หลัง · อังกฤษ"), ("u_real/4", "หลัง · มีครบ 13 สถานะ (เลื่อนดูต่อได้)")]
w, h = BOX[2] - BOX[0], BOX[3] - BOX[1]
s = Image.new("RGB", (2 * (w + 16) + 16, 2 * (h + 56) + 16), (24, 28, 34))
d = ImageDraw.Draw(s)
for i, (f, t) in enumerate(cells):
    x, y = 16 + (i % 2) * (w + 16), 8 + (i // 2) * (h + 56)
    d.text((x, y), t, font=F, fill=(240, 222, 170))
    s.paste(im(f).crop(BOX), (x, y + 44))
s.save(f"{out}/s407u-0-lines.jpg", quality=94)
