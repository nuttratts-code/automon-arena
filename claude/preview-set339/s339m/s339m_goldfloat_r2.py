# set 339m round 2: owner picked look 4 (font) WITHOUT the dark outline, matched to the gold value label.
# Gold value = IBM Plex Sans Thai SemiBold 15 (theme ShopGold) + base Label shadow: colour (0,0.02,0.06,0.85),
# offset y 1, no outline. Screen scale 1061/480 = 2.2104 → font 33 px, shadow 2 px down.
# Sheet: size (same as value / 0.8) x colour (bright / soft like the gold pastel). Rise = 16 px (owner F1).
import sys
from PIL import Image, ImageDraw, ImageFont

BASE, OUT, FONTDIR = sys.argv[1], sys.argv[2], sys.argv[3]
K = 1061 / 480
SH = (0, 5, 15)
COLS = {"bright": ((255, 84, 72), (96, 222, 104)), "soft": ((255, 128, 112), (150, 232, 140))}


def label(s, col, size, alpha=1.0):
    f = ImageFont.truetype(FONTDIR + "/IBMPlexSansThai-SemiBold.ttf", size)
    s = s.replace("-", "−")
    bb = f.getbbox(s, stroke_width=2)
    so = round(1 * K)
    im = Image.new("RGBA", (bb[2] - bb[0] + 8, bb[3] - bb[1] + 8 + so), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    o = (4 - bb[0], 4 - bb[1])
    # Godot Label shadow: shadow_outline_size 1 → a soft 2 px stroke, 0.85 alpha, offset y
    d.text((o[0], o[1] + so), s, font=f, fill=SH + (int(217 * alpha),), stroke_width=2, stroke_fill=SH + (int(217 * alpha),))
    d.text(o, s, font=f, fill=col + (int(255 * alpha),))
    return im


base = Image.open(BASE).convert("RGBA")
xs, ys = [], []
for y in range(25, 85):
    for x in range(205, 400):
        r, g, b, _ = base.getpixel((x, y))
        if r > 230 and 190 < g < 225 and 100 < b < 140:
            xs.append(x); ys.append(y)
vx0, vx1, vy0, vy1 = min(xs), max(xs), min(ys), max(ys)
cy = (vy0 + vy1) // 2
VALUE_PX = round(15 * K)  # 33


def place(s, col, size, rise, alpha=1.0, base_img=None):
    im = (base_img or base).copy()
    f = label(s, col, size, alpha)
    # same baseline idea: centre the float on the value's centre line, then rise
    im.alpha_composite(f, (vx1 + 8, cy - f.height // 2 - rise))
    return im


CROP = (140, 0, 640, 120)
ZOOM = (vx0 - 50, cy - 45, vx0 + 130, cy + 25)
sizes = [(VALUE_PX, "ขนาดเท่าตัวเลขเงิน (33 px)"), (round(VALUE_PX * 0.8), "เล็กกว่า 0.8 (26 px)")]
th = ImageFont.truetype(FONTDIR + "/IBMPlexSansThai-SemiBold.ttf", 26)
ths = ImageFont.truetype(FONTDIR + "/IBMPlexSansThai-Regular.ttf", 20)
cw, ch = CROP[2] - CROP[0], CROP[3] - CROP[1]
zw, zh = (ZOOM[2] - ZOOM[0]) * 4, (ZOOM[3] - ZOOM[1]) * 4
row_h = 44 + max(zh, ch * 2 + 30) + 20
rows = [(sz, sl, ck) for ck in ("bright", "soft") for sz, sl in sizes]
W = 30 + cw + 30 + zw + 30 + zw + 30
H = 70 + row_h * len(rows) + 30
sheet = Image.new("RGBA", (W, H), (24, 27, 33, 255))
d = ImageDraw.Draw(sheet)
d.text((30, 18), "รอบ 2 · แบบ 4 ไม่มีขอบดำ · เงาเหมือนตัวเลขเงิน (เงาเข้มลง 2 px) · ซ้าย = ขนาดจริง 1920 · ขวา = ×4 · ภาพกลางทาง (ลอยขึ้น 8 px)", font=ths, fill=(220, 224, 230))
y = 70
names = {"bright": "สีสด", "soft": "สีอ่อนโทนเดียวกับเหลืองทอง"}
n = 0
for sz, sl, ck in rows:
    n += 1
    d.text((30, y), "ข%d · %s · %s" % (n, names[ck], sl), font=th, fill=(255, 255, 255))
    red, green = COLS[ck]
    for i, (s, col) in enumerate([("-1", red), ("+13", green)]):
        im = place(s, col, sz, 8)
        sheet.alpha_composite(im.crop(CROP), (30, y + 44 + i * (ch + 30)))
        sheet.alpha_composite(im.crop(ZOOM).resize((zw, zh), Image.NEAREST), (30 + cw + 30 + i * (zw + 30), y + 44))
    y += row_h
sheet.convert("RGB").save(OUT + "/s339m-r2-goldfloat-sheet.png")

# motion strip (row 1 look), rise 16 px (F1)
strip = Image.new("RGBA", (cw * 4 + 30 * 5, ch + 80), (24, 27, 33, 255))
ds = ImageDraw.Draw(strip)
for i, (rise, al, t) in enumerate([(0, 1.0, "0.0 วิ โผล่"), (5, 1.0, "0.25 วิ"), (11, 0.8, "0.5 วิ"), (16, 0.35, "0.7 วิ จาง")]):
    im = place("+13", COLS["bright"][1], VALUE_PX, rise, al)
    strip.alpha_composite(im.crop(CROP), (30 + i * (cw + 30), 50))
    ds.text((30 + i * (cw + 30), 14), t, font=ths, fill=(220, 224, 230))
strip.convert("RGB").save(OUT + "/s339m-r2-goldfloat-motion.png")
print("ok", vx0, vx1, vy0, vy1, VALUE_PX)
