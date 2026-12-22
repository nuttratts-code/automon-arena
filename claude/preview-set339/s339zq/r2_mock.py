"""set 339zq r2: PIL mock of 3 shop-bar fixes on fresh s342h/g shots (nothing in the game is edited).
usage: python -I r2_mock.py <shots dir> <out dir>"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

S, O = Path(sys.argv[1]), Path(sys.argv[2])
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", n)
dark = Image.open(S / "th/1600x900-dark-prep.png").convert("RGB").crop((95, 10, 1505, 253))
light = Image.open(S / "th/1366x768-light-prep-late.png").convert("RGB")

# --- 1. odds row (crop px at 1600x900): text / gem blocks, moved as "difference from the plate"
ITEMS = [(95, 167), (170, 222), (245, 297), (320, 372), (395, 447)]
Y0, Y1 = 207, 229
CLEAN = [93, 169, 224, 243, 299, 318, 374, 393, 449]  # plate columns with nothing on them


def plate(px, x, y):
    a = max([c for c in CLEAN if c <= x] or [CLEAN[0]])
    b = min([c for c in CLEAN if c >= x] or [CLEAN[-1]])
    p, q = px[a, y], px[b, y]
    t = 0 if a == b else (x - a) / (b - a)
    return tuple(p[i] + (q[i] - p[i]) * t for i in range(3))


def odds(shift, grow):
    src, out = dark.load(), dark.copy()
    px = out.load()
    if grow:  # wider tag: its right end (cut corner) moves, plate colour in between
        for y in range(205, 232):
            end = [src[x, y] for x in range(449, 466)]
            for x in range(449, 449 + grow):
                px[x, y] = src[449, y]
            for i, c in enumerate(end):
                px[449 + grow + i, y] = c
    base = out.copy().load()
    for y in range(Y0, Y1):
        for x in range(95, 448):
            px[x, y] = tuple(round(v) for v in plate(src, x, y))
    for (a, b), d in zip(ITEMS, shift):
        for y in range(Y0, Y1):
            for x in range(a, b):
                s, p = src[x, y], plate(src, x, y)
                q = plate(src, x + d, y) if x + d <= 449 else base[x + d, y]
                px[x + d, y] = tuple(max(0, min(255, round(q[i] + s[i] - p[i]))) for i in range(3))
    return out


a1 = odds([0, 7, 14, 21, 28], 28)          # columns stay as wide as "100%", 7 px more between them
w = [b - a for a, b in ITEMS]
g = (447 - 95 - sum(w)) / 4                # same gap between what is SEEN, tag width unchanged
xs, x = [], 95.0
for i, (a, b) in enumerate(ITEMS):
    xs.append(round(x) - a)
    x += w[i] + g
a2 = odds(xs, 0)
print("A2 shifts", xs, "gap", g)

# --- 2. light theme: empty slot frame takes the dark-theme line (the plate is dark in both themes now)
L0, L1 = (185, 203, 213), (52, 80, 94)
lt = light.copy()
p = lt.load()
for y in range(30, 175):
    for x in range(442, 772):
        c = p[x, y]
        t = min(1.0, max(0.0, (sum(c) / 3 - 27) / (sum(L0) / 3 - 27)))
        if t > 0.02:
            p[x, y] = tuple(round(18 + (L1[i] - 18) * t) if t > 0.3 else c[i] for i in range(3))

# --- 3. seam dots: the 2 px where two frame pieces meet take their left neighbour's colour
full = Image.open(S / "th/1600x900-dark-prep.png").convert("RGB")
fx = full.copy()
q = fx.load()
for y in list(range(66, 70)) + list(range(137, 140)) + list(range(143, 147)) + list(range(196, 200)):
    for a in (134, 478):
        ref = q[a - 3, y]
        for k in range(-1, 3):
            if abs(sum(q[a + k, y]) - sum(ref)) > 12:
                q[a + k, y] = ref


def zoom(im, box, k):
    c = im.crop(box)
    return c.resize((c.width * k, c.height * k), 0)


rows = [
    ("1. แถวเปอร์เซ็นต์ · ตอนนี้: 100% เกือบชนเพชรเขียว", zoom(dark, (20, 200, 500, 236), 3)),
    ("1 แบบ A1 · ช่องกว้างเท่ากันเหมือนเดิม เพิ่มระยะระหว่างช่อง (ป้ายยาวขึ้น 28 พิกเซล)", zoom(a1, (20, 200, 500, 236), 3)),
    ("1 แบบ A2 · ระยะที่ตาเห็นเท่ากันทุกช่อง ป้ายยาวเท่าเดิม", zoom(a2, (20, 200, 500, 236), 3)),
    ("2. ธีมสว่าง กรอบช่องว่าง · ตอนนี้", light.crop((80, 10, 1290, 215))),
    ("2 หลังแก้ · ใช้สีกรอบเดียวกับธีมมืด", lt.crop((80, 10, 1290, 215))),
]
W = 1440
H = sum(r[1].height + 44 for r in rows) + 44 + 330
s = Image.new("RGB", (W, H), (20, 20, 24))
d = ImageDraw.Draw(s)
y = 0
for t, im in rows:
    d.text((10, y + 8), t, font=F(24), fill=(255, 210, 110))
    s.paste(im, (0, y + 44))
    y += im.height + 44
d.text((10, y + 8), "3. จุดดำตรงรอยต่อกรอบปุ่ม (ขยาย 10 เท่า) · ซ้าย = ตอนนี้ · ขวา = หลังแก้", font=F(24), fill=(255, 210, 110))
for i, im in enumerate((full, fx)):
    s.paste(zoom(im, (112, 180, 182, 212), 10), (i * 720, y + 50))
s.save(O / "s339zq-2-samples.png")
