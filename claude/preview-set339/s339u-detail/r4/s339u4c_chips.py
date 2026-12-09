# s339u-detail r4c (9 Dec) — the shop card's stat chips redrawn in PIL, same recipe as Godot (no Godot run, owner rule):
# shop_card.gd make_chip + px_snap · px_plate.gd · px_num.gd · data/ui_icons/px12s_<k>.png. Godot draws polygons / rects
# without anti-aliasing → a pixel is filled when its centre is inside (done here with numpy centre tests).
# New: "cd" chip (owner r4c: cooldown chip, hourglass F1, fixed order HP · ATK · CD then the rest).
import numpy as np
from PIL import Image

G = "D:/GitHub/automon-scratch/s342h/g/data"
LINE = (12, 16, 22)
CHIP_COL = {"hp": (84, 196, 98), "atk": (232, 74, 80), "armor": (110, 168, 226), "heal": (70, 190, 150),
            "burn": (240, 120, 40), "shock": (240, 200, 50), "multi": (185, 155, 255)}
ORDER = ["hp", "atk", "cd", "multi", "burn", "shock", "armor", "heal"]   # r4c owner G: HP · ATK · CD first, rest as before
CHIP_H, CHIP_H0, ICON_X, ICON, NUM_X, NUM_Y, DOT, PAD = 8.45, 9.555, 1.6, 8.45, 10.514, 1.1223, 0.65, 2.474
GL = {
    "0": [".WWW.", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
    "1": ["..WW.", ".WWW.", "WWWW.", "..WW.", "..WW.", "..WW.", "..WW.", "WWWWW"],
    "2": [".WWW.", "WW.WW", "...WW", "..WW.", ".WW..", "WW...", "WW...", "WWWWW"],
    "3": ["WWWW.", "...WW", "...WW", ".WWW.", "...WW", "...WW", "...WW", "WWWW."],
    "4": ["...WW", "..WWW", ".WWWW", "WW.WW", "WWWWW", "...WW", "...WW", "...WW"],
    "5": ["WWWWW", "WW...", "WW...", "WWWW.", "...WW", "...WW", "WW.WW", ".WWW."],
    "6": [".WWW.", "WW...", "WW...", "WWWW.", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
    "7": ["WWWWW", "...WW", "...WW", "..WW.", "..WW.", ".WW..", ".WW..", ".WW.."],
    "8": [".WWW.", "WW.WW", "WW.WW", ".WWW.", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
    "9": [".WWW.", "WW.WW", "WW.WW", "WW.WW", ".WWWW", "...WW", "...WW", ".WWW."],
    "×": [".....", ".....", "WW.WW", ".WWW.", "..W..", ".WWW.", "WW.WW", "....."],
    ".": ["..", "..", "..", "..", "..", "..", "WW", "WW"],
}

# hourglass, 12x12 + shadow (same build as the px12s icons: #0c1016 outline, shadow 1 down-right, main colour = plate colour)
HOURGLASS = ["OOOOOOOOOOOO",
             "OLCCCCCCCCDO",
             "OOOOOOOOOOOO",
             ".OGSSSSSSHO.",
             "..OGSSSSHO..",
             "...OGSsHO...",
             "...OGHsHO...",
             "..OGHHsHHO..",
             ".OGSSSSSSsO.",
             "OOOOOOOOOOOO",
             "OLCCCCCCCCDO",
             "OOOOOOOOOOOO"]

def lerp(a, b, t): return tuple(int(round(x + (y - x) * t)) for x, y in zip(a, b))

def hourglass_icon(col):
    pal = {"O": LINE + (255,), "C": col + (255,), "L": lerp(col, (255, 255, 255), .45) + (255,), "D": lerp(col, (0, 0, 0), .45) + (255,),
           "G": (226, 240, 252, 255), "H": (168, 196, 222, 255), "S": (240, 200, 96, 255), "s": (192, 138, 48, 255)}
    sh = Image.open(G + "/ui_icons/px12s_armor.png").convert("RGBA").getpixel((12, 3))   # the icons' own shadow colour
    im = Image.new("RGBA", (13, 13))
    for y, r in enumerate(HOURGLASS):
        for x, ch in enumerate(r):
            if ch != "." and im.getpixel((x + 1, y + 1))[3] == 0: im.putpixel((x + 1, y + 1), sh)
    for y, r in enumerate(HOURGLASS):
        for x, ch in enumerate(r):
            if ch != ".": im.putpixel((x, y), pal[ch])
    return im

def icon_img(k, cd_col):
    return hourglass_icon(cd_col) if k == "cd" else Image.open(G + "/ui_icons/px12s_%s.png" % k).convert("RGBA")

def num_rows(t):
    rows = [""] * 8; first = True
    for ch in t.upper():
        if ch not in GL: continue
        for r in range(8): rows[r] += ("" if first else ".") + GL[ch][r]
        first = False
    return rows

def chip_w0(t):
    nw = (len(num_rows(t)[0]) + 3) * DOT
    half = 0.452
    return np.ceil((NUM_X - ICON_X + nw + PAD) / half - 0.01) * half

def inside(poly, X, Y):   # even-odd test of pixel centres (X, Y arrays) against a polygon
    n = len(poly); r = np.zeros(X.shape, bool)
    for i in range(n):
        x1, y1 = poly[i]; x2, y2 = poly[(i + 1) % n]
        c = ((y1 > Y) != (y2 > Y))
        xi = (x2 - x1) * (Y - y1) / ((y2 - y1) if y2 != y1 else 1e-9) + x1
        r ^= c & (X < xi)
    return r

class Canvas:   # RGBA float canvas in screen px
    def __init__(s, w, h): s.a = np.zeros((h, w, 4), np.float32); s.Y, s.X = np.mgrid[0:h, 0:w] + 0.5
    def fill(s, mask, rgb, a=1.0):
        rgb = np.asarray(rgb, np.float32) / 255
        if rgb.ndim == 1: rgb = np.broadcast_to(rgb, s.a.shape[:2] + (3,))
        A = mask * a
        da = s.a[..., 3]; oa = A + da * (1 - A)
        s.a[..., :3] = np.where(oa[..., None] > 0, (rgb * A[..., None] + s.a[..., :3] * (da * (1 - A))[..., None]) / np.maximum(oa, 1e-6)[..., None], s.a[..., :3])
        s.a[..., 3] = oa
    def rect(s, x, y, w, h, rgb, a=1.0):
        s.fill(((s.X >= x) & (s.X < x + w) & (s.Y >= y) & (s.Y < y + h)).astype(np.float32), rgb, a)
    def img(s): return Image.fromarray((np.clip(s.a, 0, 1) * 255 + .5).astype(np.uint8), "RGBA")

def shape(w, h, c, o): return [(-o, c), (c, -o), (w + o, -o), (w + o, h - c), (w - c, h + o), (-o, h + o)]

def draw_chip(cv, px, py, wp, hp, sx, k, t, cd_col):
    """one chip, plate box top-left at whole px (px, py), wp x hp px; inner parts at card units x sx (px_snap rescales the chip
    so the plate is whole px: chip scale = wp / (w0 * sx) across, hp / (CHIP_H * sx) down — the icon + number ride that scale)"""
    col = cd_col if k == "cd" else CHIP_COL[k]
    # px_snap changes only chip.size; the icon + number keep their unit positions (no rescale)
    d, ln = 0.904 * sx, 0.452 * sx
    w, h = wp, hp
    c = min(2 * d, min(w, h) * .5)
    X, Y = cv.X - px, cv.Y - py
    cv.fill(inside(shape(w, h, c, ln), X, Y).astype(np.float32), LINE)
    base = np.array(col, np.float32) * .85
    k_ = np.clip(1.3 - .6 * np.clip(Y / h, 0, 1), 0, None)
    grad = np.clip(base[None, None, :] * k_[..., None], 0, 255)
    cv.fill(inside(shape(w, h, c, 0), X, Y).astype(np.float32), grad, 245 / 255)
    lt = base * .5 + .498 * 255; dk = base * .5
    cv.fill(inside([(0, h), (0, c), (c, 0), (w, 0), (w, d), (c, d), (d, c), (d, h)], X, Y).astype(np.float32), lt, 245 / 255)
    cv.fill(inside([(w, 0), (w, h - c), (w - c, h), (0, h), (0, h - d), (w - c, h - d), (w - d, h - c), (w - d, 0)], X, Y).astype(np.float32), dk, 245 / 255)
    # icon: TextureRect (1.6, 0) size 8.45, nearest
    ic = np.asarray(icon_img(k, cd_col)).astype(np.float32)
    ix, iy, isz = px + ICON_X * sx, py, ICON * sx
    m = (cv.X >= ix) & (cv.X < ix + isz) & (cv.Y >= iy) & (cv.Y < iy + isz)
    tx = np.clip(((cv.X - ix) / isz * ic.shape[1]).astype(int), 0, ic.shape[1] - 1)
    ty = np.clip(((cv.Y - iy) / isz * ic.shape[0]).astype(int), 0, ic.shape[0] - 1)
    tex = ic[ty, tx]
    cv.fill(m * tex[..., 3] / 255, tex[..., :3])
    # number: PX_NUM at (10.514, 1.1223), dot 0.65, shade 1 (light white top 2 rows, dark 0.7/0.74/0.8 bottom 2 rows), shadow on
    rows = num_rows(t); wn = len(rows[0]); dt = DOT * sx
    ox, oy = px + NUM_X * sx + dt, py + NUM_Y * sx + dt
    on = lambda x, y: 0 <= y < 8 and 0 <= x < wn and rows[y][x] != "."
    edge = lambda x, y: on(x - 1, y) or on(x + 1, y) or on(x, y - 1) or on(x, y + 1)
    for y in range(-1, 10):
        for x in range(-1, wn + 2):
            if on(x - 1, y - 1) or edge(x - 1, y - 1): cv.rect(ox + x * dt, oy + y * dt, dt, dt, (0, 0, 0), 110 / 255)
    for y in range(-1, 9):
        for x in range(-1, wn + 1):
            if on(x, y): cv.rect(ox + x * dt, oy + y * dt, dt, dt, (255, 255, 255) if y < 6 else (178, 189, 204))
            elif edge(x, y): cv.rect(ox + x * dt, oy + y * dt, dt, dt, LINE)

def row_layout(items, sx, cx_px, top_px):
    """px_snap: plate w = round(w0 sx), h = round(8.45 sx), gap = 2 round(0.452 sx), row centred on cx_px, top at top_px"""
    gx = max(2 * round(.452 * sx), 1); hp = max(round(CHIP_H * sx), 1)
    ws = [max(round(chip_w0(t) * sx), 1) for k, t in items]
    rw = sum(ws) + gx * (len(ws) - 1)
    x = round(cx_px - rw / 2); out = []
    for (k, t), w in zip(items, ws):
        out.append((x, top_px, w, hp, k, t)); x += w + gx
    return out, (round(cx_px - rw / 2), top_px, rw, hp)

def draw_row(size, items, sx, cx_px, top_px, cd_col):
    cv = Canvas(*size)
    lay, box = row_layout(items, sx, cx_px, top_px)
    for x, y, w, h, k, t in lay: draw_chip(cv, x, y, w, h, sx, k, t, cd_col)
    return cv.img(), box
