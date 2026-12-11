# set 347 r6 A2 (owner 11 Dec): food (rune) menu sample — C1 same content as the old popup, D1 centre panel 2 sides.
# PIL mock on a fresh shot of s342h/g; every plate is a real painted piece cut from the pause menu / shop plate shot.
# Run: python -I r6-food-mock.py <g folder> <shop shot> <pause shot> <out png> [sel]
import sys, json, base64, io
from PIL import Image, ImageDraw, ImageFont, ImageEnhance

G, SHOP, PAUSE, OUT = sys.argv[1:5]
SEL = sys.argv[5] if len(sys.argv) > 5 else "U5"
base = Image.open(SHOP).convert("RGBA")
pause = Image.open(PAUSE).convert("RGBA")
F = G + "/data/fonts/"
def font(n, s): return ImageFont.truetype(F + n, s)
FB, FS, FR = "IBMPlexSansThai-Bold.ttf", "IBMPlexSansThai-SemiBold.ttf", "IBMPlexSansThai-Regular.ttf"
INK, MUTE, GOLD = (236, 232, 220), (150, 162, 176), (226, 190, 92)
RAR = {"common": ("ธรรมดา", MUTE), "rare": ("หายาก", (110, 170, 255)), "legend": ("ตำนาน", (230, 170, 60))}
SCOPE = {"one": "จัดให้ 1 ตัว", "front": "แถวหน้า", "mid": "แถวกลาง", "back": "แถวหลัง", "team": "ทั้งทีม", "enemy": "ทีมศัตรู"}

K = 1600 / 854.0  # screen px per UI
def plate(name, w, h, m, cs=0.222222, gain=1.0):
    """the game's own painted plate (fill + border), 9-sliced like sys_menu._baked: corners kept, edges stretched, LANCZOS."""
    out = Image.new("RGBA", (w, h))
    md = max(1, round(m * cs * K))
    for part in ("fill", "border"):
        src = Image.open(G + "/data/ui_shop/%s_%s.png" % (name, part)).convert("RGBA")
        if part == "fill" and gain != 1.0:
            src = ImageEnhance.Brightness(src).enhance(gain)
        sw, sh = src.size
        lay = Image.new("RGBA", (w, h))
        for sx0, sx1, dx0, dx1 in [(0, m, 0, md), (m, sw - m, md, w - md), (sw - m, sw, w - md, w)]:
            for sy0, sy1, dy0, dy1 in [(0, m, 0, md), (m, sh - m, md, h - md), (sh - m, sh, h - md, h)]:
                if dx1 > dx0 and dy1 > dy0:
                    lay.paste(src.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS), (dx0, dy0))
        out.alpha_composite(lay)
    return out

def shadow_text(d, xy, t, f, fill):
    d.text((xy[0], xy[1] + 2), t, font=f, fill=(0, 5, 15, 200))
    d.text(xy, t, font=f, fill=fill)

# pieces (screen px of the 1600x900 r6 shots, measured on zoom crops)
PANEL = (589, 271, 1013, 850)   # pause plate, cut corners top-left + bottom-right
ROW = (612, 356, 988, 409)      # pause row plate (เล่นต่อ)
DIV = (506, 44, 512, 196)       # shop plate divider between reroll/lock and the cards

art = json.load(open(G + "/data/art.json", encoding="utf-8"))["art"]["rune"]
runes = json.load(open(G + "/data/game.json", encoding="utf-8"))["derived"]["stage"]["runes"]
desc = json.load(open(G + "/data/labels.json", encoding="utf-8"))["runeDesc"]
def icon(rid, px):
    im = Image.open(io.BytesIO(base64.b64decode(art[rid]))).convert("RGBA")
    k = max(1, round(px / im.width))
    big = im.resize((im.width * k * 2, im.height * k * 2), Image.NEAREST)
    return big.resize((px, px), Image.LANCZOS)

# held foods in this sample (count, worn-by)
BAG = [("U5", 2, "Bhameleon"), ("T1", 1, None), ("T6", 1, None), ("X1", 1, None), ("U3", 1, None)]

img = base.copy()
img.alpha_composite(Image.new("RGBA", img.size, (4, 8, 14, 140)))  # = sys_menu dim 0.55
d = ImageDraw.Draw(img)
X0, Y0, X1, Y1 = 330, 271, 1270, 850   # same top/bottom as the pause menu, centre x 800, right edge clears the Fight plate (1284)
img.alpha_composite(plate("m338_info", X1 - X0, Y1 - Y0, 46), (X0, Y0))
d = ImageDraw.Draw(img)
t = "อาหารของฉัน (%d)" % len(BAG)
f = font(FB, 34); w = d.textlength(t, font=f)
d.text((800 - w / 2, 290), t, font=f, fill=INK)

# left: list (rows = pause row plate, same 60 px pitch as the pause menu)
LX0, LX1 = 354, 770
y = 356
for rid, n, worn in BAG:
    r = runes[rid]
    row = plate("m338_lock", LX1 - LX0, 53, 40, gain=1.45 if rid == SEL else 1.0)  # selected = brighter fill (hover gain 1.12 was not visible)
    img.alpha_composite(row, (LX0, y))
    img.alpha_composite(icon(rid, 40), (LX0 + 10, y + 6))
    nm = r["name"] + (" ×%d" % n if n > 1 else "")
    d.text((LX0 + 60, y + 2), nm, font=font(FS, 21), fill=INK)
    rn, rc = RAR[r["rarity"]]
    d.text((LX0 + 60 + d.textlength(nm, font=font(FS, 21)) + 10, y + 7), rn, font=font(FS, 15), fill=rc)
    sub = ("จัดให้ " + worn) if worn else SCOPE.get(r["scope"], r["scope"])
    if r["scope"] == "one" and not worn:
        sub = "ยังไม่ได้จัดให้ใคร"
    d.text((LX0 + 60, y + 28), sub, font=font(FR, 15), fill=MUTE if worn or r["scope"] != "one" else (235, 110, 100))
    d.text((LX1 - 26, y + 9), "›", font=font(FS, 26), fill=MUTE)
    y += 60
# heart trade (X8 not held here -> shown greyed as the old popup does only when held; skip)

# divider = the shop plate's own divider, stretched
dv = base.crop(DIV).resize((DIV[2] - DIV[0], Y1 - Y0 - 150), Image.BILINEAR)
img.alpha_composite(dv, (788 - dv.width // 2, 350))

# right: detail of the selected food
RX0, RX1 = 806, 1246
r = runes[SEL]; held = dict((b[0], b[1]) for b in BAG)[SEL]
img.alpha_composite(icon(SEL, 64), (RX0, 356))
d.text((RX0 + 80, 352), r["name"], font=font(FB, 30), fill=INK)
rn, rc = RAR[r["rarity"]]
d.text((RX0 + 80, 392), rn + " · " + SCOPE.get(r["scope"], ""), font=font(FS, 17), fill=rc)
yy = 444
txt = desc.get(SEL, "")
f = font(FR, 19)
line = ""
for word in txt.split(" "):
    test = (line + " " + word).strip()
    if d.textlength(test, font=f) > RX1 - RX0:
        d.text((RX0, yy), line, font=f, fill=INK); yy += 30; line = word
    else:
        line = test
d.text((RX0, yy), line, font=f, fill=INK); yy += 40
d.text((RX0, yy), "มีแล้ว %d/%d" % (held, r["max"]), font=font(FS, 17), fill=MUTE); yy += 44
if r["scope"] == "one":
    d.text((RX0, yy), "จัดให้", font=font(FS, 17), fill=MUTE); yy += 28
    pick = plate("m338_lock", RX1 - RX0, 53, 40)
    img.alpha_composite(pick, (RX0, yy))
    d.text((RX0 + 16, yy + 11), "Bhameleon Lv1 · หน้าบน", font=font(FS, 20), fill=INK)
    ch = Image.new("RGBA", (30, 30)); ImageDraw.Draw(ch).text((8, -6), "›", font=font(FS, 30), fill=GOLD)
    img.alpha_composite(ch.rotate(-90, resample=Image.BICUBIC), (RX1 - 44, yy + 12))
# bottom hint, same spot/size as the pause menu's auto-save line
h = "ทุกอาหารที่มีทำงานพร้อมกัน · Esc ปิด"
f = font(FR, 19); w = d.textlength(h, font=f)
d.text((800 - w / 2, 798), h, font=f, fill=MUTE)
img.convert("RGB").save(OUT)
print("saved", OUT)
