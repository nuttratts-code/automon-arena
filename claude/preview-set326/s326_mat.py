# set 326 E4 — two material directions for the shop on the r38 shot (owner picks after F1 "looks AI-made").
# E1 = travelling merchant stall (wood + brass + cloth; refs Hearthstone Battlegrounds tavern, Slay the Spire merchant rug)
# E2 = rune-stone slabs of the plaza (arena stone texture + carved runes; refs Octopath world-as-menu, Triangle Strategy thin UI)
# Kept from earlier picks (owner F2): 2-cut corners + Fight B1. Layout = R1. PIL mock only — real pieces get painted (GPT) after the pick.
# Usage: python s326_mat.py <gui326 godot copy> <out dir>  → E1-mock.png  E2-mock.png  E-compare.png
import sys, os, json, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps, ImageEnhance, ImageChops

G = sys.argv[1]; OUT = sys.argv[2]
SC = os.path.join(os.path.dirname(G), 'out', 's326ui')
BG = Image.open(os.path.join(SC, '1920x1061-prep-late-noui.png')).convert('RGBA')
ORIG = Image.open(os.path.join(SC, '1920x1061-prep-late.png')).convert('RGBA')
F = os.path.join(G, 'data', 'fonts'); SHOP = os.path.join(G, 'data', 'ui_shop')
STONE = Image.open(os.path.join(G, 'art', 'arena_r38', 'tex', 't_3307546288_1024x1024.webp')).convert('RGB')
S = 2
def font(n, px): return ImageFont.truetype(os.path.join(F, n), round(px * S))
DISP = lambda px: font('Mitr-SemiBold.ttf', px); MED = lambda px: font('Mitr-Medium.ttf', px)
BODY = lambda px: font('IBMPlexSansThai-Regular.ttf', px); BODYB = lambda px: font('IBMPlexSansThai-SemiBold.ttf', px)
def ui(n): return Image.open(os.path.join(SHOP, n + '.png')).convert('RGBA')
MIR = {k: v.get('mirror', False) for k, v in json.load(open(os.path.join(G, 'data', 'unit_shadows.json'), encoding='utf-8'))['units'].items()}
def unit(i):
    im = Image.open(os.path.join(G, 'data', 'units', i + '.png')).convert('RGBA')
    return ImageOps.mirror(im) if MIR.get(i) else im
def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)
TRIBES = {'wind': '#3f9a8c', 'fiend': '#b8507e', 'steel': '#8a949c', 'fire': '#c4643c', 'bolt': '#c9a13e', 'spirit': '#7d78b8'}
HP = '#4c9a6c'; ATK = '#b0504f'; GOLD = '#c0a56d'; HGOLD = '#e5ca8b'; CREAM = '#f3ead6'; LIFE = '#c9686c'
FIGHT = ('#155077', '#0a2238', '#6fe0ff')
CUT = dict(panel=12, button=8, slot=4)

# ---------------- procedural / sampled materials (mock only) ----------------
def field(w, h, sx, sy, seed):
    rng = np.random.default_rng(seed)
    a = rng.random((max(2, h // max(1, sy)), max(2, w // max(1, sx)))).astype(np.float32)
    return np.asarray(Image.fromarray((a * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC), np.float32) / 255
def to_img(v, base, k=1.25):
    b = np.array(hx(base)[:3], np.float32)
    return Image.fromarray(np.clip(v[..., None] * b * k, 0, 255).astype(np.uint8), 'RGB')
def wood(w, h, base, seed, plank=None, vertical=False):
    if vertical: return wood(h, w, base, seed, plank).rotate(90, expand=True)
    rng = np.random.default_rng(seed)
    y = np.arange(h, dtype=np.float32)[:, None]
    warp = field(w, h, 70 * S, 10 * S, seed) * 16 * S
    g = np.sin((y + warp) / (1.9 * S)) * 0.5 + 0.5
    v = 0.74 + 0.16 * field(w, h, 150 * S, 5 * S, seed + 1) + 0.12 * g * field(w, h, 30 * S, 30 * S, seed + 2)
    if plank:
        rows = y // plank; off = rng.uniform(-0.08, 0.08, size=int(h // plank) + 2)
        v = v + off[rows.astype(int)]
        r = y % plank
        v = np.where(r < 1.5 * S, 0.38, np.where(r < 2.5 * S, v * 1.14, v))
    return to_img(v, base)
_tile = None
def stone(w, h, tint, seed, k=1.0):
    global _tile
    if _tile is None:
        t = ImageOps.autocontrast(ImageOps.grayscale(STONE.resize((round(1024 * 0.62 * S), round(1024 * 0.62 * S)), Image.LANCZOS)), cutoff=1)
        _tile = Image.new('L', (t.width * 3, t.height * 3))
        for i in range(3):
            for j in range(3): _tile.paste(t, (i * t.width, j * t.height))
    rng = random.Random(seed); x = rng.randint(0, _tile.width - w - 1); y = rng.randint(0, _tile.height - h - 1)
    v = np.asarray(_tile.crop((x, y, x + w, y + h)), np.float32) / 255
    return to_img((0.62 + 0.5 * v) * k, tint, 1.0)
def cloth(w, h, base, seed):
    x = np.arange(w, dtype=np.float32)[None, :]; y = np.arange(h, dtype=np.float32)[:, None]
    v = 0.9 + 0.04 * np.sin(x / (1.3 * S)) * np.sin(y / (1.3 * S)) + 0.12 * (field(w, h, 60 * S, 400 * S, seed) - 0.5) + 0.05 * field(w, h, 3, 3, seed + 1)
    return to_img(v, base, 1.1)
def brass(w, h, seed):
    y = np.arange(h, dtype=np.float32)[:, None] / max(1, h)
    v = 1.15 - 0.55 * y + 0.10 * (field(w, h, 120 * S, 2 * S, seed) - 0.5)
    return to_img(np.broadcast_to(v, (h, w)).copy(), '#b48a45', 1.0)

class Canvas:
    def __init__(self, base):
        self.W, self.H = base.size
        self.L = base.resize((self.W * S, self.H * S), Image.LANCZOS).convert('RGBA'); self.late = []
    def P(self, v): return round(v * S)
    def pts(self, x0, y0, x1, y1, c, four=False):
        x0, y0, x1, y1, c = map(self.P, (x0, y0, x1, y1, c))
        if four: return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]
        return [(x0 + c, y0), (x1, y0), (x1, y1 - c), (x1 - c, y1), (x0, y1), (x0, y0 + c)]
    def layer(self): return Image.new('RGBA', self.L.size, (0, 0, 0, 0))
    def comp(self, lay): self.L.alpha_composite(lay)
    def mask(self, pts): m = Image.new('L', self.L.size, 0); ImageDraw.Draw(m).polygon(pts, fill=255); return m
    def fillm(self, m, col, a=1.0):
        lay = Image.new('RGBA', self.L.size, col[:3] + (0,)); lay.putalpha(m.point(lambda v: int(v * a))); self.comp(lay)
    def poly(self, pts, fill=None, outline=None, w=1):
        lay = self.layer(); ImageDraw.Draw(lay).polygon(pts, fill=fill, outline=outline, width=w); self.comp(lay)
    def line(self, a, b, col, w=1):
        lay = self.layer(); ImageDraw.Draw(lay).line([tuple(map(self.P, a)), tuple(map(self.P, b))], fill=col, width=max(1, self.P(w))); self.comp(lay)
    def text(self, x, y, s, f, col, anchor='la', stroke=0, scol='#120c08'):
        lay = self.layer(); ImageDraw.Draw(lay).text((self.P(x), self.P(y)), s, font=f, fill=hx(col) if isinstance(col, str) else col, anchor=anchor,
                                                   stroke_width=self.P(stroke), stroke_fill=hx(scol)); self.comp(lay)
    def slab(self, pts, tex, xy, bevel=3, hi=0.35, lo=0.55, drop=4, edge='#140d08', vign=0.35):
        """textured body + bevel light from top-left + soft drop + dark rim. pts canvas, xy = texture top-left (screen px)."""
        m = self.mask(pts)
        if drop:
            sm = ImageChops.offset(m, 0, self.P(drop)).filter(ImageFilter.GaussianBlur(self.P(drop)))
            self.fillm(sm, (0, 0, 0), 0.55)
        lay = self.layer(); lay.paste(tex.convert('RGBA'), (self.P(xy[0]), self.P(xy[1]))); lay.putalpha(m); self.comp(lay)
        if vign:
            inner = m.filter(ImageFilter.GaussianBlur(self.P(10)))
            self.fillm(ImageChops.multiply(ImageChops.subtract(m, inner), Image.new('L', m.size, 255)), (0, 0, 0), vign * 2)
        d = self.P(bevel)
        if d:
            self.fillm(ImageChops.subtract(m, ImageChops.offset(m, d, d)).filter(ImageFilter.GaussianBlur(S * 0.6)), (255, 240, 210), hi)
            self.fillm(ImageChops.subtract(m, ImageChops.offset(m, -d, -d)).filter(ImageFilter.GaussianBlur(S * 0.6)), (0, 0, 0), lo)
        if edge: self.poly(pts, outline=hx(edge, 230), w=max(2, self.P(1.2)))
        return m
    def recess(self, pts, fill, a=0.85, depth=3):
        """carved-in area: dark fill, shadow on top-left inside, light lip bottom-right."""
        m = self.mask(pts); self.fillm(m, hx(fill), a)
        d = self.P(depth)
        self.fillm(ImageChops.subtract(m, ImageChops.offset(m, d, d)).filter(ImageFilter.GaussianBlur(S)), (0, 0, 0), 0.7)
        self.fillm(ImageChops.subtract(m, ImageChops.offset(m, -d // 2, -d // 2)), (255, 235, 200), 0.28)
        return m
    def icon(self, img, x, y, w, h):
        bb = img.getbbox(); img = img.crop(bb); k = min(w / img.width, h / img.height)
        im = img.resize((max(1, round(img.width * k * S)), max(1, round(img.height * k * S))), Image.LANCZOS)
        self.L.alpha_composite(im, (self.P(x + w / 2) - im.width // 2, self.P(y + h / 2) - im.height // 2))
    def carve(self, img, x, y, w, h, base, light=(255, 235, 200), dark=(0, 0, 0)):
        """glyph cut into the material: dark core + light lower-right lip."""
        bb = img.getbbox(); img = img.crop(bb); k = min(w / img.width, h / img.height)
        a = img.split()[3].resize((max(1, round(img.width * k * S)), max(1, round(img.height * k * S))), Image.LANCZOS)
        m = Image.new('L', self.L.size, 0); m.paste(a, (self.P(x + w / 2) - a.width // 2, self.P(y + h / 2) - a.height // 2))
        self.fillm(ImageChops.offset(m, S, S), light, 0.35); self.fillm(m, dark, 0.62); self.fillm(m, hx(base), 0.25)
    def sprite(self, img, bw, bh, cx, by): self.late.append((img, bw, bh, cx, by))
    def done(self):
        out = self.L.resize((self.W, self.H), Image.LANCZOS)
        for img, bw, bh, cx, by in self.late:
            im = img.crop(img.getbbox()); k = min(bw / im.width, bh / im.height); k = max(1, int(k)) if k >= 1 else k
            im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.NEAREST)
            out.alpha_composite(im, (int(cx - im.width / 2), int(by - im.height)))
        return out

def flat(img, col, dark=None):
    c = hx(col); dark = dark or '#%02x%02x%02x' % tuple(int(v * 0.68) for v in c[:3])
    a = img.split()[3].point(lambda v: 255 if v > 110 else 0); g = ImageOps.grayscale(img.convert('RGB'))
    vals = sorted(v for v, al in zip(g.getdata(), a.getdata()) if al); cut = vals[int(len(vals) * 0.45)] if vals else 128
    o = Image.composite(Image.new('RGBA', img.size, hx(dark)), Image.new('RGBA', img.size, c), g.point(lambda v: 255 if v < cut else 0)); o.putalpha(a); return o
def swords():
    im = ORIG.crop((1622, 912, 1716, 1004)).convert('RGB'); px = im.load(); w, h = im.size
    o = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = o.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if not (b > r + 25 and b >= g - 5): po[x, y] = (r, g, b, 255)
    return o
SWORDS = swords(); COIN = flat(ui('coin'), GOLD)
def star(cv, cx, cy, r, col):
    cv.poly([(cv.P(cx + (r if j % 2 == 0 else r * 0.45) * math.cos(-math.pi / 2 + j * math.pi / 5)), cv.P(cy + (r if j % 2 == 0 else r * 0.45) * math.sin(-math.pi / 2 + j * math.pi / 5))) for j in range(10)],
            fill=hx(col), outline=hx('#3a2810'), w=S)
def nail(cv, x, y, r=3.2):
    cv.poly([(cv.P(x + r * math.cos(t / 8 * math.tau)), cv.P(y + r * math.sin(t / 8 * math.tau))) for t in range(8)], fill=hx('#6b5229'), outline=hx('#2a1c0c'), w=S)
    cv.poly([(cv.P(x - r * 0.5 + 0.9 * math.cos(t / 6 * math.tau)), cv.P(y - r * 0.5 + 0.9 * math.sin(t / 6 * math.tau))) for t in range(6)], fill=hx('#e7cf8e'))
def fight(cv, x, y, w=300, h=104):   # Fight B1 kept as in F1 (owner F2)
    cv.poly(cv.pts(x, y + 3, x + w, y + h + 3, CUT['button'], True), fill=hx('#060c0e'))
    g = Image.new('RGBA', (cv.P(w), cv.P(h))); gd = ImageDraw.Draw(g); t, b = hx(FIGHT[0]), hx(FIGHT[1])
    for yy in range(g.height):
        u = yy / g.height; gd.line([(0, yy), (g.width, yy)], fill=tuple(int(t[j] + (b[j] - t[j]) * u) for j in range(3)) + (255,))
    m = cv.mask(cv.pts(x, y, x + w, y + h, CUT['button'], True))
    lay = cv.layer(); lay.paste(g, (cv.P(x), cv.P(y))); lay.putalpha(m); cv.comp(lay)
    gl = cv.layer(); ImageDraw.Draw(gl).polygon(cv.pts(x + 7, y + 7, x + w - 7, y + h - 7, CUT['button'] - 3, True), outline=hx(FIGHT[2]), width=3 * S)
    cv.comp(gl.filter(ImageFilter.GaussianBlur(4 * S)))
    cv.poly(cv.pts(x + 7, y + 7, x + w - 7, y + h - 7, CUT['button'] - 3, True), outline=hx(FIGHT[2], 210), w=S)
    cv.poly(cv.pts(x, y, x + w, y + h, CUT['button'], True), outline=hx(GOLD), w=cv.P(2))
    cv.icon(SWORDS, x + 24, y + 18, 70, 68); cv.text(x + 196, y + h / 2 - 2, 'เริ่มสู้', DISP(36), '#f4f1e8', 'mm')
def art_window(cv, x0, y0, x1, y1, tribe, rim):
    body = ui('card_body_' + tribe).resize((cv.P(x1 - x0), cv.P(y1 - y0)))
    body = ImageEnhance.Brightness(ImageEnhance.Color(body).enhance(0.45)).enhance(0.42)
    m = cv.recess(cv.pts(x0, y0, x1, y1, 4), rim, 0.0, 4)
    lay = cv.layer(); lay.paste(body, (cv.P(x0), cv.P(y0))); lay.putalpha(m); cv.comp(lay)
    cv.fillm(ImageChops.subtract(m, ImageChops.offset(m, cv.P(4), cv.P(4))).filter(ImageFilter.GaussianBlur(S * 1.5)), (0, 0, 0), 0.8)
def stats(cv, x, y, hp, atk, base):
    for k, (v, col) in enumerate(((hp, HP), (atk, ATK))):
        ty = y + k * 28
        cv.poly([(cv.P(x), cv.P(ty)), (cv.P(x + 54), cv.P(ty)), (cv.P(x + 54), cv.P(ty + 24)), (cv.P(x), cv.P(ty + 24))], fill=hx(base, 235))
        cv.poly([(cv.P(x), cv.P(ty)), (cv.P(x + 4), cv.P(ty)), (cv.P(x + 4), cv.P(ty + 24)), (cv.P(x), cv.P(ty + 24))], fill=hx(col))
        cv.text(x + 31, ty + 12, v, DISP(18), CREAM, 'mm')

NAMES = {'WN-2': ('Bhameleon', 'fiend', '120', '4', '3'), 'SF-2': ('Fhock', 'bolt', '100', '2', '3'), 'HL-3': ('Ironhorn', 'steel', '180', '3', '5')}
CARDS = [(None, 'sold'), ('WN-2', 'norm'), ('SF-2', 'sel'), ('WN-2', 'norm'), ('HL-3', 'poor')]
BENCH = (('WN-6', 'n'), ('SF-2', 'merge'), ('HL-8', 's'), ('PL-5', 'n'), (None, 'e'))
TR_ON = [('wind', 2, 'on'), ('bolt', 1, 'prev'), ('fiend', 2, 'on')]; TR_OFF = ['steel', 'fire', 'spirit']
X0, Y0, X1, Y1 = 142, 24, 1780, 232; BOT = 1036

# ======================= E1 merchant stall =======================
def e1():
    cv = Canvas(BG); WALL = '#4a3122'; BOARD = '#a27a4c'; DARKW = '#3a2519'
    # back wall of vertical planks + top beam the tags hang from
    cv.slab(cv.pts(X0, Y0 + 14, X1, Y1, CUT['panel']), wood(cv.P(X1 - X0), cv.P(Y1 - Y0 - 14), WALL, 3, cv.P(58), vertical=True), (X0, Y0 + 14), bevel=2, drop=6)
    cv.slab(cv.pts(X0 - 8, Y0, X1 + 8, Y0 + 22, 6), wood(cv.P(X1 - X0 + 16), cv.P(22), '#7a5634', 9), (X0 - 8, Y0), bevel=2, drop=4)
    for nx in (X0 + 10, 620, 1200, X1 - 10): nail(cv, nx, Y0 + 11)
    # brass money plate
    cv.slab(cv.pts(158, 54, 330, 98, 6), brass(cv.P(172), cv.P(44), 4), (158, 54), bevel=2, hi=0.5, drop=3, edge='#3a2a10', vign=0.15)
    cv.icon(flat(ui('coin'), '#5a3d12', '#3a270b'), 168, 62, 24, 28); cv.text(200, 76, '31', DISP(28), '#2a1a08', 'lm')
    cv.text(600, 76, 'รอบหน้า +25', MED(19), CREAM, 'rm', 1.2)
    # wooden keys with brass caps on the cut corners
    for bx, lab, kind in ((156, 'สุ่มใหม่', 'reroll'), (386, 'ล็อก', 'lock')):
        cv.slab(cv.pts(bx, 110, bx + 210, 162, CUT['button']), wood(cv.P(210), cv.P(52), '#6e4a2e', bx), (bx, 110), bevel=3, hi=0.4, drop=4)
        cv.poly([(cv.P(bx), cv.P(110 + 12)), (cv.P(bx + 12), cv.P(110)), (cv.P(bx + 20), cv.P(110)), (cv.P(bx), cv.P(110 + 20))], fill=hx('#c9a35a'), outline=hx('#3a2a10'), w=S)
        cv.poly([(cv.P(bx + 210), cv.P(162 - 12)), (cv.P(bx + 210 - 12), cv.P(162)), (cv.P(bx + 210 - 20), cv.P(162)), (cv.P(bx + 210), cv.P(162 - 20))], fill=hx('#c9a35a'), outline=hx('#3a2a10'), w=S)
        cv.text(bx + 22, 136, lab, DISP(22), CREAM, 'lm', 1.2)
        if kind == 'reroll':
            cv.icon(COIN, bx + 108, 126, 18, 20); cv.text(bx + 132, 136, '1', DISP(20), HGOLD, 'lm', 1.2)
            cv.icon(flat(ui('icon_reroll'), CREAM, '#c9bba0'), bx + 164, 122, 28, 28)
        else: cv.icon(flat(ui('icon_lock_open'), CREAM, '#c9bba0'), bx + 166, 121, 24, 30)
    cv.text(162, 196, 'Lv.12', BODYB(17), CREAM, 'lm', 1.2)
    for i, v in enumerate(('10%', '20%', '40%', '25%', '5%')): cv.text(224 + i * 76, 196, v, BODY(17), '#e2d6bd', 'lm', 1.2)
    cv.text(162, 220, 'โอกาสแต่ละระดับ', BODY(14), '#cdbfa3', 'lm', 1)
    # hanging tags
    cx = 640
    for uid, st in CARDS:
        x, y, w, h = cx, 56, 204, 168
        if st == 'sel': y += 6
        for rx in (x + 34, x + w - 34):
            cv.line((rx, Y0 + 16), (rx, y + 10), hx('#2a1a0c'), 3.2); cv.line((rx - 0.8, Y0 + 16), (rx - 0.8, y + 10), hx('#b8955c'), 1.4)
            nail(cv, rx, Y0 + 15, 3)
        if st == 'sold':   # tag taken: sun-faded patch + hook rings left behind
            cv.poly(cv.pts(x, y, x + w, y + h, CUT['button']), fill=(255, 220, 170, 26), outline=hx('#1a0f08', 90), w=S)
            cv.text(x + w / 2, y + h / 2, 'ขายแล้ว', MED(18), '#cdbfa3', 'mm', 1.2); cx += 224; continue
        n, tr, hpv, at, pr = NAMES[uid]
        cv.slab(cv.pts(x, y, x + w, y + h, CUT['button']), wood(cv.P(w), cv.P(h), BOARD, cx, cv.P(200)), (x, y), bevel=3, hi=0.45, drop=6, edge='#2a1a0c', vign=0.25)
        for rx in (x + 34, x + w - 34): nail(cv, rx, y + 10, 3.4)
        # burnt tribe brand + burnt name
        cv.carve(ui('glyph_' + tr), x + 10, y + 20, 20, 20, '#2a1608', dark=(40, 18, 6))
        cv.text(x + 36, y + 31, n, DISP(18), '#26150a', 'lm')
        art_window(cv, x + 10, y + 46, x + w - 10, y + h - 10, tr, '#1a0f08')
        stats(cv, x + 16, y + h - 72, hpv, at, '#1a120c')
        cv.sprite(unit(uid), 124, 88, x + w - 66, y + h - 16)
        # brass price tag riveted to the top-right
        poor = st == 'poor'
        cv.slab(cv.pts(x + w - 58, y + 18, x + w - 8, y + 42, 4), brass(cv.P(50), cv.P(24), cx), (x + w - 58, y + 18), bevel=1.5, hi=0.5, drop=2, edge='#3a2a10', vign=0)
        cv.icon(flat(ui('coin'), '#5a3d12', '#3a270b'), x + w - 54, y + 22, 14, 16)
        cv.text(x + w - 14, y + 30, pr, DISP(18), '#8e1f12' if poor else '#2a1a08', 'rm')
        if poor: cv.fillm(cv.mask(cv.pts(x + 10, y + 46, x + w - 10, y + h - 10, 4)), (12, 8, 6), 0.35)
        if st == 'sel': cv.poly(cv.pts(x - 2, y - 2, x + w + 2, y + h + 2, CUT['button']), outline=hx(HGOLD), w=cv.P(2.5))
        cx += 224
    # tribe banner: cloth on a rod, swallowtail foot
    bx0, by0, bx1, by1 = 30, 300, 206, 668
    cv.slab([(cv.P(bx0), cv.P(by0)), (cv.P(bx1), cv.P(by0)), (cv.P(bx1), cv.P(by1)), (cv.P((bx0 + bx1) / 2), cv.P(by1 - 34)), (cv.P(bx0), cv.P(by1))],
            cloth(cv.P(bx1 - bx0), cv.P(by1 - by0), '#203f45', 5), (bx0, by0), bevel=1.5, hi=0.18, lo=0.3, drop=6, edge='#0c1a1c', vign=0.45)
    for side in (bx0 + 8, bx1 - 8): cv.line((side, by0 + 22), (side, by1 - 40), hx('#c0a56d', 150), 1.2)   # stitched hem
    cv.slab(cv.pts(bx0 - 14, by0 - 12, bx1 + 14, by0 + 6, 0), wood(cv.P(bx1 - bx0 + 28), cv.P(18), '#6e4a2e', 21), (bx0 - 14, by0 - 12), bevel=2, drop=3)
    for ex in (bx0 - 14, bx1 + 6):
        cv.slab(cv.pts(ex, by0 - 15, ex + 8, by0 + 9, 0), brass(cv.P(8), cv.P(24), ex), (ex, by0 - 15), bevel=1, drop=2, edge='#3a2a10', vign=0)
    y = 322
    for t, n_, st in TR_ON + [(t, 1, 'off') for t in TR_OFF]:
        if st == 'off' and t == TR_OFF[0]: cv.line((50, y + 4), (186, y + 4), hx('#c0a56d', 110), 1); y += 12
        on = st != 'off'
        r = 18; cx_, cy_ = 64, y + 24
        cv.poly([(cv.P(cx_ + r * math.cos(k / 16 * math.tau)), cv.P(cy_ + r * math.sin(k / 16 * math.tau))) for k in range(16)],
                fill=hx(TRIBES[t] if on else '#3a4a4c'), outline=hx('#0c1a1c'), w=S)
        cv.icon(flat(ui('glyph_' + t), CREAM if on else '#8a9a9a', '#cfc4ad' if on else '#6a7a7a'), cx_ - 11, cy_ - 11, 22, 22)
        cv.text(96, cy_, str(n_), DISP(26), CREAM if on else '#93a3a3', 'lm', 1)
        if st == 'prev': cv.text(118, cy_, '→ 2', DISP(22), '#9fdca8', 'lm', 1)
        y += 54
    # HUD: nailed sign board
    cv.slab(cv.pts(24, BOT - 66, 424, BOT, CUT['panel']), wood(cv.P(400), cv.P(66), '#5a3c27', 31, cv.P(33)), (24, BOT - 66), bevel=2.5, drop=6)
    for nx, ny in ((38, BOT - 52), (410, BOT - 14)): nail(cv, nx, ny)
    cv.text(50, BOT - 33, 'รอบ 12', DISP(26), CREAM, 'lm', 1.2)
    cv.icon(flat(ui('icon_trophy'), GOLD), 170, BOT - 49, 30, 30); cv.text(206, BOT - 33, '7/10', DISP(26), CREAM, 'lm', 1.2)
    cv.icon(flat(ui('icon_heart'), LIFE), 300, BOT - 48, 30, 28); cv.text(338, BOT - 33, '5', DISP(26), CREAM, 'lm', 1.2)
    # bench = shelf: back board, cubby posts, front lip
    n, s, g, pad = 5, 124, 12, 12
    bw = n * s + (n - 1) * g + 2 * pad; bx = (1920 - bw) // 2; by = BOT - s - 2 * pad
    cv.slab(cv.pts(bx, by, bx + bw, BOT, CUT['panel']), wood(cv.P(bw), cv.P(BOT - by), DARKW, 41, cv.P(37)), (bx, by), bevel=2, drop=6)
    for i, (u, st) in enumerate(BENCH):
        sx = bx + pad + i * (s + g)
        cv.recess(cv.pts(sx, by + pad, sx + s, by + pad + s - 14, 4), '#140c06', 0.55, 4)
        if i: cv.slab(cv.pts(sx - g + 2, by + 4, sx - 2, BOT - 18, 0), wood(cv.P(g - 4), cv.P(BOT - 18 - by - 4), '#8a6440', i, vertical=True), (sx - g + 2, by + 4), bevel=1.5, drop=2, vign=0)
        if u:
            cv.sprite(unit(u), 100, 84, sx + s / 2, by + pad + s - 22)
        else:
            cv.line((sx + s / 2 - 12, by + pad + 55), (sx + s / 2 + 12, by + pad + 55), hx('#cdbfa3', 120), 3); cv.line((sx + s / 2, by + pad + 43), (sx + s / 2, by + pad + 67), hx('#cdbfa3', 120), 3)
        if st == 's': cv.poly(cv.pts(sx, by + pad, sx + s, by + pad + s - 14, 4), outline=hx(HGOLD), w=cv.P(2.5))
        if st == 'merge':
            for q in range(2): star(cv, sx + s - 30 + q * 18, by + pad + 12, 7, HGOLD)
    cv.slab(cv.pts(bx - 6, BOT - 20, bx + bw + 6, BOT + 2, 4), wood(cv.P(bw + 12), cv.P(22), '#8a6440', 51), (bx - 6, BOT - 20), bevel=2, hi=0.5, drop=4)
    for i, (u, st) in enumerate(BENCH):
        if u: star(cv, bx + pad + i * (s + g) + s / 2, BOT - 9, 7, GOLD)
    fight(cv, 1592, BOT - 106)
    return cv.done()

# ======================= E2 rune-stone slabs =======================
def e2():
    cv = Canvas(BG); SLATE = '#5b6468'; TAB = '#7c8582'; DEEP = '#20282b'
    cv.slab(cv.pts(X0, Y0, X1, Y1, CUT['panel']), stone(cv.P(X1 - X0), cv.P(Y1 - Y0), SLATE, 1, 0.82), (X0, Y0), bevel=3, hi=0.3, drop=7, edge='#0e1214', vign=0.4)
    # carved rune band along the slab top (our tribe glyphs as the ornament)
    gl = ['wind', 'fiend', 'steel', 'fire', 'bolt', 'spirit']
    for i, gx in enumerate(range(X0 + 28, X1 - 20, 26)):
        cv.carve(ui('glyph_' + gl[i % 6]), gx, Y0 + 5, 11, 11, DEEP, dark=(8, 12, 14))
    cv.line((X0 + 14, Y0 + 21), (X1 - 14, Y0 + 21), (8, 12, 14, 150), 1.4); cv.line((X0 + 14, Y0 + 22.5), (X1 - 14, Y0 + 22.5), (255, 240, 210, 50), 1)
    cv.recess(cv.pts(158, 34 + 10, 330, 80 + 10, 6), DEEP, 0.75, 3)
    cv.icon(COIN, 168, 50, 24, 28); cv.text(200, 64, '31', DISP(28), HGOLD, 'lm')
    cv.text(600, 64, 'รอบหน้า +25', MED(19), CREAM, 'rm', 1.2, '#0e1214')
    for bx, lab, kind in ((156, 'สุ่มใหม่', 'reroll'), (386, 'ล็อก', 'lock')):
        cv.slab(cv.pts(bx, 104, bx + 210, 158, CUT['button']), stone(cv.P(210), cv.P(54), '#6f7877', bx, 0.9), (bx, 104), bevel=3.5, hi=0.4, drop=5, edge='#0e1214', vign=0.3)
        cv.text(bx + 22, 131, lab, DISP(22), CREAM, 'lm', 1.2, '#0e1214')
        if kind == 'reroll':
            cv.icon(COIN, bx + 108, 121, 18, 20); cv.text(bx + 132, 131, '1', DISP(20), HGOLD, 'lm', 1.2, '#0e1214')
            cv.carve(ui('icon_reroll'), bx + 164, 117, 28, 28, DEEP, dark=(6, 10, 12))
        else: cv.carve(ui('icon_lock_open'), bx + 166, 116, 24, 30, DEEP, dark=(6, 10, 12))
    cv.text(162, 190, 'Lv.12', BODYB(17), CREAM, 'lm', 1.2, '#0e1214')
    for i, v in enumerate(('10%', '20%', '40%', '25%', '5%')): cv.text(224 + i * 76, 190, v, BODY(17), '#dfe3dc', 'lm', 1.2, '#0e1214')
    cv.text(162, 214, 'โอกาสแต่ละระดับ', BODY(14), '#c4cbc4', 'lm', 1, '#0e1214')
    cx = 640
    for uid, st in CARDS:
        x, y, w, h = cx, 38, 204, 182
        if st == 'sold':
            cv.recess(cv.pts(x, y, x + w, y + h, CUT['button']), DEEP, 0.7, 5)
            cv.text(x + w / 2, y + h / 2, 'ขายแล้ว', MED(18), '#aeb6b2', 'mm'); cx += 224; continue
        n, tr, hpv, at, pr = NAMES[uid]
        cv.slab(cv.pts(x, y, x + w, y + h, CUT['button']), stone(cv.P(w), cv.P(h), TAB, cx, 0.95), (x, y), bevel=4, hi=0.45, drop=5, edge='#0e1214', vign=0.35)
        # name channel carved across the top, tribe inlay disc
        cv.recess(cv.pts(x + 8, y + 8, x + w - 8, y + 40, 4), DEEP, 0.82, 3)
        r, dx, dy = 10, x + 24, y + 24
        cv.poly([(cv.P(dx + r * math.cos(k / 16 * math.tau)), cv.P(dy + r * math.sin(k / 16 * math.tau))) for k in range(16)], fill=hx(TRIBES[tr]), outline=hx('#0e1214'), w=S)
        cv.icon(flat(ui('glyph_' + tr), CREAM, '#cfc4ad'), dx - 7, dy - 7, 14, 14)
        cv.text(x + 40, y + 24, n, MED(18), CREAM, 'lm')
        art_window(cv, x + 10, y + 48, x + w - 10, y + h - 10, tr, DEEP)
        stats(cv, x + 16, y + h - 72, hpv, at, '#0e1416')
        cv.sprite(unit(uid), 124, 88, x + w - 66, y + h - 16)
        poor = st == 'poor'
        cv.icon(COIN, x + w - 50, y + 15, 16, 18); cv.text(x + w - 16, y + 24, pr, DISP(20), '#e8988c' if poor else HGOLD, 'rm')
        if poor: cv.fillm(cv.mask(cv.pts(x + 10, y + 48, x + w - 10, y + h - 10, 4)), (8, 10, 12), 0.35)
        if st == 'sel': cv.poly(cv.pts(x - 2, y - 2, x + w + 2, y + h + 2, CUT['button']), outline=hx(HGOLD), w=cv.P(2.5))
        cx += 224
    # tribe pillar
    px0, py0, px1, py1 = 26, 292, 210, 668
    cv.slab(cv.pts(px0, py0, px1, py1, CUT['panel']), stone(cv.P(px1 - px0), cv.P(py1 - py0), SLATE, 7, 0.8), (px0, py0), bevel=3, hi=0.3, drop=6, edge='#0e1214', vign=0.45)
    y = 306
    for t, n_, st in TR_ON + [(t, 1, 'off') for t in TR_OFF]:
        if st == 'off' and t == TR_OFF[0]:
            cv.line((44, y + 4), (192, y + 4), (8, 12, 14, 170), 1.4); cv.line((44, y + 5.5), (192, y + 5.5), (255, 240, 210, 45), 1); y += 12
        on = st != 'off'; r = 18; cx_, cy_ = 62, y + 24
        cv.recess([(cv.P(cx_ + (r + 3) * math.cos(k / 16 * math.tau)), cv.P(cy_ + (r + 3) * math.sin(k / 16 * math.tau))) for k in range(16)], DEEP, 0.8, 2)
        if on:
            cv.poly([(cv.P(cx_ + r * math.cos(k / 16 * math.tau)), cv.P(cy_ + r * math.sin(k / 16 * math.tau))) for k in range(16)], fill=hx(TRIBES[t]))
            cv.icon(flat(ui('glyph_' + t), CREAM, '#cfc4ad'), cx_ - 11, cy_ - 11, 22, 22)
        else: cv.carve(ui('glyph_' + t), cx_ - 11, cy_ - 11, 22, 22, DEEP, dark=(30, 38, 40))
        cv.text(94, cy_, str(n_), DISP(26), CREAM if on else '#a9b2ae', 'lm', 1.2, '#0e1214')
        if st == 'prev': cv.text(116, cy_, '→ 2', DISP(22), '#9fdca8', 'lm', 1.2, '#0e1214')
        y += 54
    cv.slab(cv.pts(24, BOT - 66, 424, BOT, CUT['panel']), stone(cv.P(400), cv.P(66), SLATE, 11, 0.8), (24, BOT - 66), bevel=3, hi=0.3, drop=6, edge='#0e1214', vign=0.4)
    cv.text(46, BOT - 33, 'รอบ 12', DISP(26), CREAM, 'lm', 1.2, '#0e1214')
    cv.icon(flat(ui('icon_trophy'), GOLD), 170, BOT - 49, 30, 30); cv.text(206, BOT - 33, '7/10', DISP(26), CREAM, 'lm', 1.2, '#0e1214')
    cv.icon(flat(ui('icon_heart'), LIFE), 300, BOT - 48, 30, 28); cv.text(338, BOT - 33, '5', DISP(26), CREAM, 'lm', 1.2, '#0e1214')
    n, s, g, pad = 5, 124, 12, 12
    bw = n * s + (n - 1) * g + 2 * pad; bx = (1920 - bw) // 2; by = BOT - s - 2 * pad
    cv.slab(cv.pts(bx, by, bx + bw, BOT, CUT['panel']), stone(cv.P(bw), cv.P(BOT - by), SLATE, 13, 0.85), (bx, by), bevel=3, hi=0.3, drop=6, edge='#0e1214', vign=0.4)
    for i, (u, st) in enumerate(BENCH):
        sx = bx + pad + i * (s + g)
        cv.recess(cv.pts(sx, by + pad, sx + s, by + pad + s, CUT['slot']), DEEP, 0.8, 5)
        if u:
            cv.sprite(unit(u), 100, 84, sx + s / 2, by + pad + s - 22); star(cv, sx + s / 2, by + pad + s - 12, 7, GOLD)
        else:
            cv.carve(Image.new('RGBA', (3, 3), (255, 255, 255, 255)).resize((24, 24)), sx + s / 2 - 1.5, by + pad + 50, 3, 24, DEEP)
            cv.carve(Image.new('RGBA', (3, 3), (255, 255, 255, 255)).resize((24, 24)), sx + s / 2 - 12, by + pad + 60.5, 24, 3, DEEP)
        if st == 's': cv.poly(cv.pts(sx, by + pad, sx + s, by + pad + s, CUT['slot']), outline=hx(HGOLD), w=cv.P(3))
        if st == 'merge':
            for q in range(2): star(cv, sx + s - 30 + q * 18, by + pad + 12, 7, HGOLD)
    fight(cv, 1592, BOT - 106)
    return cv.done()

M1 = e1(); M1.convert('RGB').save(os.path.join(OUT, 'E1-mock.png'))
M2 = e2(); M2.convert('RGB').save(os.path.join(OUT, 'E2-mock.png'))
# compare: the two shop bands and corners at full size, stacked
def crop(m, box): return m.crop(box)
W = 1920; parts = []
for lab, m in (('E1 แผงพ่อค้าเร่ · ไม้ + ทองเหลือง + ผ้า', M1), ('E2 แผ่นหินรูน · หินลาน r38 + รูนแกะ', M2)):
    top = crop(m, (130, 10, 1790, 240)); left = crop(m, (0, 280, 440, 690)); bot = crop(m, (0, 860, 1920, 1061))
    parts.append((lab, top, left, bot))
H = sum(50 + p[1].height + 10 + max(p[2].height, 0) * 0 + p[3].height + 30 for p in parts)
sheet = Image.new('RGB', (W, H), (21, 25, 27)); d = ImageDraw.Draw(sheet); y = 0
for lab, top, left, bot in parts:
    d.text((20, y + 8), lab, font=ImageFont.truetype(os.path.join(F, 'Mitr-SemiBold.ttf'), 30), fill=(241, 238, 229)); y += 50
    sheet.paste(top, (130, y)); y += top.height + 10
    sheet.paste(bot, (0, y)); y += bot.height + 30
sheet.save(os.path.join(OUT, 'E-compare.png')); print('saved')
