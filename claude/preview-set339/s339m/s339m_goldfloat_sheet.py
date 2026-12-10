# set 339m: gold float number looks (owner A1 at the gold chip, B1 one sum, C1 tick, D1 list sheet first)
# Base = newest sample shot (s342h/g, 339l probe 1920x1061). PIL only, no Godot change.
import sys
from PIL import Image, ImageDraw, ImageFont

BASE = sys.argv[1]
OUT = sys.argv[2]
FONTDIR = sys.argv[3]  # s342h/g/data/fonts

# px_num.gd glyphs (5x8) + plus / minus in the same style
G = {
    "0": [".WWW.", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
    "1": ["..WW.", ".WWW.", "WWWW.", "..WW.", "..WW.", "..WW.", "..WW.", "WWWWW"],
    "2": [".WWW.", "WW.WW", "...WW", "..WW.", ".WW..", "WW...", "WW...", "WWWWW"],
    "3": ["WWWW.", "...WW", "...WW", ".WWW.", "...WW", "...WW", "...WW", "WWWW."],
    "5": ["WWWWW", "WW...", "WW...", "WWWW.", "...WW", "...WW", "WW.WW", ".WWW."],
    "+": ["......", "..WW..", "..WW..", "WWWWWW", "WWWWWW", "..WW..", "..WW..", "......"],
    "-": ["....", "....", "....", "WWWW", "WWWW", "....", "....", "...."],
}
LINE = (12, 16, 22)
GREEN = (96, 222, 104)
RED = (255, 84, 72)


def px_text(s, col, dot, alpha=1.0):
    gl = [G[c] for c in s]
    w = sum(max(len(r) for r in g) for g in gl) + len(gl) - 1
    h = 8
    pad = 2
    im = Image.new("RGBA", ((w + pad * 2) * dot, (h + pad * 2) * dot), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    fill = set()
    x0 = 0
    for g in gl:
        gw = max(len(r) for r in g)
        for y, row in enumerate(g):
            for x, ch in enumerate(row):
                if ch == "W":
                    fill.add((x0 + x, y))
        x0 += gw + 1
    a = int(255 * alpha)
    # soft shadow 1 dot down-right, then 1-dot dark outline, then fill (px_num look)
    for (x, y) in fill:
        X, Y = (x + pad + 1) * dot, (y + pad + 1) * dot
        d.rectangle([X, Y, X + dot - 1, Y + dot - 1], fill=(0, 0, 0, int(110 * alpha)))
    for (x, y) in fill:
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                X, Y = (x + pad + dx) * dot, (y + pad + dy) * dot
                d.rectangle([X, Y, X + dot - 1, Y + dot - 1], fill=LINE + (a,))
    for (x, y) in fill:
        c = col if y < 6 else tuple(int(v * 0.78) for v in col)
        X, Y = (x + pad) * dot, (y + pad) * dot
        d.rectangle([X, Y, X + dot - 1, Y + dot - 1], fill=c + (a,))
    return im


def font_text(s, col, size, alpha=1.0):
    f = ImageFont.truetype(FONTDIR + "/IBMPlexSansThai-SemiBold.ttf", size)
    s = s.replace("-", "−")
    bb = f.getbbox(s, stroke_width=2)
    im = Image.new("RGBA", (bb[2] - bb[0] + 6, bb[3] - bb[1] + 6), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    a = int(255 * alpha)
    d.text((3 - bb[0] + 1, 3 - bb[1] + 1), s, font=f, fill=(0, 0, 0, int(110 * alpha)), stroke_width=2, stroke_fill=(0, 0, 0, int(110 * alpha)))
    d.text((3 - bb[0], 3 - bb[1]), s, font=f, fill=col + (a,), stroke_width=2, stroke_fill=LINE + (a,))
    return im


def coin_from(base, box):
    return base.crop(box).convert("RGBA")


base = Image.open(BASE).convert("RGBA")
# measure the gold value "79" (ShopGold colour) right of the coin, in the top row of the chip
xs, ys = [], []
for y in range(25, 85):
    for x in range(205, 400):
        r, g, b, _ = base.getpixel((x, y))
        if r > 230 and 190 < g < 225 and 100 < b < 140:
            xs.append(x)
            ys.append(y)
vx0, vx1, vy0, vy1 = min(xs), max(xs), min(ys), max(ys)
print("gold value bbox", vx0, vx1, vy0, vy1)
cy = (vy0 + vy1) // 2
# coin icon left of the value
coin = coin_from(base, (165, vy0 - 4, vx0 - 6, vy1 + 4))


def variant(kind, s, col, alpha=1.0):
    if kind == "px2":
        return px_text(s, col, 2, alpha)
    if kind == "px3":
        return px_text(s, col, 3, alpha)
    if kind == "font":
        return font_text(s, col, 22, alpha)
    if kind == "pxcoin":
        t = px_text(s, col, 2, alpha)
        c = coin.resize((coin.width * 2 // 3, coin.height * 2 // 3), Image.NEAREST)
        if alpha < 1:
            c.putalpha(c.getchannel("A").point(lambda v: int(v * alpha)))
        im = Image.new("RGBA", (t.width + c.width + 2, max(t.height, c.height)), (0, 0, 0, 0))
        im.alpha_composite(t, (0, (im.height - t.height) // 2))
        im.alpha_composite(c, (t.width + 2, (im.height - c.height) // 2))
        return im
    raise ValueError(kind)


def place(kind, s, col, rise, alpha=1.0):
    """float starts just right of the value, vertically centred, then rises `rise` px"""
    im = base.copy()
    f = variant(kind, s, col, alpha)
    x = vx1 + 8
    y = cy - f.height // 2 - rise
    im.alpha_composite(f, (x, y))
    return im


CROP = (140, 0, 640, 120)    # gold chip + room above (1:1 screen px at 1920x1061)
ZOOM = (vx0 - 50, cy - 45, vx0 + 130, cy + 25)  # x4 detail
kinds = [("px2", "แบบ 1 · เลขพิกเซล (เหมือนป้ายสถิติ) ขนาดเล็ก"),
         ("pxcoin", "แบบ 2 · เลขพิกเซล + เหรียญเล็ก"),
         ("px3", "แบบ 3 · เลขพิกเซล ใหญ่ขึ้น 1.5 เท่า"),
         ("font", "แบบ 4 · ฟอนต์เดียวกับตัวเลขเงิน + ขอบเข้ม")]
th = ImageFont.truetype(FONTDIR + "/IBMPlexSansThai-SemiBold.ttf", 26)
ths = ImageFont.truetype(FONTDIR + "/IBMPlexSansThai-Regular.ttf", 20)
cw, ch = CROP[2] - CROP[0], CROP[3] - CROP[1]
zw, zh = (ZOOM[2] - ZOOM[0]) * 4, (ZOOM[3] - ZOOM[1]) * 4
row_h = 44 + max(zh, ch * 2 + 30) + 20
W = 30 + cw + 30 + zw + 30 + zw + 30
H = 70 + row_h * len(kinds) + 60
sheet = Image.new("RGBA", (W, H), (24, 27, 33, 255))
d = ImageDraw.Draw(sheet)
d.text((30, 18), "เลขเงินลอย (339m) · ลอยขึ้นจากข้างตัวเลขเงิน · −1 สีแดง (สุ่มใหม่) · +13 สีเขียว (เงินเข้าต้นรอบ) · ซ้าย = ขนาดจริง 1920 · ขวา = ขยาย ×4", font=ths, fill=(220, 224, 230))
y = 70
for kind, label in kinds:
    d.text((30, y), label, font=th, fill=(255, 255, 255))
    yy = y + 44
    for i, (s, col) in enumerate([("-1", RED), ("+13", GREEN)]):
        im = place(kind, s, col, 10)
        sheet.alpha_composite(im.crop(CROP), (30, yy + i * (ch + 30)))
        z = im.crop(ZOOM).resize((zw, zh), Image.NEAREST)
        sheet.alpha_composite(z, (30 + cw + 30 + i * (zw + 30), yy))
    y += row_h
d.text((30, H - 44), "การเคลื่อน (ทุกแบบเหมือนกัน): โผล่ขึ้นข้างเลขเงิน → ลอยขึ้น ~24 px ใน 0.7 วิ → จางหาย · ตัวเลขเงินนับวิ่งไปค่าใหม่ 0.15 วิ (C1)", font=ths, fill=(200, 204, 210))
sheet.convert("RGB").save(OUT + "/s339m-goldfloat-sheet.png")

# motion strip for variant 1: 4 moments, 1:1
strip = Image.new("RGBA", (cw * 4 + 30 * 5, ch + 80), (24, 27, 33, 255))
ds = ImageDraw.Draw(strip)
for i, (rise, al, t) in enumerate([(0, 1.0, "0.0 วิ โผล่"), (8, 1.0, "0.25 วิ"), (16, 0.8, "0.5 วิ"), (24, 0.35, "0.7 วิ จาง")]):
    im = place("px2", "+13", GREEN, rise, al)
    strip.alpha_composite(im.crop(CROP), (30 + i * (cw + 30), 50))
    ds.text((30 + i * (cw + 30), 14), t, font=ths, fill=(220, 224, 230))
strip.convert("RGB").save(OUT + "/s339m-goldfloat-motion.png")
print("ok")
