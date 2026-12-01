# set 328 r1 — shop screen sample drawn ONLY from design/ux/shop-screen.md v4 tables (§5.2 grid, §5.6 card sub-grid).
# PIL over the real r38 prep shot (base = set 326 no-UI shot). Every rect = bu × s; no eye-tuned pixel.
# Usage: python s328_r1.py <gui326 godot copy> <out dir>
# Writes: R1-main.png · R1-overlay.png · R1-v-latch.png · R1-v-legend.png · R1-v-lift.png · rects.json + layers for the measure script.
import sys, os, json, math
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageOps

G = sys.argv[1]; OUT = sys.argv[2]; os.makedirs(OUT, exist_ok=True)
SC = os.path.join(os.path.dirname(G), 'out', 's326ui')
BG = Image.open(os.path.join(SC, '1920x1061-prep-late-noui.png')).convert('RGBA')
ORIG = Image.open(os.path.join(SC, '1920x1061-prep-late.png')).convert('RGBA')
W, H = BG.size
s = min(W / 854, H / 480)          # 2.2104 at 1920x1061 (§5.0)
WL = W / s; CL = WL / 2            # 868.6 · 434.3
SS = 2                             # supersample
FD = os.path.join(G, 'data', 'fonts'); SHOP = os.path.join(G, 'data', 'ui_shop')
def font(n, bu): return ImageFont.truetype(os.path.join(FD, n), round(bu * s * SS))
MITR = 'Mitr-SemiBold.ttf'; MITRM = 'Mitr-Medium.ttf'; PLEX = 'IBMPlexSansThai-SemiBold.ttf'
def ui(n): return Image.open(os.path.join(SHOP, n + '.png')).convert('RGBA')
MIR = {k: v.get('mirror', False) for k, v in json.load(open(os.path.join(G, 'data', 'unit_shadows.json'), encoding='utf-8'))['units'].items()}
def unit(i):
    im = Image.open(os.path.join(G, 'data', 'units', i + '.png')).convert('RGBA')
    return ImageOps.mirror(im) if MIR.get(i) else im
def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)

P = dict(panel='#17262b', surf='#223439', gold='#ad9660', hgold='#d6be86', text='#ece7da', mute='#9aa49b', shadow='#0d1618',
         red='#ff8f86', green='#6fbf73')   # C1 (set 326) · one lighter red (set 327)
TRIBE = {'WN': ('fiend', '#b8507e'), 'SF': ('bolt', '#c9a13e'), 'HL': ('steel', '#8a949c'), 'PL': ('fire', '#c4643c'), 'WY': ('wind', '#3f9a8c'), 'PT': ('spirit', '#7d78b8')}

# ---------------- layers: one RGBA per element id (2x), so each can be measured alone on #ff00ff ----------------
class Canvas:
    def __init__(self): self.layers = {}; self.order = []; self.sprites = []; self.rects = {}
    def L(self, eid):
        if eid not in self.layers:
            self.layers[eid] = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0)); self.order.append(eid)
        return self.layers[eid]
    def D(self, eid): return ImageDraw.Draw(self.L(eid))
    def rect(self, eid, x0, y0, x1, y1): self.rects[eid] = [x0, y0, x1, y1]   # bu, spec target
def px(v): return v * s * SS

def nine(cv, eid, tex, x0, y0, x1, y1, margin, corner_bu, mod=None):
    """9-slice at the visible rect (bu). corner_bu = margin_px × corner_scale (nine_frame.gd), clamped to half the box."""
    c = min(corner_bu, (x1 - x0) / 2, (y1 - y0) / 2)
    X0, Y0, X1, Y1, C = px(x0), px(y0), px(x1), px(y1), px(c)
    tw, th = tex.size; m = margin
    xs_s = [0, m, tw - m, tw]; ys_s = [0, m, th - m, th]
    xs_d = [X0, X0 + C, X1 - C, X1]; ys_d = [Y0, Y0 + C, Y1 - C, Y1]
    lay = cv.L(eid)
    for i in range(3):
        for j in range(3):
            sw, sh = xs_s[i + 1] - xs_s[i], ys_s[j + 1] - ys_s[j]
            dx0, dx1, dy0, dy1 = round(xs_d[i]), round(xs_d[i + 1]), round(ys_d[j]), round(ys_d[j + 1])
            if sw <= 0 or sh <= 0 or dx1 <= dx0 or dy1 <= dy0: continue
            piece = tex.crop((xs_s[i], ys_s[j], xs_s[i + 1], ys_s[j + 1])).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS)
            if mod: piece = mod(piece)
            lay.alpha_composite(piece, (dx0, dy0))

def three(cv, eid, tex, x0, y0, x1, y1, cap_frac):
    """horizontal 3-slice; caps keep aspect (cap_frac of the source width)."""
    X0, Y0, X1, Y1 = round(px(x0)), round(px(y0)), round(px(x1)), round(px(y1))
    tw, th = tex.size; cs = round(tw * cap_frac); h = Y1 - Y0; cd = round(cs * h / th)
    lay = cv.L(eid)
    for sx0, sx1, dx0, dx1 in ((0, cs, X0, X0 + cd), (cs, tw - cs, X0 + cd, X1 - cd), (tw - cs, tw, X1 - cd, X1)):
        lay.alpha_composite(tex.crop((sx0, 0, sx1, th)).resize((dx1 - dx0, h), Image.LANCZOS), (dx0, Y0))

def ink_text(cv, eid, s_, f, col, x, cy, align='l'):
    """text placed by its visible ink: vertical ink centre = cy; x = ink left / centre / right (bu)."""
    d = cv.D(eid); bb = d.textbbox((0, 0), s_, font=f, anchor='la')
    w_, h_ = bb[2] - bb[0], bb[3] - bb[1]
    X = px(x) - (0 if align == 'l' else w_ / 2 if align == 'c' else w_) - bb[0]
    Y = px(cy) - h_ / 2 - bb[1]
    d.text((X, Y), s_, font=f, fill=hx(col) if isinstance(col, str) else col, anchor='la')
    return w_ / (s * SS)   # ink width in bu

def ink_w(s_, f):
    bb = ImageDraw.Draw(Image.new('L', (4, 4))).textbbox((0, 0), s_, font=f, anchor='la'); return (bb[2] - bb[0]) / (s * SS)

def icon(cv, eid, img, x0, y0, w, h):
    im = img.crop(img.getbbox()); k = min(px(w) / im.width, px(h) / im.height)
    im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
    cv.L(eid).alpha_composite(im, (round(px(x0) + (px(w) - im.width) / 2), round(px(y0) + (px(h) - im.height) / 2)))

def paste_px(lay, img, bw, bh, cx, by):
    """pixel sprite, nearest, fitted into bw×bh bu, bottom-centred at (cx, by) bu — on a 2x layer."""
    im = img.crop(img.getbbox()); k = min(px(bw) / im.width, px(bh) / im.height)
    nw, nh = max(1, round(im.width * k)), max(1, round(im.height * k))
    lay.alpha_composite(im.resize((nw, nh), Image.NEAREST), (round(px(cx) - nw / 2), round(px(by) - nh)))

def tint(img, col):
    a = img.split()[3]; c = hx(col)
    g = ImageOps.grayscale(img.convert('RGB'))
    out = ImageOps.colorize(g, black=tuple(int(v * 0.55) for v in c[:3]), white=c[:3]).convert('RGBA'); out.putalpha(a); return out

def white_key(region):
    im = ORIG.crop(region).convert('RGB'); pxl = im.load(); w, h = im.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b = pxl[x, y]; mx, mn = max(r, g, b), min(r, g, b)
            if mx > 205 and mx - mn < 40: po[x, y] = (255, 255, 255, 255)
    return out
def swords():
    im = ORIG.crop((1622, 912, 1716, 1004)).convert('RGB'); pxl = im.load(); w, h = im.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0)); po = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b = pxl[x, y]
            if not (b > r + 25 and b >= g - 5): po[x, y] = (r, g, b, 255)
    return out
BOOK = white_key((1238, 342, 1298, 390)); SKULL = white_key((1340, 338, 1395, 392)); NOTE = white_key((1516, 340, 1566, 390)); SWORDS = swords()

def cut_poly(x0, y0, x1, y1, c):   # cut TL + BR (owner default), bu → 2x px
    return [(px(x0 + c), px(y0)), (px(x1), px(y0)), (px(x1), px(y1 - c)), (px(x1 - c), px(y1)), (px(x0), px(y1)), (px(x0), px(y0 + c))]

def star(d, cx, cy, ro, col):   # bu
    ri = ro * 0.42
    d.polygon([(px(cx + (ro if j % 2 == 0 else ri) * math.sin(j * math.pi / 5)), px(cy - (ro if j % 2 == 0 else ri) * math.cos(j * math.pi / 5))) for j in range(10)], fill=hx(col))

# ---- MOCK pieces (owner C1: drawn in PIL until the §17 painted pieces exist) ----
def mock_ring(cv, eid, x0, y0, x1, y1, col):        # ASSET-4: stroke 1.1 bu, corner 8 bu, cut TL/BR
    cv.D(eid).polygon(cut_poly(x0, y0, x1, y1, 8), outline=hx(col), width=round(px(1.1)))
def mock_badge(cv, eid, cx, cy):                     # ASSET-5: 12×12 bu star + up arrow on a dark disc
    d = cv.D(eid); r = 6
    d.ellipse([px(cx - r), px(cy - r), px(cx + r), px(cy + r)], fill=hx(P['shadow']), outline=hx(P['hgold']), width=round(px(0.8)))
    star(d, cx - 1.4, cy + 0.6, 3.6, P['hgold'])
    d.polygon([(px(cx + 3.4), px(cy - 4.2)), (px(cx + 5.4), px(cy - 1.4)), (px(cx + 4.1), px(cy - 1.4)), (px(cx + 4.1), px(cy + 3)),
               (px(cx + 2.7), px(cy + 3)), (px(cx + 2.7), px(cy - 1.4)), (px(cx + 1.4), px(cy - 1.4))], fill=hx(P['text']))
def mock_latch(cv, eid, x0, y0, w, h):                # ASSET-1: closed padlock latch, 9×10 bu default
    d = cv.D(eid); bw = w; bh = h * 0.58
    d.rectangle([px(x0 + w * 0.22), px(y0), px(x0 + w * 0.78), px(y0 + h * 0.5)], fill=hx(P['gold']))
    d.rectangle([px(x0 + w * 0.38), px(y0 + h * 0.16), px(x0 + w * 0.62), px(y0 + h * 0.5)], fill=hx(P['shadow']))
    d.rectangle([px(x0), px(y0 + h - bh), px(x0 + bw), px(y0 + h)], fill=hx(P['hgold']))
    d.rectangle([px(x0), px(y0 + h - bh * 0.35), px(x0 + bw), px(y0 + h)], fill=hx(P['gold']))
    d.rectangle([px(x0 + w * 0.44), px(y0 + h - bh * 0.72), px(x0 + w * 0.56), px(y0 + h - bh * 0.25)], fill=hx(P['shadow']))
def coin_empty():                                     # ASSET-2: coin.png outline, hollow centre
    c = ui('coin'); a = c.split()[3]; w, h = c.size
    m = Image.new('L', c.size, 0); ImageDraw.Draw(m).ellipse([w * 0.24, h * 0.24, w * 0.76, h * 0.76], fill=255)
    a = Image.composite(Image.new('L', c.size, 0), a, m); c = ImageEnhance.Color(c).enhance(0.25); c.putalpha(a); return c
def divider(cv, eid, x0, y0, x1, y1):                 # ASSET-7: 1 bu painted strip (mock = flat fill)
    cv.D(eid).rectangle([px(x0), px(y0), px(x1) - 1, px(y1) - 1], fill=hx(P['gold'], 150))

def render(latch='V1', legend='V1', lift=False, dropok=False):
    cv = Canvas(); plate = ui('plate')
    # ================= E1 shop plate =================
    x0, x1 = CL - 370, CL + 370
    cv.rect('E1', x0, 12, x1, 104); nine(cv, 'E1', plate, x0, 12, x1, 104, 80, 80 * 0.26)
    coin = ui('coin')
    # E3a gold row y 17…31
    E3L, E3R = CL - 365, CL - 163
    icon(cv, 'E3a', coin, E3L, 17, 14, 14)
    ink_text(cv, 'E3a', '2', font(MITR, 15), P['text'], E3L + 18, 24)
    ink_text(cv, 'E3a', 'รอบหน้า +25', font(MITRM, 12), P['mute'], E3R, 24, 'r')
    # E3b reroll y 35…57 · E3c lock y 63…85 (3-slice, inner pad 8 = A2, assumed)
    for eid, tex, y0_, lab in (('E3b', 'btn_reroll', 35, 'สุ่มใหม่'), ('E3c', 'btn_lock', 63, 'ล็อก')):
        cv.rect(eid, E3L, y0_, E3R, y0_ + 22); three(cv, eid, ui(tex), E3L, y0_, E3R, y0_ + 22, 0.12)
        cy = y0_ + 11; wl = ink_text(cv, eid, lab, font(MITR, 15), P['text'], E3L + 8, cy)
        if eid == 'E3b':
            icon(cv, eid, coin, E3L + 8 + wl + 6, cy - 5, 10, 10)
            ink_text(cv, eid, '1', font(MITR, 14), P['text'], E3L + 8 + wl + 6 + 10 + 3, cy)
            icon(cv, eid, tint(ui('icon_reroll'), P['hgold']), E3R - 8 - 14, cy - 7, 14, 14)
        else:
            icon(cv, eid, tint(ui('icon_lock_open'), P['hgold']), E3R - 8 - 14, cy - 7, 14, 14)
    # E3d Lv + odds y 89…99 (centre 94); Lv slot = width "Lv.88", 5 slots = gem 9 + "100%"; slots spread evenly over 202 (spacing not in spec)
    fo = font(PLEX, 9); lvw = ink_w('Lv.88', fo); pw = ink_w('100%', fo); slot = 9 + 2 + pw
    gap = (202 - lvw - 5 * slot) / 5
    ink_text(cv, 'E3d', 'Lv.12', fo, P['mute'], E3L, 94)
    gx = E3L + lvw + gap
    for gname, pct in (('gem_mute', '10%'), ('gem_r-unc', '20%'), ('gem_r-rare', '40%'), ('gem_r-epic', '25%'), ('gem_r-legend', '5%')):
        icon(cv, 'E3d', ImageEnhance.Color(ui(gname)).enhance(0.6), gx, 89.5, 9, 9)
        ink_text(cv, 'E3d', pct, fo, P['text'], gx + 11, 94); gx += slot + gap
    cv.rect('E3d_tap', E3L, 85, E3R, 104)
    # E3e gutter divider x CL−151, y 23…93
    cv.rect('E3e', CL - 151, 23, CL - 150, 93); divider(cv, 'E3e', CL - 151, 23, CL - 150, 93)
    # ================= E4 cards (k 0…4) =================
    cards = [None, None, ('WN-2', 'Bhameleon', 1, 'mute', 'normal'), ('SF-2', 'Fhock', 2, 'r-unc', 'locked'), ('WN-2', 'Bhameleon', 3, 'r-rare', 'poor')]
    for k, c in enumerate(cards):
        cx0 = CL - 139 + 102 * k; cy0 = 17; cx1, cy1 = cx0 + 96, cy0 + 82; eid = f'E4.{k}'
        cv.rect(eid, cx0, cy0, cx1, cy1)
        if c is None:   # E5 bought slot = bench_socket 9-slice at card rect (ASSET-3)
            nine(cv, eid, ui('bench_socket'), cx0, cy0, cx1, cy1, 34, 34 * 0.24); continue
        uid, name, price, rar, state = c; tribe, tcol = TRIBE[uid[:2]]
        def dim(p): p = ImageEnhance.Color(p).enhance(0.45); return ImageEnhance.Brightness(p).enhance(0.62)
        nine(cv, eid, ui('card_body_' + tribe), cx0, cy0, cx1, cy1, 30, 30 * 0.1365, dim)
        # picture x 24 %…w−5, y 20…h−14.7: fit, feet at box bottom — drawn on the card layer UNDER pills/frame
        bx0, bx1, by0, by1 = cx0 + 96 * 0.24, cx1 - 5, cy0 + 20, cy1 - 14.7
        paste_px(cv.L(eid), unit(uid), bx1 - bx0, by1 - by0, (bx0 + bx1) / 2, by1)
        hp, atk = {'WN-2': ('120', '4'), 'SF-2': ('100', '2')}[uid]
        for j, (st, v) in enumerate((('hp', hp), ('atk', atk))):                                      # pills x 8.5…34.5 from y 24.5; h 12, pitch 14 (not in spec)
            py0 = cy0 + 24.5 + 14 * j
            three(cv, eid, ui(f'pill_fr_{st}_{rar}'), cx0 + 8.5, py0, cx0 + 34.5, py0 + 12, 0.42)
            ink_text(cv, eid, v, font(PLEX, 10), '#f3efe4', cx0 + 24, py0 + 6, 'c')
        nine(cv, eid, ui('card_frame_' + rar), cx0, cy0, cx1, cy1, 30, 30 * 0.1365)
        d = cv.D(eid)
        d.rectangle([px(cx0 + 1.5), px(cy0 + 1.5), px(cx1 - 1.5) - 1, px(cy0 + 16.6)], fill=hx(P['panel'], 240))  # square name bar (inside the frame line)
        icon(cv, eid, ui('badge_coin_' + tribe), cx0 + 5, cy0 + 4, 11.7, 11.7)                        # tribe coin 11.7 at 5,4
        # name slot x 20…w−21.5 = 54.5 bu; §13 overflow: shrink to 9 bu, then ellipsis
        nb = 11.0
        while nb > 9 and ink_w(name, font(MITRM, nb)) > 54.5: nb -= 0.5
        nm = name
        while ink_w(nm, font(MITRM, nb)) > 54.5 and len(nm) > 2: nm = nm[:-2] + '…'
        ink_text(cv, eid, nm, font(MITRM, nb), P['text'], cx0 + 20, cy0 + 8.3)
        poor = state == 'poor'
        icon(cv, eid, coin_empty() if poor else coin, cx1 - 17.5, cy0 + 2.8, 11, 11)                     # coin right −17.5…−6.5
        ink_text(cv, eid, str(price), font(PLEX, 9), P['red'] if poor else P['text'], cx1 - 2.5, cy0 + 8.3, 'r')
        if state == 'locked':
            if latch == 'V1': mock_latch(cv, eid + 'L', cx1 - 14, cy0 + 18, 9, 10); cv.rect('E4L', cx1 - 14, cy0 + 18, cx1 - 5, cy0 + 28)
            elif latch == 'V2': mock_latch(cv, eid + 'L', cx1 - 17, cy0 + 18, 12, 13); cv.rect('E4L', cx1 - 17, cy0 + 18, cx1 - 5, cy0 + 31)
            else: mock_latch(cv, eid + 'L', cx0 + 5, cy1 - 15, 9, 10); cv.rect('E4L', cx0 + 5, cy1 - 15, cx0 + 14, cy1 - 5)
    # ================= E8 toast (dark chip, centred CL, y 110…130, width = text + 16) =================
    msg = 'ม้านั่งเต็ม — ขายตัวก่อน'; fm = font(MITRM, 13); tw = min(ink_w(msg, fm) + 16, 500)
    cv.rect('E8', CL - tw / 2, 110, CL + tw / 2, 130); nine(cv, 'E8', plate, CL - tw / 2, 110, CL + tw / 2, 130, 80, 80 * 0.08)
    ink_text(cv, 'E8', msg, fm, P['text'], CL, 120, 'c')
    # ================= E9 info plate (3 × 37 cells) / R-3 V2 = 4th cell "?" =================
    ncell = 3 if legend == 'V1' else 4
    e9x0 = CL + 370 - 37 * ncell
    cv.rect('E9', e9x0, 110, CL + 370, 130); nine(cv, 'E9', plate, e9x0, 110, CL + 370, 130, 80, 80 * 0.08)
    fi = font(MITR, 10)
    cells = [(BOOK, '1'), (SKULL, '100%'), (NOTE, None)] + ([(None, '?')] if ncell == 4 else [])
    for j, (ic, t) in enumerate(cells):
        c0 = e9x0 + 37 * j
        if j: divider(cv, 'E9', c0, 114, c0 + 1, 126)
        if ic is not None and t:
            tw_ = ink_w(t, fi); gw = 11 + 2 + tw_; gx0 = c0 + (37 - gw) / 2
            icon(cv, 'E9', tint(ic, P['hgold']), gx0, 114.5, 11, 11); ink_text(cv, 'E9', t, fi, P['text'], gx0 + 13, 120)
        elif ic is not None:
            icon(cv, 'E9', tint(ic, P['hgold']), c0 + 13, 114.5, 11, 11)
        else:
            ink_text(cv, 'E9', '?', font(MITR, 13), P['hgold'], c0 + 18.5, 120, 'c')
    # ================= E10 tribes panel x 12…61, top 116 =================
    rows = [('wind', '#3f9a8c', 2, True), ('fiend', '#b8507e', 2, True), ('steel', '#8a949c', 1, False), ('fire', '#c4643c', 1, False), ('bolt', '#c9a13e', 1, False), ('spirit', '#7d78b8', 1, False)]
    hgt = 10 + len(rows) * 26 - 6 + 7
    cv.rect('E10', 12, 116, 61, 116 + hgt); nine(cv, 'E10', plate, 12, 116, 61, 116 + hgt, 80, 80 * 0.26)
    d = cv.D('E10'); extra = 0
    for k, (tr, col, n, on) in enumerate(rows):
        if k == 2:
            ry = 121 + 26 * 2 - 6 + 3    # 3 below last active row
            divider(cv, 'E10', 17, ry, 56, ry + 1); extra = 7
        ty = 121 + 26 * k + extra
        cv.rect(f'E10a.{k}', 17, ty, 56, ty + 20)
        d.ellipse([px(18), px(ty + 1), px(36), px(ty + 19)], fill=hx(col if on else '#4a5552'))
        g = ui('glyph_' + tr); g = g if on else tint(g, '#9aa49b')
        icon(cv, 'E10', g, 21, ty + 4, 12, 12)
        ink_text(cv, 'E10', str(n), font(MITR, 14), P['text'] if on else P['mute'], 46.5, ty + 10, 'c')
    # ================= E11 bench tray + sockets =================
    tx0, tx1 = CL - 154.5, CL + 154.5
    cv.rect('E11', tx0, 403, tx1, 468); nine(cv, 'E11', ui('bench_tray'), tx0, 403, tx1, 468, 64, 64 * 0.139)
    bench = [('WN-6', 1), ('HL-3', 1), ('HL-8', 2), ('PL-5', 1), ('SF-3', 1)]
    for k, (uid, lv) in enumerate(bench):
        sx = CL - 149.5 + 61 * k; eid = f'E11a.{k}'
        cv.rect(eid, sx, 408, sx + 55, 463); nine(cv, eid, ui('bench_socket'), sx, 408, sx + 55, 463, 34, 34 * 0.24)
        up = 2 if (lift and k == 0) else 0
        cv.sprites.append((unit(uid), 45, 41, sx + 27.5, 463 - 13 - up, 1))
        sd = cv.D(f'E11c.{k}'); n = lv
        for j in range(n): star(sd, sx + 27.5 + (j - (n - 1) / 2) * 9, 455, 4.5, P['hgold'])
        cv.rect(f'E11c.{k}', sx + 27.5 - 4.5 * n, 450.5, sx + 27.5 + 4.5 * n, 459.5)
        if k == 0: mock_ring(cv, 'E11d.0', sx - 1, 407, sx + 56, 464, P['hgold']); cv.rect('E11d.0', sx - 1, 407, sx + 56, 464)
        if k == 2:
            mock_ring(cv, 'E11d.2', sx - 1, 407, sx + 56, 464, P['hgold']); cv.rect('E11d.2', sx - 1, 407, sx + 56, 464)
            mock_badge(cv, 'E11d.2b', sx + 27.5, 407); cv.rect('E11d.2b', sx + 21.5, 401, sx + 33.5, 413)
        if k == 1 and dropok: mock_ring(cv, 'E11d.1', sx - 1, 407, sx + 56, 464, P['green'])
    # ================= E12 round box x 12…201, y 438…468 =================
    cv.rect('E12', 12, 438, 201, 468); nine(cv, 'E12', plate, 12, 438, 201, 468, 80, 80 * 0.26)
    fb = font(MITR, 18); x = 20
    x += ink_text(cv, 'E12', 'รอบ 12', fb, P['text'], x, 453) + 6
    divider(cv, 'E12', x, 442.5, x + 1, 463.5); x += 1 + 6
    icon(cv, 'E12', tint(ui('icon_trophy'), P['hgold']), x, 446, 16, 14); x += 16 + 3
    x += ink_text(cv, 'E12', '7/10', fb, P['text'], x, 453) + 8
    icon(cv, 'E12', tint(ui('icon_heart'), '#c9686c'), x, 446, 16, 14); x += 16 + 3
    ink_text(cv, 'E12', '5', fb, P['text'], x, 453)
    # ================= E13 Fight x W_L−164…W_L−12, y 420…468 =================
    fx0, fx1 = WL - 164, WL - 12
    cv.rect('E13', fx0, 420, fx1, 468); three(cv, 'E13', ui('fight_btn'), fx0, 420, fx1, 468, 0.27)
    icon(cv, 'E13', SWORDS, fx0 + 14, 429, 34, 30)
    ink_text(cv, 'E13', 'เริ่มสู้', font(MITR, 18), '#f4f1e8', (fx0 + 48 + fx1 - 10) / 2, 444, 'c')
    return cv

def compose(cv, base):
    out = base.copy()
    for eid in cv.order: out.alpha_composite(cv.layers[eid].resize((W, H), Image.LANCZOS))
    for img, bw, bh, cx, by, integ in cv.sprites:
        im = img.crop(img.getbbox()); k = min(bw * s / im.width, bh * s / im.height)
        nw, nh = max(1, round(im.width * k)), max(1, round(im.height * k))
        out.alpha_composite(im.resize((nw, nh), Image.NEAREST), (round(cx * s - nw / 2), round(by * s - nh)))
    return out

def overlay(img, cv):
    o = img.copy(); d = ImageDraw.Draw(o); lf = ImageFont.truetype(os.path.join(FD, MITR), 18)
    lines = {'TL': ('h', 12, '#00e5ff'), 'SB': ('h', 104, '#ffd400'), 'BL': ('h', 468, '#00e5ff'), 'EL': ('v', 12, '#ff4fd8'), 'ER': ('v', WL - 12, '#ff4fd8'), 'CL': ('v', CL, '#7CFF4F')}
    for nm, (k, v, col) in lines.items():
        p = v * s
        if k == 'h': d.line([(0, p), (W, p)], fill=col, width=2); d.text((W - 60 if nm != 'SB' else 4, p + 2), nm, font=lf, fill=col)
        else: d.line([(p, 0), (p, H)], fill=col, width=2); d.text((p + 4, 300 if nm != 'CL' else 330), nm, font=lf, fill=col)
    sf = ImageFont.truetype(os.path.join(FD, MITR), 14)
    for eid, (x0, y0, x1, y1) in cv.rects.items():
        if eid.startswith('E10a') or eid.startswith('E11c'): col = '#ffffff'
        else: col = '#ff3b3b'
        d.rectangle([x0 * s, y0 * s, x1 * s - 1, y1 * s - 1], outline=col, width=1)
        d.text((x0 * s + 2, y0 * s + 1), eid, font=sf, fill=col)
    return o

if __name__ == '__main__':
    cv = render()
    main = compose(cv, BG); main.convert('RGB').save(os.path.join(OUT, 'R1-main.png'))
    overlay(main, cv).convert('RGB').save(os.path.join(OUT, 'R1-overlay.png'))
    # debug: every element alone on #ff00ff (spec §14.0) → measure script
    dbg = os.path.join(OUT, 'layers'); os.makedirs(dbg, exist_ok=True)
    mag = Image.new('RGBA', (W, H), (255, 0, 255, 255))
    for eid in cv.order:
        im = mag.copy(); im.alpha_composite(cv.layers[eid].resize((W, H), Image.LANCZOS)); im.convert('RGB').save(os.path.join(dbg, eid + '.png'))
    json.dump({'s': s, 'WL': WL, 'CL': CL, 'rects': cv.rects}, open(os.path.join(OUT, 'rects.json'), 'w'), indent=1)
    # ---- variant sheets ----
    tf = ImageFont.truetype(os.path.join(FD, MITR), 30)
    def sheet(items, name, zoom):
        cw = max(c.width for _, c in items) * zoom; ch = max(c.height for _, c in items) * zoom
        sh = Image.new('RGB', (len(items) * (cw + 30) + 30, ch + 90 + max(c.height for _, c in items) + 30), (28, 30, 32)); sd = ImageDraw.Draw(sh)
        for i, (lab, c) in enumerate(items):
            x = 30 + i * (cw + 30); sd.text((x, 16), lab, font=tf, fill=(255, 230, 150))
            sh.paste(c.resize((c.width * zoom, c.height * zoom), Image.NEAREST), (x, 64))
            sh.paste(c, (x, 64 + ch + 16))   # real size under it
        sh.save(os.path.join(OUT, name))
    c3 = lambda im: im.crop((round((CL - 139 + 306) * s) - 6, round(17 * s) - 6, round((CL - 139 + 402) * s) + 6, round(99 * s) + 6))
    sheet([('R-1 V1 ตามสเปก 9×10 ขวาบน', c3(compose(render(latch='V1'), BG).convert('RGB'))),
           ('V2 ใหญ่ขึ้น 12×13 ขวาบน', c3(compose(render(latch='V2'), BG).convert('RGB'))),
           ('V3 9×10 ซ้ายล่าง', c3(compose(render(latch='V3'), BG).convert('RGB')))], 'R1-v-latch.png', 3)
    e9 = lambda im: im.crop((round((CL + 222) * s) - 10, round(104 * s), round((CL + 370) * s) + 10, round(136 * s)))
    sheet([('R-3 V1 ใส่ "?" ในเมนู (3 ช่อง)', e9(compose(render(legend='V1'), BG).convert('RGB'))),
           ('V2 ช่องที่ 4 "?"', e9(compose(render(legend='V2'), BG).convert('RGB')))], 'R1-v-legend.png', 3)
    bz = lambda im: im.crop((round((CL - 154.5) * s) - 6, round(396 * s), round((CL - 154.5 + 128) * s), round(468 * s) + 6))
    sheet([('R-4 V1 ไม่ยก (ทอง=เลือก เขียว=วางได้)', bz(compose(render(dropok=True), BG).convert('RGB'))),
           ('V2 ตัวที่เลือกยกขึ้น 2 bu', bz(compose(render(dropok=True, lift=True), BG).convert('RGB')))], 'R1-v-lift.png', 2)
    print('ok', s, WL, CL)
