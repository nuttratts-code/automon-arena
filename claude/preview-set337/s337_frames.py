# set 337 r1: pixel 9-slice frame variants for the shop plate (owner A1 + all shop frames).
# Sample sheet only (ui-preview 3b). Drawn in dots; 1 dot = 0.5 UI unit (same dot as px12 icons / px_num).
# Real size on a 1920x1080 screen: 1 UI unit = 2.25 px -> 1 dot = 1.125 px (nearest), shown under each big view.
import sys
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1] if len(sys.argv) > 1 else "s337_frames.png"
DARK = (12, 9, 5, 255)
GD = (120, 88, 36, 255)    # dark gold
GB = (214, 172, 74, 255)   # bright gold
GL = (246, 214, 128, 255)  # light gold (bevel top)
GS = (92, 64, 26, 255)     # shade gold (bevel bottom)
INL = (58, 72, 84, 255)    # inner light line
FILL = (19, 32, 45, 230)   # navy, alpha 0.9

VARIANTS = [
    ("a", "a ใกล้ของเดิม (ทอง 2 ชั้น + เส้นในจาง)", [DARK, GD, GB, GB, GD, DARK, INL]),
    ("b", "b นูน (ขอบบน/ซ้ายสว่าง ล่าง/ขวาเข้ม)", "bevel"),
    ("c", "c บาง (ทอง 2 จุด)", [DARK, GB, GB, DARK]),
    ("d", "d ทองสองเส้น", [DARK, GB, GB, DARK, GD, DARK]),
]


def frame(w, h, cut, layers):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(h):
        for x in range(w):
            sides = {"l": x, "t": y, "r": w - 1 - x, "b": h - 1 - y,
                     "tl": x + y - cut, "br": (w - 1 - x) + (h - 1 - y) - cut}
            side = min(sides, key=sides.get)
            d = sides[side]
            if d < 0:
                continue
            if layers == "bevel":
                lit = side in ("l", "t", "tl")
                lay = [DARK, GL if lit else GS, GB, GB, GD, DARK]
            else:
                lay = layers
            px[x, y] = lay[d] if d < len(lay) else FILL
    return im


def font(sz):
    for f in ("C:/Windows/Fonts/LeelUIsl.ttf", "C:/Windows/Fonts/LeelawUI.ttf", "C:/Windows/Fonts/tahoma.ttf"):
        try:
            return ImageFont.truetype(f, sz)
        except OSError:
            pass
    return ImageFont.load_default()


DOTPX = 1.125
# ShopPlate 734.5 x 96 UI units, OddsTag 243 x 32 UI units -> dots = units * 2
PLATE = (1469, 192, 12)
TAG = (486, 64, 6)
BIG = 4
BG = (70, 96, 60, 255)  # grass-ish so the see-through fill reads

f_t, f_s = font(30), font(20)
rows = []
for key, label, lay in VARIANTS:
    p = frame(*PLATE[:2], PLATE[2], lay)
    t = frame(*TAG[:2], TAG[2], lay)
    big = p.crop((0, 0, 70, 48)).resize((70 * BIG * 2, 48 * BIG * 2), Image.NEAREST)
    big_br = p.crop((PLATE[0] - 70, PLATE[1] - 48, PLATE[0], PLATE[1])).resize((70 * BIG * 2, 48 * BIG * 2), Image.NEAREST)
    real_p = p.resize((round(PLATE[0] * DOTPX), round(PLATE[1] * DOTPX)), Image.NEAREST)
    real_t = t.resize((round(TAG[0] * DOTPX), round(TAG[1] * DOTPX)), Image.NEAREST)
    rows.append((label, big, big_br, real_p, real_t))

W = 1720
H = sum(60 + r[1].height + 30 + r[3].height + 20 + r[4].height + 40 for r in rows) + 80
sheet = Image.new("RGBA", (W, H), BG)
dr = ImageDraw.Draw(sheet)
dr.text((20, 20), "set 337 r1 · กรอบพิกเซลใหม่ · บน: มุมซ้ายบน/ขวาล่าง ขยาย ×8 · ล่าง: ขนาดจริงบนจอ 1920×1080 (ป้ายร้าน + ป้ายโอกาส)", font=f_s, fill=(255, 255, 255, 255))
y = 70
for label, big, big_br, real_p, real_t in rows:
    dr.text((20, y), label, font=f_t, fill=(255, 240, 200, 255))
    y += 50
    sheet.alpha_composite(big, (20, y))
    sheet.alpha_composite(big_br, (40 + big.width, y))
    y += big.height + 20
    sheet.alpha_composite(real_p, (20, y))
    y += real_p.height + 15
    sheet.alpha_composite(real_t, (20, y))
    y += real_t.height + 40
sheet.crop((0, 0, W, y)).save(OUT)
print("saved", OUT, W, y)
