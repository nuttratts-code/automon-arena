# set 328 round 4 (S1): stat chip variants on the real H3 prep shot — shop · bench · field, one row per variant.
# python s328_chips.py <gui327 dir> <out png>
# Values = real card_vals from the run (printed by s328_shots.gd "S328U"); cell rects = "S328C" (base 854x480, x 2.248).
import sys
from PIL import Image, ImageDraw, ImageFont

G = sys.argv[1].rstrip('/') + '/'
OUT = sys.argv[2]
K = 1920 / 854
import os
base = Image.open(G + 'out/s328/1920x1061-%s.png' % os.environ.get('BASE', 's328-h3')).convert('RGBA')
SHOP_DY = float(os.environ.get('SHOP_DY', '30'))
ONLY = os.environ.get('ONLY', '')
FNUM = G + 'data/fonts/Mitr-SemiBold.ttf'
FTH = G + 'data/fonts/IBMPlexSansThai-SemiBold.ttf'
ORDER = ["hp", "atk", "multi", "burn", "shock", "armor", "heal"]
# icon colours: battle screen ICON_COL (battle_team.gd) + red heart for hp
ICOL = {"hp": "#ef6b73", "atk": "#e0d2b4", "multi": "#e0d2b4", "burn": "#ef8a3c", "shock": "#f2d64b",
        "armor": "#a9c3d3", "heal": "#7fd18a"}
# filled chip colours = current shop pill hues (matte)
FCOL = {"hp": "#3f8a4a", "atk": "#b8363c", "multi": "#6d4fc4", "burn": "#d9702a", "shock": "#c9a227",
        "armor": "#4f7aa0", "heal": "#3f9a7a"}
PLATE = (17, 22, 30, 225)
EDGE = (64, 78, 96, 255)

def vals_list(v):
    out = []
    for k in ORDER:
        x = v.get(k, 0)
        if k == "multi":
            if x > 1: out.append((k, "×%d" % x))
        elif x: out.append((k, "%d" % x))
    return out

SHOP = {1: {"hp": 100, "atk": 2, "multi": 2, "armor": 5}, 2: {"hp": 100, "atk": 10, "multi": 2, "burn": 2},
        3: {"hp": 100, "atk": 2}, 4: {"hp": 120, "atk": 4}}
BENCH = [{"hp": 100, "atk": 10}, {"hp": 125, "atk": 3}, {"hp": 300, "atk": 4, "armor": 20}, {"hp": 100, "atk": 5, "burn": 4},
         {"hp": 100, "atk": 2}]
# board cell (base units) + values; feet = cell bottom-centre pulled up (back row less room)
BOARD = [((141.7, 135.1, 99.2, 119.3), {"hp": 200, "atk": 8}, 0.86),
         ((277.6, 135.1, 92.6, 119.3), {"hp": 360, "atk": 16}, 0.86),
         ((413.4, 135.1, 86.0, 119.3), {"hp": 80, "atk": 3}, 0.80),
         ((91.5, 205.2, 139.1, 169.8), {"hp": 280, "atk": 16, "burn": 12}, 0.86),
         ((281.1, 205.2, 126.5, 169.8), {"hp": 100, "atk": 3, "heal": 10}, 0.86),
         ((471.3, 205.2, 120.2, 169.8), {"hp": 200, "atk": 10, "multi": 2}, 0.86)]

_icache = {}
def icon(k, sz, col):
    key = (k, sz, col)
    if key in _icache: return _icache[key]
    c = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    if k == "hp":
        h = Image.open(G + 'data/ui_icons/hp.png').convert('RGBA').resize((128, 128), Image.NEAREST)
        px = h.load()
        cr = Image.new('RGBA', (1, 1), col).getpixel((0, 0))
        for y in range(128):
            for x in range(128):
                r, g, b, a = px[x, y]
                if a > 0: px[x, y] = (cr[0], cr[1], cr[2], a) if r > 128 else (16, 22, 30, a)
        c = h
    else:
        o = Image.open(G + 'data/ui_icons/r35d/%s_o.png' % k).convert('RGBA')
        f = Image.open(G + 'data/ui_icons/r35d/%s.png' % k).convert('RGBA')
        dark = Image.new('RGBA', o.size, (16, 22, 30, 255)); c.paste(dark, (0, 0), o)
        tint = Image.new('RGBA', f.size, col); c.paste(tint, (0, 0), f)
    c = c.resize((sz, sz), Image.LANCZOS)
    _icache[key] = c
    return c

def font(sz, th=False):
    return ImageFont.truetype(FTH if th else FNUM, sz)

def txt(d, xy, s, f, fill=(240, 244, 248), anchor='lm', stroke=0):
    d.text(xy, s, font=f, fill=fill, anchor=anchor, stroke_width=stroke, stroke_fill=(10, 14, 20))

# ---------- chip styles: each draws one row centred at (cx, cy), h = chip height px; returns nothing ----------
def tw(f, s): return f.getlength(s)

def st_plate_icon(im, cx, cy, items, h):  # A: one dark plate per stat, coloured icon + white number
    d = ImageDraw.Draw(im); f = font(int(h * 0.78)); ic = int(h * 0.82); gap = int(h * 0.18)
    ws = [ic + 2 + tw(f, s) + h * 0.5 for _, s in items]
    x = cx - (sum(ws) + gap * (len(ws) - 1)) / 2
    for (k, s), w in zip(items, ws):
        d.rounded_rectangle([x, cy - h / 2, x + w, cy + h / 2], radius=int(h * 0.28), fill=PLATE, outline=EDGE)
        im.alpha_composite(icon(k, ic, ICOL[k]), (int(x + h * 0.18), int(cy - ic / 2)))
        txt(d, (x + h * 0.18 + ic + 2, cy + 1), s, f)
        x += w + gap

def st_bar(im, cx, cy, items, h):  # B: one plate holding every stat, thin dividers
    d = ImageDraw.Draw(im); f = font(int(h * 0.78)); ic = int(h * 0.82); pad = h * 0.3
    ws = [ic + 2 + tw(f, s) for _, s in items]
    W = sum(ws) + pad * 2 * len(ws)
    x = cx - W / 2
    d.rounded_rectangle([x, cy - h / 2, x + W, cy + h / 2], radius=int(h * 0.5), fill=PLATE, outline=EDGE)
    for i, ((k, s), w) in enumerate(zip(items, ws)):
        x += pad
        im.alpha_composite(icon(k, ic, ICOL[k]), (int(x), int(cy - ic / 2)))
        txt(d, (x + ic + 2, cy + 1), s, f)
        x += w + pad
        if i < len(items) - 1: d.line([x, cy - h * 0.3, x, cy + h * 0.3], fill=EDGE, width=1)

def st_fill(im, cx, cy, items, h):  # C: matte coloured chip, number only (no icon) — colour carries meaning
    d = ImageDraw.Draw(im); f = font(int(h * 0.8)); gap = int(h * 0.16)
    ws = [max(h * 1.2, tw(f, s) + h * 0.6) for _, s in items]
    x = cx - (sum(ws) + gap * (len(ws) - 1)) / 2
    for (k, s), w in zip(items, ws):
        d.rounded_rectangle([x, cy - h / 2, x + w, cy + h / 2], radius=int(h * 0.3), fill=FCOL[k], outline=(12, 16, 22), width=2)
        txt(d, (x + w / 2, cy + 1), s, f, anchor='mm', stroke=2)
        x += w + gap

def st_fill_icon(im, cx, cy, items, h):  # D: coloured chip with a white icon + number
    d = ImageDraw.Draw(im); f = font(int(h * 0.78)); ic = int(h * 0.8); gap = int(h * 0.16)
    ws = [ic + 2 + tw(f, s) + h * 0.45 for _, s in items]
    x = cx - (sum(ws) + gap * (len(ws) - 1)) / 2
    for (k, s), w in zip(items, ws):
        d.rounded_rectangle([x, cy - h / 2, x + w, cy + h / 2], radius=int(h * 0.3), fill=FCOL[k], outline=(12, 16, 22), width=2)
        im.alpha_composite(icon(k, ic, "#f4f6f8"), (int(x + h * 0.15), int(cy - ic / 2)))
        txt(d, (x + h * 0.15 + ic + 2, cy + 1), s, f, stroke=2)
        x += w + gap

def st_bare(im, cx, cy, items, h):  # E: no plate at all — icon + number with a dark outline
    d = ImageDraw.Draw(im); f = font(int(h * 0.85)); ic = int(h * 0.9); gap = int(h * 0.35)
    ws = [ic + 2 + tw(f, s) for _, s in items]
    x = cx - (sum(ws) + gap * (len(ws) - 1)) / 2
    for (k, s), w in zip(items, ws):
        im.alpha_composite(icon(k, ic, ICOL[k]), (int(x), int(cy - ic / 2)))
        txt(d, (x + ic + 2, cy + 1), s, f, stroke=3)
        x += w + gap

def st_two_plus(im, cx, cy, items, h):  # F: HP + attack big in one plate, the rest as small icon tags above it
    main = [it for it in items if it[0] in ("hp", "atk")]
    rest = [it for it in items if it[0] not in ("hp", "atk")]
    st_bar(im, cx, cy, main, h)
    if rest:
        st_plate_icon(im, cx, cy - h * 1.05, rest, int(h * 0.78))

STYLES = [("A", "แผ่นเข้มแยกทีละค่า · ไอคอนสี + ตัวเลขขาว", st_plate_icon),
          ("B", "แถบเดียวรวมทุกค่า · มีเส้นคั่น", st_bar),
          ("C", "เม็ดสีทึบ · ตัวเลขอย่างเดียว ไม่มีไอคอน", st_fill),
          ("D", "เม็ดสีทึบ + ไอคอนขาว", st_fill_icon),
          ("E", "ไม่มีพื้น · ไอคอน + ตัวเลขขอบเข้ม", st_bare),
          ("F", "เลือด+โจมตีเป็นแถบหลัก · ค่าอื่นเป็นป้ายเล็กด้านบน", st_two_plus)]

def r(b):  # base rect → px
    x, y, w, h = b
    return x * K, y * K, w * K, h * K

def draw_all(fn, pos):
    im = base.copy()
    # shop cards s_1..s_4 (s_0 = sold slot)
    for i in range(1, 5):
        x, y, w, h = r((282.21 + 103 * i, 17.0, 107.0, 92.0))
        items = vals_list(SHOP[i])
        if pos == "feet": fn(im, x - 2 + 212 / 2, y + h - SHOP_DY, items, 22)  # visible card = cell left − 2 px, 212 px wide (measured on the shot; the cell box is wider)
    for i in range(5):
        x, y, w, h = r((280.77 + 67 * i, 394.09, 63.0, 66.0))
        fn(im, x + w / 2, y + h - 27, vals_list(BENCH[i]), 19)
    for b, v, fy in BOARD:
        x, y, w, h = r(b)
        fn(im, x + w / 2, y + h * fy + 18, vals_list(v), 22)
    return im

rows = []
f_t = font(34, th=True)
for tag, label, fn in STYLES:
    if ONLY and tag not in ONLY: continue
    im = draw_all(fn, "feet")
    shop = im.crop((850, 32, 1785, 248))
    bench = im.crop((610, 860, 1380, 1040))
    bench = bench.resize((int(bench.width * 1.1), int(bench.height * 1.1)), Image.LANCZOS)
    field = im.crop((300, 330, 1320, 880))
    W = 1870
    row = Image.new('RGBA', (W, 60 + 432 + 10 + field.height), (24, 26, 32, 255))
    d = ImageDraw.Draw(row)
    d.text((14, 10), "%s  %s" % (tag, label), font=f_t, fill='white')
    row.paste(shop.resize((shop.width * 2, shop.height * 2), Image.LANCZOS), (0, 60))
    row.paste(bench, (0, 502))
    row.paste(field, (W - field.width, 502))
    d.text((14, 502 + bench.height + 14), "ม้านั่ง (ขนาด ×1.1)", font=font(26, th=True), fill=(170, 180, 190))
    d.text((W - field.width + 10, 502 + field.height - 40), "สนาม (ขนาดจริง)", font=font(26, th=True), fill='white', stroke_width=2, stroke_fill='black')
    rows.append(row)
    rows[-1].save(OUT.replace('.png', '-%s.png' % tag))
sheet = Image.new('RGBA', (1870, sum(x.height for x in rows) + 8 * len(rows)), (10, 12, 16, 255))
y = 0
for rw in rows:
    sheet.paste(rw, (0, y)); y += rw.height + 8
sheet.convert('RGB').save(OUT)
print(sheet.size)
