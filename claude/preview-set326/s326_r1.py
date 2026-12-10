# set 326 r1 — outside UI sample (owner: try the UI review, all points in one round). PIL over the real r38 prep shot.
# Usage: python s326_r1.py <gui326 godot copy> <out dir>
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance, ImageOps

G = sys.argv[1]; OUT = sys.argv[2]; os.makedirs(OUT, exist_ok=True)
SC = os.path.join(os.path.dirname(G), 'out', 's326ui')
BG = Image.open(os.path.join(SC, '1920x1061-prep-late-noui.png')).convert('RGBA')
ORIG = Image.open(os.path.join(SC, '1920x1061-prep-late.png')).convert('RGBA')
W, H = BG.size
S = 2  # draw UI at 2x then downsample (smooth cuts)
F = os.path.join(G, 'data', 'fonts')
def font(n, px): return ImageFont.truetype(os.path.join(F, n), px * S)
SHOP = os.path.join(G, 'data', 'ui_shop')
def ui(n): return Image.open(os.path.join(SHOP, n + '.png')).convert('RGBA')
import json
MIR = {k: v.get('mirror', False) for k, v in json.load(open(os.path.join(G, 'data', 'unit_shadows.json'), encoding='utf-8'))['units'].items()}
def unit(i):  # hub facing (mirror) applied, like shop_card.gd mirror_of()
    im = Image.open(os.path.join(G, 'data', 'units', i + '.png')).convert('RGBA')
    return ImageOps.mirror(im) if MIR.get(i) else im

def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)

PALS = {
    'C1': dict(panel='#17262b', surf='#223439', hi='#30444a', gold='#ad9660', hgold='#d6be86', text='#ece7da', mute='#9aa49b', shadow='#0d1618', name='ปรับนิดเดียว (แนะนำ)'),
    'C2': dict(panel='#1C292B', surf='#2D3B38', hi='#40504A', gold='#A58B58', hgold='#D3BB83', text='#EAE6D9', mute='#9AA49B', shadow='#101917', name='ชุดสีของรีวิว'),
    'C3': dict(panel='#131d26', surf='#1d2b37', hi='#2a3c4a', gold='#c9a24a', hgold='#efc977', text='#ffffff', mute='#a7b4bd', shadow='#0a1016', name='สีเดิม'),
}
TRIBE = {'WN': ('fiend', '#b8507e'), 'SF': ('bolt', '#c9a13e'), 'HL': ('steel', '#8a949c'), 'PL': ('fire', '#c4643c'), 'WY': ('wind', '#3f9a8c'), 'PT': ('spirit', '#7d78b8')}

def cutpts(x0, y0, x1, y1, c, four=False):
    x0, y0, x1, y1, c = x0 * S, y0 * S, x1 * S, y1 * S, c * S
    if four:
        return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]
    return [(x0 + c, y0), (x1, y0), (x1, y1 - c), (x1 - c, y1), (x0, y1), (x0, y0 + c)]

def tint(img, col, keep_shade=True):
    a = img.split()[3]
    c = hx(col) if isinstance(col, str) else col
    if keep_shade:
        g = ImageOps.grayscale(img.convert('RGB'))
        out = ImageOps.colorize(g, black=tuple(int(v * 0.55) for v in c[:3]), white=c[:3]).convert('RGBA')
    else:
        out = Image.new('RGBA', img.size, c)
    out.putalpha(a); return out

def flat_icon(img, col, dark):
    """flat 2-tone version of a glossy icon: one colour + darker lower half (light from top)."""
    a = img.split()[3].point(lambda v: 255 if v > 110 else 0)
    w, h = img.size
    out = Image.new('RGBA', (w, h), hx(col))
    lower = Image.new('RGBA', (w, h), hx(dark))
    m = Image.new('L', (w, h), 0); ImageDraw.Draw(m).rectangle([0, int(h * 0.58), w, h], fill=255)
    out = Image.composite(lower, out, m); out.putalpha(a); return out

def white_key(region):
    """white glyph lifted off the scene: bright + low saturation → alpha."""
    im = ORIG.crop(region).convert('RGB'); px = im.load(); w, h = im.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]; mx, mn = max(r, g, b), min(r, g, b)
            if mx > 205 and mx - mn < 40: po[x, y] = (255, 255, 255, 255)
    return out

def swords():
    im = ORIG.crop((1622, 912, 1716, 1004)).convert('RGB'); px = im.load(); w, h = im.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if not (b > r + 25 and b >= g - 5): po[x, y] = (r, g, b, 255)
    return out
SWORDS = swords()

def paste_nn(dst, img, box_w, box_h, cx, by, integer=True):
    """pixel art: nearest scale to fit box (integer scale when it fits), bottom-centred at (cx, by)."""
    bb = img.getbbox(); img = img.crop(bb)
    k = min(box_w / img.width, box_h / img.height)
    if integer and k >= 1: k = max(1, int(k))
    nw, nh = max(1, round(img.width * k)), max(1, round(img.height * k))
    im = img.resize((nw, nh), Image.NEAREST)
    dst.alpha_composite(im, (int(cx - nw / 2), int(by - nh)))

def render(P, fight='B1'):
    L = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))   # UI shapes + text (2x)
    SH = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))  # drop shadows (2x)
    d = ImageDraw.Draw(L); ds = ImageDraw.Draw(SH)
    sprites = []  # (img, box_w, box_h, cx, by) pasted at 1x after downsample
    icons = []    # (img, x, y, w, h) pasted at 1x

    def panel(x0, y0, x1, y1, c, fill, border, bw=1.5, alpha=235, four=False, shadow=True, light=True):
        if shadow:
            ds.polygon(cutpts(x0, y0 + 5, x1, y1 + 5, c, four), fill=(0, 0, 0, 95))
        d.polygon(cutpts(x0, y0, x1, y1, c, four), fill=hx(fill, alpha))
        if light:  # light from top-left: 1 px inner highlight on top/left, darker bottom/right
            p = cutpts(x0 + 2, y0 + 2, x1 - 2, y1 - 2, max(1, c - 1), four)
            n = len(p)
            for i in range(n):
                a, b = p[i], p[(i + 1) % n]
                top_left = (b[0] - a[0]) > 0 and abs(b[1] - a[1]) < 1 or (b[0] - a[0]) < 1 and (b[1] - a[1]) < 0 or (a[0] < b[0] and a[1] > b[1])
                d.line([a, b], fill=(255, 255, 255, 60) if top_left else (0, 0, 0, 80), width=S)
        if border:
            d.polygon(cutpts(x0, y0, x1, y1, c, four), outline=hx(border), width=round(bw * S))

    def text(x, y, s, f, col, anchor='la'):
        d.text((x * S, y * S), s, font=f, fill=hx(col) if isinstance(col, str) else col, anchor=anchor)

    # ---------- shop panel (height 225 → 204, −9 %; left/right edges kept) ----------
    X0, Y0, X1, Y1 = 142, 28, 1780, 232
    panel(X0, Y0, X1, Y1, 20, P['panel'], P['gold'])
    coin = ui('coin')
    icons.append((coin, 158, 42, 26, 28))
    text(192, 56, '31', font('Mitr-SemiBold.ttf', 26), P['text'], 'lm')
    text(600, 56, 'รอบหน้า +25', font('Mitr-Medium.ttf', 20), P['mute'], 'rm')
    # reroll + lock = matte metal, no neon, no diagonal sheen
    panel(154, 80, 600, 134, 12, P['surf'], P['gold'], shadow=False)
    text(176, 107, 'สุ่มใหม่', font('Mitr-SemiBold.ttf', 25), P['text'], 'lm')
    icons.append((coin, 286, 96, 20, 22)); text(312, 107, '1', font('Mitr-SemiBold.ttf', 22), P['text'], 'lm')
    icons.append((tint(ui('icon_reroll'), P['hgold']), 550, 90, 34, 34))
    panel(154, 142, 600, 188, 12, P['surf'], P['gold'], shadow=False)
    text(176, 165, 'ล็อก', font('Mitr-SemiBold.ttf', 25), P['text'], 'lm')
    icons.append((tint(ui('icon_lock_open'), P['hgold']), 554, 148, 28, 34))
    # level + odds row lives INSIDE the shop now (was a strip hanging under it)
    fo = font('IBMPlexSansThai-SemiBold.ttf', 16)
    text(156, 208, 'Lv.12', fo, P['mute'], 'lm')
    gx = 214
    for gname, pct in (('gem_mute', '10%'), ('gem_r-unc', '20%'), ('gem_r-rare', '40%'), ('gem_r-epic', '25%'), ('gem_r-legend', '5%')):
        gm = ImageEnhance.Color(ui(gname)).enhance(0.6)
        icons.append((gm, gx, 199, 18, 18)); text(gx + 22, 208, pct, fo, P['text'], 'lm'); gx += 77
    d.line([(624 * S, 42 * S), (624 * S, 218 * S)], fill=hx(P['gold'], 90), width=S)
    # 5 slots: w 214, gap 12, right edge = panel inner edge
    for i in range(5):
        cx0 = 648 + i * 226; cy0, cx1, cy1 = 40, cx0 + 214, 220
        if i < 2:  # bought slot = recessed socket, same size + same cut as a card, no text
            d.polygon(cutpts(cx0, cy0, cx1, cy1, 10), fill=hx(P['shadow'], 215))
            d.line([(cx0 * S + 10 * S, cy0 * S + S), (cx1 * S, cy0 * S + S)], fill=(0, 0, 0, 120), width=2 * S)
            d.polygon(cutpts(cx0, cy0, cx1, cy1, 10), outline=hx(P['gold'], 70), width=S)
            continue
        uid = ['WN-2', 'SF-2', 'WN-2'][i - 2]; tribe, tcol = TRIBE[uid[:2]]
        name = {'WN-2': 'Bhameleon', 'SF-2': 'Fhock'}[uid]
        body = ui('card_body_' + tribe).resize(((cx1 - cx0) * S, (cy1 - cy0) * S))
        body = ImageEnhance.Color(body).enhance(0.45); body = ImageEnhance.Brightness(body).enhance(0.62)
        m = Image.new('L', L.size, 0); ImageDraw.Draw(m).polygon(cutpts(cx0, cy0, cx1, cy1, 10), fill=255)
        big = Image.new('RGBA', L.size, (0, 0, 0, 0)); big.paste(body, (cx0 * S, cy0 * S))
        L.paste(big, (0, 0), m)
        # name bar (square, owner r38p) + flat tribe disc + cost
        d.rectangle([cx0 * S, cy0 * S, cx1 * S, (cy0 + 30) * S], fill=hx(P['panel'], 245))
        d.polygon([(cx0 * S, (cy0 + 10) * S), ((cx0 + 10) * S, cy0 * S), (cx0 * S, cy0 * S)], fill=(0, 0, 0, 0))
        d.ellipse([(cx0 + 8) * S, (cy0 + 4) * S, (cx0 + 30) * S, (cy0 + 26) * S], fill=hx(tcol))
        icons.append((ui('glyph_' + tribe), cx0 + 11, cy0 + 7, 16, 16))
        text(cx0 + 38, cy0 + 15, name, font('Mitr-Medium.ttf', 19), P['text'], 'lm')
        icons.append((coin, cx1 - 40, cy0 + 5, 18, 20)); text(cx1 - 12, cy0 + 15, '3', font('Mitr-SemiBold.ttf', 18), P['text'], 'mm')
        # stat tags (square, owner r38p), muted colours
        hp, atk = {'WN-2': ('120', '4'), 'SF-2': ('100', '2')}[uid]
        for k, (v, col) in enumerate(((hp, '#4c8256'), (atk, '#a44a4c'))):
            ty = cy0 + 40 + k * 30
            d.rectangle([(cx0 + 8) * S, ty * S, (cx0 + 58) * S, (ty + 24) * S], fill=hx(col, 235), outline=hx('#000000', 120), width=S)
            text(cx0 + 33, ty + 12, v, font('Mitr-SemiBold.ttf', 17), '#f3efe4', 'mm')
        sprites.append((unit(uid), 150, 126, (cx0 + cx1) // 2 + 22, cy1 - 8, False))
        d.polygon(cutpts(cx0, cy0, cx1, cy1, 10), outline=hx(P['gold']), width=round(1.5 * S))

    # ---------- info plate (was white icons floating mid-field): right under the shop, right edge = shop edge ----------
    panel(1530, 244, 1780, 290, 10, P['panel'], P['gold'])
    fi = font('Mitr-SemiBold.ttf', 20)
    book = white_key((1238, 342, 1298, 390)); skull = white_key((1340, 338, 1395, 392)); note = white_key((1516, 340, 1566, 390))
    icons.append((tint(book, P['hgold']), 1546, 254, 30, 26)); text(1584, 267, '1', fi, P['text'], 'lm')
    icons.append((tint(skull, P['hgold']), 1614, 252, 28, 30)); text(1648, 267, '100%', fi, P['text'], 'lm')
    d.line([(1722 * S, 252 * S), (1722 * S, 282 * S)], fill=hx(P['gold'], 90), width=S)
    icons.append((tint(note, P['hgold']), 1734, 253, 28, 28))

    # ---------- tribe panel: ONE panel, flat discs, active above a thin rule, inactive dimmed ----------
    TX0, TY0, TX1 = 28, 300, 140
    rows = [('wind', '#3f9a8c', 2, True), ('fiend', '#b8507e', 2, True), ('steel', '#8a949c', 1, False), ('fire', '#c4643c', 1, False), ('bolt', '#c9a13e', 1, False), ('spirit', '#7d78b8', 1, False)]
    rh, gap = 52, 6
    ty_end = TY0 + 10 + 6 * rh + 5 * gap + 12 + 10
    panel(TX0, TY0, TX1, ty_end, 16, P['panel'], P['gold'])
    y = TY0 + 10
    for k, (tr, col, n, on) in enumerate(rows):
        if k == 2:
            d.line([((TX0 + 14) * S, (y + 3) * S), ((TX1 - 14) * S, (y + 3) * S)], fill=hx(P['gold'], 110), width=S); y += 12
        if on:
            d.rectangle([(TX0 + 6) * S, y * S, (TX1 - 6) * S, (y + rh) * S], fill=hx(col, 50))
        dcol = col if on else '#4a5552'
        d.ellipse([(TX0 + 14) * S, (y + 6) * S, (TX0 + 54) * S, (y + 46) * S], fill=hx(dcol))
        g = ui('glyph_' + tr)
        if not on: g = tint(g, '#9aa49b', keep_shade=False)
        icons.append((g, TX0 + 22, y + 14, 24, 24))
        text(TX0 + 76, y + rh // 2, str(n), font('Mitr-SemiBold.ttf', 26), P['text'] if on else P['mute'], 'mm')
        y += rh + gap

    # ---------- bottom row: one bottom line y = 1033 (margin 28), bench centred on the screen ----------
    BOT = 1033
    panel(28, BOT - 72, 448, BOT, 14, P['panel'], P['gold'])
    text(48, BOT - 36, 'รอบ 12', font('Mitr-SemiBold.ttf', 28), P['text'], 'lm')
    d.line([(168 * S, (BOT - 56) * S), (168 * S, (BOT - 16) * S)], fill=hx(P['gold'], 90), width=S)
    icons.append((tint(ui('icon_trophy'), P['hgold']), 186, BOT - 52, 34, 30))
    text(228, BOT - 36, '7/10', font('Mitr-SemiBold.ttf', 28), P['text'], 'lm')
    icons.append((tint(ui('icon_heart'), '#c9686c'), 340, BOT - 52, 34, 30))
    text(382, BOT - 36, '5', font('Mitr-SemiBold.ttf', 28), P['text'], 'lm')
    # bench: outer tray keeps the gold edge, sockets are recessed with no gold, gold only on the selected one
    n, sw, sg, pad = 5, 124, 12, 14
    bw_ = n * sw + (n - 1) * sg + 2 * pad
    bx0 = (W - bw_) // 2; by0 = BOT - (sw + 2 * pad)
    panel(bx0, by0, bx0 + bw_, BOT, 18, P['panel'], P['gold'])
    bench = ['WN-6', 'HL-3', 'HL-8', 'PL-5', 'SF-3']
    for i, uid in enumerate(bench):
        sx = bx0 + pad + i * (sw + sg); sy = by0 + pad
        d.polygon(cutpts(sx, sy, sx + sw, sy + sw, 8), fill=hx(P['shadow'], 225))
        d.line([((sx + 8) * S, (sy + 1) * S), ((sx + sw) * S, (sy + 1) * S)], fill=(0, 0, 0, 140), width=2 * S)
        d.line([(sx * S, (sy + sw - 1) * S), ((sx + sw - 8) * S, (sy + sw - 1) * S)], fill=(255, 255, 255, 30), width=S)
        if i == 0:
            d.polygon(cutpts(sx, sy, sx + sw, sy + sw, 8), outline=hx(P['hgold']), width=round(2.5 * S))
        sprites.append((unit(uid), 100, 90, sx + sw // 2, sy + 100, False))
        import math
        scx, scy, ro, ri = sx + sw // 2, sy + sw - 12, 8, 3.4
        d.polygon([((scx + (ro if j % 2 == 0 else ri) * math.sin(j * math.pi / 5)) * S, (scy - (ro if j % 2 == 0 else ri) * math.cos(j * math.pi / 5)) * S) for j in range(10)], fill=hx(P['hgold']))

    # ---------- Fight ----------
    FX0, FY0, FX1, FY1 = 1552, BOT - 112, 1892, BOT
    fs = font('Mitr-SemiBold.ttf', 34)
    if fight in ('B1', 'B2'):
        if fight == 'B1':  # owner target kept (dark blue + cyan inner edge), gold edge as thin as the panels
            top, bot, edge, glow = '#155077', '#0a2238', P['gold'], '#6fe0ff'
        else:              # matte metal: no glow, wins by size + contrast
            top, bot, edge, glow = '#2f6a66', '#1d4643', P['hgold'], None
        ds.polygon(cutpts(FX0, FY0 + 6, FX1, FY1 + 6, 16, True), fill=(0, 0, 0, 110))
        grad = Image.new('RGBA', ((FX1 - FX0) * S, (FY1 - FY0) * S))
        gd = ImageDraw.Draw(grad); t, b = hx(top), hx(bot)
        for yy in range(grad.height):
            u = yy / grad.height; gd.line([(0, yy), (grad.width, yy)], fill=tuple(int(t[j] + (b[j] - t[j]) * u) for j in range(3)) + (255,))
        m = Image.new('L', L.size, 0); ImageDraw.Draw(m).polygon(cutpts(FX0, FY0, FX1, FY1, 16, True), fill=255)
        big = Image.new('RGBA', L.size, (0, 0, 0, 0)); big.paste(grad, (FX0 * S, FY0 * S)); L.paste(big, (0, 0), m)
        if glow:
            gl = Image.new('RGBA', L.size, (0, 0, 0, 0)); ImageDraw.Draw(gl).polygon(cutpts(FX0 + 6, FY0 + 6, FX1 - 6, FY1 - 6, 12, True), outline=hx(glow, 255), width=3 * S)
            gl = gl.filter(ImageFilter.GaussianBlur(5 * S)); L.alpha_composite(gl)
            d.polygon(cutpts(FX0 + 6, FY0 + 6, FX1 - 6, FY1 - 6, 12, True), outline=hx(glow, 200), width=S)
        else:
            d.line([((FX0 + 16) * S, (FY0 + 2) * S), ((FX1 - 16) * S, (FY0 + 2) * S)], fill=(255, 255, 255, 70), width=S)
        d.polygon(cutpts(FX0, FY0, FX1, FY1, 16, True), outline=hx(edge), width=2 * S)
        # crossed swords (simple flat marks)
        cx, cy = FX0 + 96, (FY0 + FY1) // 2
        icons.append((SWORDS, cx - 42, cy - 40, 84, 80))
        text(FX0 + 220, (FY0 + FY1) // 2 - 2, 'เริ่มสู้', fs, '#f4f1e8', 'mm')

    out = BG.copy()
    shadow = SH.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(4))
    out.alpha_composite(shadow)
    out.alpha_composite(L.resize((W, H), Image.LANCZOS))
    if fight == 'B3':  # current painted Fight, cut from the real shot
        out.alpha_composite(ORIG.crop((1540, 880, 1900, 1040)), (1540, BOT - 160 + 7))
    for img, x, y, w, h in icons:
        im = img.copy(); im.thumbnail((w, h), Image.LANCZOS); out.alpha_composite(im, (x + (w - im.width) // 2, y + (h - im.height) // 2))
    for img, bw__, bh, cx, by, integ in sprites:
        paste_nn(out, img, bw__, bh, cx, by, integ)
    return out.convert('RGB')

main = render(PALS['C1'], 'B1')
main.save(os.path.join(OUT, 'R1-new.png'))
# before / after, stacked
ba = Image.new('RGB', (W, H * 2 + 20), (20, 20, 20)); ba.paste(ORIG.convert('RGB'), (0, 0)); ba.paste(main, (0, H + 20))
dd = ImageDraw.Draw(ba); lf = ImageFont.truetype(os.path.join(F, 'Mitr-SemiBold.ttf'), 40)
for y, t in ((10, 'ก่อน (ของจริงตอนนี้)'), (H + 30, 'หลัง (ตัวอย่าง R1)')):
    dd.rectangle([700, y, 1220, y + 56], fill=(0, 0, 0)); dd.text((960, y + 28), t, font=lf, fill=(255, 230, 150), anchor='mm')
ba.resize((W // 2, (H * 2 + 20) // 2), Image.LANCZOS).save(os.path.join(OUT, 'R1-before-after.png'))
# variants sheet: palettes (left column + 2 cards) and Fight buttons
crops = []
for key in ('C1', 'C2', 'C3'):
    im = render(PALS[key], 'B1'); c = im.crop((140, 24, 1784, 300)); crops.append((PALS[key]['name'], key, c.resize((960, round(c.height * 960 / c.width)), Image.LANCZOS)))
fights = []
for key, nm in (('B1', 'B1 คงแสงฟ้า ขอบบางลง (แนะนำ)'), ('B2', 'B2 โลหะด้าน ไม่เรือง'), ('B3', 'B3 แบบเดิม')):
    im = render(PALS['C1'], key); fights.append((nm, im.crop((1520, 900, 1910, 1050))))
sw_, sh_ = 960, 162
sheet = Image.new('RGB', (sw_ * 3 + 80, sh_ + 70 + 150 + 90), (28, 30, 32)); sd = ImageDraw.Draw(sheet)
tf = ImageFont.truetype(os.path.join(F, 'Mitr-SemiBold.ttf'), 30)
for i, (nm, key, c) in enumerate(crops):
    x = 20 + i * (sw_ + 20); sd.text((x, 18), f'{key} {nm}', font=tf, fill=(255, 230, 150)); sheet.paste(c, (x, 60))
y2 = 60 + sh_ + 30
for i, (nm, c) in enumerate(fights):
    x = 20 + i * (sw_ + 20); sd.text((x, y2), nm, font=tf, fill=(255, 230, 150)); sheet.paste(c, (x, y2 + 44))
sheet.save(os.path.join(OUT, 'R1-variants.png'))
print('ok')
