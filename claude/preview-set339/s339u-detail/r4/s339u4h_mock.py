# s339u-detail r4h (9 Dec) — PIL mock, OUTSIDE only. Owner after r4g: "why not grow right?" → pick K1: keep the K2 LEFT edge,
# panel grows to the RIGHT to the measured need (2 cells per row as r4g). Sheet = r4g | r4h normal | r4h long + zoom, 1920 + 1600.
# Run (in this folder): python s339u4h_mock.py <out dir> [res ...]
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import s339u4g_mock as G
import s339u4_mock as M, s339u4e_mock as E
from PIL import Image, ImageDraw

OUT = sys.argv[1] if len(sys.argv) > 1 else "."
RESL = sys.argv[2:] or ["1920", "1600"]
G_RECT = G.panel_rect
G.TAG = "r4h"; G.LABELS = ("r4g รอบที่แล้ว (ยืดซ้าย)", "r4h · ยืดขวา · PT-6 ค่าเดิม", "r4h · ยืดขวา · ค่ายาวครบ 8 ช่อง")
G.SUB = lambda lr: "แผงกว้าง %.0f หน่วย (เดิม %.0f) ขอบซ้ายที่เดิม ยืดไปทางขวา (K1) · ขอบขวาห่างขอบจอ %d px" % (lr["panel_w"], lr["k2_w"], lr["right_margin_px"])

def rect_h(R):                    # K1: left edge = K2 x0, width = r4g measured need
    gx0, y0, x1, y1 = G_RECT(R); x0 = M.RES[R]["panel"][0]
    return (x0, y0, x0 + (x1 - gx0), y1)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    allrep = {}
    for R in RESL:
        g_img, _ = G.build_f(R, E.PT6, G.NORMAL, False)        # r4g (old rect)
        G.panel_rect = rect_h
        nimg, nr = G.build_f(R, E.PT6, G.NORMAL, False)
        limg, lr = G.build_f(R, E.PT6, G.LONG, True)
        sc = M.RES[R]["wh"][1] / 480.0; W = M.RES[R]["wh"][0]
        for r in (nr, lr): r.update(right_margin_px=W - r["panel_right_px"])
        allrep[R] = dict(normal=nr, long=lr)
        print(R, json.dumps({k: lr[k] for k in ("panel_w", "panel_left_px", "panel_right_px", "right_margin_px", "col_bottom", "skill_fs")}))
        limg.save("%s/s339u4h-%s-full-PT6-long.png" % (OUT, R))
        # sheet: crop box spans the r4g rect and the r4h rect
        G.F4.panel_rect = G_RECT
        G.sheet(R, g_img, nimg, limg, allrep[R], "%s/s339u4h-%s-sheet.png" % (OUT, R))
        G.panel_rect = G_RECT
        im = Image.open(M.CLOSED % M.RES[R]["key"]).convert("RGB"); d = ImageDraw.Draw(im)
        for rc, col in ((G_RECT(R), (80, 200, 255)), (rect_h(R), (255, 70, 70))):
            d.rectangle([rc[0] * sc, rc[1] * sc, rc[2] * sc, rc[3] * sc], outline=col, width=4)
        im.save("%s/s339u4h-%s-cover-check.png" % (OUT, R))
    json.dump(allrep, open(OUT + "/mock_report_r4h.json", "w"), indent=1, ensure_ascii=False)
