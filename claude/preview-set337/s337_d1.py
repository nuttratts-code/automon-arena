# set 337 r4 (owner D1): keep the painted plate, pre-render it ONCE at 2x its on-screen size (1920x1080),
# premultiplied Lanczos, so Godot never shrinks it more than 2x (and mipmaps cover that). Smooth diagonal, no sparkle.
# Compare: "now" = Godot shrinking the 2084 px painting at draw time without mipmaps (approx: point sampling).
import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops

SRC, OUT = sys.argv[1], sys.argv[2]
src = Image.open(SRC).convert("RGBA")
SW, SH = src.size
M = 80
UI2PX = 1080 / 480  # 2.25 screen px per UI unit at 1920x1080


def premul(im):
    r, g, b, a = im.split()
    return Image.merge("RGBA", [ImageChops.multiply(c, a) for c in (r, g, b)] + [a])


def unpremul(im):
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            px[x, y] = (0, 0, 0, 0) if a == 0 else tuple(min(255, round(c * 255 / a)) for c in (r, g, b)) + (a,)
    return im


def nine(w, h, k, resample):
    """9-slice the source to w x h px, corners scaled by k (source px -> output px)."""
    m = max(1, round(M * k))
    out = Image.new("RGBA", (w, h))
    s = premul(src)
    xs = [(0, M, 0, m), (M, SW - M, m, w - m), (SW - M, SW, w - m, w)]
    ys = [(0, M, 0, m), (M, SH - M, m, h - m), (SH - M, SH, h - m, h)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            out.paste(s.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), resample), (dx0, dy0))
    return unpremul(out)


def font(sz):
    for f in ("C:/Windows/Fonts/LeelawUI.ttf", "C:/Windows/Fonts/tahoma.ttf"):
        try:
            return ImageFont.truetype(f, sz)
        except OSError:
            pass
    return ImageFont.load_default()


# (UI w, UI h, corner_scale)
PIECES = {"plate": (734.5, 96, 0.26), "tag": (243, 32, 0.08)}
BG = (70, 96, 60, 255)
rows = []
for key, (uw, uh, cs) in PIECES.items():
    W1, H1 = round(uw * UI2PX), round(uh * UI2PX)
    k1 = cs * UI2PX  # source px -> screen px
    now = nine(W1, H1, k1, Image.NEAREST)                       # draw-time shrink, no mipmaps (approx)
    tex2 = nine(W1 * 2, H1 * 2, k1 * 2, Image.LANCZOS)          # D1 texture (2x)
    tex2.save(OUT.replace(".png", f"_{key}_tex2x.png"))
    d1 = unpremul(premul(tex2).resize((W1, H1), Image.BOX))     # shown at 1x (mipmap level 1 ~ box)
    rows.append((key, now, d1, tex2))

f_t, f_s = font(28), font(20)
Wsh = 1720
sheet = Image.new("RGBA", (Wsh, 6000), BG)
dr = ImageDraw.Draw(sheet)
dr.text((20, 16), "set 337 r4 · D1 กรอบภาพวาดเดิม ทำไว้ก่อนที่ 2 เท่าของจอ · ซ้าย = ตอนนี้ (จำลอง) · ขวา = D1 · ซูม ×4 แล้วขนาดจริง", font=f_s, fill=(255, 255, 255, 255))
y = 60
for key, now, d1, tex2 in rows:
    cw, ch = 100, 70
    z_now = now.crop((0, 0, cw, ch)).resize((cw * 4, ch * 4), Image.NEAREST)
    z_d1 = tex2.crop((0, 0, cw * 2, ch * 2)).resize((cw * 4, ch * 4), Image.BILINEAR)  # editor zoom 4x = tex 2x
    dr.text((20, y), ("ป้ายร้าน" if key == "plate" else "ป้ายโอกาส") + " · ซูม ×4 มุมซ้ายบน", font=f_t, fill=(255, 240, 200, 255))
    y += 44
    dr.text((20, y), "ตอนนี้", font=f_s, fill=(255, 255, 255, 255))
    dr.text((40 + z_now.width, y), "D1", font=f_s, fill=(255, 255, 255, 255))
    y += 30
    sheet.alpha_composite(z_now, (20, y))
    sheet.alpha_composite(z_d1, (40 + z_now.width, y))
    y += z_now.height + 20
    dr.text((20, y), "ขนาดจริง: บน = ตอนนี้ · ล่าง = D1", font=f_s, fill=(255, 255, 255, 255))
    y += 30
    sheet.alpha_composite(now.crop((0, 0, min(now.width, Wsh - 40), now.height)), (20, y))
    y += now.height + 10
    sheet.alpha_composite(d1.crop((0, 0, min(d1.width, Wsh - 40), d1.height)), (20, y))
    y += d1.height + 40
sheet.crop((0, 0, Wsh, y)).save(OUT)
print("saved", OUT, y)
