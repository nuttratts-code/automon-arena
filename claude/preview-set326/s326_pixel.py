# set 326 — pixel UI test (owner A1: pixel frames + icons, smooth Thai font Mitr). Compare smooth A1 sheet pieces
# vs pixel pieces at art pixel 3 px (= creature sprites inside cards/sockets) and 6 px (= front-row creatures in the arena).
# Usage: python s326_pixel.py <gui326 godot copy> <out dir>   (needs A1-style-sheet.png from s326_sheet.py in <out dir>)
import sys, os, json
from PIL import Image, ImageDraw, ImageFont, ImageOps, ImageEnhance

G = sys.argv[1]; OUT = sys.argv[2]
SC = os.path.join(os.path.dirname(G), 'out', 's326ui')
BGSHOT = Image.open(os.path.join(SC, '1920x1061-prep-late-noui.png')).convert('RGBA')
ORIG = Image.open(os.path.join(SC, '1920x1061-prep-late.png')).convert('RGBA')
SHEET = Image.open(os.path.join(OUT, 'A1-style-sheet.png')).convert('RGBA')
F = os.path.join(G, 'data', 'fonts'); SHOP = os.path.join(G, 'data', 'ui_shop')
def font(n, px): return ImageFont.truetype(os.path.join(F, n), px)
DISP = lambda px: font('Mitr-SemiBold.ttf', px); MED = lambda px: font('Mitr-Medium.ttf', px)
BODY = lambda px: font('IBMPlexSansThai-Regular.ttf', px)
def ui(n): return Image.open(os.path.join(SHOP, n + '.png')).convert('RGBA')
MIR = {k: v.get('mirror', False) for k, v in json.load(open(os.path.join(G, 'data', 'unit_shadows.json'), encoding='utf-8'))['units'].items()}
def unit(i):
    im = Image.open(os.path.join(G, 'data', 'units', i + '.png')).convert('RGBA')
    return ImageOps.mirror(im) if MIR.get(i) else im
def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)

P = dict(panel='#17262b', surf='#223439', gold='#ad9660', hgold='#d6be86', text='#ece7da', mute='#a7b0a7',
         shadow='#0d1618', silver='#8c999a', hp='#42724b')
HI, ATK = '#2d3d42', '#a44a4c'
FIGHT = ('#155077', '#0a2238', '#6fe0ff')
CUTG = dict(panel=4, button=3, slot=2)   # cuts in ART pixels (stair steps)

W, H = 1920, 1080
out = BGSHOT.crop((0, 0, 1920, 1061)).resize((W, H))
out = Image.blend(out, Image.new('RGBA', (W, H), (0, 0, 0, 255)), 0.15)
d = ImageDraw.Draw(out)

# ---------- pixel helpers: draw on an art-pixel grid, then NEAREST ×k ----------
def inside(w, h, c, four=False):
    def f(x, y):
        if x < 0 or y < 0 or x >= w or y >= h: return False
        if x + y < c: return False                                   # top-left cut
        if (w - 1 - x) + (h - 1 - y) < c: return False               # bottom-right cut
        if four and ((w - 1 - x) + y < c or x + (h - 1 - y) < c): return False
        return True
    return f

def ring_depth(f, w, h, maxd=4):
    """distance (in pixels, 4-neighbour) from the shape edge, 0 = edge pixel."""
    D = {}
    for y in range(h):
        for x in range(w):
            if not f(x, y): continue
            for k in range(maxd + 1):
                if any(not f(x + dx * (k + 1) // 1, y + dy * (k + 1) // 1) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))) and \
                   all(f(x + dx * j, y + dy * j) for j in range(1, k + 1) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    D[(x, y)] = k; break
            else:
                D[(x, y)] = maxd + 1
    return D

def lit_side(f, x, y, k):
    """True if the nearest outside is up or left (light from top-left)."""
    return not f(x - (k + 1), y) or not f(x, y - (k + 1)) or not f(x - (k + 1), y - (k + 1)) and f(x + k + 1, y + k + 1)

def px_plate(w, h, cut, fill, edge, ew=1, four=False, bevel=True, grad=None, glow=False, recess=False):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); p = im.load()
    f = inside(w, h, cut, four); D = ring_depth(f, w, h)
    for (x, y), k in D.items():
        if grad:
            t, b = hx(grad[0]), hx(grad[1]); u = y / max(1, h - 1)
            u = round(u * 4) / 4                              # 5 flat bands, no smooth gradient
            col = tuple(int(t[j] + (b[j] - t[j]) * u) for j in range(3)) + (255,)
        else:
            col = hx(fill)
        if recess:
            if k == 0: col = hx('#05090a')
            elif k == 1: col = hx('#05090a') if lit_side(f, x, y, k) else hx(HI)
        else:
            if edge and k < ew: col = hx(edge)
            elif bevel and k == ew: col = hx(HI) if lit_side(f, x, y, k) else hx(P['shadow'])
            if glow and k == ew + 1: col = hx(FIGHT[2])
            if glow and k == ew + 2 and (x + y) % 2 == 0: col = hx('#3b9fc4')      # dither = pixel glow
        p[x, y] = col
    return im

def up(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)

def px_icon(img, size, col, dark=None):
    """icon redrawn on the art grid: box-downscale, hard alpha, 2 tones split at its own mid tone."""
    c = hx(col); dark = dark or '#%02x%02x%02x' % tuple(int(v * 0.66) for v in c[:3])
    bb = img.getbbox(); img = img.crop(bb)
    k = size / max(img.size); sm = img.resize((max(1, round(img.width * k)), max(1, round(img.height * k))), Image.BOX)
    a = sm.split()[3].point(lambda v: 255 if v > 120 else 0)
    g = ImageOps.grayscale(sm.convert('RGB'))
    vals = sorted(v for v, al in zip(g.get_flattened_data(), a.get_flattened_data()) if al)
    cut = vals[int(len(vals) * 0.45)] if vals else 128
    m = g.point(lambda v: 255 if v < cut else 0)
    o = Image.composite(Image.new('RGBA', sm.size, hx(dark)), Image.new('RGBA', sm.size, c), m); o.putalpha(a)
    return o

def paste_sprite(dst, img, box_w, box_h, cx, by, kmax):
    bb = img.getbbox(); im = img.crop(bb)
    k = max(1, min(kmax, int(min(box_w / im.width, box_h / im.height))))
    im = im.resize((im.width * k, im.height * k), Image.NEAREST)
    dst.alpha_composite(im, (int(cx - im.width / 2), int(by - im.height)))

def swords():
    im = ORIG.crop((1622, 912, 1716, 1004)).convert('RGB'); px = im.load(); w, h = im.size
    o = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = o.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if not (b > r + 25 and b >= g - 5): po[x, y] = (r, g, b, 255)
    return o
SWORDS = swords()

def text(x, y, s, f, col, anchor='la'):
    d.text((x, y), s, font=f, fill=hx(col) if isinstance(col, str) else col, anchor=anchor)

# ---------- pixel pieces at grid k (screen size kept close to the smooth piece) ----------
def card(x, y, k):
    gw, gh = 200 // k, 182 // k
    base = px_plate(gw, gh, CUTG['button'], P['surf'], P['gold'])
    body = ui('card_body_fiend')
    body = ImageEnhance.Brightness(ImageEnhance.Color(body).enhance(0.45)).enhance(0.62).resize((gw - 4, gh - 4), Image.BOX)
    f = inside(gw, gh, CUTG['button']); D = ring_depth(f, gw, gh)
    bp = base.load(); bdy = body.load()
    for (xx, yy), kk in D.items():
        if kk >= 2: bp[xx, yy] = bdy[min(gw - 5, xx - 2), min(gh - 5, yy - 2)]
    # name bar (square) + tags on the grid
    nb = 30 // k
    for yy in range(2, 2 + nb):
        for xx in range(2, gw - 2):
            if f(xx, yy) and D[(xx, yy)] >= 2: bp[xx, yy] = hx(P['surf'])
    for xx in range(2, gw - 2):
        if f(xx, 2 + nb): bp[xx, 2 + nb] = hx(P['shadow'])
    for t, (col) in enumerate((P['hp'], ATK)):
        ty = (42 + t * 30) // k
        for yy in range(ty, ty + 24 // k):
            for xx in range(8 // k + 1, 64 // k):
                bp[xx, yy] = hx(col) if yy not in (ty, ty + 24 // k - 1) else hx('#0b1214')
        mx, my = 8 // k + 2, ty + (24 // k) // 2 - 1          # + mark (HP) / sword mark (attack), 3x3 art pixels
        pts = ((1, 0), (0, 1), (1, 1), (2, 1), (1, 2)) if t == 0 else ((2, 0), (1, 1), (0, 2), (0, 1))
        for (ax, ay) in pts: bp[mx + ax, my + ay] = hx(P['text'])
    # tier mark on the bottom-right cut
    for i in range(4):
        xx, yy = gw - CUTG['button'] - 1 - i - 1, gh - 1
        if 0 <= xx < gw: bp[xx, yy] = hx('#5f7283')
    im = up(base, k)
    # tribe disc + coin as pixel icons
    disc = px_plate(16 // k + 2, 16 // k + 2, 2 if k == 3 else 1, '#b8507e', None, bevel=False)
    im.alpha_composite(up(disc, k), (6, 6))
    out.alpha_composite(im, (x, y))
    paste_sprite(out, unit('WN-2'), 140, 118, x + im.width / 2 + 22, y + im.height - 8, 3)
    out.alpha_composite(up(px_icon(ui('coin'), max(4, 15 // k), P['hgold']), k), (x + im.width - 38, y + 8))
    text(x + 30, y + 16, 'Bhameleon', MED(16), P['text'], 'lm')
    text(x + im.width - 10, y + 16, '3', DISP(17), P['text'], 'rm')
    for t, v in enumerate(('120', '4')):
        text(x + 44, y + (42 + t * 30) // k * k + 12, v, DISP(16), P['text'], 'mm')

def socket(x, y, k, sel=False):
    g = 132 // k
    base = px_plate(g, g, CUTG['slot'], P['shadow'], None, recess=True)
    if sel:
        f = inside(g, g, CUTG['slot']); D = ring_depth(f, g, g); bp = base.load()
        for (xx, yy), kk in D.items():
            if kk < 2: bp[xx, yy] = hx(P['hgold'])
    im = up(base, k); out.alpha_composite(im, (x, y))
    paste_sprite(out, unit('PL-5'), 104, 92, x + im.width / 2, y + im.height - 26, 3)
    out.alpha_composite(up(px_icon(Image.open(os.path.join(SHOP, 'icon_trophy.png')).convert('RGBA'), 1, P['hgold']), 1), (0, 0)) if False else None
    star = Image.new('RGBA', (5, 5), (0, 0, 0, 0)); sp = star.load()
    for (xx, yy) in ((2, 0), (1, 1), (2, 1), (3, 1), (0, 2), (1, 2), (2, 2), (3, 2), (4, 2), (1, 3), (3, 3), (0, 4), (4, 4)):
        sp[xx, yy] = hx(P['hgold'])
    sk = 3 if k == 3 else 2
    out.alpha_composite(up(star, sk), (int(x + im.width / 2 - 7), y + im.height - 22))

def reroll(x, y, k):
    gw, gh = 210 // k, 54 // k
    base = px_plate(gw, gh + 1, CUTG['button'], P['surf'], P['gold'])
    th = px_plate(gw, gh + 1, CUTG['button'], '#070d0f', None, bevel=False)
    im = Image.new('RGBA', (gw, gh + 2), (0, 0, 0, 0)); im.alpha_composite(th, (0, 1)); im.alpha_composite(base, (0, 0))
    im = up(im, k); out.alpha_composite(im, (x, y))
    text(x + 16, y + gh * k / 2, 'สุ่มใหม่', DISP(21), P['text'], 'lm')
    out.alpha_composite(up(px_icon(ui('coin'), max(4, 18 // k), P['hgold']), k), (x + 100, y + gh * k / 2 - 9 if False else int(y + gh * k / 2 - 9)))
    text(x + 126, y + gh * k / 2, '1', DISP(19), P['text'], 'lm')
    ic = up(px_icon(ui('icon_reroll'), max(5, 27 // k), P['hgold']), k)
    out.alpha_composite(ic, (x + gw * k - ic.width - 14, int(y + gh * k / 2 - ic.height / 2)))

def fight(x, y, k):
    gw, gh = 222 // k, 93 // k
    th = px_plate(gw, gh, CUTG['button'], '#070d0f', None, four=True, bevel=False)
    base = px_plate(gw, gh, CUTG['button'], None, P['gold'], four=True, bevel=False, grad=FIGHT[:2], glow=True)
    im = Image.new('RGBA', (gw, gh + 1), (0, 0, 0, 0)); im.alpha_composite(th, (0, 1)); im.alpha_composite(base, (0, 0))
    im = up(im, k); out.alpha_composite(im, (x, y))
    sw = SWORDS.crop(SWORDS.getbbox())
    g = max(8, 60 // k); sm = sw.resize((g, g), Image.BOX); a = sm.split()[3].point(lambda v: 255 if v > 120 else 0); sm.putalpha(a)
    sm = sm.quantize(6).convert('RGBA'); sm.putalpha(a)
    out.alpha_composite(up(sm, k), (x + 18, int(y + gh * k / 2 - g * k / 2)))
    text(x + 148, y + gh * k / 2 - 2, 'เริ่มสู้', DISP(30), '#f4f1e8', 'mm')

def row_panel(y0, k):
    if k == 1:
        d.rectangle([30, y0, 1890, y0 + 290], fill=hx(P['panel'], 235)); return
    gw, gh = 1860 // k, 290 // k
    out.alpha_composite(up(px_plate(gw, gh, CUTG['panel'], P['panel'], P['gold']), k), (30, y0))

# ---------- layout ----------
text(30, 18, 'ทดลอง UI แนวพิกเซล  (กรอบ + ไอคอนเป็นเม็ด · ตัวหนังสือ Mitr เรียบ)', DISP(30), P['text'])
text(30, 58, 'ชิ้นจริง 4 ชิ้น วางบนฉากจริง · ขนาดบนจอเท่ากันทุกแถว · ตัวละครในการ์ด/ช่อง = เม็ดละ 3 px · ตัวละครแถวหน้าในลาน ≈ 6–7 px', BODY(18), P['mute'])
rows = [(1, 'เดิม (เรียบ · ใบ A1)'), (3, 'พิกเซล เม็ดละ 3 px  = เท่าตัวละครในการ์ด'), (6, 'พิกเซล เม็ดละ 6 px  = เท่าตัวละครแถวหน้าในลาน')]
# smooth crops from the A1 sheet (normal column)
crops = dict(card=(986, 644, 1192, 830), socket=(1016, 866, 1152, 1002), socksel=(1252, 866, 1388, 1002), reroll=(986, 1040, 1200, 1100), fight=(986, 1326, 1210, 1424))
for i, (k, lab) in enumerate(rows):
    y0 = 100 + i * 322
    row_panel(y0, k)
    text(50, y0 + 14, lab, DISP(22), P['hgold'])
    if k == 1:
        for n, x in (('card', 60), ('socket', 380), ('socksel', 540), ('reroll', 740), ('fight', 1000)):
            c = SHEET.crop(crops[n]); out.alpha_composite(c, (x, y0 + 60 + (0 if n in ('card',) else 40)))
    else:
        card(60, y0 + 60, k); socket(380, y0 + 100, k, sel=False); socket(540, y0 + 100, k, sel=True)
        reroll(740, y0 + 120, k); fight(1000, y0 + 110, k)
    if k == 1:
        text(1300, y0 + 90, 'ขอบเรียบ มุมตัดเฉียง แสงฟุ้ง', BODY(18), P['mute'])
    elif k == 3:
        for j, s in enumerate(['ขอบ 1 เม็ด = 3 px (เลือก 2 เม็ด = 6 px)', 'มุมตัดเป็นขั้นบันได 4 / 3 / 2 เม็ด', 'แสงเริ่มสู้ = เส้นฟ้าทึบ + จุดสลับเม็ด', 'ไอคอนวาดบนตารางเม็ดเดียวกัน']):
            text(1300, y0 + 70 + j * 30, '· ' + s, BODY(18), P['text'] if j == 0 else P['mute'])
    else:
        for j, s in enumerate(['ขอบ 1 เม็ด = 6 px · หนาเท่าตัวละครในลาน', 'ไอคอนเหลือไม่กี่เม็ด รายละเอียดหาย', 'ตัวละครในการ์ดยังเป็นเม็ด 3 px = สองขนาดปนกัน']):
            text(1300, y0 + 70 + j * 30, '· ' + s, BODY(18), P['text'] if j == 0 else P['mute'])
out.convert('RGB').save(os.path.join(OUT, 'P1-pixel-compare.png'))
print('saved')
