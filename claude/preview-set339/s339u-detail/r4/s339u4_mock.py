# s339u-detail r4b (9 Dec) — PIL mock of the card detail panel, OUTSIDE only (owner: design outside first, no Godot runs).
# V1 = shop-size card top-left + info right · V2 = card x1.25 centred + one info line under it · V3 = the panel IS one big card
# (picture box full width + name band + coin, chips on the picture), all on the A1 P6 fill + D4 card metal frame (frame_noband).
# Parts: card crops from the r4 Godot probe shots (parts only, owner B1) · scene behind the panel from the closed shot ·
# fonts / plates / colours = r3 + r4 probe values (s339u3_panel.gd, s339u4_panel.gd). F1: HUD hidden (probe base) + "ไม่มีสกิล" centred.
# Run: python s339u4_mock.py <out dir> [res ...]
import sys, os, re, json, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

SCR = "D:/GitHub/automon-scratch/s342h"
G = SCR + "/g/data"
PROBE = SCR + "/out_s339u4"
CLOSED = SCR + "/out_s339u2/k%s_0_closed.png"
OUT = sys.argv[1] if len(sys.argv) > 1 else "."
RESL = sys.argv[2:] or ["1920", "1600"]
SS = 4
RES = {"1920": dict(wh=(1920, 1061), key="1920x1061", panel=(595.559631347656, 120.0, 807.079956054688, 372.800598144531)),
       "1600": dict(wh=(1600, 900), key="1600x900", panel=(587.372619628906, 120.0, 800.079956054688, 372.800598144531))}

def hexc(h, a=1.0):
    h = h.lstrip("#"); return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)] + [a]
def lighten(c, k): return [x + (1 - x) * k for x in c[:3]] + [c[3]]
def darken(c, k): return [x * (1 - k) for x in c[:3]] + [c[3]]
def wa(c, a): return list(c[:3]) + [a]
INK = hexc("#e8eef2"); MUTE = hexc("#c9d3da", .98); DIM = hexc("#c9d3da", .62); OUTL = [.04, .05, .07, .8]
P6_FILL = hexc("#16283a"); P6_ON = hexc("#24425a"); P6_EDGE = hexc("#e6dcc0")
OWN = [.30, .56, .95, 1]; FOE = [.92, .30, .34, 1]
ACC = hexc("#8cc0de"); GOLD = hexc("#f0c860")
RAR = {"ธรรมดา": ("mute", None), "หายาก": ("r-rare", hexc("#7fb2f0")), "ตำนาน": ("r-legend", hexc("#f0c860"))}
FONTF = {False: G + "/fonts/IBMPlexSansThai-Regular.ttf", True: G + "/fonts/IBMPlexSansThai-SemiBold.ttf"}
LAB = json.load(open(G + "/labels.json", encoding="utf-8"))["skills"]
# id, card name, rarity, tribe, tribe file, row hint, cd s, shop, shown Lv, price/paid, probe shot tag
CH = [("PL-1", "Firasheep", "ธรรมดา", "เพลิงเผา", "fire", "กลาง + หลัง", "6.5", True, 1, 3, "1_shop_PL1"),
      ("WY-2", "Pangofan", "ธรรมดา", "วายุ", "wind", "หน้า", "6", False, 1, 3, "2_owned_WY2"),
      ("PT-6", "Anglerer", "หายาก", "ภูติ", "spirit", "หลัง", "5", True, 1, 7, "3_tallest_PT6"),
      ("WN-8", "Mantimmor", "ตำนาน", "อสูร", "fiend", "หลัง", "6", True, 2, 15, "4_WN8_lv2"),
      ("HL-1", "Steerhino", "ธรรมดา", "เหล็กกล้า", "steel", "หน้า", "6", True, 1, 3, "5_noskill")]
# Thai word list for line breaks (Godot breaks Thai by words; PIL cannot) — only the words in these 5 skills
WORDS = sorted("เมื่อ ตี โดน เพื่อน สุ่ม ตัว เผ่า เดียวกัน เป้าหมาย อีก ฮิต ไม่ รวม ชนิด ศัตรู แถว กลาง เลน ดาเมจ ล้ม เอง ได้ พลัง โจมตี ฟื้น ของ ที่ นั้น ทำ ดูด เลือด ช็อต แตก".split(), key=len, reverse=True)

class P:   # one panel drawn in UI units on a local RGBA layer (screen px, origin ox, oy)
    def __init__(s, sc, rect, base):
        s.s = sc; s.x0, s.y0, x1, y1 = rect; s.w = x1 - s.x0; s.h = y1 - s.y0
        s.ox = int(s.x0 * sc) - 12; s.oy = int(s.y0 * sc) - 12
        s.lw = int(s.w * sc) + 26; s.LH = int(s.h * sc) + 26
        s.img = base.crop((s.ox, s.oy, s.ox + s.lw, s.oy + s.LH)).convert("RGBA")
        s.fc = {}
    def px(s, x, y): return ((s.x0 + x) * s.s - s.ox, (s.y0 + y) * s.s - s.oy)
    def font(s, fs, b):
        k = (round(fs * s.s, 2), b)
        if k not in s.fc: s.fc[k] = ImageFont.truetype(FONTF[b], fs * s.s, layout_engine=ImageFont.Layout.RAQM)
        return s.fc[k]
    def lh(s, fs, b=False):   # Godot: ascent / descent rounded up in UI font px (IBM Plex Sans Thai hhea 1116 / 534 per 1000)
        return math.ceil(fs * 1.116 - 1e-6) + math.ceil(fs * 0.534 - 1e-6)
    def tw(s, t, fs, b=False): return s.font(fs, b).getlength(t) / s.s
    def mask_poly(s, pts, width=None):
        m = Image.new("L", (s.lw * SS, s.LH * SS)); d = ImageDraw.Draw(m)
        q = [tuple(v * SS for v in s.px(*p)) for p in pts]
        if width is None: d.polygon(q, fill=255)
        else: d.line(q + [q[0]], fill=255, width=max(1, round(width * s.s * SS)), joint="curve")
        return np.asarray(m.resize((s.lw, s.LH), Image.BOX)).astype(np.float32) / 255
    def comp(s, rgba, mask):   # rgba: HxWx4 float 0..1 colour field (or 4-list), mask HxW
        if not isinstance(rgba, np.ndarray): rgba = np.broadcast_to(np.array(rgba, np.float32), (s.LH, s.lw, 4))
        a = rgba[..., 3] * mask
        src = np.asarray(s.img).astype(np.float32) / 255
        out = src.copy()
        out[..., :3] = src[..., :3] * (1 - a[..., None]) + rgba[..., :3] * a[..., None]
        out[..., 3] = 1
        s.img = Image.fromarray((out * 255 + .5).astype(np.uint8), "RGBA")
    def vgrad(s, y0, y1, fn):   # vertical gradient: colour = fn(t), t 0..1 over UI y0..y1
        ys = (np.arange(s.LH) + s.oy + .5) / s.s - s.y0
        t = np.clip((ys - y0) / max(1e-3, y1 - y0), 0, 1)
        col = np.array([fn(v) for v in np.linspace(0, 1, 64)], np.float32)[np.clip((t * 63).round().astype(int), 0, 63)]
        return np.broadcast_to(col[:, None, :], (s.LH, s.lw, 4)).copy()
    def paste(s, im, x, y):   # RGBA image at UI pos (screen px already)
        L = Image.new("RGBA", s.img.size); L.paste(im, (round(s.px(x, y)[0]), round(s.px(x, y)[1])))
        s.img = Image.alpha_composite(s.img, L)
    def text(s, t, x, y, fs, col, b=False, ol=3, ocol=None):
        f = s.font(fs, b); a = math.ceil(fs * 1.116 - 1e-6) * s.s
        L = Image.new("RGBA", s.img.size); d = ImageDraw.Draw(L)
        oc = ocol or wa(OUTL, OUTL[3] * col[3])
        X, Y = s.px(x, y)
        d.text((X, Y + a), t, font=f, anchor="ls", fill=tuple(int(v * 255) for v in col),
               stroke_width=max(1, round(ol * s.s / 4)), stroke_fill=tuple(int(v * 255) for v in oc))
        s.img = Image.alpha_composite(s.img, L)

def cut(x, y, w, h, k): return [(x + k, y), (x + w, y), (x + w, y + h - k), (x + w - k, y + h), (x, y + h), (x, y + k)]

def fill_p6(p):   # A1 P6 fill (lit top → dark bottom), no drawn edge — D4 frame on top
    r = (1, 1, p.w - 2, p.h - 2)
    f = wa(P6_FILL, .84)
    p.comp(p.vgrad(r[1], r[1] + r[3], lambda t: darken(lighten(f, .16 * (1 - t)), .18 * t)), p.mask_poly(cut(*r, 5)))

def p6(p, x, y, w, h, on, k):
    r = (x + 1, y + 1, w - 2, h - 2)
    f = wa(P6_ON, .90) if on else wa(P6_FILL, .84)
    p.comp(p.vgrad(r[1], r[1] + r[3], lambda t: darken(lighten(f, .16 * (1 - t)), .18 * t)), p.mask_poly(cut(*r, k)))
    p.comp([.05, .05, .06, .85], p.mask_poly(cut(r[0] - 1, r[1] - 1, r[2] + 2, r[3] + 2, k + 1), 1.0))
    p.comp(wa(P6_EDGE, .83 if on else .45), p.mask_poly(cut(*r, k), 1.0))

def inner(p, x, y, w, h):
    q = cut(x, y, w, h, 3)
    p.comp([.03, .05, .08, .42], p.mask_poly(q)); p.comp(wa(P6_EDGE, .14), p.mask_poly(q, 1.0))

def btn(p, x, y, w, h, tint):
    r = (x + 1, y + 1, w - 2, h - 2)
    p.comp(p.vgrad(r[1], r[1] + r[3], lambda t: wa(darken(lighten(tint, .18 * (1 - t)), .2 * t), .94)), p.mask_poly(cut(*r, 4)))
    p.comp([.05, .05, .06, .85], p.mask_poly(cut(r[0] - 1, r[1] - 1, r[2] + 2, r[3] + 2, 5), 1.0))
    p.comp(wa(lighten(tint, .45), .9), p.mask_poly(cut(*r, 4), 1.0))

def nine(p, tex, x, y, w, h, m, cs):   # NineFrame stretch: tex margin m px drawn at m*cs UI
    T = Image.open(tex).convert("RGBA"); tw_, th_ = T.size; M = m * cs
    xs = [(0, m, x, M), (m, tw_ - m, x + M, w - 2 * M), (tw_ - m, tw_, x + w - M, M)]
    ys = [(0, m, y, M), (m, th_ - m, y + M, h - 2 * M), (th_ - m, th_, y + h - M, M)]
    L = Image.new("RGBA", p.img.size)
    for sx0, sx1, dx, dw in xs:
        for sy0, sy1, dy, dh in ys:
            X0, Y0 = p.px(dx, dy); X1, Y1 = p.px(dx + dw, dy + dh)
            W_, H_ = round(X1) - round(X0), round(Y1) - round(Y0)
            if W_ > 0 and H_ > 0:
                L.alpha_composite(T.crop((sx0, sy0, sx1, sy1)).resize((W_, H_), Image.LANCZOS), (round(X0), round(Y0)))
    p.img = Image.alpha_composite(p.img, L)

def band3(p, rk, x, y, w, cs):   # card name band (separator + fill), 3-sliced across, + separator again at the bottom
    B = Image.open(G + "/ui_shop/s339u4/band_%s.png" % rk).convert("RGBA")
    Bm = Image.new("RGBA", (B.width, 60 + 11)); Bm.paste(B.crop((0, 0, B.width, 60)), (0, 0)); Bm.paste(B.crop((0, 3, B.width, 14)), (0, 60))
    T = Bm; m = 60; M = m * cs; h = T.height * cs
    L = Image.new("RGBA", p.img.size)
    for sx0, sx1, dx, dw in [(0, m, x, M), (m, T.width - m, x + M, w - 2 * M), (T.width - m, T.width, x + w - M, M)]:
        X0, Y0 = p.px(dx, y); X1, Y1 = p.px(dx + dw, y + h)
        L.alpha_composite(T.crop((sx0, 0, sx1, T.height)).resize((round(X1) - round(X0), round(Y1) - round(Y0)), Image.LANCZOS), (round(X0), round(Y0)))
    p.img = Image.alpha_composite(p.img, L)
    return h

# ---------- skill rich text (r3 _skill_bb: trigger accent bold, numbers gold bold, other-Lv lines faded) ----------
def skill_runs(c, vl):
    g = LAB.get(c[0]) or []
    lines = []
    for gr in g:
        on = gr.get("lv") is None or (vl in gr["lv"])
        t = gr["text"][min(vl - 1, len(gr["text"]) - 1)] if on else gr["text"][0]
        t = t.replace("[", "(").replace("]", ")")
        if not on: lines.append([(t, wa(MUTE, .98 * .45), False)]); continue
        parts = t.split("→", 1); runs = []
        body = parts[-1]
        if len(parts) > 1: runs.append((parts[0] + "→", ACC, True))
        pos = 0
        for m in re.finditer(r"(?<!Lv)(?<![\d–\-.])(\d+(\.\d+)?%?)", body):
            if m.start() > pos: runs.append((body[pos:m.start()], [1, 1, 1, 1], False))
            runs.append((m.group(1), GOLD, True)); pos = m.end()
        if pos < len(body): runs.append((body[pos:], [1, 1, 1, 1], False))
        lines.append(runs)
    return lines

def atoms(runs):   # break into unbreakable atoms: after spaces and between Thai dictionary words
    out = []; cur = []
    def brk():
        nonlocal cur
        if cur: out.append(cur); cur = []
    for t, col, b in runs:
        i = 0
        while i < len(t):
            if t[i] == " ":
                cur.append((" ", col, b)); brk(); i += 1; continue
            w = next((w for w in WORDS if t.startswith(w, i)), None)
            if w:
                if cur and cur[-1][0] != " " and re.match(r"[\u0E00-\u0E7F]", cur[-1][0][-1:] or "x"): brk()
                cur.append((w, col, b)); i += len(w)
                if i < len(t) and re.match(r"[\u0E00-\u0E7F]", t[i]): brk()
                continue
            cur.append((t[i], col, b)); i += 1
    brk()
    return out

def layout_skill(p, lines, fs, width):
    rows = []
    for runs in lines:
        row = []; x = 0.0
        for a in atoms(runs):
            aw = sum(p.tw(t, fs, b) for t, _, b in a)
            aw_ns = sum(p.tw(t, fs, b) for t, _, b in a if t != " ")
            if row and x + aw_ns > width + 0.01:
                rows.append(row); row = []; x = 0.0
                if a == [a[0]] and a[0][0] == " ": continue
            row.append(a); x += aw
        if row: rows.append(row)
    return rows

def draw_skill(p, rows, fs, x, y):
    step = p.lh(fs) - 1
    for i, row in enumerate(rows):
        cx = x
        # merge same-style neighbours so Thai marks shape together
        segs = []
        for a in row:
            for t, col, b in a:
                if segs and segs[-1][1] == col and segs[-1][2] == b: segs[-1][0] += t
                else: segs.append([t, col, b])
        for t, col, b in segs:
            p.text(t.rstrip() if t is segs[-1][0] else t, cx, y + i * step, fs, col, b, ol=2, ocol=OUTL)
            cx += p.tw(t, fs, b)

# ---------- shared lower part: Lv tabs · skill box · buy/sell · footer ----------
def lower(p, c, y, fs_list=(8, 7, 6, 5)):
    IW = p.w - 16; x = 8
    vl = c[8]
    th = p.lh(9, True) + 2
    bh = p.lh(10, True) + 4
    fh = p.lh(8)
    bottom = p.h - 7
    sk_top = y + th + 4
    sk_bot = bottom - fh - 4 - bh - 4
    lines = skill_runs(c, vl)
    used = None; rows = []
    for fs in fs_list:
        rows = layout_skill(p, lines, fs, IW - 10) if lines else []
        need = (len(rows) * p.lh(fs) - max(0, len(rows) - 1)) + 6 if rows else 0
        used = fs
        if need <= sk_bot - sk_top + .5 or not lines: break
    over = (need - (sk_bot - sk_top)) if lines and need > sk_bot - sk_top + .5 else 0
    # tabs
    tw_ = (IW - 6) / 3
    for L in (1, 2, 3):
        on = L == vl
        t = "Lv%d%s" % (L, " (ตอนนี้)" if (not c[7] and L == 1) else "")
        tx = x + (L - 1) * (tw_ + 3)
        p6(p, tx, y, tw_, th, on, 3)
        p.text(t, tx + (tw_ - p.tw(t, 9, on)) / 2, y + 1, 9, INK if on else DIM, on)
    # skill box
    inner(p, x, sk_top, IW, sk_bot - sk_top)
    if rows: draw_skill(p, rows, used, x + 5, sk_top + 3)
    else:
        t = "ไม่มีสกิล"; p.text(t, x + (IW - p.tw(t, 9)) / 2, sk_top + (sk_bot - sk_top - p.lh(9)) / 2, 9, wa(MUTE, .98 * .45))
    # buy / sell
    by = sk_bot + 4
    if c[7]: bt, tint = "ซื้อลงม้านั่ง %d เงิน" % c[9], darken(OWN, .35)
    else: bt, tint = "ขาย ได้คืน %d" % c[9], darken(FOE, .4)
    btn(p, x, by, IW, bh, tint)
    p.text(bt, x + (IW - p.tw(bt, 10, True)) / 2, by + 2, 10, INK, True)
    # footer
    p.text("แตะพื้นที่ว่างเพื่อปิด", x, bottom - fh, 8, DIM)
    p.text("คำศัพท์", x + IW - p.tw("คำศัพท์", 8, True), bottom - fh, 8, ACC, True)
    return used, over

def info_parts(c, sep):   # id rarity · glyph tribe · แถว… · ตีทุก N วิ
    rk, rc = RAR[c[2]]
    a = [(c[0], 8, DIM, True), (" ", 8, DIM, False), (c[2], 8, rc or DIM, True), (sep, 8, DIM, False), ("G", 9, INK, True), (c[3], 9, INK, True)]
    b = [("แถว" + c[5], 8, DIM, False), (sep, 8, DIM, False), ("ตีทุก ", 8, DIM, False), (c[6] + " วิ", 9, INK, True)]
    return a, b

def _pw(p, parts): return sum(13 if t == "G" else p.tw(t, fs, b) for t, fs, col, b in parts)

def info_lines(p, c, w):   # one line if it fits (wide dots, then narrow dots), else two lines
    for sep in ("  ·  ", " · "):
        a, b = info_parts(c, sep)
        if _pw(p, a + [(sep, 8, DIM, False)] + b) <= w: return [a + [(sep, 8, DIM, False)] + b]
    return list(info_parts(c, "  ·  "))

def draw_info(p, c, x, y, w):
    lines = info_lines(p, c, w)
    lhm = max(p.lh(9, True), p.lh(8))
    gl = Image.open(G + "/ui_shop/glyph_%s.png" % c[4]).convert("RGBA")
    for li, parts in enumerate(lines):
        yy = y + li * lhm
        cx = x + max(0, (w - _pw(p, parts)) / 2)
        for t, fs, col, b in parts:
            if t == "G":
                sz = round(10 * p.s); X, Y = p.px(cx, yy + (lhm - 10) / 2)
                L = Image.new("RGBA", p.img.size); L.alpha_composite(gl.resize((sz, sz), Image.LANCZOS), (round(X), round(Y))); p.img = Image.alpha_composite(p.img, L)
                cx += 13; continue
            p.text(t, cx, yy + (lhm - p.lh(fs, b)) / 2 + (1 if fs == 8 else 0), fs, col, b)
            cx += p.tw(t, fs, b)

def info_plate(p, c, y):   # inner plate (pad 5,2) holding the info line(s); returns its height
    IW = p.w - 16
    n = len(info_lines(p, c, IW - 10))
    h = n * max(p.lh(9, True), p.lh(8)) + 4
    inner(p, 8, y, IW, h)
    draw_info(p, c, 8 + 5, y + 2, IW - 10)
    return h

def card_crop(R, c, var, sc, hold):   # our real shop card from the r4 probe shot (parts only)
    im = Image.open("%s/r4_%s_%s_%s.png" % (PROBE, R, var, c[10])).convert("RGBA")
    x, y, w, h = hold
    return im.crop((round(x * sc), round(y * sc), round((x + w) * sc), round((y + h) * sc)))

def frame(p, c, cs):
    nine(p, G + "/ui_shop/s339u4/frame_noband_%s.png" % RAR[c[2]][0], 0, 0, p.w, p.h, 60, cs)

def build(R, c, V):
    cfg = RES[R]; W, H = cfg["wh"]; sc = H / 480.0
    base = Image.open("%s/r4_%s_V1_%s.png" % (PROBE, R, c[10])).convert("RGB")   # F1: HUD under the panel hidden (probe)
    closed = Image.open(CLOSED % cfg["key"]).convert("RGB")
    x0, y0, x1, y1 = cfg["panel"]
    cl = closed.crop((int(x0 * sc), int(y0 * sc), int(x1 * sc) + 2, int(y1 * sc) + 2))
    # F1: the closed shot still shows the HUD row (📖 0 · 💀 100% · ✎) under the panel → cover it with the grass rows just above it
    ha, hb = int((150 - y0) * sc), int((178 - y0) * sc)
    cl.paste(cl.crop((0, 2 * ha - hb, cl.width, ha)), (0, ha))
    scene = base.copy(); scene.paste(cl, (int(x0 * sc), int(y0 * sc)))
    p = P(sc, cfg["panel"], scene)
    fill_p6(p)
    IW = p.w - 16
    cs = (107 - 9.0) / 460.0
    if V == "V1":
        hold = (8, 7, 107, 92)
        p.paste(card_crop(R, c, "V1", sc, (x0 + 8, y0 + 7, 107, 92)), 8, 7)
        # info column (r4 _info): id+rarity · glyph tribe · row · ตีทุก, centred beside the card
        rk, rc = RAR[c[2]]
        ix = 8 + 107 + 6
        rows_h = [p.lh(8, True), max(p.lh(10, True), 10), p.lh(8), max(p.lh(8), p.lh(9, True))]
        ih = sum(rows_h) + 3
        iy = 7 + (92 - ih) / 2
        p.text(c[0], ix, iy, 8, DIM, True); p.text(c[2], ix + p.tw(c[0], 8, True) + 4, iy, 8, rc or DIM, True)
        y = iy + rows_h[0] + 1
        gl = Image.open(G + "/ui_shop/glyph_%s.png" % c[4]).convert("RGBA").resize((round(10 * sc),) * 2, Image.LANCZOS)
        L = Image.new("RGBA", p.img.size); X, Y = p.px(ix, y + (rows_h[1] - 10) / 2); L.alpha_composite(gl, (round(X), round(Y))); p.img = Image.alpha_composite(p.img, L)
        p.text(c[3], ix + 13, y, 10, INK, True)
        y += rows_h[1] + 1
        p.text("แถว" + c[5], ix, y, 8, DIM)
        y += rows_h[2] + 1
        p.text("ตีทุก", ix, y + (rows_h[3] - p.lh(8)) / 2, 8, DIM); p.text(c[6] + " วิ", ix + p.tw("ตีทุก", 8) + 3, y + (rows_h[3] - p.lh(9, True)) / 2, 9, INK, True)
        top = 7 + 92 + 4
    elif V == "V2":
        k = 1.25; cw, chh = 107 * k, 92 * k
        cx = 8 + (IW - cw) / 2
        p.paste(card_crop(R, c, "V2", sc, (x0 + cx, y0 + 7, cw, chh)), cx, 7)
        y = 7 + chh + 4
        top = y + info_plate(p, c, y) + 4
    else:   # V3: the panel is one big card
        k = 1.25; cs = cs * k
        pa_h = 5.975 * k + 66 * k + 1.5            # picture area: card Pic top inset + Pic height (x1.25 = same creature size as V2)
        body = Image.open(G + "/ui_shop/card_body_%s.png" % c[4]).convert("RGBA")
        X0, Y0 = p.px(0, 0); X1, Y1 = p.px(p.w, pa_h)
        bw, bh = round(X1) - round(X0), round(Y1) - round(Y0)
        f = max(bw / body.width, bh / body.height)
        bb = body.resize((round(body.width * f), round(body.height * f)), Image.LANCZOS)
        bb = bb.crop(((bb.width - bw) // 2, (bb.height - bh) // 2, (bb.width - bw) // 2 + bw, (bb.height - bh) // 2 + bh))
        # creature: hub ★ picture (data/units/<id>.png = hub export, mirror False for all 5, card place = auto fit), nearest
        u = Image.open(G + "/units/%s.png" % c[0]).convert("RGBA")
        pbw, pbh = p.w - 2 * 4.96 * k, 66 * k
        kk = min(pbw / u.width, pbh / u.height)
        uw, uh = u.width * kk, u.height * kk
        ux = (p.w - uw) / 2; uy = 5.975 * k + pbh - uh
        UX0, UY0 = p.px(ux, uy); UX1, UY1 = p.px(ux + uw, uy + uh)
        ui = u.resize((round(UX1) - round(UX0), round(UY1) - round(UY0)), Image.NEAREST)
        pic = Image.new("RGBA", p.img.size); pic.paste(bb, (round(X0), round(Y0)))
        pic.alpha_composite(ui, (round(UX0), round(UY0)))
        g2 = Image.open(G + "/ui_shop/glyphol_%s.png" % c[4]).convert("RGBA")
        GX, GY = p.px(2.79 * k + 1, 9 * k - 2); gs = round(16 * k * sc)
        pic.alpha_composite(g2.resize((gs, gs), Image.LANCZOS), (round(GX), round(GY)))
        # stat chips: crop of the chip row of the x1.25 probe card (V2), centred like the card (Chips node = centre − 0.9)
        cw, chh = 107 * k, 92 * k; ccx = 8 + (IW - cw) / 2
        card_l = x0 + ccx + 3 * k; card_b = y0 + 7 + (92 - 2) * k
        chip_cx = card_l + 50.5 * k - .9 * k
        chip_b = card_b - 26.36 * k + 8.45 * k
        im2 = np.asarray(Image.open("%s/r4_%s_V2_%s.png" % (PROBE, R, c[10])).convert("RGB")).astype(int)
        ya, yb = round((chip_b - 8.45 * k - 1) * sc), round((chip_b + 1) * sc)
        strip = im2[ya:yb, round((card_l) * sc):round((card_l + 101 * k) * sc)]
        green = (np.abs(strip - np.array([84, 196, 98])).sum(2) < 90).any(0)
        lx = round(card_l * sc) + int(np.argmax(green)) - 3
        rx = round(2 * chip_cx * sc - lx)
        ys_ = np.where((np.abs(im2[ya - 6:yb + 6, lx + 4:lx + 10] - np.array([84, 196, 98])).sum(2) < 90).any(1))[0]
        ca, cb = min(ya - 6 + ys_.min(), round((chip_b - 8.45 * k) * sc)) - 2, round(chip_b * sc) + 1
        chips = Image.fromarray(im2[ca:cb, lx:rx].astype(np.uint8)).convert("RGBA")
        CX, CY = p.px(p.w / 2, pa_h - 3 * cs)   # chip row bottom on the band top, like on the card
        pic.alpha_composite(chips, (round(CX - chips.width / 2), round(CY - chips.height)))
        # clip the picture to the card shape (top-left cut) under the frame
        m = Image.fromarray((p.mask_poly(cut(0, 0, p.w, pa_h + 4, 30 * cs)) * 255).astype(np.uint8))
        pic.putalpha(Image.fromarray(np.minimum(np.asarray(pic.getchannel("A")), np.asarray(m))))
        p.img = Image.alpha_composite(p.img, pic)
        bh_ = band3(p, RAR[c[2]][0], 0, pa_h - 3 * cs, p.w, cs)
        # name + coin + price on the band (card Name 7 / Price 8, x1.25)
        by0 = pa_h - 3 * cs; fill_top = by0 + 14 * cs; fill_h = 46 * cs
        p.text(c[1], 5.06 * k + 2, fill_top + (fill_h - p.lh(7 * k)) / 2, 7 * k, INK, False)
        pr = str(c[9]); pw_ = p.tw(pr, 8 * k, True)
        p.text(pr, p.w - 9.5 * k - pw_ - 1, fill_top + (fill_h - p.lh(8 * k, True)) / 2, 8 * k, INK, True)
        coin = Image.open(G + "/ui_shop/coin_s336t.png").convert("RGBA"); cwp = round(7 * k * sc)
        CX, CY = p.px(p.w - 9.5 * k - pw_ - 3 - 7 * k, fill_top + (fill_h - 6.3 * k) / 2)
        L = Image.new("RGBA", p.img.size); L.alpha_composite(coin.resize((cwp, round(cwp * coin.height / coin.width)), Image.LANCZOS), (round(CX), round(CY))); p.img = Image.alpha_composite(p.img, L)
        y = by0 + bh_ + 4
        top = y + info_plate(p, c, y) + 4
    used, over = lower(p, c, top)
    frame(p, c, cs)
    out = scene.convert("RGBA"); out.alpha_composite(p.img, (p.ox, p.oy))
    return out.convert("RGB"), dict(fs=used, over=round(over, 1), box=(p.ox, p.oy, p.ox + p.lw, p.oy + p.LH))

TITLE = {"V1": "V1 · การ์ดขนาดร้านซ้ายบน + ข้อมูลขวา", "V2": "V2 · การ์ดใหญ่ (×1.25) กลาง + ข้อมูลใต้การ์ด",
         "V3": "V3 · แผงทั้งแผ่นเป็นการ์ดใบใหญ่ (รูปเต็มกว้าง · แถบชื่อ + เหรียญ · ชิปบนรูป)"}
ROWT = {"PL-1": "PL-1 ร้าน · ไม่มีสกิล", "WY-2": "WY-2 มีแล้ว (ขาย)", "PT-6": "PT-6 ร้าน · สกิลยาวสุด", "WN-8": "WN-8 ร้าน · ดู Lv2", "HL-1": "HL-1 ร้าน · ไม่มีสกิล"}

def sheet(R, shots, rep, out):
    sc = RES[R]["wh"][1] / 480.0
    x0, y0, x1, y1 = RES[R]["panel"]
    bx = (int(x0 * sc) - 40, int(y0 * sc) - 16, int(x1 * sc) + 40, int(y1 * sc) + 24)
    cw, ch = bx[2] - bx[0], bx[3] - bx[1]
    hd, lab = 70, 44
    W = 3 * cw + 4 * 16; H = hd + 5 * (ch + lab + 16) + 16
    S = Image.new("RGB", (W, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    fb = ImageFont.truetype(FONTF[True], 30, layout_engine=ImageFont.Layout.RAQM); fr = ImageFont.truetype(FONTF[False], 24, layout_engine=ImageFont.Layout.RAQM)
    d.text((16, 16), "s339u-detail r4b · ภาพจำลอง PIL (ไม่ใช่ Godot) · %s · 1:1 · พื้น P6 ของ A1 + กรอบโลหะการ์ด (D4)" % RES[R]["key"], font=fb, fill=(235, 238, 242))
    for vi, V in enumerate(("V1", "V2", "V3")):
        for ci, c in enumerate(CH):
            X = 16 + vi * (cw + 16); Y = hd + ci * (ch + lab + 16)
            inf = rep["%s %s %s" % (R, V, c[0])]
            t = "%s  |  %s" % (TITLE[V].split(" · ")[0], ROWT[c[0]])
            fs_t = "สกิลตัว %d" % inf["fs"] if c[0] not in ("PL-1", "HL-1") else ""
            if inf["over"] > 0: fs_t += "  ! ล้น %.0f" % inf["over"]
            d.text((X, Y + 4), t, font=fr, fill=(200, 210, 220))
            if fs_t: d.text((X + cw - d.textlength(fs_t, font=fr), Y + 4), fs_t, font=fr, fill=(255, 120, 110) if (inf["fs"] <= 6 or inf["over"] > 0) else (150, 200, 150))
            S.paste(shots[(V, c[0])].crop(bx), (X, Y + lab))
    S.save(out)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    rep = {}
    for R in RESL:
        shots = {}
        for V in ("V1", "V2", "V3"):
            for c in CH:
                im, inf = build(R, c, V)
                shots[(V, c[0])] = im
                if c[0] == "PT-6": im.save("%s/s339u4b-%s-full-%s-PT6.png" % (OUT, R, V))
                rep["%s %s %s" % (R, V, c[0])] = inf
                print(R, V, c[0], inf)
        sheet(R, shots, rep, "%s/s339u4b-%s-sheet.png" % (OUT, R))
    json.dump(rep, open(OUT + "/mock_report.json", "w"), indent=1)
