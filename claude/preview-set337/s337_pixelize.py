# set 337 r2 (owner C1): pixelize the CURRENT plate (plate_fill90_s336z.png) at its real on-screen size.
# Same 9-slice math as NineFrame (margin 80 src px, corner_scale per node), but done once offline at full
# resolution, then box-downscaled to dots (1 dot = 0.5 UI unit) -> Godot would show it 1:1 dot, nearest, no shrink.
import sys
from PIL import Image, ImageDraw, ImageFont

SRC, OUT = sys.argv[1], sys.argv[2]
src = Image.open(SRC).convert("RGBA")
SW, SH = src.size
M = 80


def nine(w, h):
    """9-slice src to w x h at source scale (corners kept 80 px, middles stretched)."""
    out = Image.new("RGBA", (w, h))
    xs = [(0, M, 0, M), (M, SW - M, M, w - M), (SW - M, SW, w - M, w)]
    ys = [(0, M, 0, M), (M, SH - M, M, h - M), (SH - M, SH, h - M, h)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            piece = src.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS)
            out.paste(piece, (dx0, dy0))
    return out


def premul_box(im, size):
    # premultiplied downscale so transparent pixels do not bleed dark/purple into the edge
    r, g, b, a = im.split()
    from PIL import ImageChops
    rp, gp, bp = (ImageChops.multiply(c, a) for c in (r, g, b))
    small = [c.resize(size, Image.BOX) for c in (rp, gp, bp, a)]
    A = small[3]
    px = [c.load() for c in small]
    res = Image.new("RGBA", size)
    rpx = res.load()
    for y in range(size[1]):
        for x in range(size[0]):
            al = px[3][x, y]
            if al == 0:
                continue
            rpx[x, y] = tuple(min(255, round(px[i][x, y] * 255 / al)) for i in range(3)) + (al,)
    return res


def pixelize(dw, dh, cs, colours, outline=0):
    s = cs * 2  # source px -> dots
    big = nine(round(dw / s), round(dh / s))
    sm = premul_box(big, (dw, dh))
    # crisp alpha: outside 0, edge solid, fill keeps its 0.9
    px = sm.load()
    for y in range(dh):
        for x in range(dw):
            r, g, b, a = px[x, y]
            if a < 110:
                px[x, y] = (0, 0, 0, 0)
            elif a < 240 and a >= 200:
                px[x, y] = (r, g, b, 230)
            else:
                px[x, y] = (r, g, b, 255 if a >= 240 else 230)
    if outline:
        DK = (12, 9, 5, 255)
        a0 = [[px[x, y][3] for x in range(dw)] for y in range(dh)]
        def A(x, y):
            return a0[y][x] if 0 <= x < dw and 0 <= y < dh else 0
        for y in range(dh):
            for x in range(dw):
                a = a0[y][x]
                if a == 0:
                    continue
                nb = (A(x - 1, y), A(x + 1, y), A(x, y - 1), A(x, y + 1))
                if a == 255 and min(nb) == 0:
                    px[x, y] = DK          # outer line: solid 1 dot all round
                elif outline == 2 and a == 255 and 230 in nb:
                    px[x, y] = DK          # inner line: between gold and fill
    if colours:
        rgb = sm.convert("RGB").quantize(colours, method=Image.Quantize.MEDIANCUT).convert("RGB")
        q = rgb.convert("RGBA")
        q.putalpha(sm.split()[3])
        sm = q
    return sm


def current_godot(dw, dh, cs):
    # approx of what Godot does now: shrink at draw time, linear, no mipmaps (~point sampling)
    s = cs * 2
    big = nine(round(dw / s), round(dh / s))
    return big.resize((dw, dh), Image.NEAREST)


def font(sz):
    for f in ("C:/Windows/Fonts/LeelawUI.ttf", "C:/Windows/Fonts/tahoma.ttf"):
        try:
            return ImageFont.truetype(f, sz)
        except OSError:
            pass
    return ImageFont.load_default()


DOTPX = 1.125
PLATE = (1469, 192, 0.26)
TAG = (486, 64, 0.08)
BG = (70, 96, 60, 255)
ROWS = [
    ("r2a เดิม (ขอบดำแหว่ง)", lambda d: pixelize(*d, 0)),
    ("r3a ขอบดำนอกวาดใหม่ 1 จุดเต็มรอบ", lambda d: pixelize(*d, 0, 1)),
]
f_t, f_s = font(30), font(20)
blocks = []
for label, fn in ROWS:
    p, t = fn(PLATE), fn(TAG)
    zl = p.crop((0, 0, 90, 60)).resize((90 * 6, 60 * 6), Image.NEAREST)
    zt = t.crop((0, 0, 60, 40)).resize((60 * 6, 40 * 6), Image.NEAREST)
    rp = p.resize((round(PLATE[0] * DOTPX), round(PLATE[1] * DOTPX)), Image.NEAREST)
    rt = t.resize((round(TAG[0] * DOTPX), round(TAG[1] * DOTPX)), Image.NEAREST)
    blocks.append((label, zl, zt, rp, rt))
W = 1720
sheet = Image.new("RGBA", (W, 8000), BG)
dr = ImageDraw.Draw(sheet)
dr.text((20, 20), "set 337 r3 · ขอบดำวาดใหม่ · บน: มุมซ้ายบน ป้ายร้าน / ป้ายโอกาส ขยาย ×6 · ล่าง: ขนาดจริงบนจอ 1920×1080", font=f_s, fill=(255, 255, 255, 255))
y = 70
for label, zl, zt, rp, rt in blocks:
    dr.text((20, y), label, font=f_t, fill=(255, 240, 200, 255))
    y += 50
    sheet.alpha_composite(zl, (20, y))
    sheet.alpha_composite(zt, (40 + zl.width, y))
    y += zl.height + 20
    sheet.alpha_composite(rp, (20, y))
    y += rp.height + 15
    sheet.alpha_composite(rt, (20, y))
    y += rt.height + 40
sheet.crop((0, 0, W, y)).save(OUT)
for label, fn in ROWS[1:]:
    pass
print("saved", OUT, W, y)
