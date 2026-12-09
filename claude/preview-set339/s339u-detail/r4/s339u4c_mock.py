# s339u-detail r4c (9 Dec) — PIL mock, OUTSIDE only (no Godot run). Owner r4c order + picks:
# remove buy/sell button (A1: buy/sell stays in the shop as now) · remove footer "แตะพื้นที่ว่างเพื่อปิด / คำศัพท์" (B3: glossary dropped
# for now) · remove the row line · remove "ตีทุก N วิ" (I1: the new chip shows it) · add a cooldown chip on the card (F1 hourglass,
# order HP · ATK · CD then the rest, H1 detail-panel card only) · freed height → skill text (C1) · other-Lv skill lines hidden (E1) ·
# V1 only (D2). Parts + panel recipe = s339u4_mock.py (r4b); chips = s339u4c_chips.py (Godot chip recipe in PIL).
# Run (in this folder): python s339u4c_mock.py <out dir> [res ...]
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import s339u4_mock as M
import s339u4c_chips as C

OUT = sys.argv[1] if len(sys.argv) > 1 else "."
RESL = sys.argv[2:] or ["1920", "1600"]
# cooldown plate colours to pick from (chip list sheet); the panels use CD_USE
CDC = [("K1 เงิน", (176, 184, 198)), ("K2 ฟ้าน้ำแข็ง", (96, 200, 226)), ("K3 ชมพู", (236, 120, 186))]
CD_USE = CDC[0][1]
# chips shown on each card now (r4 probe cards, Lv shown) — [(stat, text)] in the old order
OLD = {"PL-1": [("hp", "70"), ("atk", "4"), ("burn", "3")], "WY-2": [("hp", "100"), ("atk", "2")], "PT-6": [("hp", "80"), ("atk", "6")],
       "WN-8": [("hp", "400"), ("atk", "40")], "HL-1": [("hp", "100"), ("atk", "4"), ("armor", "5")]}

def new_items(c):
    it = dict(OLD[c[0]]); it["cd"] = c[6]
    return [(k, it[k]) for k in C.ORDER if k in it]

def fit_row(crop, items, sx):   # where the Godot row sits on this crop: best top / centre for the dark outline box
    a = np.asarray(crop.convert("RGB")).astype(np.float32); L = np.array(C.LINE, np.float32)
    best = None
    for top in range(int(a.shape[0] * .68), int(a.shape[0] * .82)):
        for cx in np.arange(a.shape[1] / 2 - 6, a.shape[1] / 2 + 6, .5):
            _, (bx, by, bw, bh) = C.row_layout(items, sx, cx, top)
            s = a[by - 1:by + bh + 1, bx - 1:bx + bw + 1]
            sc = sum(np.abs(v - L).sum(-1).mean() for v in (s[0], s[-1], s[:, 0], s[:, -1]))
            if best is None or sc < best[0]: best = (sc, top, cx, (bx, by, bw, bh))
    return best[1:]

def card_with_cd(R, c, sc):
    cfg = M.RES[R]; x0, y0 = cfg["panel"][:2]
    crop = M.card_crop(R, c, "V1", sc, (x0 + 8, y0 + 7, 107, 92))
    sx = sc * .991                      # fitted on 3 cards × 2 sizes (chips drawn at ~0.99 of the UI scale on the probe card)
    top, cx, (bx, by, bw, bh) = fit_row(crop, OLD[c[0]], sx)
    a = np.asarray(crop).astype(np.float32).copy()
    # take the old row out: rows between the line just above and just below the old box, blended top → bottom
    ya, yb = by - 2, by + bh + 1
    for y in range(ya + 1, yb):
        t = (y - ya) / (yb - ya)
        a[y, bx - 2:bx + bw + 2] = a[ya, bx - 2:bx + bw + 2] * (1 - t) + a[yb, bx - 2:bx + bw + 2] * t
    base = Image.fromarray((a + .5).astype(np.uint8), "RGBA")
    row, box = C.draw_row(base.size, new_items(c), sx, cx, top, CD_USE)
    base.alpha_composite(row)
    return base, box

def lower_c(p, c, y, fs_list=(8, 7, 6, 5)):   # Lv tabs + skill box down to the panel bottom (no buy/sell, no footer)
    IW = p.w - 16; x = 8; vl = c[8]
    th = p.lh(9, True) + 2
    bottom = p.h - 7
    sk_top = y + th + 4; sk_bot = bottom
    g = M.LAB.get(c[0]) or []
    lines = [l for gr, l in zip(g, M.skill_runs(c, vl)) if gr.get("lv") is None or vl in gr["lv"]]   # E1: shown Lv only
    used = None; rows = []; need = 0
    for fs in fs_list:
        rows = M.layout_skill(p, lines, fs, IW - 10) if lines else []
        need = (len(rows) * p.lh(fs) - max(0, len(rows) - 1)) + 6 if rows else 0
        used = fs
        if need <= sk_bot - sk_top + .5 or not lines: break
    over = (need - (sk_bot - sk_top)) if lines and need > sk_bot - sk_top + .5 else 0
    tw_ = (IW - 6) / 3
    for L in (1, 2, 3):
        on = L == vl
        t = "Lv%d%s" % (L, " (ตอนนี้)" if (not c[7] and L == 1) else "")
        tx = x + (L - 1) * (tw_ + 3)
        M.p6(p, tx, y, tw_, th, on, 3)
        p.text(t, tx + (tw_ - p.tw(t, 9, on)) / 2, y + 1, 9, M.INK if on else M.DIM, on)
    M.inner(p, x, sk_top, IW, sk_bot - sk_top)
    if rows: M.draw_skill(p, rows, used, x + 5, sk_top + 3)
    else:
        t = "ไม่มีสกิล"; p.text(t, x + (IW - p.tw(t, 9)) / 2, sk_top + (sk_bot - sk_top - p.lh(9)) / 2, 9, M.wa(M.MUTE, .98 * .45))
    return used, over, need, sk_bot - sk_top

def build_c(R, c):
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
    card, box = card_with_cd(R, c, sc)
    p.paste(card, 8, 7)
    # info column: id + rarity · glyph + tribe (row line and ตีทุก removed), centred beside the card
    rk, rc = M.RAR[c[2]]
    ix = 8 + 107 + 6
    rows_h = [p.lh(8, True), max(p.lh(10, True), 10)]
    ih = sum(rows_h) + 1
    iy = 7 + (92 - ih) / 2
    p.text(c[0], ix, iy, 8, M.DIM, True); p.text(c[2], ix + p.tw(c[0], 8, True) + 4, iy, 8, rc or M.DIM, True)
    y = iy + rows_h[0] + 1
    gl = Image.open(M.G + "/ui_shop/glyph_%s.png" % c[4]).convert("RGBA").resize((round(10 * sc),) * 2, Image.LANCZOS)
    L = Image.new("RGBA", p.img.size); X, Y = p.px(ix, y + (rows_h[1] - 10) / 2); L.alpha_composite(gl, (round(X), round(Y))); p.img = Image.alpha_composite(p.img, L)
    p.text(c[3], ix + 13, y, 10, M.INK, True)
    used, over, need, room = lower_c(p, c, 7 + 92 + 4)
    M.frame(p, c, cs)
    out = scene.convert("RGBA"); out.alpha_composite(p.img, (p.ox, p.oy))
    return out.convert("RGB"), dict(fs=used, over=round(over, 1), need=round(need, 1), room=round(room, 1), chips=new_items(c), row_box=box)

def chip_sheet(out):   # small parts as a list (owner rule): the row on each card + the CD chip in K1 / K2 / K3, x1 and x4, at both sizes
    rows = []
    for R in ("1920", "1600"):
        sx = M.RES[R]["wh"][1] / 480.0 * .991
        for name, col in CDC:
            for cid in ("PL-1", "HL-1", "WN-8"):
                c = next(x for x in M.CH if x[0] == cid)
                cv_w = 260
                img, box = C.draw_row((cv_w, 30), new_items(c), sx, cv_w / 2, 6, col)
                bg = Image.new("RGBA", img.size, (120, 52, 40, 255)); bg.alpha_composite(img)
                rows.append((R, name, cid, bg.crop((box[0] - 4, 0, box[0] + box[2] + 6, 30))))
    fb = ImageFont.truetype(M.FONTF[True], 26, layout_engine=ImageFont.Layout.RAQM); fr = ImageFont.truetype(M.FONTF[False], 22, layout_engine=ImageFont.Layout.RAQM)
    Z = 4; colw = 190 * Z + 40
    H = 70 + 2 * (len(CDC) * (30 * Z + 46)) + 40
    S = Image.new("RGB", (40 + 3 * colw, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    d.text((20, 18), "s339u-detail r4c · ป้ายคูลดาวน์ (นาฬิกาทราย) 3 สีให้เลือก · ลำดับ HP · โจมตี · คูลดาวน์ · ที่เหลือ · ×4 (บน 1920 · ล่าง 1600)", font=fb, fill=(235, 238, 242))
    y = 70
    for i, (R, name, cid, im) in enumerate(rows):
        col = i % 3
        if col == 0 and i: y += 30 * Z + 46
        X = 20 + col * colw
        d.text((X, y), "%s · %s · %s" % (name, cid, R), font=fr, fill=(200, 210, 220))
        S.paste(im.resize((im.width * Z, im.height * Z), Image.NEAREST).convert("RGB"), (X, y + 32))
    S.save(out)

ROWT = {"PL-1": "PL-1 ร้าน · ไม่มีสกิล", "WY-2": "WY-2 มีแล้ว", "PT-6": "PT-6 ร้าน · สกิลยาวสุด", "WN-8": "WN-8 ร้าน · ดู Lv2", "HL-1": "HL-1 ร้าน · ไม่มีสกิล"}

def sheet(R, before, after, rep, out):
    sc = M.RES[R]["wh"][1] / 480.0
    x0, y0, x1, y1 = M.RES[R]["panel"]
    bx = (int(x0 * sc) - 40, int(y0 * sc) - 16, int(x1 * sc) + 40, int(y1 * sc) + 24)
    cw, ch = bx[2] - bx[0], bx[3] - bx[1]
    hd, lab = 70, 44
    W = 5 * cw + 6 * 16; H = hd + 2 * (ch + lab + 16) + 16
    S = Image.new("RGB", (W, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    fb = ImageFont.truetype(M.FONTF[True], 30, layout_engine=ImageFont.Layout.RAQM); fr = ImageFont.truetype(M.FONTF[False], 24, layout_engine=ImageFont.Layout.RAQM)
    d.text((16, 16), "s339u-detail r4c · ภาพจำลอง PIL (ไม่ใช่ Godot) · %s · 1:1 · แถวบน = V1 รอบก่อน (r4b) · แถวล่าง = V1 ใหม่ (r4c)" % M.RES[R]["key"], font=fb, fill=(235, 238, 242))
    for ri, (tag, shots) in enumerate((("r4b", before), ("r4c", after))):
        for ci, c in enumerate(M.CH):
            X = 16 + ci * (cw + 16); Y = hd + ri * (ch + lab + 16)
            t = "%s  |  %s" % (tag, ROWT[c[0]])
            d.text((X, Y + 4), t, font=fr, fill=(200, 210, 220))
            if ri == 1 and c[0] not in ("PL-1", "HL-1"):
                inf = rep["%s %s" % (R, c[0])]
                fs_t = "สกิลตัว %d" % inf["fs"] + ("  ! ล้น %.0f" % inf["over"] if inf["over"] > 0 else "")
                d.text((X + cw - d.textlength(fs_t, font=fr), Y + 4), fs_t, font=fr, fill=(255, 120, 110) if (inf["fs"] <= 6 or inf["over"] > 0) else (150, 200, 150))
            S.paste(shots[c[0]].crop(bx), (X, Y + lab))
    S.save(out)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    rep = {}
    for R in RESL:
        before, after = {}, {}
        for c in M.CH:
            before[c[0]] = M.build(R, c, "V1")[0]
            im, inf = build_c(R, c)
            after[c[0]] = im
            if c[0] == "PT-6": im.save("%s/s339u4c-%s-full-PT6.png" % (OUT, R))
            rep["%s %s" % (R, c[0])] = inf
            print(R, c[0], inf)
        sheet(R, before, after, rep, "%s/s339u4c-%s-sheet.png" % (OUT, R))
    chip_sheet(OUT + "/s339u4c-cd-chips.png")
    json.dump(rep, open(OUT + "/mock_report_r4c.json", "w"), indent=1, ensure_ascii=False)
