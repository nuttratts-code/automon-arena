# set 347 r8b (owner B1 A1, 11 Dec): r8 mock without ANY old frame line. Team cards / tap console content is taken from
# shots on a flat plate-colour backdrop (tools/s347/s347r8b_mock.gd): heads = mk1 - mk0, numbers / badges = inside the old
# frame (4 px in) where it differs from the flat old fill; tap console = 6 px in. Result background = the battle look too.
# (r8 version: r8/r8-mock.py)
# Pieces from tools/s347/s347r8_mock.gd (s342h/g): r8m-over / clean / chips / tap / end-over / end-clean + r8m.json.
# Far line already moved by the tool (C1 preview: far = near -/+ 1/4 near gap on the battle camera).
# Run: python -I r8b-mock.py <g folder> <pieces dir> <out dir>
import sys, json
from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageFilter

G, P, OUT = sys.argv[1:4]
J = json.load(open(P + "/r8m.json", encoding="utf-8"))
F = G + "/data/fonts/"
def font(n, s): return ImageFont.truetype(F + n, s)
MITR, MITRB, PLEX = "Mitr-Medium.ttf", "Mitr-SemiBold.ttf", "IBMPlexSansThai-SemiBold.ttf"
INK, MUTE, GOLD = (240, 236, 222), (160, 170, 182), (238, 200, 96)
K = 1600 / 854.0

def plate(name, w, h, m, cs=0.222222, sub="ui_shop"):
    """the game's own painted plate (fill + border), 9-sliced like sys_menu._baked (corners kept, edges stretched)."""
    out = Image.new("RGBA", (w, h))
    md = max(1, round(m * cs * K))
    md = min(md, h // 2 - 1, w // 2 - 1)
    for part in ("fill", "border"):
        src = Image.open(G + "/data/%s/%s_%s.png" % (sub, name, part)).convert("RGBA")
        sw, sh = src.size
        lay = Image.new("RGBA", (w, h))
        for sx0, sx1, dx0, dx1 in [(0, m, 0, md), (m, sw - m, md, w - md), (sw - m, sw, w - md, w)]:
            for sy0, sy1, dy0, dy1 in [(0, m, 0, md), (m, sh - m, md, h - md), (sh - m, sh, h - md, h)]:
                if dx1 > dx0 and dy1 > dy0:
                    lay.paste(src.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS), (dx0, dy0))
        out.alpha_composite(lay)
    return out

def nine(path, w, h, m, md):
    src = Image.open(path).convert("RGBA")
    sw, sh = src.size
    out = Image.new("RGBA", (w, h))
    for sx0, sx1, dx0, dx1 in [(0, m, 0, md), (m, sw - m, md, w - md), (sw - m, sw, w - md, w)]:
        for sy0, sy1, dy0, dy1 in [(0, m, 0, md), (m, sh - m, md, h - md), (sh - m, sh, h - md, h)]:
            out.paste(src.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS), (dx0, dy0))
    return out

def pic(path, h):
    im = Image.open(path).convert("RGBA")
    return im.resize((max(1, round(im.width * h / im.height)), h), Image.LANCZOS)

def text(d, xy, t, f, fill, anchor="la"):
    d.text((xy[0], xy[1] + 2), t, font=f, fill=(0, 5, 15, 200), anchor=anchor)
    d.text(xy, t, font=f, fill=fill, anchor=anchor)

def rowfill(im, box):
    """the old see-through fill on the flat backdrop: one colour per row (it is a vertical gradient)."""
    import statistics
    x0, y0, x1, y1 = box
    return {y: tuple(int(statistics.median([im.getpixel((x, y))[k] for x in range(x0, x1, 2)])) for k in range(3)) for y in range(y0, y1)}

def inner(mk, box, inset, thr=26, cut=0):
    """content inside an old frame: pixels > thr from that row's flat fill, `inset` px inside the frame, cut corners skipped."""
    x0, y0, x1, y1 = [round(v) for v in box]
    a, b, c, d = x0 + inset, y0 + inset, x1 - inset, y1 - inset
    im = mk.convert("RGB")
    rf = rowfill(im, (a, b, c, d))
    res = Image.new("RGBA", (c - a, d - b))
    for y in range(b, d):
        f = rf[y]
        for x in range(a, c):
            if cut and ((x - x0) + (y - y0) < cut or (x1 - x) + (y1 - y) < cut):
                continue
            p = im.getpixel((x, y))
            if max(abs(p[k] - f[k]) for k in range(3)) > thr:
                res.putpixel((x - a, y - b), p + (255,))
    return res, (a, b)

def heads(mk1, mk0, box, grow=16):
    """head pictures: mk1 - mk0 (the same frame with the heads off)."""
    x0, y0, x1, y1 = [round(v) for v in box]
    bx = (x0 - 2, y0 - grow, x1, y1)
    o = mk1.crop(bx).convert("RGB")
    m = ImageChops.difference(o, mk0.crop(bx).convert("RGB")).convert("L").point(lambda v: 255 if v > 12 else 0)
    r = o.convert("RGBA")
    r.putalpha(m)
    return r, bx[:2]

def bars_on(src, box):
    """the game's bars as drawn (owner set 268 r35b): the bar box cut from the board-as-drawn shot (scene around it = clean)."""
    x0, y0, x1, y1 = [round(v) for v in box]
    bx = (x0 - 3, y0 - 2, x1 + 12, y1 + 4)
    return src.crop(bx), bx[:2]

over = Image.open(P + "/r8m-over.png").convert("RGBA")
clean = Image.open(P + "/r8m-clean.png").convert("RGBA")
chips = Image.open(P + "/r8m-chips.png").convert("RGBA")
tap = Image.open(P + "/r8m-tap.png").convert("RGBA")

def field(img, mk, bars, chips):
    # bars (kept as the game draws them, owner set 268 r35b) + the game's board chips above them (A3)
    for k, r in bars.items():
        x0, y0, x1, y1 = [round(v) for v in r]
        bb, at = bars_on(mk, r)
        img.alpha_composite(bb, at)
        cb = (x0 - 60, y0 - 22, x1 + 60, y0)
        cc = chips.crop(cb)
        mask = Image.new("L", cc.size, 0)
        mask.putdata([0 if (p[0] > 240 and p[1] < 20 and p[2] > 240) else 255 for p in cc.convert("RGB").getdata()])
        cc.putalpha(mask)
        img.alpha_composite(cc, cb[:2])

def cards(img, mk1, mk0, cs):
    # new plate + the card content only (no old frame line, no grass through the old fill)
    for k, r in cs.items():
        x0, y0, x1, y1 = [round(v) for v in r]
        img.alpha_composite(plate("m338_lock", x1 - x0, y1 - y0, 40), (x0, y0))
        t, at = inner(mk0, r, 4, cut=14)
        img.alpha_composite(t, at)
        h, at = heads(mk1, mk0, r)
        img.alpha_composite(h, at)

def topbar(img, src, t):
    d = ImageDraw.Draw(img)
    # time on a lock-row plate; pause / speed stay icons only (r6 owner: shop icons have no frames)
    img.alpha_composite(plate("m338_lock", 150, 54, 40), (1262, 45))
    text(d, (1337, 72), t, font(MITRB, 30), INK, "mm")
    for bx in [(1415, 45, 1475, 105), (1495, 45, 1555, 105)]:
        o = over.crop(bx).convert("RGB")
        b = clean.crop(bx).convert("RGB")
        mk = ImageChops.difference(o, b).convert("L").point(lambda v: 255 if v > 30 else 0).filter(ImageFilter.MaxFilter(3))
        oo = over.crop(bx)
        oo.putalpha(mk)
        img.alpha_composite(oo, bx[:2])
    # enemy food (set 346: runes shown as food) — cloche icon + words on a lock-row plate
    img.alpha_composite(plate("m338_lock", 236, 46, 40), (1334, 152))
    ic = pic(G + "/data/ui_shop/s347/rune.png", 26)
    img.alpha_composite(ic, (1352, 162))
    text(d, (1352 + ic.width + 10, 175), "อาหารศัตรู 2", font(MITR, 24), INK, "lm")

# ---- 1: battle mid + 2: battle mid with a tapped unit
mk1 = Image.open(P + "/r8m-mk1.png").convert("RGBA")
mk0 = Image.open(P + "/r8m-mk0.png").convert("RGBA")
tapk = Image.open(P + "/r8m-tapk.png").convert("RGBA")
for name in ["1-battle", "2-battle-tap"]:
    img = clean.copy()
    field(img, over, J["bars"], chips)
    cards(img, mk1, mk0, J["cards"])
    if name == "2-battle-tap":
        bx = (476, 780, 1126, 888)
        img.alpha_composite(plate("m338_info", bx[2] - bx[0], bx[3] - bx[1], 46), bx[:2])
        t, at = inner(tapk, bx, 6, cut=26)
        img.alpha_composite(t, at)
    topbar(img, over, "6.5 วิ")
    img.convert("RGB").save("%s/s347r8b-%s.png" % (OUT, name))

# ---- 3: result screen
endo = Image.open(P + "/r8m-end-over.png").convert("RGBA")
endc = Image.open(P + "/r8m-end-clean.png").convert("RGBA")
img = endc.copy()
field(img, Image.open(P + "/r8m-end-bt.png").convert("RGBA"), J["end-bars"], Image.open(P + "/r8m-end-chips.png").convert("RGBA"))
cards(img, Image.open(P + "/r8m-end-mk1.png").convert("RGBA"), Image.open(P + "/r8m-end-mk0.png").convert("RGBA"), J["end-cards"])
topbar(img, over, "56.0 วิ")
img.alpha_composite(Image.new("RGBA", img.size, (4, 8, 14, 110)))
X0, Y0, X1, Y1 = 230, 226, 1370, 675
img.alpha_composite(plate("m338_info", X1 - X0, Y1 - Y0, 46), (X0, Y0))
d = ImageDraw.Draw(img)
text(d, (270, 270), "รอบ 6 · 56.0 วิ", font(PLEX, 24), MUTE, "lm")
text(d, (268, 365), "ชนะ!", font(MITRB, 64), (120, 214, 140), "lm")
x = 268
for icon, t in [("icon_heart", "5"), ("icon_trophy", "ชนะ 4/10"), ("coin", "+2 โบนัสชนะ")]:
    f = font(MITR, 26)
    ic = pic(G + "/data/ui_shop/%s.png" % icon, 30)
    w = 18 + ic.width + 10 + round(d.textlength(t, font=f)) + 20
    img.alpha_composite(plate("m338_lock", w, 58, 40), (x, 432))
    img.alpha_composite(ic, (x + 18, 446))
    d = ImageDraw.Draw(img)
    text(d, (x + 18 + ic.width + 10, 461), t, f, GOLD if icon == "coin" else INK, "lm")
    x += w + 12
text(d, (268, 530), "ต่อไป: เลือกอาหาร 1 จาก 3", font(PLEX, 24), MUTE, "lm")
# right side: the recap as the game draws it (bars + names), cut out of its old flat panel
rb = (860, 250, 1345, 490)
o = endo.crop(rb).convert("RGB")
bg = o.getpixel((5, 230))
mk = ImageChops.difference(o, Image.new("RGB", o.size, bg)).convert("L").point(lambda v: 255 if v > 22 else 0)
oo = endo.crop(rb)
oo.putalpha(mk)
img.alpha_composite(oo, rb[:2])
d = ImageDraw.Draw(img)
# buttons: lock-row plates · the next step on the Fight plate
for bx, t in [((652, 567, 788, 649), "ดูรีเพลย์"), ((802, 567, 1038, 649), "รายละเอียดแมตช์")]:
    img.alpha_composite(plate("m338_lock", bx[2] - bx[0], bx[3] - bx[1], 40), bx[:2])
    d = ImageDraw.Draw(img)
    text(d, ((bx[0] + bx[2]) / 2, (bx[1] + bx[3]) / 2), t, font(MITR, 26), INK, "mm")
fb = (1052, 562, 1334, 654)
img.alpha_composite(nine(G + "/data/ui_shop/fight_btn.png", fb[2] - fb[0], fb[3] - fb[1], 70, 26), fb[:2])
d = ImageDraw.Draw(img)
text(d, ((fb[0] + fb[2]) / 2, (fb[1] + fb[3]) / 2), "เลือกอาหาร →", font(MITRB, 28), INK, "mm")
img.convert("RGB").save("%s/s347r8b-3-result.png" % OUT)
print("r8b mock: done")
