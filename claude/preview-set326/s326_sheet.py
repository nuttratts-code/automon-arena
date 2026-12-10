# set 326 A1 — one-page UI style sheet (PIL, full colour). Owner picks: palette C1 + GPT tweaks, Fight B1,
# A1 silver = metal · B1 HP green / attack red · C1 Fight 4 cuts · D1 cuts 12/8/4, edges 2/3.
# Usage: python s326_sheet.py <gui326 godot copy> <out dir>
import sys, os, json
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps

G = sys.argv[1]; OUT = sys.argv[2]; os.makedirs(OUT, exist_ok=True)
SC = os.path.join(os.path.dirname(G), 'out', 's326ui')
BGSHOT = Image.open(os.path.join(SC, '1920x1061-prep-late-noui.png')).convert('RGBA')
ORIG = Image.open(os.path.join(SC, '1920x1061-prep-late.png')).convert('RGBA')
F = os.path.join(G, 'data', 'fonts'); SHOP = os.path.join(G, 'data', 'ui_shop')
S = 2
W, H = 2400, 2010

def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)
def font(n, px): return ImageFont.truetype(os.path.join(F, n), round(px * S))
DISP = lambda px: font('Mitr-SemiBold.ttf', px)
MED = lambda px: font('Mitr-Medium.ttf', px)
BODY = lambda px: font('IBMPlexSansThai-Regular.ttf', px)
BODYB = lambda px: font('IBMPlexSansThai-SemiBold.ttf', px)
def ui(n): return Image.open(os.path.join(SHOP, n + '.png')).convert('RGBA')
MIR = {k: v.get('mirror', False) for k, v in json.load(open(os.path.join(G, 'data', 'unit_shadows.json'), encoding='utf-8'))['units'].items()}
def unit(i):
    im = Image.open(os.path.join(G, 'data', 'units', i + '.png')).convert('RGBA')
    return ImageOps.mirror(im) if MIR.get(i) else im

# ---------------- the 10 slots (C1 + GPT tweaks, owner OK 1 Dec) ----------------
P = dict(panel='#17262b', surf='#223439', gold='#ad9660', hgold='#d6be86', text='#ece7da', mute='#a7b0a7',
         shadow='#0d1618', silver='#8c999a', hp='#42724b', fight='#155077')
HI = '#2d3d42'                      # bevel highlight (material recipe, not a slot)
FIGHT = ('#155077', '#0a2238', '#6fe0ff')
ATK, LIFE, WARN = '#a44a4c', '#c9686c', '#dc8478'
TRIBES = [('wind', 'ลม', '#3f9a8c'), ('fiend', 'มาร', '#b8507e'), ('steel', 'เหล็ก', '#8a949c'),
          ('fire', 'ไฟ', '#c4643c'), ('bolt', 'สายฟ้า', '#c9a13e'), ('spirit', 'วิญญาณ', '#7d78b8')]
TIERS = [('unc', 'ระดับ 2', '#638558'), ('rare', 'ระดับ 3', '#5f7283'), ('epic', 'ระดับ 4', '#826a84'), ('legend', 'ระดับ 5', '#947c3f')]
CUT = dict(panel=12, button=8, slot=4)
EDGE = dict(normal=2, selected=3)
SHEETBG = '#1a1c1e'

L = Image.new('RGBA', (W * S, H * S), hx(SHEETBG))
d = ImageDraw.Draw(L, 'RGBA')   # blend translucent fills
late = []   # (img, x, y, w, h, nearest) pasted after downsample

def P2(v): return round(v * S)
def cutpts(x0, y0, x1, y1, c, four=False):
    x0, y0, x1, y1, c = P2(x0), P2(y0), P2(x1), P2(y1), P2(c)
    if four:
        return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]
    return [(x0 + c, y0), (x1, y0), (x1, y1 - c), (x1 - c, y1), (x0, y1), (x0, y0 + c)]

def text(x, y, s, f, col, anchor='la'):
    d.text((P2(x), P2(y)), s, font=f, fill=hx(col) if isinstance(col, str) else col, anchor=anchor)

def bevel(x0, y0, x1, y1, c, four, inset):
    """light from top-left: 1 px light on top/left (+ the top-left cut), 1 px dark on bottom/right (+ bottom-right cut)."""
    p = cutpts(x0 + inset, y0 + inset, x1 - inset, y1 - inset, max(1, c - inset * 0.6), four)
    n = len(p)
    for i in range(n):
        a, b = p[i], p[(i + 1) % n]
        dx, dy = b[0] - a[0], b[1] - a[1]
        lit = (dy == 0 and dx > 0) or (dx == 0 and dy < 0) or (dx > 0 and dy < 0)
        mid = (dx != 0 and dy != 0)
        col = hx(HI) if lit else hx(P['shadow'], 230)
        if mid and not lit and dx < 0 and dy > 0: col = hx(P['shadow'], 160)   # L2 mid tone on the cut
        if mid and lit: col = hx(HI, 200)
        d.line([a, b], fill=col, width=S)

def blend_poly(pts, fill):   # ImageDraw replaces RGBA pixels; translucent fills go through a layer
    lay = Image.new('RGBA', L.size, (0, 0, 0, 0)); ImageDraw.Draw(lay).polygon(pts, fill=fill); L.alpha_composite(lay)

def plate(x0, y0, x1, y1, c, fill=None, edge=None, ew=2, four=False, thick=0, alpha=255, bev=True):
    fill = fill or P['surf']
    if thick:   # S2: 2 px thickness under a pressable plate
        d.polygon(cutpts(x0, y0 + thick, x1, y1 + thick, c, four), fill=hx('#070d0f'))
    blend_poly(cutpts(x0, y0, x1, y1, c, four), hx(fill, alpha))
    if bev: bevel(x0, y0, x1, y1, c, four, ew + 0.5)
    if edge: d.polygon(cutpts(x0, y0, x1, y1, c, four), outline=hx(edge), width=P2(ew))

def socket(x0, y0, x1, y1, c, plus=False):
    """recessed: dark fill, shadow on the top/left inner edge, faint light bottom/right (light from top-left)."""
    d.polygon(cutpts(x0, y0, x1, y1, c), fill=hx(P['shadow'], 240))
    d.line([(P2(x0 + c), P2(y0 + 1)), (P2(x1), P2(y0 + 1))], fill=(0, 0, 0, 170), width=2 * S)
    d.line([(P2(x0 + 1), P2(y0 + c)), (P2(x0 + 1), P2(y1))], fill=(0, 0, 0, 170), width=2 * S)
    d.line([(P2(x0), P2(y1 - 1)), (P2(x1 - c), P2(y1 - 1))], fill=hx(HI, 200), width=S)
    d.line([(P2(x1 - 1), P2(y0)), (P2(x1 - 1), P2(y1 - c))], fill=hx(HI, 200), width=S)
    if plus:
        cx, cy, r = (x0 + x1) / 2, (y0 + y1) / 2, min(x1 - x0, y1 - y0) * 0.12
        d.line([(P2(cx - r), P2(cy)), (P2(cx + r), P2(cy))], fill=hx(P['silver'], 150), width=P2(3))
        d.line([(P2(cx), P2(cy - r)), (P2(cx), P2(cy + r))], fill=hx(P['silver'], 150), width=P2(3))

def flat_icon(img, col, dark=None):
    """flat 2-tone: one colour + darker lower half (light from top), hard alpha, no gloss."""
    c = hx(col); dark = dark or '#%02x%02x%02x' % tuple(int(v * 0.68) for v in c[:3])
    a = img.split()[3].point(lambda v: 255 if v > 110 else 0)
    w, h = img.size
    g = ImageOps.grayscale(img.convert('RGB'))
    vals = sorted(v for v, al in zip(g.get_flattened_data(), a.get_flattened_data()) if al)
    cut = vals[int(len(vals) * 0.45)] if vals else 128
    m = g.point(lambda v: 255 if v < cut else 0)          # darker half of the drawing → dark tone (keeps inner shapes)
    out = Image.composite(Image.new('RGBA', (w, h), hx(dark)), Image.new('RGBA', (w, h), c), m); out.putalpha(a)
    return out.crop(out.getbbox())

def icon(img, x, y, w, h):   # fit into box, centred, painted pieces → LANCZOS at 2x
    k = min(w / img.width, h / img.height); nw, nh = max(1, round(img.width * k * S)), max(1, round(img.height * k * S))
    im = img.resize((nw, nh), Image.LANCZOS)
    L.alpha_composite(im, (P2(x + w / 2) - nw // 2, P2(y + h / 2) - nh // 2))

def sprite(img, box_w, box_h, cx, by):
    late.append((img, box_w, box_h, cx, by))

def swords():
    im = ORIG.crop((1622, 912, 1716, 1004)).convert('RGB'); px = im.load(); w, h = im.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if not (b > r + 25 and b >= g - 5): po[x, y] = (r, g, b, 255)
    return out
SWORDS = swords()

def mini_plus(x, y, col):   # HP mark (flat, 2-tone)
    c = hx(col); dk = tuple(int(v * 0.7) for v in c[:3]) + (255,)
    d.rectangle([P2(x + 3), P2(y), P2(x + 7), P2(y + 10)], fill=c); d.rectangle([P2(x), P2(y + 3), P2(x + 10), P2(y + 7)], fill=c)
    d.rectangle([P2(x + 3), P2(y + 6), P2(x + 7), P2(y + 10)], fill=dk)
def mini_sword(x, y, col):  # attack mark
    c = hx(col)
    d.line([(P2(x + 1), P2(y + 10)), (P2(x + 10), P2(y + 1))], fill=c, width=P2(2.5))
    d.line([(P2(x), P2(y + 7)), (P2(x + 4), P2(y + 11))], fill=c, width=P2(2))

def star(cx, cy, r, col):
    import math
    pts = []
    for i in range(10):
        rr = r if i % 2 == 0 else r * 0.45; a = -math.pi / 2 + i * math.pi / 5
        pts.append((P2(cx + rr * math.cos(a)), P2(cy + rr * math.sin(a))))
    d.polygon(pts, fill=hx(col))

def section(x, y, s):
    text(x, y, s, DISP(24), P['hgold'])
    d.line([(P2(x), P2(y + 36)), (P2(x + 60), P2(y + 36))], fill=hx(P['gold']), width=P2(2))

# ================= header =================
text(30, 22, 'ใบกำหนดสไตล์ UI', DISP(38), P['text'])
text(330, 34, 'Automon Arena · set 326 A1 · ฐานสี C1 (ปรับตาม GPT) · ปุ่มเริ่มสู้ B1 · ตัวอย่างนอก Godot', BODY(20), P['mute'])
text(W - 30, 34, 'หน่วย px = จอ 1920 กว้าง · ชิ้นส่วนในใบนี้ขนาดจริง', BODY(18), P['mute'], 'ra')

# ================= 10 colour slots =================
section(30, 86, 'สี 10 ช่อง  (ทุกชิ้นใช้แค่ชื่อช่อง ห้ามใช้เลขสีเอง)')
slots = [('panel', '1 พื้นแผง', 'แผงร้าน · แผง HUD · ถาดสำรอง'), ('surf', '2 พื้นปุ่ม', 'ปุ่ม · การ์ด · ป้ายชื่อ'),
         ('gold', '3 ทองปกติ', 'ขอบปกติ 2 px · เส้นคั่น'), ('hgold', '4 ทองตอนเลือก', 'ขอบเลือก 3 px · ไอคอนทอง'),
         ('text', '5 ตัวหนังสือ', 'ชื่อ · ตัวเลข · ปุ่ม'), ('mute', '6 ตัวหนังสือรอง', 'คำอธิบาย · ค่าที่ไม่สำคัญ'),
         ('shadow', '7 เงา', 'ช่องลึก · เงาตก · ขอบมืด'), ('silver', '8 เงิน (โลหะ)', 'ชิ้นรอง · ปิดใช้ · ไม่ติด'),
         ('hp', '9 HP', 'ป้ายพลังชีวิต (คู่ไอคอน +)'), ('fight', '10 ปุ่มหลัก', 'ปุ่มเริ่มสู้เท่านั้น')]
sx, sw, sg = 30, 220, 14
for i, (k, name, use) in enumerate(slots):
    x = sx + i * (sw + sg); y = 140
    if k == 'fight':
        g = Image.new('RGBA', (P2(sw), P2(110)))
        gd = ImageDraw.Draw(g); t, b = hx(FIGHT[0]), hx(FIGHT[1])
        for yy in range(g.height):
            u = yy / g.height; gd.line([(0, yy), (g.width, yy)], fill=tuple(int(t[j] + (b[j] - t[j]) * u) for j in range(3)) + (255,))
        m = Image.new('L', g.size, 0); ImageDraw.Draw(m).polygon([(p[0] - P2(x), p[1] - P2(y)) for p in cutpts(x, y, x + sw, y + 110, CUT['button'])], fill=255)
        L.paste(g, (P2(x), P2(y)), m)
        d.polygon(cutpts(x + 5, y + 5, x + sw - 5, y + 105, CUT['button'] - 3), outline=hx(FIGHT[2], 220), width=S)
    else:
        d.polygon(cutpts(x, y, x + sw, y + 110, CUT['button']), fill=hx(P[k]), outline=hx('#000000', 90), width=S)
    text(x + 2, y + 122, name, BODYB(20), P['text'])
    text(x + 2, y + 150, (FIGHT[0] + '→' + FIGHT[1]) if k == 'fight' else P[k], font('IBMPlexMono-Medium.ttf', 17), P['hgold'])
    text(x + 2, y + 174, use, BODY(16), P['mute'])

# ================= extra meaning colours =================
section(30, 372, 'สีความหมายเสริม  (ไม่นับใน 10 · ใช้เฉพาะความหมายนี้ ห้ามใช้ตกแต่ง)')
acc = [(ATK, 'โจมตี', 'คู่ไอคอนดาบ'), (LIFE, 'หัวใจชีวิต', 'HUD เท่านั้น'), (WARN, 'ซื้อไม่ไหว', 'ราคาสีนี้'),
       (HI, 'ไฮไลต์ขอบ', 'สูตรวัสดุ'), (FIGHT[2], 'แสงเริ่มสู้', 'ขอบในเท่านั้น')] + \
      [(c, n, 'แผ่นเผ่า') for _, n, c in TRIBES] + [(c, n, 'ขีดมุมการ์ด') for _, n, c in TIERS]
for i, (c, n, u) in enumerate(acc):
    x = 30 + i * 155; y = 424
    d.polygon(cutpts(x, y, x + 140, y + 46, CUT['slot']), fill=hx(c), outline=hx('#000000', 90), width=S)
    text(x + 2, y + 54, n, BODYB(17), P['text']); text(x + 2, y + 77, c, font('IBMPlexMono-Medium.ttf', 15), P['hgold'])
    text(x + 2, y + 97, u, BODY(15), P['mute'])
# group labels
for gx, gl in ((30, 'ค่าเกม'), (30 + 5 * 155, 'เผ่า 6 สี'), (30 + 11 * 155, 'ระดับการ์ด 4 สี (จากเพชรเดิม)')):
    text(gx, 404, gl, BODY(15), P['silver'])

# ================= left column: material · light · edges · cuts · icons =================
LX = 30; LY = 560
section(LX, LY, 'วัสดุ + แสง')
plate(LX, LY + 60, LX + 300, LY + 190, CUT['panel'], P['panel'], P['gold'], EDGE['normal'])
text(LX + 24, LY + 100, 'โลหะผิวด้าน', DISP(24), P['text'])
text(LX + 24, LY + 136, 'สีเรียบ ไม่ไล่สี ไม่วาว', BODY(17), P['mute'])
# sun + arrow from top-left
d.ellipse([P2(LX + 322), P2(LY + 52), P2(LX + 346), P2(LY + 76)], fill=hx(P['hgold']))
d.line([(P2(LX + 352), P2(LY + 82)), (P2(LX + 392), P2(LY + 122))], fill=hx(P['hgold']), width=P2(3))
d.polygon([(P2(LX + 398), P2(LY + 128)), (P2(LX + 382), P2(LY + 124)), (P2(LX + 394), P2(LY + 112))], fill=hx(P['hgold']))
for k, s in enumerate(['แสงมาจากบนซ้ายเสมอ', 'ขอบใน 1 px บน/ซ้าย = ไฮไลต์ ' + HI, 'ขอบใน 1 px ล่าง/ขวา = เงา', 'มุมตัดแนวเฉียง = สีกลาง', 'เรืองได้ชิ้นเดียว: ปุ่มเริ่มสู้']):
    text(LX + 420, LY + 64 + k * 26, '· ' + s, BODY(17), P['text'] if k in (0, 4) else P['mute'])

EY = LY + 222
section(LX, EY, 'ขอบ 2 ขนาด')
plate(LX, EY + 56, LX + 200, EY + 106, CUT['button'], P['surf'], P['gold'], EDGE['normal'])
text(LX + 100, EY + 81, 'ปกติ 2 px', MED(19), P['text'], 'mm')
plate(LX + 230, EY + 56, LX + 430, EY + 106, CUT['button'], P['surf'], P['hgold'], EDGE['selected'])
text(LX + 330, EY + 81, 'ตอนเลือก 3 px', MED(19), P['text'], 'mm')
plate(LX + 460, EY + 56, LX + 660, EY + 106, CUT['button'], P['surf'], P['silver'], EDGE['normal'])
text(LX + 560, EY + 81, 'ปิดใช้ 2 px', MED(19), P['mute'], 'mm')
text(LX, EY + 116, 'สีขอบบอกสถานะ ความหนามีแค่ 2 ขนาด · ปุ่มเริ่มสู้ก็ใช้ขอบทอง 2 px (B1)', BODY(16), P['mute'])

CY = EY + 162
section(LX, CY, 'มุมตัด 3 ขนาด  (ทรง 2 มุม: บนซ้าย + ล่างขวา)')
xs = LX
for role, label, bw_, bh_ in (('panel', 'แผง 12', 200, 110), ('button', 'ปุ่ม/การ์ด 8', 150, 80), ('slot', 'ช่อง/ชิป 4', 90, 60)):
    plate(xs, CY + 56, xs + bw_, CY + 56 + bh_, CUT[role], P['surf'], P['gold'], EDGE['normal'])
    c = CUT[role]
    d.line([(P2(xs), P2(CY + 50)), (P2(xs + c), P2(CY + 50))], fill=hx(FIGHT[2]), width=S)   # dimension tick
    text(xs, CY + 64 + bh_, label + ' px', MED(18), P['text'])
    xs += bw_ + 30
# Fight 4 cuts
plate(xs, CY + 56, xs + 150, CY + 136, CUT['button'], FIGHT[1], P['gold'], EDGE['normal'], four=True, bev=False)
text(xs, CY + 144, 'เริ่มสู้ 4 มุม (ข้อยกเว้นเดียว)', MED(18), P['text'])
text(LX, CY + 204, 'มุมตัดตามหน้าที่ ไม่ใช่ตามขนาดกล่อง · เลขคู่ ภาพไม่แตกเมื่อขยาย', BODY(16), P['mute'])

IY = CY + 250
section(LX, IY, 'ไอคอนแบน 2 โทน')
ic = [('coin', 'เหรียญ', P['hgold']), ('icon_reroll', 'สุ่มใหม่', P['hgold']), ('icon_lock', 'ล็อก', P['hgold']),
      ('icon_trophy', 'ถ้วย', P['hgold']), ('icon_heart', 'หัวใจ', LIFE)]
text(LX, IY + 56, 'เดิม', BODY(16), P['silver']); text(LX, IY + 116, 'ใหม่', BODY(16), P['hgold'])
for i, (n, lab, col) in enumerate(ic):
    x = LX + 60 + i * 84
    icon(ui(n), x, IY + 46, 40, 40)
    icon(flat_icon(ui(n), col), x, IY + 104, 40, 40)
    text(x + 20, IY + 152, lab, BODY(15), P['mute'], 'ma')
for i, (tr, lab, col) in enumerate(TRIBES):
    x = LX + 500 + (i % 3) * 84; y = IY + 46 + (i // 3) * 64
    d.ellipse([P2(x), P2(y), P2(x + 40), P2(y + 40)], fill=hx(col))
    d.arc([P2(x + 1), P2(y + 1), P2(x + 39), P2(y + 39)], 200, 360, fill=hx(HI), width=S)
    icon(flat_icon(ui('glyph_' + tr), P['text'], '#c9c3b4'), x + 8, y + 8, 24, 24)
text(LX + 500, IY + 176, 'เผ่า = แผ่นกลมสีเผ่า + รูปสีครีม', BODY(15), P['mute'])
text(LX, IY + 182, 'สีเดียว + ครึ่งล่างเข้มขึ้น · ไม่วาว ไม่มีอีโมจิ · ขนาดและน้ำหนักเส้นเท่ากันทุกตัว', BODY(16), P['mute'])

# ================= right column: state matrix =================
MX = 830; MY = 560
section(MX, MY, 'ชิ้นส่วนจริงทุกสถานะ  (ขนาดจริง)')
cols = ['ปกติ', 'เลือก', 'ว่าง', 'กด', 'ปิดใช้ / ซื้อไม่ไหว', 'ล็อก']
CX0, CW = MX + 150, 236
for j, c in enumerate(cols):
    text(CX0 + j * CW + CW / 2 - 8, MY + 52, c, BODYB(17), P['hgold'], 'ma')
rows = [('การ์ดร้าน', 196), ('ช่องสำรอง', 142), ('ปุ่มสุ่มใหม่', 74), ('ปุ่มล็อก', 74), ('แผ่นเผ่า', 62), ('ปุ่มเริ่มสู้', 104)]
ry = MY + 86
coin = ui('coin'); fcoin = flat_icon(coin, P['hgold'])

def card(x, y, state):
    w, h = 200, 182
    if state == 'empty':
        socket(x, y, x + w, y + h, CUT['button']); return
    dim = state == 'poor'
    body = ui('card_body_fiend').resize((P2(w), P2(h)))
    from PIL import ImageEnhance
    body = ImageEnhance.Brightness(ImageEnhance.Color(body).enhance(0.45)).enhance(0.62)
    m = Image.new('L', L.size, 0); ImageDraw.Draw(m).polygon(cutpts(x, y, x + w, y + h, CUT['button']), fill=255)
    big = Image.new('RGBA', L.size, (0, 0, 0, 0)); big.paste(body, (P2(x), P2(y))); L.paste(big, (0, 0), m)
    bevel(x, y, x + w, y + h, CUT['button'], False, 2.5)
    # name bar (square, r38p) in button surface
    d.rectangle([P2(x + 4), P2(y + 4), P2(x + w - 4), P2(y + 32)], fill=hx(P['surf']))
    d.line([(P2(x + 4), P2(y + 32)), (P2(x + w - 4), P2(y + 32))], fill=hx(P['shadow']), width=S)
    d.ellipse([P2(x + 9), P2(y + 9), P2(x + 27), P2(y + 27)], fill=hx('#b8507e'))
    icon(flat_icon(ui('glyph_fiend'), P['text'], '#c9c3b4'), x + 12, y + 12, 12, 12)
    text(x + 33, y + 18, 'Bhameleon', MED(16), P['text'], 'lm')
    icon(fcoin, x + w - 38, y + 10, 14, 16)
    text(x + w - 12, y + 18, '3', DISP(17), WARN if dim else P['text'], 'rm')
    # stat tags (square) with marks
    for k, (v, col, mk) in enumerate((('120', P['hp'], mini_plus), ('4', ATK, mini_sword))):
        ty = y + 42 + k * 30
        d.rectangle([P2(x + 8), P2(ty), P2(x + 64), P2(ty + 24)], fill=hx(col), outline=hx('#000000', 110), width=S)
        mk(x + 13, ty + 7, P['text']); text(x + 46, ty + 12, v, DISP(16), P['text'], 'mm')
    sprite(unit('WN-2'), 140, 118, x + w / 2 + 22, y + h - 8)
    # tier mark on the bottom-right cut (tier colour) — no side stripe
    c = CUT['button']
    d.line([(P2(x + w - c - 14), P2(y + h - 2)), (P2(x + w - c), P2(y + h - 2))], fill=hx(TIERS[1][2]), width=P2(4))
    edge, ew = (P['hgold'], EDGE['selected']) if state == 'sel' else ((P['silver'], EDGE['normal']) if dim else (P['gold'], EDGE['normal']))
    d.polygon(cutpts(x, y, x + w, y + h, CUT['button']), outline=hx(edge), width=P2(ew))
    if dim:
        blend_poly(cutpts(x, y + 34, x + w, y + h, CUT['button']), (13, 22, 24, 70))
    if state == 'lock':
        plate(x - 8, y + h - 34, x + 30, y + h + 2, CUT['slot'], P['surf'], P['hgold'], EDGE['normal'])
        icon(flat_icon(ui('icon_lock'), P['hgold']), x - 2, y + h - 29, 26, 26)

def btn(x, y, label, state, kind):
    w, h = 210, 54
    sink = 2 if state == 'press' else 0
    off = state == 'off'
    edge = P['silver'] if off else P['gold']
    plate(x, y + sink, x + w, y + h + sink, CUT['button'], P['surf'], edge, EDGE['normal'], thick=0 if sink else 2)
    if kind == 'lockon':
        plate(x, y, x + w, y + h, CUT['button'], P['surf'], P['hgold'], EDGE['selected'], thick=2)
    tc = P['mute'] if off else P['text']
    text(x + 18, y + h / 2 + sink, label, DISP(21), tc, 'lm')
    if kind == 'reroll':
        icon(fcoin if not off else flat_icon(coin, P['silver']), x + 102, y + 17 + sink, 16, 20)
        text(x + 124, y + h / 2 + sink, '1', DISP(19), WARN if off else tc, 'lm')
        icon(flat_icon(ui('icon_reroll'), P['silver'] if off else P['hgold']), x + w - 44, y + 13 + sink, 28, 28)
    else:
        n = 'icon_lock' if kind == 'lockon' else 'icon_lock_open'
        icon(flat_icon(ui(n), P['hgold']), x + w - 42, y + 11 + sink, 24, 30)

def chip(x, y, tr, col, n, on):
    plate(x, y, x + 100, y + 50, CUT['slot'], P['panel'], None, bev=True)
    dcol = col if on else '#4a5552'
    d.ellipse([P2(x + 8), P2(y + 7), P2(x + 44), P2(y + 43)], fill=hx(dcol))
    icon(flat_icon(ui('glyph_' + tr), P['text'] if on else P['silver'], '#c9c3b4' if on else '#6f7a7b'), x + 15, y + 14, 22, 22)
    text(x + 66, y + 25, str(n), DISP(24), P['text'] if on else P['mute'], 'mm')

def fight(x, y, state):
    w, h = 220, 92
    sink = 2 if state == 'press' else 0
    off = state == 'off'
    if not sink:
        d.polygon(cutpts(x, y + 2, x + w, y + h + 2, CUT['button'], True), fill=hx('#070d0f'))
    y += sink
    if off:
        d.polygon(cutpts(x, y, x + w, y + h, CUT['button'], True), fill=hx('#2a3438'))
    else:
        g = Image.new('RGBA', (P2(w), P2(h))); gd = ImageDraw.Draw(g); t, b = hx(FIGHT[0]), hx(FIGHT[1])
        for yy in range(g.height):
            u = yy / g.height; gd.line([(0, yy), (g.width, yy)], fill=tuple(int(t[j] + (b[j] - t[j]) * u) for j in range(3)) + (255,))
        m = Image.new('L', g.size, 0); ImageDraw.Draw(m).polygon([(p[0] - P2(x), p[1] - P2(y)) for p in cutpts(x, y, x + w, y + h, CUT['button'], True)], fill=255)
        L.paste(g, (P2(x), P2(y)), m)
        gl = Image.new('RGBA', L.size, (0, 0, 0, 0))
        ImageDraw.Draw(gl).polygon(cutpts(x + 6, y + 6, x + w - 6, y + h - 6, CUT['button'] - 3, True), outline=hx(FIGHT[2]), width=3 * S)
        L.alpha_composite(gl.filter(ImageFilter.GaussianBlur(4 * S)))
        d.polygon(cutpts(x + 6, y + 6, x + w - 6, y + h - 6, CUT['button'] - 3, True), outline=hx(FIGHT[2], 210), width=S)
    d.polygon(cutpts(x, y, x + w, y + h, CUT['button'], True), outline=hx(P['silver'] if off else P['gold']), width=P2(EDGE['normal']))
    sw_ = SWORDS if not off else ImageOps.grayscale(SWORDS.convert('RGB')).convert('RGBA')
    if off: sw_.putalpha(SWORDS.split()[3].point(lambda v: v * 0.55))
    icon(sw_, x + 18, y + 16, 62, 60)
    text(x + 150, y + h / 2 - 2, 'เริ่มสู้', DISP(30), P['mute'] if off else '#f4f1e8', 'mm')

NA = lambda x, y, h: text(x + CW / 2 - 8, y + h / 2, '—', BODY(20), '#3a4043', 'mm')
for i, (name, h) in enumerate(rows):
    y = ry
    text(MX, y + h / 2, name, BODYB(19), P['text'], 'lm')
    d.line([(P2(MX), P2(y + h + 12)), (P2(MX + 1540), P2(y + h + 12))], fill=hx('#2a2e31'), width=S)
    cell = lambda j: CX0 + j * CW + 8
    if name == 'การ์ดร้าน':
        card(cell(0), y, 'norm'); card(cell(1), y, 'sel'); card(cell(2), y, 'empty'); NA(cell(3), y, h)
        card(cell(4), y, 'poor'); card(cell(5), y, 'lock')
    elif name == 'ช่องสำรอง':
        for j, st in ((0, 'n'), (1, 's'), (2, 'e')):
            x = cell(j) + 30
            socket(x, y, x + 132, y + 132, CUT['slot'], plus=(st == 'e'))
            if st == 's': d.polygon(cutpts(x, y, x + 132, y + 132, CUT['slot']), outline=hx(P['hgold']), width=P2(EDGE['selected']))
            if st != 'e':
                sprite(unit('PL-5'), 104, 92, x + 66, y + 106)
                star(x + 66, y + 120, 7, P['hgold'])
        for j in (3, 4, 5): NA(cell(j), y, h)
    elif name == 'ปุ่มสุ่มใหม่':
        btn(cell(0), y + 6, 'สุ่มใหม่', 'n', 'reroll'); NA(cell(1), y, h); NA(cell(2), y, h)
        btn(cell(3), y + 6, 'สุ่มใหม่', 'press', 'reroll'); btn(cell(4), y + 6, 'สุ่มใหม่', 'off', 'reroll'); NA(cell(5), y, h)
    elif name == 'ปุ่มล็อก':
        btn(cell(0), y + 6, 'ล็อก', 'n', 'lock'); NA(cell(1), y, h); NA(cell(2), y, h)
        btn(cell(3), y + 6, 'ล็อก', 'press', 'lock'); NA(cell(4), y, h); btn(cell(5), y + 6, 'ล็อกอยู่', 'n', 'lockon')
    elif name == 'แผ่นเผ่า':
        chip(cell(0) + 50, y + 6, 'wind', '#3f9a8c', 2, True); NA(cell(1), y, h); NA(cell(2), y, h); NA(cell(3), y, h)
        chip(cell(4) + 50, y + 6, 'steel', '#8a949c', 1, False); NA(cell(5), y, h)
        text(cell(4) + 50, y + 66, 'เผ่าที่ยังไม่ติด', BODY(14), P['mute'])
    elif name == 'ปุ่มเริ่มสู้':
        fight(cell(0), y + 4, 'n'); NA(cell(1), y, h); NA(cell(2), y, h)
        fight(cell(3), y + 4, 'press'); fight(cell(4), y + 4, 'off'); NA(cell(5), y, h)
    ry += h + 26
text(MX, ry - 4, 'กด = แผ่นจมลง 2 px พร้อมตัวหนังสือ ขอบหนาข้างล่างหายไป · ซื้อไม่ไหว = ราคาสีเตือน + ขอบเงิน ตัวละครคงสีเดิม (กฎ I1) · ว่าง = ช่องลึก (ช่องสำรองมีเครื่องหมาย +)', BODY(15), P['mute'])

# ================= bottom: composite over the plaza + contrast =================
BY = 1530
section(30, BY, 'วางบนฉากจริง + ความคมชัดของตัวหนังสือ')
SY = BY + 52; SH_ = 400
crop = BGSHOT.crop((0, 1061 - SH_, 1700, 1061))
L.paste(crop.resize((P2(1700), P2(SH_)), Image.LANCZOS), (P2(30), P2(SY)))
# HUD plate
ox, oy = 30, SY
plate(ox + 30, oy + SH_ - 82, ox + 420, oy + SH_ - 22, CUT['panel'], P['panel'], P['gold'], EDGE['normal'], alpha=242)
text(ox + 50, oy + SH_ - 52, 'รอบ 12', DISP(26), P['text'], 'lm')
d.line([(P2(ox + 162), P2(oy + SH_ - 72)), (P2(ox + 162), P2(oy + SH_ - 32))], fill=hx(P['gold'], 140), width=S)
icon(flat_icon(ui('icon_trophy'), P['hgold']), ox + 176, oy + SH_ - 68, 30, 30)
text(ox + 212, oy + SH_ - 52, '7/10', DISP(26), P['text'], 'lm')
icon(flat_icon(ui('icon_heart'), LIFE), ox + 310, oy + SH_ - 68, 30, 28)
text(ox + 348, oy + SH_ - 52, '5', DISP(26), P['text'], 'lm')
# shop slice (panel + reroll + one card)
plate(ox + 30, oy + 20, ox + 730, oy + 226, CUT['panel'], P['panel'], P['gold'], EDGE['normal'], alpha=242)
icon(fcoin, ox + 46, oy + 32, 24, 28); text(ox + 78, oy + 46, '31', DISP(24), P['text'], 'lm')
text(ox + 470, oy + 46, 'รอบหน้า +25', MED(18), P['mute'], 'rm')
btn(ox + 44, oy + 74, 'สุ่มใหม่', 'n', 'reroll'); btn(ox + 266, oy + 74, 'ล็อก', 'n', 'lock')
text(ox + 48, oy + 160, 'Lv.12   10% · 20% · 40% · 25% · 5%', BODY(16), P['mute'], 'lm')
card(ox + 510, oy + 32, 'norm')
# bench slice
bx = ox + 640; byy = oy + SH_ - 170
plate(bx, byy, bx + 468, byy + 158, CUT['panel'], P['panel'], P['gold'], EDGE['normal'], alpha=242)
for i, (u, st) in enumerate((('HL-3', 's'), ('SF-3', 'n'), (None, 'e'))):
    sx_ = bx + 14 + i * 150
    socket(sx_, byy + 14, sx_ + 140, byy + 144, CUT['slot'], plus=(u is None))
    if st == 's': d.polygon(cutpts(sx_, byy + 14, sx_ + 140, byy + 144, CUT['slot']), outline=hx(P['hgold']), width=P2(EDGE['selected']))
    if u: sprite(unit(u), 104, 92, sx_ + 70, byy + 120); star(sx_ + 70, byy + 134, 7, P['hgold'])
fight(ox + 1440, oy + SH_ - 118, 'n')

# contrast table
def lum(c):
    def ch(v):
        v /= 255; return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    return 0.2126 * ch(c[0]) + 0.7152 * ch(c[1]) + 0.0722 * ch(c[2])
def ratio(a, b):
    la, lb = sorted((lum(a), lum(b)), reverse=True); return (la + 0.05) / (lb + 0.05)
def over(fg, bg, a):  # panel colour at alpha a over ground colour
    return tuple(round(fg[i] * a + bg[i] * (1 - a)) for i in range(3))
gpx = sorted(BGSHOT.convert('RGB').get_flattened_data(), key=lum)
bright, dark = gpx[int(len(gpx) * 0.98)], gpx[int(len(gpx) * 0.05)]
TX = 1760; ty = SY
text(TX, ty, 'ความคมชัด (เกณฑ์ ≥ 4.5:1)', BODYB(18), P['hgold'])
text(TX, ty + 26, 'แผงทึบ 242/255 · วัดบนพื้นหินสว่าง / ใบไม้มืด', BODY(14), P['mute'])
pairs = [('ตัวหนังสือ บนแผง', P['text'], P['panel']), ('ตัวหนังสือรอง บนแผง', P['mute'], P['panel']),
         ('ตัวหนังสือ บนปุ่ม', P['text'], P['surf']), ('ตัวหนังสือรอง บนปุ่ม', P['mute'], P['surf']),
         ('ตัวเลข บนป้าย HP', P['text'], P['hp']), ('ตัวเลข บนป้ายโจมตี', P['text'], ATK),
         ('ราคาซื้อไม่ไหว บนป้ายชื่อ', WARN, P['surf']), ('ทองเลือก บนแผง', P['hgold'], P['panel'])]
rows_out = []
for k, (lab, fg, bgc) in enumerate(pairs):
    a = 242 / 255 if bgc in (P['panel'],) else 1.0
    r1 = ratio(hx(fg), over(hx(bgc), bright, a)); r2 = ratio(hx(fg), over(hx(bgc), dark, a))
    r = min(r1, r2); ok = r >= 4.5
    y = ty + 60 + k * 40
    text(TX, y, lab, BODY(16), P['text'])
    text(TX + 610 - 30, y, '%.1f : 1' % r, font('IBMPlexMono-Medium.ttf', 16), '#9fd39a' if ok else WARN, 'ra')
    rows_out.append((lab, round(r1, 2), round(r2, 2), ok))
text(TX, ty + 60 + len(pairs) * 40 + 6, 'ค่าที่ต่ำกว่าระหว่างพื้นสว่างกับพื้นมืด', BODY(14), P['mute'])

# ---------------- finish ----------------
out = L.resize((W, H), Image.LANCZOS)
for img, bw_, bh_, cx, by in late:
    bb = img.getbbox(); im = img.crop(bb)
    k = min(bw_ / im.width, bh_ / im.height)
    if k >= 1: k = max(1, int(k))
    nw, nh = max(1, round(im.width * k)), max(1, round(im.height * k))
    out.alpha_composite(im.resize((nw, nh), Image.NEAREST), (int(cx - nw / 2), int(by - nh)))
out.convert('RGB').save(os.path.join(OUT, 'A1-style-sheet.png'))
print('saved', os.path.join(OUT, 'A1-style-sheet.png'))
for r in rows_out: print('contrast', r)
