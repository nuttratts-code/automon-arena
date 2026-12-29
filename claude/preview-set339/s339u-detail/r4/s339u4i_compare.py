# s339u-detail r4i (9 Dec) — compare sheet: r4h PIL mock | r4i Godot sample shot (s342h, s339u4i_panel.gd.txt), 1:1, 1920 + 1600.
# Row 1: PT-6 normal mock | game · PT-6 long mock | game. Row 2: the other 4 game shots (PL-1 shop · WY-2 owned · WN-8 Lv2 · no skill).
# Run (in this folder): python s339u4i_compare.py <godot out dir> <sheet out dir>
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import s339u4g_mock as G, s339u4h_mock as Hh
import s339u4_mock as M, s339u4e_mock as E
from PIL import Image, ImageDraw, ImageFont
GO, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
fb = ImageFont.truetype(M.FONTF[True], 30, layout_engine=ImageFont.Layout.RAQM)
fr = ImageFont.truetype(M.FONTF[False], 24, layout_engine=ImageFont.Layout.RAQM)
G.panel_rect = Hh.rect_h
for R in ("1920", "1600"):
    sc = M.RES[R]["wh"][1] / 480.0
    gi = json.load(open("%s/r4i_%s_mock.json" % (GO, R)))
    mx0, my0, mx1, my1 = [v * sc for v in Hh.rect_h(R)]
    gx0, gy0, gx1, gy1 = gi["panel_px"]
    box = (int(min(mx0, gx0)) - 24, int(my0) - 16, int(max(mx1, gx1)) + 24, int(my1) + 22)
    box = (box[0], box[1], min(box[2], M.RES[R]["wh"][0]), box[3])
    mn, _ = G.build_f(R, E.PT6, G.NORMAL, False)
    ml, _ = G.build_f(R, E.PT6, G.LONG, True)
    g = lambda n: Image.open("%s/r4i_%s_%s.png" % (GO, R, n)).convert("RGB")
    row1 = [(mn, "mock r4h · PT-6"), (g("3_tallest_PT6"), "เกม r4i · PT-6"), (ml, "mock r4h · ค่ายาว"), (g("6_PT6_long"), "เกม r4i · ค่ายาว")]
    row2 = [(g("1_shop_PL1"), "เกม · PL-1 ในร้าน"), (g("2_owned_WY2"), "เกม · WY-2 ของเรา"), (g("4_WN8_lv2"), "เกม · WN-8 Lv2"), (g("5_noskill"), "เกม · ไม่มีสกิล " + gi.get("no_skill_id", ""))]
    cw, ch = box[2] - box[0], box[3] - box[1]
    gp, hd, lab = 16, 84, 40
    W = 4 * cw + 5 * gp; H = hd + 2 * (lab + ch) + gp
    S = Image.new("RGB", (W, H), (18, 22, 28)); d = ImageDraw.Draw(S)
    d.text((gp, 10), "s339u-detail r4i · แผง r4h ในเกมจริง (Godot, ตัวอย่าง s342h) เทียบ mock · %s · 1:1" % M.RES[R]["key"], font=fb, fill=(235, 238, 242))
    d.text((gp, 46), "ค่าสมมติ: โบนัสเขียว + รูน 3 อัน = ของปลอมชุดเดียวกับ mock ทุกตัว · แผงเกมกว้าง %.1f หน่วย (mock %.1f) · ขอบขวาห่างขอบจอ %d px" % (gi["panel_w"], Hh.rect_h(R)[2] - Hh.rect_h(R)[0], gi["right_gap_px"]), font=fr, fill=(200, 210, 220))
    for ri, row in enumerate((row1, row2)):
        Y = hd + ri * (lab + ch)
        for i, (im, t) in enumerate(row):
            X = gp + i * (cw + gp)
            d.text((X, Y + 6), t, font=fr, fill=(200, 210, 220))
            S.paste(im.crop(box), (X, Y + lab))
    S.save("%s/s339u4i-%s-sheet.png" % (OUT, R))
    print(R, S.size, box)
