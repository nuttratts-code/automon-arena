# s339u-detail r4d (9 Dec) — PIL mock, OUTSIDE only (no Godot run). Owner picks: CD colour K3 pink (r4c) · A1 PT-6 ·
# B2 display-only long numbers (widest the PIL glyphs can draw) · C1 old rule ROW_N 4 (set 326 G1: chips 1–4 bottom row,
# 5–8 on the row above, ROW_STEP 10.46) · D1 next to the normal PT-6 card (r4c recipe in K3).
# Run (in this folder): python s339u4d_mock.py <out dir> [res ...]
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import s339u4_mock as M
import s339u4c_chips as C
import s339u4c_mock as P4

OUT = sys.argv[1] if len(sys.argv) > 1 else "."
RESL = sys.argv[2:] or ["1920", "1600"]
P4.CD_USE = P4.CDC[2][1]            # K3 pink (owner r4c)
ROW_N, ROW_STEP = 4, 10.46          # shop_card.gd (s342h/g) ROW_N + ROW_STEP
# B2: display-only long numbers (not game values). 999 = longest 3-digit form; "1.2K" cannot be drawn (PIL glyph set has no K)
ALL8 = [("hp", "999"), ("atk", "999"), ("cd", "12.5"), ("multi", "×10"), ("burn", "99"), ("shock", "99"), ("armor", "99"), ("heal", "99")]
PT6 = [c for c in M.CH if c[0] == "PT-6"][0]

def card_all8(R, c, sc):            # = P4.card_with_cd, but two rows (bottom row first, 5+ on the row above)
    cfg = M.RES[R]; x0, y0 = cfg["panel"][:2]
    crop = M.card_crop(R, c, "V1", sc, (x0 + 8, y0 + 7, 107, 92))
    sx = sc * .991
    top, cx, (bx, by, bw, bh) = P4.fit_row(crop, P4.OLD[c[0]], sx)
    a = np.asarray(crop).astype(np.float32).copy()
    ya, yb = by - 2, by + bh + 1
    for y in range(ya + 1, yb):
        t = (y - ya) / (yb - ya)
        a[y, bx - 2:bx + bw + 2] = a[ya, bx - 2:bx + bw + 2] * (1 - t) + a[yb, bx - 2:bx + bw + 2] * t
    base = Image.fromarray((a + .5).astype(np.uint8), "RGBA")
    boxes = []
    for ri in range((len(ALL8) + ROW_N - 1) // ROW_N):
        items = ALL8[ri * ROW_N:(ri + 1) * ROW_N]
        row, box = C.draw_row(base.size, items, sx, cx, top - round(ROW_STEP * sx * ri), P4.CD_USE)
        base.alpha_composite(row); boxes.append(box)
    return base, boxes

def card_box(R):                    # the panel card on screen px (for the zoom crops)
    cfg = M.RES[R]; sc = cfg["wh"][1] / 480.0; x0, y0 = cfg["panel"][:2]
    return (round((x0 + 8) * sc), round((y0 + 7) * sc), round((x0 + 8 + 107) * sc), round((y0 + 7 + 92) * sc))

def sheet(R, normal, full8, rep, out):
    sc = M.RES[R]["wh"][1] / 480.0
    x0, y0, x1, y1 = M.RES[R]["panel"]
    bx = (int(x0 * sc) - 40, int(y0 * sc) - 16, int(x1 * sc) + 40, int(y1 * sc) + 24)
    cw, ch = bx[2] - bx[0], bx[3] - bx[1]
    cb = card_box(R); z = 3
    zw, zh = (cb[2] - cb[0]) * z, (cb[3] - cb[1]) * z
    hd, lab, g = 84, 44, 16
    W = max(2 * cw, 2 * zw) + 3 * g; H = hd + ch + lab + g + zh + lab + g
    S = Image.new("RGB", (W, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    fb = ImageFont.truetype(M.FONTF[True], 30, layout_engine=ImageFont.Layout.RAQM); fr = ImageFont.truetype(M.FONTF[False], 24, layout_engine=ImageFont.Layout.RAQM)
    d.text((g, 10), "s339u-detail r4d · ภาพจำลอง PIL (ไม่ใช่ Godot) · %s · 1:1" % M.RES[R]["key"], font=fb, fill=(235, 238, 242))
    d.text((g, 46), "คูลดาวน์สี K3 ชมพู · ป้าย 1–4 แถวล่าง, 5–8 แถวบน (กฎเดิม ROW_N 4)", font=fr, fill=(200, 210, 220))
    tags = ("ปกติ · PT-6 ค่าจริง (HP 80 · โจมตี 6 · คูลดาวน์ 5)", "ป้ายครบ 8 · ค่าสมมติยาวสุด (ไม่ใช่ค่าเกม)")
    for i, (im, t) in enumerate(zip((normal, full8), tags)):
        X = g + i * (max(cw, zw) + g)
        d.text((X, hd + 4), t, font=fr, fill=(200, 210, 220))
        S.paste(im.crop(bx), (X, hd + lab))
        Y = hd + lab + ch + g
        d.text((X, Y + 4), "ซูม ×3 (การ์ด)", font=fr, fill=(160, 170, 180))
        S.paste(im.crop(cb).resize((zw, zh), Image.NEAREST), (X, Y + lab))
    S.save(out)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    rep = {}
    for R in RESL:
        normal, inf_n = P4.build_c(R, PT6)
        keep_card, keep_items = P4.card_with_cd, P4.new_items
        P4.card_with_cd, P4.new_items = card_all8, (lambda c: ALL8)
        full8, inf_8 = P4.build_c(R, PT6)
        P4.card_with_cd, P4.new_items = keep_card, keep_items
        sc = M.RES[R]["wh"][1] / 480.0; cb = card_box(R)
        rows = inf_8["row_box"]
        inf_8["rows_px"] = [dict(x=b[0], y=b[1], w=b[2], h=b[3], left_in_card=b[0], right_in_card=(cb[2] - cb[0]) - (b[0] + b[2])) for b in rows]
        inf_8["card_px_w"] = cb[2] - cb[0]
        rep[R] = dict(normal=inf_n, all8=inf_8)
        print(R, json.dumps(rep[R], ensure_ascii=False, default=str))
        full8.save("%s/s339u4d-%s-full-PT6-all8.png" % (OUT, R))
        sheet(R, normal, full8, rep, "%s/s339u4d-%s-sheet.png" % (OUT, R))
    json.dump(rep, open(OUT + "/mock_report_r4d.json", "w"), indent=1, ensure_ascii=False, default=str)
