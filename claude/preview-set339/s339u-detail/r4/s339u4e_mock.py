# s339u-detail r4e (9 Dec) — PIL mock, OUTSIDE only (no Godot run). Owner order: the column beside the card on the V1 panel gets
# (1) the r3 battle stat block (HP big + bar · ตี/ครั้ง/ไฟ/ฟ้า/เกราะ/ฮีล grid) + (2) the runes the unit wears (fake values); every
# number = base (+bonus), base white, bonus green, e.g. "80 (+20)"; cooldown colour K3. Owner picks: A1 make now · B1 chip icons
# instead of words, 2 cells per row, id·rarity·tribe on one line, runes = full-width strip under the card above the Lv tabs ·
# C1 missing value = faint "–" (r3) · D1 sheet = r4d normal | r4e with runes + x3 zoom, 1920 + 1600.
# Run (in this folder): python s339u4e_mock.py <out dir> [res ...]
import sys, os, json
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import s339u4_mock as M
import s339u4c_chips as C
import s339u4c_mock as P4

OUT = sys.argv[1] if len(sys.argv) > 1 else "."
RESL = sys.argv[2:] or ["1920", "1600"]
P4.CD_USE = P4.CDC[2][1]                     # K3 pink
K3 = tuple(v / 255 for v in P4.CD_USE) + (1.0,)
BONUS = M.hexc("#7ddc6a")                     # bonus green (base = INK white)
PT6 = [c for c in M.CH if c[0] == "PT-6"][0]
# fake stat values (not game values except the base HP 80 · ATK 6 · CD 5 of PT-6): key -> (base, bonus) · None = unit has none
STATS = {"hp": ("80", "+20"), "atk": ("6", "+2"), "cd": ("5", None), "multi": None, "burn": None, "shock": None,
         "armor": ("0", "+3"), "heal": None}
GRID = ["atk", "cd", "multi", "burn", "shock", "armor", "heal"]       # chip order after HP (r4c owner G)
# fake runes (names are placeholders — rune names are decided later at the Godot rune port, set 251)
RUNES = [("รูนเลือด", "ธรรมดา", "HP", "+20"), ("รูนคม", "หายาก", "ตี", "+2"), ("รูนโล่", "ตำนาน", "เกราะ", "+3")]
RCOL = {"ธรรมดา": M.hexc("#c9d3da"), "หายาก": M.hexc("#7fb2f0"), "ตำนาน": M.hexc("#f0c860")}
ICON_PX = 2                                   # px12s icons drawn at a whole x2 (crisp), both sizes

def icon(p, k, x, y, fade=1.0):               # icon top-left at UI x, y (snapped to a whole screen px)
    im = C.icon_img(k, P4.CD_USE)
    im = im.resize((im.width * ICON_PX, im.height * ICON_PX), Image.NEAREST)
    if fade < 1:
        a = im.getchannel("A").point(lambda v: int(v * fade)); im.putalpha(a)
    L = Image.new("RGBA", p.img.size); X, Y = p.px(x, y); L.alpha_composite(im, (round(X), round(Y)))
    p.img = Image.alpha_composite(p.img, L)
    return 12 * ICON_PX / p.s                 # drawn size in UI (12 px body, the 13th = shadow)

def val_w(p, v, fs):
    base, bon = v
    return p.tw(base, fs, True) + (p.tw(" (" + bon + ")", fs, True) if bon else 0)

def val(p, v, x, y, fs):                      # "base (+bonus)": base white, bonus (with brackets) green
    base, bon = v
    p.text(base, x, y, fs, M.INK, True)
    if bon: p.text(" (" + bon + ")", x + p.tw(base, fs, True), y, fs, BONUS, True)

def column(p, c, x, w, y0):
    rep = {}
    # line 1: id · rarity · glyph + tribe (8 bold)
    rk, rc = M.RAR[c[2]]
    y = y0
    p.text(c[0], x, y, 8, M.DIM, True); xx = x + p.tw(c[0], 8, True) + 4
    p.text(c[2], xx, y, 8, rc or M.DIM, True); xx += p.tw(c[2], 8, True) + 5
    gl = Image.open(M.G + "/ui_shop/glyph_%s.png" % c[4]).convert("RGBA").resize((round(9 * p.s),) * 2, Image.LANCZOS)
    L = Image.new("RGBA", p.img.size); X, Y = p.px(xx, y + (p.lh(8, True) - 9) / 2); L.alpha_composite(gl, (round(X), round(Y))); p.img = Image.alpha_composite(p.img, L)
    xx += 11; p.text(c[3], xx, y, 8, M.INK, True); xx += p.tw(c[3], 8, True)
    rep["line1_w"] = round(xx - x, 1)
    y += p.lh(8, True) + 1
    # HP big (14 bold) + "HP" 8 dim (bottom-aligned, r3) + 2 px bar
    hfs = 14
    while hfs > 10 and val_w(p, STATS["hp"], hfs) + 3 + p.tw("HP", 8) > w: hfs -= 1
    val(p, STATS["hp"], x, y, hfs)
    hl = p.lh(hfs, True)
    p.text("HP", x + val_w(p, STATS["hp"], hfs) + 3, y + hl - p.lh(8) - 1, 8, M.DIM)
    rep["hp_fs"] = hfs; rep["hp_w"] = round(val_w(p, STATS["hp"], hfs) + 3 + p.tw("HP", 8), 1)
    y += hl
    p.comp([.486, .769, .333, 1], p.mask_poly([(x, y), (x + w, y), (x + w, y + 2), (x, y + 2)]))   # #7cc455
    y += 2 + 3
    # grid: 2 cells per row, chip icon + value; missing = faint "–" + faded icon
    cw = (w - 4) / 2
    gfs = 10
    while gfs > 7 and max(12 * ICON_PX / p.s + 2 + val_w(p, STATS[k], gfs) for k in GRID if STATS[k]) > cw: gfs -= 1
    rh = p.lh(gfs, True)
    for i, k in enumerate(GRID):
        cx = x + (i % 2) * (cw + 4); cy = y + (i // 2) * (rh + 1)
        v = STATS[k]
        isz = icon(p, k, cx, cy + (rh - 12 * ICON_PX / p.s) / 2 - .5, 1.0 if v else .35)
        if v: val(p, v, cx + isz + 2, cy, gfs)
        else: p.text("–", cx + isz + 3, cy, 9, M.wa(M.MUTE, .28))
    rows = (len(GRID) + 1) // 2
    y += rows * rh + (rows - 1)
    rep["grid_fs"] = gfs; rep["cell_w"] = round(cw, 1)
    rep["cell_need"] = round(max(12 * ICON_PX / p.s + 2 + val_w(p, STATS[k], gfs) for k in GRID if STATS[k]), 1)
    rep["col_bottom"] = round(y, 1)
    return y, rep

def runes(p, x, w, y):                         # full-width strip: header + one line per rune (marker · name · effect right)
    lh = p.lh(8, True)
    h = 3 + lh + len(RUNES) * lh + 2
    M.inner(p, x, y, w, h)
    yy = y + 2
    p.text("รูนที่ใส่อยู่", x + 5, yy, 8, M.DIM, True); p.text(str(len(RUNES)), x + 5 + p.tw("รูนที่ใส่อยู่ ", 8, True), yy, 8, M.INK, True)
    yy += lh
    for name, rar, stat, bon in RUNES:
        m = 5; mx, my = x + 7, yy + (lh - m) / 2 - .5
        p.comp(RCOL[rar], p.mask_poly([(mx + m / 2, my), (mx + m, my + m / 2), (mx + m / 2, my + m), (mx, my + m / 2)]))
        p.text(name, x + 16, yy, 8, M.INK, True)
        bw = p.tw(bon, 8, True); sw = p.tw(stat + " ", 8)
        p.text(stat, x + w - 6 - bw - sw, yy, 8, M.DIM); p.text(bon, x + w - 6 - bw, yy, 8, BONUS, True)
        yy += lh
    return y + h

def build_e(R, c):
    cfg = M.RES[R]; W, H = cfg["wh"]; sc = H / 480.0
    base = Image.open("%s/r4_%s_V1_%s.png" % (M.PROBE, R, c[10])).convert("RGB")
    closed = Image.open(M.CLOSED % cfg["key"]).convert("RGB")
    x0, y0, x1, y1 = cfg["panel"]
    cl = closed.crop((int(x0 * sc), int(y0 * sc), int(x1 * sc) + 2, int(y1 * sc) + 2))
    ha, hb = int((150 - y0) * sc), int((178 - y0) * sc)
    cl.paste(cl.crop((0, 2 * ha - hb, cl.width, ha)), (0, ha))
    scene = base.copy(); scene.paste(cl, (int(x0 * sc), int(y0 * sc)))
    p = M.P(sc, cfg["panel"], scene)
    M.fill_p6(p)
    cs = (107 - 9.0) / 460.0
    card, box = P4.card_with_cd(R, c, sc)
    p.paste(card, 8, 7)
    ix = 8 + 107 + 6; iw = p.w - 8 - ix
    cb, rep = column(p, c, ix, iw, 7)
    ry = max(7 + 92, cb) + 4
    rb = runes(p, 8, p.w - 16, ry)
    used, over, need, room = P4.lower_c(p, c, rb + 4)
    M.frame(p, c, cs)
    out = scene.convert("RGBA"); out.alpha_composite(p.img, (p.ox, p.oy))
    rep.update(col_w=round(iw, 1), runes_y=round(ry, 1), runes_bottom=round(rb, 1), skill_fs=used, skill_over=round(over, 1),
               skill_need=round(need, 1), skill_room=round(room, 1))
    return out.convert("RGB"), rep

def sheet(R, normal, newp, rep, out):
    sc = M.RES[R]["wh"][1] / 480.0
    x0, y0, x1, y1 = M.RES[R]["panel"]
    bx = (int(x0 * sc) - 40, int(y0 * sc) - 16, int(x1 * sc) + 40, int(y1 * sc) + 24)
    cw, ch = bx[2] - bx[0], bx[3] - bx[1]
    # zoom x3: the column (card right edge → panel right, card top → column bottom) · x2: the rune strip
    colb = (round((x0 + 8 + 107 + 2) * sc), round((y0 + 3) * sc), round((x1 - 3) * sc), round((y0 + rep["col_bottom"] + 3) * sc))
    runb = (round((x0 + 4) * sc), round((y0 + rep["runes_y"] - 2) * sc), round((x1 - 4) * sc), round((y0 + rep["runes_bottom"] + 2) * sc))
    z1, z2 = 3, 2
    c1 = newp.crop(colb); c1 = c1.resize((c1.width * z1, c1.height * z1), Image.NEAREST)
    c2 = newp.crop(runb); c2 = c2.resize((c2.width * z2, c2.height * z2), Image.NEAREST)
    hd, lab, g = 84, 44, 16
    W = max(2 * cw + 3 * g, c1.width + c2.width + 3 * g); H = hd + ch + lab + g + lab + max(c1.height, c2.height) + g
    S = Image.new("RGB", (W, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    fb = ImageFont.truetype(M.FONTF[True], 30, layout_engine=ImageFont.Layout.RAQM); fr = ImageFont.truetype(M.FONTF[False], 24, layout_engine=ImageFont.Layout.RAQM)
    d.text((g, 10), "s339u-detail r4e · ภาพจำลอง PIL (ไม่ใช่ Godot) · %s · 1:1" % M.RES[R]["key"], font=fb, fill=(235, 238, 242))
    d.text((g, 46), "ค่าพลัง + รูน ค่าสมมติทั้งหมด (ไม่ใช่ค่าเกม) · ตัวเลข ขาว = ค่าพื้น · เขียว = ได้เพิ่ม · คูลดาวน์สี K3", font=fr, fill=(200, 210, 220))
    for i, (im, t) in enumerate(zip((normal, newp), ("r4d ปกติ (สูตร r4c · คูลดาวน์ K3)", "r4e · ค่าพลังข้างการ์ด + รูนที่ใส่อยู่"))):
        X = g + i * (cw + g)
        d.text((X, hd + 4), t, font=fr, fill=(200, 210, 220))
        S.paste(im.crop(bx), (X, hd + lab))
    Y = hd + lab + ch + g
    d.text((g, Y + 4), "ซูม ×3 · คอลัมน์ข้างการ์ด", font=fr, fill=(160, 170, 180))
    d.text((2 * g + c1.width, Y + 4), "ซูม ×2 · แถบรูน", font=fr, fill=(160, 170, 180))
    S.paste(c1, (g, Y + lab)); S.paste(c2, (2 * g + c1.width, Y + lab))
    S.save(out)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    allrep = {}
    for R in RESL:
        normal, _ = P4.build_c(R, PT6)
        newp, rep = build_e(R, PT6)
        allrep[R] = rep
        print(R, json.dumps(rep, ensure_ascii=False))
        newp.save("%s/s339u4e-%s-full-PT6.png" % (OUT, R))
        sheet(R, normal, newp, rep, "%s/s339u4e-%s-sheet.png" % (OUT, R))
    json.dump(allrep, open(OUT + "/mock_report_r4e.json", "w"), indent=1, ensure_ascii=False)
