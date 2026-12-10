# r4r E2 look check: panel crops E1 (before E2) | E2 | diff x4 for the 4 panel states + the closed screen (whole, 1/3 size)
import sys
from PIL import Image, ImageChops, ImageDraw
A = "D:/GitHub/automon-scratch/s342h/out_s339u4r_d1/e1_%s.png"
B = "D:/GitHub/automon-scratch/s342h/out_s339u4r_e2/e2post_q_%s.png"
out = sys.argv[1]
states = ["1_board1", "2_pl2", "3_hl5", "4_shop"]
closed = Image.open(A % "5_closed").convert("RGB")
rows = []
for s in states:
    a = Image.open(A % s).convert("RGB"); b = Image.open(B % s).convert("RGB")
    m = ImageChops.difference(a, closed).convert("L").point(lambda v: 255 if v > 40 else 0)
    bb = m.getbbox()
    bb = (max(bb[0] - 8, 0), max(bb[1] - 8, 0), min(bb[2] + 8, a.width), min(bb[3] + 8, a.height))
    ca, cb = a.crop(bb), b.crop(bb)
    d = ImageChops.difference(ca, cb).point(lambda v: min(255, v * 4))
    n = sum(1 for v in ImageChops.difference(ca, cb).convert("L").getdata() if v > 8)
    print(s, "panel bbox", bb, "px differing >8:", n)
    rows.append((s, n, [ca, cb, d]))
a5 = Image.open(A % "5_closed").convert("RGB"); b5 = Image.open(B % "5_closed").convert("RGB")
d5 = ImageChops.difference(a5, b5)
print("5_closed whole-screen px differing >8:", sum(1 for v in d5.convert("L").getdata() if v > 8))
sm = lambda im: im.resize((im.width // 3, im.height // 3))
rows.append(("5_closed (1/3)", -1, [sm(a5), sm(b5), sm(d5.point(lambda v: min(255, v * 4)))]))
W = max(sum(im.width for im in r[2]) + 40 for r in rows); H = sum(max(im.height for im in r[2]) + 24 for r in rows) + 24
sheet = Image.new("RGB", (W, H), (24, 24, 28)); dr = ImageDraw.Draw(sheet)
dr.text((8, 4), "r4r E2 look check: E1 (before E2) | E2 | diff x4", fill=(255, 255, 255))
y = 24
for name, n, ims in rows:
    dr.text((8, y), name + ("" if n < 0 else "  (px differing: %d)" % n), fill=(255, 220, 120)); y += 14
    x = 8
    for im in ims:
        sheet.paste(im, (x, y)); x += im.width + 12
    y += max(im.height for im in ims) + 10
sheet.save(out); print("sheet", out)
