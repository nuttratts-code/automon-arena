# set 320 z (owner B1): sample sheet for 2-tribe creatures in the card name strip — PIL only (small part = list sheet, owner set 299).
# Base = Snockfire (PL-2, fire + bolt) card top from the z shot (PC 1920, ~2.21 px/unit). Icons are re-drawn the way r43.gd draws them:
# medallion.png x tribe colour (_badge_col307) + medallion_spec.png + owner glyph x (0.98, 0.965, 0.945) at 0.57 of the size.
# Rows: now (main tribe only) / ก side by side / ข second half behind the first / ค main + small second at the bottom-right.
# Each row: big view (x4) + real size PC + real size phone (x0.735). Usage: python S307z-dual-sheet.py
import colorsys
from PIL import Image, ImageDraw, ImageFont
SP = r"D:\GitHub\automon-scratch"
G = SP + r"\g286"
F = ImageFont.truetype(G + r"\data\fonts\IBMPlexSansThai-SemiBold.ttf", 26)
shot = Image.open(SP + r"\out\s302_s307z_pc\8_prepH_hybrid.png").convert("RGB")
S = 4                                   # supersample
BOX = (594, 44, 806, 88)                # Snockfire card top (frame + strip)
STRIP = (53, 77)                        # dark strip rows (shot px)
L0, D, CY = 596, 25, 65                 # icon left, size, centre y (shot px)
NAME = (628, 768)                       # old name pixels x range (coin starts after)
GAP = 7.7                               # 3.5 units
COL = {"fire": 0.014, "bolt": 0.124}
med = Image.open(G + r"\ui_r48\medallion.png").convert("RGBA")
spec = Image.open(G + r"\ui_r48\medallion_spec.png").convert("RGBA")

def mul(im, c):
    r, g, b, a = im.split()
    return Image.merge("RGBA", (r.point(lambda v: int(v * c[0])), g.point(lambda v: int(v * c[1])), b.point(lambda v: int(v * c[2])), a))

def icon(tribe, size):
    n = max(1, int(round(size)))
    rgb = colorsys.hsv_to_rgb(COL[tribe], 0.87, 0.93)
    out = mul(med.resize((n, n), Image.LANCZOS), rgb)
    out.alpha_composite(spec.resize((n, n), Image.LANCZOS))
    gs = max(1, int(round(n * 0.57)))
    gl = mul(Image.open(G + r"\data\ui_icons\r38w\owner_%s.png" % tribe).convert("RGBA").resize((gs, gs), Image.LANCZOS), (0.98, 0.965, 0.945))
    out.alpha_composite(gl, ((n - gs) // 2, (n - gs) // 2))
    return out

def ring(size):   # dark outline disc behind the small second icon
    n = int(round(size)); im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(im).ellipse((0, 0, n - 1, n - 1), fill=(10, 14, 18, 255)); return im

base = shot.crop(BOX).resize(((BOX[2] - BOX[0]) * S, (BOX[3] - BOX[1]) * S), Image.LANCZOS).convert("RGBA")
name = base.crop(((NAME[0] - BOX[0]) * S, (STRIP[0] - BOX[1]) * S, (NAME[1] - BOX[0]) * S, (STRIP[1] + 1 - BOX[1]) * S))
nb = name.getbbox() if False else None
# trim the name image to its bright pixels (columns)
px = name.load(); cols = [x for x in range(name.width) if any(sum(px[x, y][:3]) > 420 for y in range(name.height))]
name = name.crop((cols[0], 0, cols[-1] + 1, name.height))
COIN_X = 770 - BOX[0]                    # name must end before the coin (shot px, card-local)

def row(icons, name_x):
    im = base.copy()
    d = ImageDraw.Draw(im)
    d.rectangle(((L0 - 1 - BOX[0]) * S, (STRIP[0] - BOX[1]) * S, (NAME[1] - BOX[0]) * S, (STRIP[1] + 1 - BOX[1]) * S - 1), fill=(24, 32, 38, 255))
    for kind, t, x, y, sz in icons:
        g = ring(sz * S) if kind == "ring" else icon(t, sz * S)
        im.alpha_composite(g, (int(round((x - BOX[0]) * S)), int(round((y - BOX[1]) * S))))
    nm = name
    room = (COIN_X - 3 - (name_x - BOX[0])) * S
    if nm.width > room: nm = nm.resize((int(room), int(nm.height * room / nm.width)), Image.LANCZOS)   # = Godot shrinks the font
    im.alpha_composite(nm, (int(round((name_x - BOX[0]) * S)), (STRIP[0] - BOX[1]) * S + (name.height - nm.height) // 2))
    return im

y0 = CY - D / 2
sm = D * 0.52
rows = [
    ("ตอนนี้ — แสดงแค่เผ่าหลัก (เพลิงเผา)", [("i", "fire", L0, y0, D)], L0 + D + GAP),
    ("ก) 2 ไอคอนเคียงกัน (สูงเท่าแถบทั้งคู่)", [("i", "fire", L0, y0, D), ("i", "bolt", L0 + D + 2.2, y0, D)], L0 + 2 * D + 2.2 + GAP),
    ("ข) ไอคอนที่ 2 ซ้อนครึ่งหนึ่งหลังอันแรก", [("i", "bolt", L0 + D * 0.55, y0, D), ("i", "fire", L0, y0, D)], L0 + D * 1.55 + GAP),
    ("ค) ไอคอนหลัก + ไอคอนเล็กที่มุมขวาล่าง", [("i", "fire", L0, y0, D), ("ring", "", L0 + D * 0.80 - 1, STRIP[1] + 1 - sm - 2, sm + 2), ("i", "bolt", L0 + D * 0.80, STRIP[1] + 1 - sm - 1, sm)], L0 + D * 0.80 + sm + GAP),
]
blocks = []
for t, ic, nx in rows:
    big = row(ic, nx)
    real = big.resize((big.width // S, big.height // S), Image.LANCZOS)
    phone = big.resize((int(big.width / S * 0.735), int(big.height / S * 0.735)), Image.LANCZOS)
    blocks.append((t, big, real, phone))
W = blocks[0][1].width + 40
H = sum(44 + b.height + 12 + r.height + 30 for _, b, r, _ in blocks) + 20
out = Image.new("RGB", (W, H), (24, 28, 36)); d = ImageDraw.Draw(out); y = 10
for t, big, real, phone in blocks:
    d.text((20, y), t, font=F, fill=(230, 220, 160)); y += 44
    out.paste(big, (20, y), big); y += big.height + 12
    out.paste(real, (20, y), real); d.text((40 + real.width, y + 6), "ขนาดจริง PC", font=F, fill=(170, 170, 170))
    out.paste(phone, (300 + real.width, y), phone); d.text((320 + real.width + phone.width, y + 6), "มือถือ", font=F, fill=(170, 170, 170))
    y += real.height + 30
out.save(SP + r"\wt268\claude\preview-set268\S307z-dual-tribe.png"); print(out.size)
