# set 415n: rows of crops from n_film.gd. usage: python n_sheet.py <out.jpg> <w> <h> <zoom> "<tag/film>|<x>|<y>|<title>" ...
import glob, sys
from PIL import Image, ImageDraw, ImageFont
B = "D:/GitHub/automon-scratch/s411fx/"
out, W, H, Z = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
F = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 22)
rows = []
for a in sys.argv[5:]:
    n, x, y, t = a.split("|")
    fs = sorted(glob.glob(B + n + "_[0-9][0-9].png"))
    sp = 1920 / 864.0
    cx, cy = int(float(x) * sp), int(float(y) * sp)
    x0 = max(0, min(1920 - W, cx - W // 2)); y0 = max(0, cy - H // 2)
    ims = []
    for f in fs:
        im = Image.open(f).convert("RGB").crop((x0, y0, x0 + W, y0 + H)).resize((W * Z, H * Z), Image.NEAREST)
        ims.append(((int(f[-6:-4]) - 1) / 60.0, im))
    rows.append((t, ims))
n = max(len(r[1]) for r in rows)
S = Image.new("RGB", (14 + n * (W * Z + 12), len(rows) * (H * Z + 46) + 10), (24, 27, 34))
d = ImageDraw.Draw(S)
for j, (t, ims) in enumerate(rows):
    y = 8 + j * (H * Z + 46)
    for i, (s, im) in enumerate(ims):
        d.text((14 + i * (W * Z + 12), y), ("%s · " % t if i == 0 else "") + "%.2f วิ" % s, font=F, fill=(250, 246, 230))
        S.paste(im, (14 + i * (W * Z + 12), y + 32))
S.save(out, quality=90)
print(S.size)
