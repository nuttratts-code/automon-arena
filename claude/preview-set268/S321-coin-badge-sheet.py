# set 321: owner "the badge looks like a ball — I want a COIN (like this picture) · glyph bigger".
# Sample sheet only (PIL, no Godot). Coin drawn on a pixel grid like the owner's picture: dark outline ·
# tribe-colour rim (lit top / dark bottom) · thin groove · flat face, upper half lighter, lower half darker ·
# light arc top-left on the rim · cream glyph (owner glyphs r38w). Colours: g = today's badge (card hue, s .87 v .93,
# steel grey) · ก = same hues at one equal lightness (OKLab L .62) so no tribe is much darker / lighter.
import colorsys, math, numpy as np
from PIL import Image, ImageDraw, ImageFont
G = r"D:\GitHub\automon-scratch\g286"
TR = ["steel", "fire", "bolt", "wind", "spirit", "fiend"]
HUE = {"fire": .014, "bolt": .124, "wind": .486, "spirit": .729, "fiend": .912}
CREAM = np.array([250, 246, 241]) / 255

def col_g(k):
    return np.array(colorsys.hsv_to_rgb(.59, .10, .78) if k == "steel" else colorsys.hsv_to_rgb(HUE[k], .87, .93))

def lin(c): return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def srgb(c): return np.where(c <= .0031308, 12.92 * c, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
def to_oklab(c):
    r, g, b = lin(np.asarray(c, float))
    l = (.4122214708 * r + .5363325363 * g + .0514459929 * b) ** (1 / 3)
    m = (.2119034982 * r + .6806995451 * g + .1073969566 * b) ** (1 / 3)
    s = (.0883024619 * r + .2817188376 * g + .6299787005 * b) ** (1 / 3)
    return np.array([.2104542553 * l + .7936177850 * m - .0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + .4505937099 * s,
                     .0259040371 * l + .7827717662 * m - .8086757660 * s])
def from_oklab(L, a, b):
    l = (L + .3963377774 * a + .2158037573 * b) ** 3; m = (L - .1055613458 * a - .0638541728 * b) ** 3
    s = (L - .0894841775 * a - 1.2914855480 * b) ** 3
    return srgb(np.array([4.0767416621 * l - 3.3077115913 * m + .2309699292 * s, -1.2684380046 * l + 2.6097574011 * m - .3413193965 * s,
                          -.0041960863 * l - .7034186147 * m + 1.7076147010 * s]))
def col_k(k, L=.62):
    if k == "steel": return from_oklab(L, -.006, -.018)
    _, a, b = to_oklab(col_g(k)); h = math.atan2(b, a)
    for C in np.arange(.20, 0, -.005):   # strongest colour that still fits sRGB
        c = from_oklab(L, C * math.cos(h), C * math.sin(h))
        if c.min() >= -.002 and c.max() <= 1.002: return np.clip(c, 0, 1)

def mix(c, t, w): return c * (1 - w) + np.asarray(t) * w

def coin(k, C, gl=.74, N=48):
    img = np.zeros((N, N, 4)); cx = cy = (N - 1) / 2; R = N / 2
    rim_w, ol = 3.8, 1.9
    for y in range(N):
        for x in range(N):
            d = math.hypot(x - cx, y - cy)
            if d > R - .2: continue
            top = y < cy
            if d > R - ol: c = C * .16
            elif d > R - ol - rim_w:
                c = mix(C, (1, 1, 1), .22) if top else C * .70
                ang = math.degrees(math.atan2(y - cy, x - cx))
                if -165 < ang < -95: c = mix(C, (1, 1, 1), .62)   # light arc, top-left
            elif d > R - ol - rim_w - 1.4: c = C * .62            # groove
            else: c = mix(C, (1, 1, 1), .06) if y < cy - .5 else C * .80
            img[y, x, :3] = np.clip(c, 0, 1); img[y, x, 3] = 1
    gs = int(round(N * gl)); g = Image.open(G + r"\data\ui_icons\r38w\owner_%s.png" % k).convert("RGBA")
    a = np.asarray(g.resize((gs * 4, gs * 4), Image.LANCZOS).resize((gs, gs), Image.BOX).getchannel("A")) / 255
    o = (N - gs) // 2
    for y in range(gs):
        for x in range(gs):
            if a[y, x] > .45 and img[o + y, o + x, 3]: img[o + y, o + x, :3] = CREAM
    return Image.fromarray((img * 255).astype(np.uint8))

orb = np.asarray(Image.open("S307-orb.png")).astype(np.float32) / 255
spec = np.asarray(Image.open("S307-orb-spec.png")).astype(np.float32) / 255
def ball(k):   # today's badge (round g), for comparison
    rgb = orb[..., :3] * col_g(k); a = orb[..., 3:4]; sa = spec[..., 3:4]; rgb = rgb * (1 - sa) + sa
    img = Image.fromarray(np.dstack([rgb * 255, a * 255]).astype(np.uint8))
    gs = int(256 * .57); gl = Image.open(G + r"\data\ui_icons\r38w\owner_%s.png" % k).convert("RGBA").resize((gs, gs), Image.LANCZOS)
    cr = Image.new("RGBA", (gs, gs), (250, 246, 241, 0)); cr.putalpha(gl.getchannel("A"))
    img.alpha_composite(cr, ((256 - gs) // 2, (256 - gs) // 2)); return img

ROWS = [("ตอนนี้: ลูกบอล (สี g, สัญลักษณ์ 57%)", lambda k: ball(k), True),
        ("เหรียญ · สีเดิม g · สัญลักษณ์ 66%", lambda k: coin(k, col_g(k), .66), False),
        ("เหรียญ · สี ก (สว่างเท่ากัน) · 66%", lambda k: coin(k, col_k(k), .66), False),
        ("เหรียญ · สี ก · 74%", lambda k: coin(k, col_k(k), .74), False),
        ("เหรียญ · สี ก · 82%", lambda k: coin(k, col_k(k), .82), False)]
Z, REAL = 128, 18
pcoin = Image.open(G + r"\ui_r48\coin.png").convert("RGBA")
f = ImageFont.truetype(r"C:\Windows\Fonts\tahoma.ttf", 17); fb = ImageFont.truetype(r"C:\Windows\Fonts\tahomabd.ttf", 12)
LW, CW = 300, 150
W = LW + len(TR) * CW + 20; RH = Z + 2 * REAL + 2 * 36 + 30
out = Image.new("RGB", (W, 70 + len(ROWS) * RH), (24, 28, 36)); d = ImageDraw.Draw(out)
d.text((10, 6), "ตราเผ่าแบบเหรียญ (ตามรูปตัวอย่าง) · บน = ซูม · ล่าง = ขนาดจริง PC ×1 และ ×2 บนแถบชื่อ", fill=(240, 220, 170), font=f)
for j, (lab, fn, smooth) in enumerate(ROWS):
    y0 = 70 + j * RH
    d.text((10, y0 + Z // 2), lab, fill=(230, 230, 230), font=f, anchor="lm")
    for i, k in enumerate(TR):
        x = LW + i * CW; b = fn(k)
        big = b.resize((Z, Z), Image.LANCZOS if smooth else Image.NEAREST); out.paste(big, (x + (CW - Z) // 2, y0), big)
        for s, yy in ((1, y0 + Z + 12), (2, y0 + Z + 12 + 36)):
            sw, sh = 130 * s // 2 if s == 2 else 130, 24 * s if s == 1 else 34
            strip = Image.new("RGB", (130, 24), (22, 32, 46)); sd = ImageDraw.Draw(strip)
            sd.line([(0, 0), (129, 0)], fill=(196, 160, 82)); sd.line([(0, 23), (129, 23)], fill=(196, 160, 82))
            sm = b.resize((REAL, REAL), Image.LANCZOS); strip.paste(sm, (3, 3), sm)
            sd.text((REAL + 6, 12), "Snockfire", fill=(235, 235, 235), font=fb, anchor="lm")
            pc = pcoin.resize((REAL, REAL), Image.LANCZOS); strip.paste(pc, (130 - REAL - 3, 3), pc)
            if s == 2: strip = strip.crop((0, 0, 65, 24)).resize((130, 48), Image.NEAREST)
            out.paste(strip, (x + (CW - 130) // 2, yy))
for i, k in enumerate(TR):
    d.text((LW + i * CW + CW // 2, 48), k, fill=(200, 200, 200), font=f, anchor="mm")
out.save("S321-coin-badge-sheet.png"); print("ok", out.size)
