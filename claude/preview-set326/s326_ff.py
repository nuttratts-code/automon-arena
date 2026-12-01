# set 326 F1 — shop style sheet in the FF-Resonance-inspired direction (idea level only, nothing copied) + shop mock.
# Claude pass + GPT (gpt-6.2-sol, saw 8 reference screens) + Gemini (gemini-4-hydrogen-high, text only), merged 1 Dec.
# Usage: python s326_ff.py <gui326 godot copy> <out dir>  → F1-shop-sheet.png + F1-shop-mock.png
import sys, os, json, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps, ImageEnhance

G = sys.argv[1]; OUT = sys.argv[2]
SC = os.path.join(os.path.dirname(G), 'out', 's326ui')
BG = Image.open(os.path.join(SC, '1920x1061-prep-late-noui.png')).convert('RGBA')
ORIG = Image.open(os.path.join(SC, '1920x1061-prep-late.png')).convert('RGBA')
F = os.path.join(G, 'data', 'fonts'); SHOP = os.path.join(G, 'data', 'ui_shop')
S = 2
def font(n, px): return ImageFont.truetype(os.path.join(F, n), round(px * S))
DISP = lambda px: font('Mitr-SemiBold.ttf', px); MED = lambda px: font('Mitr-Medium.ttf', px)
BODY = lambda px: font('IBMPlexSansThai-Regular.ttf', px); BODYB = lambda px: font('IBMPlexSansThai-SemiBold.ttf', px)
MONO = lambda px: font('IBMPlexMono-Medium.ttf', px)
def ui(n): return Image.open(os.path.join(SHOP, n + '.png')).convert('RGBA')
MIR = {k: v.get('mirror', False) for k, v in json.load(open(os.path.join(G, 'data', 'unit_shadows.json'), encoding='utf-8'))['units'].items()}
def unit(i):
    im = Image.open(os.path.join(G, 'data', 'units', i + '.png')).convert('RGBA')
    return ImageOps.mirror(im) if MIR.get(i) else im
def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)

# ---- merged palette (cooler, toward the Fight hue; gold only for money / selection / Fight edge) ----
P = dict(panel='#1a2f38', surf='#263f49', gold='#c0a56d', hgold='#e5ca8b', text='#f1eee5', mute='#a9b8ba',
         shadow='#0c171b', silver='#8a9da3', hp='#4c9a6c', fight='#155077')
LIFT = '#2f4c58'; FIGHT = ('#155077', '#0a2238', '#6fe0ff'); ATK = '#b0504f'; WARN = '#e8988c'; LIFE = '#c9686c'
CUT = dict(panel=12, button=8, slot=4)
TRIBES = {'wind': '#3f9a8c', 'fiend': '#b8507e', 'steel': '#8a949c', 'fire': '#c4643c', 'bolt': '#c9a13e', 'spirit': '#7d78b8'}

class Canvas:
    def __init__(self, base):
        self.W, self.H = base.size
        self.L = base.resize((self.W * S, self.H * S), Image.LANCZOS).convert('RGBA')
        self.late = []
    def P(self, v): return round(v * S)
    def pts(self, x0, y0, x1, y1, c, four=False):
        x0, y0, x1, y1, c = map(self.P, (x0, y0, x1, y1, c))
        if four: return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]
        return [(x0 + c, y0), (x1, y0), (x1, y1 - c), (x1 - c, y1), (x0, y1), (x0, y0 + c)]
    def layer(self): return Image.new('RGBA', self.L.size, (0, 0, 0, 0))
    def comp(self, lay): self.L.alpha_composite(lay)
    def poly(self, pts, fill=None, outline=None, w=1):
        lay = self.layer(); ImageDraw.Draw(lay).polygon(pts, fill=fill, outline=outline, width=w); self.comp(lay)
    def line(self, a, b, col, w=1):
        lay = self.layer(); ImageDraw.Draw(lay).line([tuple(map(self.P, a)), tuple(map(self.P, b))], fill=col, width=max(1, self.P(w))); self.comp(lay)
    def text(self, x, y, s, f, col, anchor='la'):
        lay = self.layer(); ImageDraw.Draw(lay).text((self.P(x), self.P(y)), s, font=f, fill=hx(col) if isinstance(col, str) else col, anchor=anchor); self.comp(lay)
    def glass(self, x0, y0, x1, y1, c, fill=None, alpha=0.92, four=False, hair=True, halo=True):
        """tinted matte glass: flat tint + top-left lift (~6 %), silver hairline bright at top-left fading to bottom-right, 1 px dark halo."""
        fill = fill or P['panel']; pts = self.pts(x0, y0, x1, y1, c, four)
        if halo: self.poly(self.pts(x0 - 1, y0 - 1, x1 + 1, y1 + 1, c, four), outline=hx(P['shadow'], 200), w=S)
        m = Image.new('L', self.L.size, 0); ImageDraw.Draw(m).polygon(pts, fill=255)
        w, h = self.P(x1 - x0), self.P(y1 - y0)
        g = Image.new('RGBA', (w, h)); gp = ImageDraw.Draw(g); a, b = hx(LIFT), hx(fill)
        for yy in range(0, h, 2):
            u = min(1, (yy / h) * 1.6)
            gp.rectangle([0, yy, w, yy + 2], fill=tuple(int(a[j] + (b[j] - a[j]) * u) for j in range(3)) + (int(255 * alpha),))
        lay = self.layer(); lay.paste(g, (self.P(x0), self.P(y0))); lay.putalpha(Image.composite(lay.split()[3], Image.new('L', lay.size, 0), m)); self.comp(lay)
        if hair:
            hl = self.layer(); ImageDraw.Draw(hl).polygon(pts, outline=hx(P['silver']), width=max(2, round(1.5 * S)))
            fade = Image.linear_gradient('L').rotate(45, expand=True).resize((w, h))
            fade = ImageOps.invert(fade).point(lambda v: 40 + v * 0.7)
            fm = Image.new('L', self.L.size, 0); fm.paste(fade, (self.P(x0), self.P(y0)))
            hl.putalpha(Image.composite(fm, Image.new('L', hl.size, 0), hl.split()[3].point(lambda v: 255 if v else 0))); self.comp(hl)
    def edge(self, x0, y0, x1, y1, c, col, w, four=False):
        self.poly(self.pts(x0, y0, x1, y1, c, four), outline=hx(col), w=self.P(w))
    def well(self, x0, y0, x1, y1, c):   # recessed socket, light from top-left
        self.poly(self.pts(x0, y0, x1, y1, c), fill=hx(P['shadow'], 235))
        self.line((x0 + c, y0 + 1), (x1, y0 + 1), (0, 0, 0, 170), 2); self.line((x0 + 1, y0 + c), (x0 + 1, y1), (0, 0, 0, 170), 2)
        self.line((x0, y1 - 1), (x1 - c, y1 - 1), hx(LIFT, 220), 1); self.line((x1 - 1, y0), (x1 - 1, y1 - c), hx(LIFT, 220), 1)
    def icon(self, img, x, y, w, h):
        bb = img.getbbox(); img = img.crop(bb); k = min(w / img.width, h / img.height)
        im = img.resize((max(1, round(img.width * k * S)), max(1, round(img.height * k * S))), Image.LANCZOS)
        self.L.alpha_composite(im, (self.P(x + w / 2) - im.width // 2, self.P(y + h / 2) - im.height // 2))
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
    vals = sorted(v for v, al in zip(g.get_flattened_data(), a.get_flattened_data()) if al); cut = vals[int(len(vals) * 0.45)] if vals else 128
    o = Image.composite(Image.new('RGBA', img.size, hx(dark)), Image.new('RGBA', img.size, c), g.point(lambda v: 255 if v < cut else 0)); o.putalpha(a); return o
def swords():
    im = ORIG.crop((1622, 912, 1716, 1004)).convert('RGB'); px = im.load(); w, h = im.size
    o = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = o.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if not (b > r + 25 and b >= g - 5): po[x, y] = (r, g, b, 255)
    return o
SWORDS = swords(); COIN = flat(ui('coin'), P['gold'])

# ---------------- pieces ----------------
def card(cv, x, y, state='norm', uid='WN-2', tribe='fiend', name='Bhameleon', hp='120', atk='4', price='3', w=204, h=176):
    if state == 'sold':
        cv.well(x, y, x + w, y + h, CUT['button']); cv.text(x + w / 2, y + h / 2, 'ขายแล้ว', MED(18), P['mute'], 'mm'); return
    body = ui('card_body_' + tribe).resize((cv.P(w), cv.P(h)))
    body = ImageEnhance.Brightness(ImageEnhance.Color(body).enhance(0.4)).enhance(0.5)
    m = Image.new('L', cv.L.size, 0); ImageDraw.Draw(m).polygon(cv.pts(x, y, x + w, y + h, CUT['button']), fill=255)
    lay = cv.layer(); lay.paste(body, (cv.P(x), cv.P(y))); lay.putalpha(Image.composite(lay.split()[3], Image.new('L', lay.size, 0), m)); cv.comp(lay)
    cv.poly([(cv.P(x), cv.P(y + 38)), (cv.P(x + w), cv.P(y + 38)), (cv.P(x + w), cv.P(y + 40)), (cv.P(x), cv.P(y + 40))], fill=hx(P['shadow'], 160))
    cv.poly(cv.pts(x, y, x + w, y + 38, CUT['button']), fill=hx(P['surf'], 245))  # name strip (96 % backing)
    cv.poly([(cv.P(x + 10), cv.P(y + 11)), (cv.P(x + 26), cv.P(y + 11)), (cv.P(x + 26), cv.P(y + 27)), (cv.P(x + 10), cv.P(y + 27))], fill=hx(TRIBES[tribe]))
    cv.icon(flat(ui('glyph_' + tribe), P['text'], '#cfcac0'), x + 12, y + 13, 12, 12)
    cv.text(x + 34, y + 19, name, MED(18), P['text'], 'lm')
    poor = state == 'poor'
    cv.icon(COIN, x + w - 40, y + 10, 16, 18); cv.text(x + w - 12, y + 19, price, DISP(20), WARN if poor else P['gold'], 'rm')
    for k, (v, col, mk) in enumerate(((hp, P['hp'], '+'), (atk, ATK, '⚔'))):
        ty = y + h - 64 + k * 30
        tx = x + 10
        cv.poly([(cv.P(tx), cv.P(ty)), (cv.P(tx + 58), cv.P(ty)), (cv.P(tx + 58), cv.P(ty + 26)), (cv.P(tx), cv.P(ty + 26))], fill=hx(P['shadow'], 235))
        cv.poly([(cv.P(tx), cv.P(ty)), (cv.P(tx + 4), cv.P(ty)), (cv.P(tx + 4), cv.P(ty + 26)), (cv.P(tx), cv.P(ty + 26))], fill=hx(col))
        cv.text(tx + 34, ty + 13, v, DISP(19), P['text'], 'mm')
    cv.sprite(unit(uid), 132, 96, x + w - 70, y + h - 14)
    cv.poly(cv.pts(x, y, x + w, y + h, CUT['button']), outline=hx(P['silver'], 120), w=cv.P(1.5))
    if state == 'sel':
        cv.edge(x + 1, y + 1, x + w - 1, y + h - 1, CUT['button'], P['hgold'], 2)
        cv.poly([(cv.P(x - 6), cv.P(y + 50)), (cv.P(x + 2), cv.P(y + 50)), (cv.P(x + 2), cv.P(y + 90)), (cv.P(x - 6), cv.P(y + 90))], fill=hx(P['hgold']))
    if poor:
        cv.poly(cv.pts(x, y + 40, x + w, y + h, CUT['button']), fill=(12, 23, 27, 60))
    if state == 'lock':
        cv.glass(x - 6, y + h - 40, x + 34, y + 2 + h, CUT['slot'], P['surf'], 1, hair=False)
        cv.icon(flat(ui('icon_lock'), P['hgold']), x + 1, y + h - 34, 26, 28)

def button(cv, x, y, label, kind, state='n', w=210, h=56):
    s = 2 if state == 'press' else 0
    if not s: cv.poly(cv.pts(x, y + 2, x + w, y + h + 2, CUT['button']), fill=hx('#060c0e'))
    cv.glass(x, y + s, x + w, y + h + s, CUT['button'], P['surf'], 0.97, halo=False)
    off = state == 'off'; on = state == 'on'
    if on: cv.edge(x + 1, y + 1, x + w - 1, y + h - 1, CUT['button'], P['hgold'], 2)
    tc = P['mute'] if off else P['text']
    cv.text(x + 18, y + h / 2 + s, label, DISP(22), tc, 'lm')
    if kind == 'reroll':
        cv.icon(COIN if not off else flat(ui('coin'), P['silver']), x + 106, y + h / 2 - 10 + s, 18, 20)
        cv.text(x + 130, y + h / 2 + s, '1', DISP(20), WARN if off else P['gold'], 'lm')
        cv.icon(flat(ui('icon_reroll'), P['silver'] if off else P['text'], '#b9c2c4'), x + w - 46, y + h / 2 - 14 + s, 28, 28)
    elif kind == 'lock':
        cv.icon(flat(ui('icon_lock' if on else 'icon_lock_open'), P['hgold'] if on else P['text'], '#b9c2c4'), x + w - 44, y + h / 2 - 15 + s, 24, 30)

def fight(cv, x, y, state='n', w=300, h=104):
    s = 2 if state == 'press' else 0; off = state == 'off'
    if not s: cv.poly(cv.pts(x, y + 3, x + w, y + h + 3, CUT['button'], True), fill=hx('#060c0e'))
    y += s
    if off: cv.poly(cv.pts(x, y, x + w, y + h, CUT['button'], True), fill=hx('#2b3a40'))
    else:
        g = Image.new('RGBA', (cv.P(w), cv.P(h))); gd = ImageDraw.Draw(g); t, b = hx(FIGHT[0]), hx(FIGHT[1])
        for yy in range(g.height):
            u = yy / g.height; gd.line([(0, yy), (g.width, yy)], fill=tuple(int(t[j] + (b[j] - t[j]) * u) for j in range(3)) + (255,))
        m = Image.new('L', cv.L.size, 0); ImageDraw.Draw(m).polygon(cv.pts(x, y, x + w, y + h, CUT['button'], True), fill=255)
        lay = cv.layer(); lay.paste(g, (cv.P(x), cv.P(y))); lay.putalpha(Image.composite(lay.split()[3], Image.new('L', lay.size, 0), m)); cv.comp(lay)
        gl = cv.layer(); ImageDraw.Draw(gl).polygon(cv.pts(x + 7, y + 7, x + w - 7, y + h - 7, CUT['button'] - 3, True), outline=hx(FIGHT[2]), width=3 * S)
        cv.comp(gl.filter(ImageFilter.GaussianBlur(4 * S)))
        cv.poly(cv.pts(x + 7, y + 7, x + w - 7, y + h - 7, CUT['button'] - 3, True), outline=hx(FIGHT[2], 210), w=S)
    cv.edge(x, y, x + w, y + h, CUT['button'], P['silver'] if off else P['gold'], 2, True)
    sw = SWORDS if not off else ImageOps.grayscale(SWORDS.convert('RGB')).convert('RGBA')
    if off: sw.putalpha(SWORDS.split()[3].point(lambda v: int(v * 0.5)))
    cv.icon(sw, x + 24, y + 18, 70, 68)
    cv.text(x + 196, y + h / 2 - 2, 'เริ่มสู้', DISP(36), P['mute'] if off else '#f4f1e8', 'mm')

def tribe_row(cv, x, y, tribe, n, state, w=150, h=50):
    on = state in ('on', 'prev')
    if on:   # left accent + fading fill (no box)
        g = Image.new('RGBA', (cv.P(w), cv.P(h)))
        for xx in range(g.width):
            ImageDraw.Draw(g).line([(xx, 0), (xx, g.height)], fill=hx(LIFT, int(230 * (1 - xx / g.width))))
        lay = cv.layer(); lay.paste(g, (cv.P(x), cv.P(y))); cv.comp(lay)
        cv.poly([(cv.P(x), cv.P(y)), (cv.P(x + 3), cv.P(y)), (cv.P(x + 3), cv.P(y + h)), (cv.P(x), cv.P(y + h))], fill=hx(TRIBES[tribe]))
    d = TRIBES[tribe] if on else '#46545a'
    cv.poly([(cv.P(x + 12), cv.P(y + 7)), (cv.P(x + 48), cv.P(y + 7)), (cv.P(x + 48), cv.P(y + 43)), (cv.P(x + 12), cv.P(y + 43))], fill=hx(d))
    cv.icon(flat(ui('glyph_' + tribe), P['text'] if on else P['silver'], '#cfcac0' if on else '#6f7d82'), x + 18, y + 13, 24, 24)
    cv.text(x + 62, y + h / 2, str(n), DISP(26), P['text'] if on else P['mute'], 'lm')
    if state == 'prev':
        cv.text(x + 84, y + h / 2, '→ %d' % (n + 1), DISP(22), '#8fd19a', 'lm')

def socket(cv, x, y, uid, state='n', s=124):
    cv.well(x, y, x + s, y + s, CUT['slot'])
    if state == 'e':
        cv.line((x + s / 2 - 12, y + s / 2), (x + s / 2 + 12, y + s / 2), hx(P['silver'], 140), 3); cv.line((x + s / 2, y + s / 2 - 12), (x + s / 2, y + s / 2 + 12), hx(P['silver'], 140), 3); return
    cv.sprite(unit(uid), 100, 86, x + s / 2, y + s - 22)
    for i in range(1):
        cx, cy, r = x + s / 2, y + s - 12, 7
        cv.poly([(cv.P(cx + (r if j % 2 == 0 else r * 0.45) * math.cos(-math.pi / 2 + j * math.pi / 5)), cv.P(cy + (r if j % 2 == 0 else r * 0.45) * math.sin(-math.pi / 2 + j * math.pi / 5))) for j in range(10)], fill=hx(P['gold']))
    if state == 's': cv.edge(x, y, x + s, y + s, CUT['slot'], P['hgold'], 3)
    if state == 'merge':
        cv.edge(x, y, x + s, y + s, CUT['slot'], '#8fd19a', 2)
        cv.glass(x + s - 54, y - 12, x + s + 6, y + 14, CUT['slot'], P['surf'], 1, hair=False)
        for q in range(2):
            cx2, cy2, r2 = x + s - 34 + q * 20, y + 1, 7
            cv.poly([(cv.P(cx2 + (r2 if j % 2 == 0 else r2 * 0.45) * math.cos(-math.pi / 2 + j * math.pi / 5)), cv.P(cy2 + (r2 if j % 2 == 0 else r2 * 0.45) * math.sin(-math.pi / 2 + j * math.pi / 5))) for j in range(10)], fill=hx(P['hgold']))

# ================= MOCK: our shop on the real scene =================
cv = Canvas(BG)
X0, Y0, X1, Y1 = 142, 24, 1780, 232
cv.glass(X0, Y0, X1, Y1, CUT['panel'])
cv.icon(COIN, 160, 38, 24, 28); cv.text(194, 52, '31', DISP(28), P['gold'], 'lm')
cv.text(600, 52, 'รอบหน้า +25', MED(19), P['mute'], 'rm')
cv.line((160, 74), (600, 74), hx(P['silver'], 70), 1)
button(cv, 156, 86, 'สุ่มใหม่', 'reroll'); button(cv, 386, 86, 'ล็อก', 'lock')
cv.text(160, 182, 'Lv.12', BODYB(17), P['mute'], 'lm')
for i, (t, v) in enumerate((('wind', '10%'), ('fiend', '20%'), ('steel', '40%'), ('fire', '25%'), ('bolt', '5%'))):
    cv.text(222 + i * 76, 182, v, BODY(17), P['mute'], 'lm')
cv.text(160, 210, 'โอกาสแต่ละระดับ', BODY(14), hx(P['mute'], 160), 'lm')
cv.line((624, 40), (624, 216), hx(P['silver'], 60), 1)
cards = [(None, 'sold'), ('WN-2', 'norm'), ('SF-2', 'sel'), ('WN-2', 'norm'), ('HL-3', 'poor')]
cx = 640
names = {'WN-2': ('Bhameleon', 'fiend', '120', '4', '3'), 'SF-2': ('Fhock', 'bolt', '100', '2', '3'), 'HL-3': ('Ironhorn', 'steel', '180', '3', '5')}
for uid, st in cards:
    if uid: n, tr, hpv, at, pr = names[uid]; card(cv, cx, 40, st, uid, tr, n, hpv, at, pr)
    else: card(cv, cx, 40, 'sold')
    cx += 224
# tribe rail (borderless rows, active first, preview of the selected card)
cv.glass(24, 290, 214, 640, CUT['panel'], alpha=0.9)
rows = [('wind', 2, 'on'), ('bolt', 1, 'prev'), ('fiend', 2, 'on')]
y = 304
for t, n, st in rows: tribe_row(cv, 32, y, t, n, st); y += 56
cv.line((44, y + 2), (194, y + 2), hx(P['silver'], 70), 1); y += 12
for t in ('steel', 'fire', 'spirit'): tribe_row(cv, 32, y, t, 1, 'off'); y += 56
# HUD bottom-left
BOT = 1036
cv.glass(24, BOT - 64, 424, BOT, CUT['panel'])
cv.text(44, BOT - 32, 'รอบ 12', DISP(26), P['text'], 'lm'); cv.line((156, BOT - 52), (156, BOT - 12), hx(P['silver'], 90), 1)
cv.icon(flat(ui('icon_trophy'), P['gold']), 170, BOT - 48, 30, 30); cv.text(206, BOT - 32, '7/10', DISP(26), P['text'], 'lm')
cv.icon(flat(ui('icon_heart'), LIFE), 300, BOT - 47, 30, 28); cv.text(338, BOT - 32, '5', DISP(26), P['text'], 'lm')
# bench
n, s, g, pad = 5, 124, 12, 12
bw = n * s + (n - 1) * g + 2 * pad; bx = (1920 - bw) // 2; by = BOT - s - 2 * pad
cv.glass(bx, by, bx + bw, BOT, CUT['panel'])
for i, (u, st) in enumerate((('WN-6', 'n'), ('SF-2', 'merge'), ('HL-8', 's'), ('PL-5', 'n'), (None, 'e'))):
    socket(cv, bx + pad + i * (s + g), by + pad, u, st)
fight(cv, 1592, BOT - 106)
MOCK = cv.done(); MOCK.convert('RGB').save(os.path.join(OUT, 'F1-shop-mock.png'))

# ================= SHEET =================
W, H = 2400, 1780
sh = Canvas(Image.new('RGBA', (W, H), hx('#15191b')))
T = sh.text
T(30, 20, 'ใบกำหนดสไตล์หน้าร้านค้า · แนวทางจาก FF Resonance', DISP(36), P['text'])
T(30, 66, 'ศึกษา 8 หน้าจอจริง · Claude + GPT (เห็นภาพ) + Gemini (คำบรรยาย) · เอาแค่แนวคิด ไม่ลอกกรอบ/ลาย/ฟอนต์ · ทรง 2 มุมตัดของเราเอง', BODY(19), P['mute'])
def sec(x, y, s): T(x, y, s, DISP(23), P['hgold']); sh.line((x, y + 34), (x + 56, y + 34), hx(P['gold']), 2)
# 1. what we take
sec(30, 110, 'สิ่งที่เอามาจาก FF (ปรับเป็นของเรา)')
takes = [('วัสดุเดียวทั้งจอ', 'กระจกทึบสีฟ้าเขียวเทา 90–97 % ไม่เบลอฉาก', 'ทรง 2 มุมตัด ไม่มีลายมุม'),
         ('ลำดับด้วยความสว่าง', 'ช่องไฟแทนกรอบ · เส้นเงิน 1.5 px จางจากบนซ้าย', 'เลิกขอบทองรอบทุกแผง'),
         ('ทอง = เงิน + ที่เลือก', 'ทองใช้กับราคา เหรียญ ชิ้นที่เลือก ขอบปุ่มเริ่มสู้', 'ไม่ใช้ทองตกแต่ง'),
         ('ดูผลก่อนซื้อ', 'แตะการ์ด → แถวเผ่าขึ้น "1 → 2" · ช่องสำรองขึ้น 2 ดาว', 'แทนแถบหน้าตัวละครของ FF'),
         ('ข้อมูลอยู่ที่เดิมทุกการ์ด', 'เผ่า+ชื่อซ้าย · ราคาขวา · HP/โจมตีล่าง', 'ตัวเลขชิดเส้นเดียวกัน'),
         ('สถานะชัด', 'ปกติ · เลือก · ซื้อไม่ไหว · ขายแล้ว · ล็อก', 'บอกบนชิ้นนั้นเลย')]
for i, (a, b, c) in enumerate(takes):
    x = 30 + (i % 3) * 790; y = 160 + (i // 3) * 104
    sh.glass(x, y, x + 770, y + 92, CUT['button'], alpha=0.97, halo=False)
    T(x + 18, y + 14, a, DISP(21), P['text']); T(x + 18, y + 46, b, BODY(17), P['mute']); T(x + 18, y + 68, 'ต่างจาก FF: ' + c, BODY(15), P['silver'])
# 2. palette
sec(30, 386, 'สี 10 ช่อง (ใหม่: เย็นลง เข้าหาสีปุ่มเริ่มสู้)')
slots = [('panel', '1 พื้นแผง', 'กระจก 90–97 %'), ('surf', '2 พื้นปุ่ม', 'ปุ่ม · แถบชื่อการ์ด'), ('gold', '3 ทองปกติ', 'ราคา · เหรียญ · ขอบเริ่มสู้'),
         ('hgold', '4 ทองตอนเลือก', 'ขอบ+แถบชิ้นที่เลือก'), ('text', '5 ตัวหนังสือ', 'ชื่อ · ตัวเลข'), ('mute', '6 ตัวหนังสือรอง', 'ป้าย · โอกาส · ไม่ติด'),
         ('shadow', '7 เงา', 'ช่องลึก · ฐานป้าย'), ('silver', '8 เงิน', 'เส้นโครง 1.5 px'), ('hp', '9 HP', 'ขีดป้าย HP'), ('fight', '10 ปุ่มหลัก', 'เริ่มสู้เท่านั้น')]
for i, (k, n_, u) in enumerate(slots):
    x = 30 + i * 234; y = 436
    sh.poly(sh.pts(x, y, x + 220, y + 84, CUT['button']), fill=hx(P[k]), outline=hx('#000000', 90), w=S)
    T(x + 2, y + 92, n_, BODYB(19), P['text']); T(x + 2, y + 118, P[k], MONO(16), P['hgold']); T(x + 2, y + 140, u, BODY(15), P['mute'])
T(30, 604, 'เทียบ C1 เดิม: พื้นแผง #17262b → #1a2f38 · ทอง #ad9660 → #c0a56d · ตัวหนังสือรอง #a7b0a7 → #a9b8ba · HP #42724b → #4c9a6c (ใช้เป็นขีดสี เลขอยู่บนฐานเงา)', BODY(16), P['silver'])
# contrast check
def lum(c):
    f = lambda v: (v / 255) / 12.92 if v / 255 <= 0.03928 else ((v / 255 + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])
def ratio(a, b): x, y = sorted((lum(a), lum(b)), reverse=True); return (x + .05) / (y + .05)
gp = sorted(BG.convert('RGB').get_flattened_data(), key=lum); bright = gp[int(len(gp) * 0.98)]
ov = lambda fg, a: tuple(round(hx(fg)[i] * a + bright[i] * (1 - a)) for i in range(3))
cons = [('ตัวหนังสือ/แผง', ratio(hx(P['text']), ov(P['panel'], 0.92))), ('รอง/แผง', ratio(hx(P['mute']), ov(P['panel'], 0.92))),
        ('ทอง/แผง', ratio(hx(P['gold']), ov(P['panel'], 0.92))), ('ตัวหนังสือ/ปุ่ม', ratio(hx(P['text']), hx(P['surf']))),
        ('รอง/ปุ่ม', ratio(hx(P['mute']), hx(P['surf']))), ('ซื้อไม่ไหว/แถบชื่อ', ratio(hx(WARN), hx(P['surf']))),
        ('เลข/ฐานป้าย', ratio(hx(P['text']), hx(P['shadow'])))]
T(30, 636, 'ความคมชัด (บนพื้นหินสว่างสุด 98 %, เกณฑ์ ≥ 4.5):  ' + ' · '.join('%s %.1f' % c for c in cons), BODY(16), '#9fd39a' if min(c[1] for c in cons) >= 4.5 else WARN)
print('contrast', [(a, round(b, 2)) for a, b in cons])
# 3. material + gold rule (left)
sec(30, 690, 'วัสดุ · แสง · ทอง')
sh.L.alpha_composite(BG.crop((300, 600, 900, 900)).resize((sh.P(560), sh.P(250)), Image.LANCZOS), (sh.P(30), sh.P(740)))
sh.glass(60, 770, 400, 950, CUT['panel'])
T(84, 800, 'กระจกทึบ 92 %', DISP(22), P['text']); T(84, 836, 'บนซ้ายสว่างขึ้น ~6 %', BODY(16), P['mute'])
T(84, 862, 'เส้นเงินจางลงไปทางล่างขวา', BODY(16), P['mute']); T(84, 888, 'ขอบมืด 1 px กันพื้นสว่าง', BODY(16), P['mute'])
T(84, 914, 'ฉากไม่เบลอ ไม่มืด ตอนเตรียมทีม', BODY(16), P['mute'])
for j, s_ in enumerate(['ทองมีที่ใช้แค่ 4 ที่:', '  1. ราคา + เหรียญ (ทองปกติ)', '  2. ชิ้นที่เลือก: ขอบ 2 px + แถบซ้าย (ทองเลือก)', '  3. ปุ่มล็อกตอนล็อกอยู่', '  4. ขอบปุ่มเริ่มสู้ 2 px (B1)',
                        'แผงอื่นทั้งหมด: เส้นเงิน ไม่มีทอง', 'แสงเรือง: ปุ่มเริ่มสู้ชิ้นเดียว', 'มุมตัด แผง 12 · ปุ่ม/การ์ด 8 · ช่อง 4', 'เริ่มสู้ตัด 4 มุม (DO 39)']):
    T(610, 742 + j * 30, s_, BODYB(17) if j in (0, 5, 6) else BODY(17), P['text'] if j in (0, 5, 6) else P['mute'])
# 4. states (right)
sec(1040, 690, 'ชิ้นส่วนทุกสถานะ (ขนาดจริง)')
labs = ['ปกติ', 'เลือก', 'ซื้อไม่ไหว', 'ขายแล้ว', 'ล็อก']
for j, (st, lb) in enumerate(zip(('norm', 'sel', 'poor', 'sold', 'lock'), labs)):
    x = 1050 + j * 268
    T(x + 102, 740, lb, BODYB(17), P['hgold'], 'ma')
    card(sh, x, 770, st, 'SF-2' if st == 'sel' else 'WN-2', 'bolt' if st == 'sel' else 'fiend', 'Fhock' if st == 'sel' else 'Bhameleon', '100' if st == 'sel' else '120', '2' if st == 'sel' else '4', '3')
y = 990
T(1050, y, 'ช่องสำรอง', BODYB(17), P['text'])
for j, (st, lb) in enumerate((('n', 'ปกติ'), ('s', 'เลือก'), ('merge', 'ซื้อแล้วขึ้น 2 ดาว'), ('e', 'ว่าง'))):
    x = 1050 + j * 200; socket(sh, x, y + 30, 'PL-5', st); T(x + 62, y + 166, lb, BODY(15), P['mute'], 'ma')
T(1900, y, 'แถวเผ่า', BODYB(17), P['text'])
for j, (t, n_, st, lb) in enumerate((('wind', 2, 'on', 'ติด'), ('bolt', 1, 'prev', 'ดูผลการ์ดที่เลือก'), ('steel', 1, 'off', 'ยังไม่ติด'))):
    tribe_row(sh, 1900, y + 32 + j * 62, t, n_, st); T(2070, y + 57 + j * 62, lb, BODY(15), P['mute'], 'lm')
y = 1220
T(30, y, 'ปุ่ม', BODYB(17), P['text'])
for j, (lb, k, st, cap) in enumerate((('สุ่มใหม่', 'reroll', 'n', 'ปกติ'), ('สุ่มใหม่', 'reroll', 'press', 'กด (จม 2 px)'), ('สุ่มใหม่', 'reroll', 'off', 'เงินไม่พอ'), ('ล็อก', 'lock', 'n', 'ล็อก ปกติ'), ('ล็อกอยู่', 'lock', 'on', 'ล็อกอยู่'))):
    x = 30 + j * 236; button(sh, x, y + 30, lb, k, st); T(x + 105, y + 98, cap, BODY(15), P['mute'], 'ma')
for j, (st, cap) in enumerate((('n', 'ปกติ (เรือง)'), ('press', 'กด'), ('off', 'ปิดใช้'))):
    x = 1240 + j * 330; fight(sh, x, y + 24, st); T(x + 150, y + 140, cap, BODY(15), P['mute'], 'ma')
# 5. type + modal + pixel verdict
y = 1400
sec(30, y, 'ตัวหนังสือ (Mitr) · ขนาดที่ 1920')
for j, (s_, f, c) in enumerate((('เริ่มสู้ 36', DISP(36), P['text']), ('เงิน/ตัวเลขหลัก 26–28', DISP(28), P['gold']), ('ชื่อ/ปุ่ม 20–22', DISP(22), P['text']), ('ป้าย/โอกาส 17 (ขั้นต่ำ)', BODY(17), P['mute']))):
    T(30, y + 52 + j * 46, s_, f, c)
T(30, y + 246, 'GPT + Gemini: บนมือถือควรใหญ่กว่านี้ (ป้าย ≥ 22 · ชื่อ 26–32) → วัดบนจอมือถือจริงก่อนตัด', BODY(15), WARN)
sec(800, y, 'กล่องยืนยัน (เฉพาะตอนต้องตัดสินใจ)')
sh.L.alpha_composite(MOCK.crop((500, 380, 1300, 760)).resize((sh.P(640), sh.P(300)), Image.LANCZOS), (sh.P(800), sh.P(y + 52)))
sh.poly(sh.pts(800, y + 52, 1440, y + 352, 0), fill=(6, 12, 14, 150))
sh.glass(900, y + 92, 1340, y + 312, CUT['panel'], alpha=0.97)
sh.edge(908, y + 100, 1332, y + 304, CUT['panel'] - 3, P['silver'], 1)
T(1120, y + 130, 'ขาย Bhameleon ?', DISP(24), P['text'], 'mm'); sh.icon(COIN, 1080, y + 160, 18, 20); T(1104, y + 170, '+2', DISP(22), P['gold'], 'lm')
button(sh, 930, y + 222, 'ขาย', 'x', 'n', 180, 56); button(sh, 1130, y + 222, 'ไม่ขาย', 'x', 'n', 180, 56)
sec(1500, y, 'พิกเซลหรือเรียบ?')
for j, s_ in enumerate(['Claude · GPT · Gemini เห็นตรงกัน: กรอบแบบเรียบ', 'แนว HD-2D = ตัวละครพิกเซล + UI เรียบบาง', 'กรอบพิกเซล 3 px ทำมุมตัดเป็นขั้นบันได', 'และเส้นบาง 1.5 px ทำไม่ได้', 'พิกเซลเก็บไว้ที่ตัวละคร (และไอคอนเผ่าได้)']):
    T(1500, y + 52 + j * 34, s_, BODYB(18) if j == 0 else BODY(17), P['text'] if j == 0 else P['mute'])
sh.done().convert('RGB').save(os.path.join(OUT, 'F1-shop-sheet.png'))
print('saved')
