# set 321: key the two GPT coin pictures (6 empty coins on magenta, 3x2) -> S321-coin<att>_<tribe>.png (256 px)
# and a compare sheet: ball now / GPT attempt 1 / attempt 2, each with the owner glyph at 74 %, zoom + real-size strips.
import numpy as np
from PIL import Image, ImageDraw, ImageFont
G = r"D:\GitHub\automon-scratch\g286"
TR = ["steel", "fire", "bolt", "wind", "spirit", "fiend"]
GL = .74
CREAM = (250, 246, 241)

def key(im):
    a = np.asarray(im.convert("RGB")).astype(float); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    al = 1 - np.clip(((np.minimum(r, b) - g) - 60) / 120, 0, 1)
    sp = np.clip(np.minimum(r, b) - g, 0, None) * (1 - al)   # despill magenta at the rim
    rgb = np.dstack([r - sp, g, b - sp]).clip(0, 255)
    return np.dstack([rgb, al * 255]).astype(np.uint8)

def split(att):
    k = key(Image.open("S321-gpt-coins-%d.png" % att)); H, W = k.shape[:2]; out = {}
    for i, t in enumerate(TR):
        cx, cy = i % 3, i // 3
        cell = k[cy * H // 2:(cy + 1) * H // 2, cx * W // 3:(cx + 1) * W // 3]
        ys, xs = np.where(cell[..., 3] > 128)
        c = Image.fromarray(cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
        s = max(c.size); sq = Image.new("RGBA", (s, s)); sq.paste(c, ((s - c.width) // 2, (s - c.height) // 2))
        sq = sq.resize((256, 256), Image.LANCZOS); sq.save("S321-coin%d_%s.png" % (att, t)); out[t] = sq
    return out

def with_glyph(c, t):
    c = c.copy(); gs = int(256 * GL)
    gl = Image.open(G + r"\data\ui_icons\r38w\owner_%s.png" % t).convert("RGBA").resize((gs, gs), Image.LANCZOS)
    cr = Image.new("RGBA", (gs, gs), CREAM + (0,)); cr.putalpha(gl.getchannel("A"))
    c.alpha_composite(cr, ((256 - gs) // 2, (256 - gs) // 2)); return c

orb = np.asarray(Image.open("S307-orb.png")).astype(np.float32) / 255
spec = np.asarray(Image.open("S307-orb-spec.png")).astype(np.float32) / 255
import colorsys
HUE = {"fire": .014, "bolt": .124, "wind": .486, "spirit": .729, "fiend": .912}
def ball(t):
    tc = np.array(colorsys.hsv_to_rgb(.59, .10, .78) if t == "steel" else colorsys.hsv_to_rgb(HUE[t], .87, .93))
    rgb = orb[..., :3] * tc; a = orb[..., 3:4]; sa = spec[..., 3:4]; rgb = rgb * (1 - sa) + sa
    img = Image.fromarray(np.dstack([rgb * 255, a * 255]).astype(np.uint8)); gs = int(256 * .57)
    gl = Image.open(G + r"\data\ui_icons\r38w\owner_%s.png" % t).convert("RGBA").resize((gs, gs), Image.LANCZOS)
    cr = Image.new("RGBA", (gs, gs), CREAM + (0,)); cr.putalpha(gl.getchannel("A"))
    img.alpha_composite(cr, ((256 - gs) // 2, (256 - gs) // 2)); return img

c1, c2 = split(1), split(2)
ROWS = [("ตอนนี้: ลูกบอล", ball), ("GPT ครั้งที่ 1 · สัญลักษณ์ 74%", lambda t: with_glyph(c1[t], t)),
        ("GPT ครั้งที่ 2 · สัญลักษณ์ 74%", lambda t: with_glyph(c2[t], t))]
Z, REAL = 128, 18
pcoin = Image.open(G + r"\ui_r48\coin.png").convert("RGBA")
f = ImageFont.truetype(r"C:\Windows\Fonts\tahoma.ttf", 17); fb = ImageFont.truetype(r"C:\Windows\Fonts\tahomabd.ttf", 12)
LW, CW = 260, 150; RH = Z + 24 + 48 + 50
out = Image.new("RGB", (LW + 6 * CW + 20, 70 + len(ROWS) * RH), (24, 28, 36)); d = ImageDraw.Draw(out)
d.text((10, 6), "ตราเผ่าแบบเหรียญ จาก GPT (สี ก · ลายเรียบ) · บน = ซูม · ล่าง = ขนาดจริง PC ×1 และ ×2 บนแถบชื่อ", fill=(240, 220, 170), font=f)
for i, t in enumerate(TR): d.text((LW + i * CW + CW // 2, 48), t, fill=(200, 200, 200), font=f, anchor="mm")
for j, (lab, fn) in enumerate(ROWS):
    y0 = 70 + j * RH; d.text((10, y0 + Z // 2), lab, fill=(230, 230, 230), font=f, anchor="lm")
    for i, t in enumerate(TR):
        x = LW + i * CW; b = fn(t); big = b.resize((Z, Z), Image.LANCZOS); out.paste(big, (x + (CW - Z) // 2, y0), big)
        for s, yy in ((1, y0 + Z + 12), (2, y0 + Z + 12 + 36)):
            strip = Image.new("RGB", (130, 24), (22, 32, 46)); sd = ImageDraw.Draw(strip)
            sd.line([(0, 0), (129, 0)], fill=(196, 160, 82)); sd.line([(0, 23), (129, 23)], fill=(196, 160, 82))
            sm = b.resize((REAL, REAL), Image.LANCZOS); strip.paste(sm, (3, 3), sm)
            sd.text((REAL + 6, 12), "Snockfire", fill=(235, 235, 235), font=fb, anchor="lm")
            pc = pcoin.resize((REAL, REAL), Image.LANCZOS); strip.paste(pc, (130 - REAL - 3, 3), pc)
            if s == 2: strip = strip.crop((0, 0, 65, 24)).resize((130, 48), Image.NEAREST)
            out.paste(strip, (x + (CW - 130) // 2, yy))
out.save("S321-gpt-coin-compare.png"); print("ok", out.size)
