# s339u-detail r4g (9 Dec) — owner after r4f: 2 cells per row (4 rows), picks C1 width = need per screen, right edge kept (J2) · D1 order kept · E1 sheet r4f | r4g normal | r4g long.
# Base = r4f below.
# s339u-detail r4f (9 Dec) — PIL mock, OUTSIDE only (no Godot run). Owner order after r4e: the column = 4 cells per row, every stat the
# same cell style (no big HP, no HP bar), must end above the card bottom, built for long numbers → the panel grows to the right ·
# Lv tabs become stars · runes worn move to the bottom box. Owner picks: E1 test = 3 digits + 3-digit bonus on all 8 ·
# F1 three tabs ★ / ★★ / ★★★ (picked = gold) · G1 rune box under the skill box at the panel bottom · H1 sheet r4e | r4f normal | r4f long.
# Run (in this folder): python s339u4f_mock.py <out dir> [res ...]
import sys, os, json
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import s339u4_mock as M
import s339u4c_mock as P4
import s339u4d_mock as D
import s339u4e_mock as E          # sets CD K3, icon(), val(), runes(), BONUS, RUNES, PT6

OUT = sys.argv[1] if len(sys.argv) > 1 else "."
RESL = sys.argv[2:] or ["1920", "1600"]
ORDER8 = ["hp", "atk", "cd", "multi", "burn", "shock", "armor", "heal"]
NORMAL = dict(E.STATS)
LONG = {"hp": ("999", "+999"), "atk": ("999", "+999"), "cd": ("12.5", "−2.5"), "multi": ("×10", "+2"),
        "burn": ("99", "+99"), "shock": ("99", "+99"), "armor": ("99", "+99"), "heal": ("99", "+99")}
GFS, GAP, IX = 9, 4, 8 + 107 + 6
PER = 2                           # r4g: cells per row
import s339u4f_mock as F4
GOLD = (240, 200, 96); OFF = (120, 132, 148); LINE = (12, 16, 22)
STAR = ["...Y...", "..YYY..", "YYYYYYY", ".YYYYY.", "..YYY..", ".YY.YY.", "YY...YY"]

def cell_w(p):                    # fixed cell width = widest long-case cell (icon + gap + value)
    isz = 12 * E.ICON_PX / p.s
    return max(isz + 2 + E.val_w(p, LONG[k], GFS) for k in ORDER8) + 1

def panel_rect(R):                # owner J2 (9 Dec): width = measured need per screen (B1), right edge stays at the K2 x1, panel grows LEFT
    cfg = M.RES[R]; x0, y0, x1, y1 = cfg["panel"]; sc = cfg["wh"][1] / 480.0
    p = M.P(sc, cfg["panel"], Image.new("RGB", cfg["wh"]))
    need = IX + PER * cell_w(p) + (PER - 1) * GAP + 8
    return (min(x0, x1 - need), y0, x1, y1)

def star_img(on):
    w = len(STAR[0]) + 2; im = Image.new("RGBA", (w, w))
    for y, r in enumerate(STAR):
        for x, ch in enumerate(r):
            if ch == "Y":
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        if im.getpixel((x + 1 + dx, y + 1 + dy))[3] == 0: im.putpixel((x + 1 + dx, y + 1 + dy), LINE + (255,))
    for y, r in enumerate(STAR):
        for x, ch in enumerate(r):
            if ch == "Y":
                c = GOLD if on else OFF
                if on and y <= 2 and x in (2, 3, 4): c = (255, 236, 160)
                im.putpixel((x + 1, y + 1), c + (255,))
    return im.resize((w * 2, w * 2), Image.NEAREST)

def column(p, c, stats):
    rk, rc = M.RAR[c[2]]
    cw = cell_w(p); rh = p.lh(GFS, True)
    NR = -(-len(ORDER8) // PER)
    h = p.lh(8, True) + 2 + NR * rh + (NR - 1)
    y = 7 + (92 - h) / 2; x = IX
    p.text(c[0], x, y, 8, M.DIM, True); xx = x + p.tw(c[0], 8, True) + 4
    p.text(c[2], xx, y, 8, rc or M.DIM, True); xx += p.tw(c[2], 8, True) + 5
    gl = Image.open(M.G + "/ui_shop/glyph_%s.png" % c[4]).convert("RGBA").resize((round(9 * p.s),) * 2, Image.LANCZOS)
    L = Image.new("RGBA", p.img.size); X, Y = p.px(xx, y + (p.lh(8, True) - 9) / 2); L.alpha_composite(gl, (round(X), round(Y))); p.img = Image.alpha_composite(p.img, L)
    p.text(c[3], xx + 11, y, 8, M.INK, True)
    y += p.lh(8, True) + 2
    for i, k in enumerate(ORDER8):
        cx = x + (i % PER) * (cw + GAP); cy = y + (i // PER) * (rh + 1)
        v = stats[k]
        isz = E.icon(p, k, cx, cy + (rh - 12 * E.ICON_PX / p.s) / 2 - .5, 1.0 if v else .35)
        if v: E.val(p, v, cx + isz + 2, cy, GFS)
        else: p.text("–", cx + isz + 3, cy, 9, M.wa(M.MUTE, .28))
    bottom = y + NR * rh + (NR - 1)
    need = max(12 * E.ICON_PX / p.s + 2 + E.val_w(p, stats[k], GFS) for k in ORDER8 if stats[k])
    return dict(col_top=round(7 + (92 - h) / 2, 1), col_bottom=round(bottom, 1), cell_w=round(cw, 1), cell_need=round(need, 1),
                col_right=round(x + PER * cw + (PER - 1) * GAP, 1))

def lower(p, c):                  # star tabs · skill box · rune box at the panel bottom (G1)
    IW = p.w - 16; x = 8; vl = c[8]
    th = p.lh(9, True) + 2; y = 7 + 92 + 4
    rh = 3 + p.lh(8, True) * (1 + len(E.RUNES)) + 2
    rtop = p.h - 7 - rh
    sk_top, sk_bot = y + th + 4, rtop - 4
    tw_ = (IW - 6) / 3
    for L in (1, 2, 3):
        on = L == vl; tx = x + (L - 1) * (tw_ + 3)
        M.p6(p, tx, y, tw_, th, on, 3)
        st = star_img(on); sw = st.width / p.s; gap = 1
        tot = L * sw + (L - 1) * gap
        for j in range(L):
            X, Y = p.px(tx + (tw_ - tot) / 2 + j * (sw + gap), y + (th - st.height / p.s) / 2)
            Lr = Image.new("RGBA", p.img.size); Lr.alpha_composite(st, (round(X), round(Y))); p.img = Image.alpha_composite(p.img, Lr)
    g = M.LAB.get(c[0]) or []
    lines = [l for gr, l in zip(g, M.skill_runs(c, vl)) if gr.get("lv") is None or vl in gr["lv"]]
    used = None; rows = []; need = 0
    for fs in (8, 7, 6, 5):
        rows = M.layout_skill(p, lines, fs, IW - 10) if lines else []
        need = (len(rows) * p.lh(fs) - max(0, len(rows) - 1)) + 6 if rows else 0
        used = fs
        if need <= sk_bot - sk_top + .5 or not lines: break
    M.inner(p, x, sk_top, IW, sk_bot - sk_top)
    if rows: M.draw_skill(p, rows, used, x + 5, sk_top + 3)
    E.runes(p, x, IW, rtop)
    return dict(skill_fs=used, skill_need=round(need, 1), skill_room=round(sk_bot - sk_top, 1), runes_y=round(rtop, 1))

def build_f(R, c, stats, long_card):
    cfg = M.RES[R]; sc = cfg["wh"][1] / 480.0
    rect = panel_rect(R)
    base = Image.open("%s/r4_%s_V1_%s.png" % (M.PROBE, R, c[10])).convert("RGB")
    closed = Image.open(M.CLOSED % cfg["key"]).convert("RGB")
    x0, y0, x1, y1 = rect
    cl = closed.crop((int(x0 * sc), int(y0 * sc), int(x1 * sc) + 2, int(y1 * sc) + 2))
    ha, hb = int((150 - y0) * sc), int((178 - y0) * sc)
    cl.paste(cl.crop((0, 2 * ha - hb, cl.width, ha)), (0, ha))
    scene = base.copy()
    # the old probe panel sits at the K2 rect: cover it with the closed shot, then draw the wider panel
    ox0 = cfg["panel"][0]
    scene.paste(closed.crop((int(ox0 * sc) - 14, int(y0 * sc) - 14, int(x1 * sc) + 16, int(y1 * sc) + 16)), (int(ox0 * sc) - 14, int(y0 * sc) - 14))
    scene.paste(cl, (int(x0 * sc), int(y0 * sc)))
    p = M.P(sc, rect, scene)
    M.fill_p6(p)
    card = (D.card_all8(R, c, sc)[0] if long_card else P4.card_with_cd(R, c, sc)[0])
    p.paste(card, 8, 7)
    rep = column(p, c, stats)
    rep.update(lower(p, c))
    M.frame(p, c, (107 - 9.0) / 460.0)
    out = scene.convert("RGBA"); out.alpha_composite(p.img, (p.ox, p.oy))
    rep.update(panel_w=round(x1 - x0, 1), panel_left_px=round(x0 * sc), panel_right_px=round(x1 * sc), screen_px=cfg["wh"][0], k2_w=round(cfg["panel"][2] - cfg["panel"][0], 1), moved_left=round(cfg["panel"][0] - x0, 1))
    return out.convert("RGB"), rep

TAG = "r4g"; LABELS = ("r4f รอบที่แล้ว (แถวละ 4)", "r4g · แถวละ 2 · PT-6 ค่าเดิม", "r4g · แถวละ 2 · ค่ายาวครบ 8 ช่อง")
def SUB(lr): return "แผงกว้าง %.0f หน่วย (เดิม %.0f) ขอบขวาที่เดิม ขยับขอบซ้ายไปทางซ้าย %.0f หน่วย (J2)" % (lr["panel_w"], lr["k2_w"], lr["moved_left"])

def sheet(R, e_img, nimg, limg, rep, out):
    sc = M.RES[R]["wh"][1] / 480.0
    x0, y0, x1, y1 = panel_rect(R); fx0 = F4.panel_rect(R)[0]
    bx0 = min(x0, fx0)
    bx = (int(bx0 * sc) - 40, int(y0 * sc) - 16, int(x1 * sc) + 40, int(y1 * sc) + 24)
    cw, ch = bx[2] - bx[0], bx[3] - bx[1]
    lr = rep["long"]
    zb = (round((x0 + 4) * sc), round((y0 + 4) * sc), round((x0 + lr["col_right"] + 4) * sc), round((y0 + 7 + 92 + 3) * sc))
    z = 2; zc = limg.crop(zb); zc = zc.resize((zc.width * z, zc.height * z), Image.NEAREST)
    hd, lab, g = 84, 44, 16
    W = max(3 * cw + 4 * g, zc.width + 2 * g); H = hd + ch + lab + g + lab + zc.height + g
    S = Image.new("RGB", (W, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    fb = ImageFont.truetype(M.FONTF[True], 30, layout_engine=ImageFont.Layout.RAQM); fr = ImageFont.truetype(M.FONTF[False], 24, layout_engine=ImageFont.Layout.RAQM)
    d.text((g, 10), "s339u-detail %s · ภาพจำลอง PIL (ไม่ใช่ Godot) · %s · 1:1" % (TAG, M.RES[R]["key"]), font=fb, fill=(235, 238, 242))
    d.text((g, 46), "ค่าสมมติทั้งหมด (ไม่ใช่ค่าเกม) · ขาว = ค่าพื้น · เขียว = ได้เพิ่ม · " + SUB(lr), font=fr, fill=(200, 210, 220))
    for i, (im, t) in enumerate(zip((e_img, nimg, limg), LABELS)):
        X = g + i * (cw + g)
        d.text((X, hd + 4), t, font=fr, fill=(200, 210, 220))
        S.paste(im.crop(bx), (X, hd + lab))
    Y = hd + lab + ch + g
    d.text((g, Y + 4), "ซูม ×2 · การ์ด + คอลัมน์ ค่ายาว", font=fr, fill=(160, 170, 180))
    S.paste(zc, (g, Y + lab))
    S.save(out)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    allrep = {}
    for R in RESL:
        e_img, _ = F4.build_f(R, E.PT6, NORMAL, False)
        nimg, nr = build_f(R, E.PT6, NORMAL, False)
        limg, lr = build_f(R, E.PT6, LONG, True)
        allrep[R] = dict(normal=nr, long=lr)
        print(R, json.dumps(allrep[R], ensure_ascii=False))
        limg.save("%s/s339u4g-%s-full-PT6-long.png" % (OUT, R))
        sheet(R, e_img, nimg, limg, allrep[R], "%s/s339u4g-%s-sheet.png" % (OUT, R))
    json.dump(allrep, open(OUT + "/mock_report_r4g.json", "w"), indent=1, ensure_ascii=False)
