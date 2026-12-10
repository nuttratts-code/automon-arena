# s339u-detail r4m: pop-frame sheet for ① (picked shop / bench card rises 8 UI). Uses the shots already taken by
# s342h/g tools/card3d_test/s339u4m_check.gd (out_s339u4m/c{R}_{case}_pop00..09.png = 10 frames right after the tap, + the settled shot).
# Measures the lift per frame by matching the card's inside band against frame 00 (whole screen px).
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont
SRC = sys.argv[2] if len(sys.argv) > 2 else "D:/GitHub/automon-scratch/s342h/out_s339u4m"
OUT = sys.argv[1]; SUF = sys.argv[3] if len(sys.argv) > 3 else ""
F = ImageFont.truetype("C:/Windows/Fonts/tahoma.ttf", 18); FB = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 22)
# cell rects in UI units from s339u4m_check logs (S339U4M lines); ks = screen h / 480
CASES = {"1600x900": (1.875, {"1_shop": (378.21, 17.0, 107.0, 92.0), "2_bench": (278.2595, 376.8006, 99.082, 85.0994)}),
         "1920x1061": (2.21041666666667, {"1_shop": (385.21, 17.0, 107.0, 92.0), "2_bench": (281.7595, 376.8006, 99.082, 85.0994)})}
NAME = {"1_shop": "ร้าน (ช่อง 2)", "2_bench": "ม้านั่ง (ช่อง 2)"}
def lift(a0, ak, x0, x1, y0, y1):
    band0 = a0[:, x0:x1].astype(int); bk = ak[:, x0:x1].astype(int)
    best = (1e18, 0)
    for s in range(-6, 30):
        d = np.abs(bk[y0:y1] - band0[y0 + s:y1 + s]).mean()
        best = min(best, (d, s))
    return best[1]
for R, (ks, cs) in CASES.items():
    rows = []
    for case, (cx, cy, cw, ch) in cs.items():
        X, Y, W, H = cx * ks, cy * ks, cw * ks, ch * ks
        box = (int(X - 0.45 * W), max(0, int(Y - 0.35 * H)), int(X + 1.45 * W), int(Y + H + 0.1 * H))
        names = ["%s/c%s_%s_pop%02d.png" % (SRC, R, case, f) for f in range(10)] + ["%s/c%s_%s.png" % (SRC, R, case)]
        ims = [Image.open(n).convert("RGB") for n in names]
        a0 = np.asarray(ims[0])
        # card inside band: middle 60 % of the cell width, from 25 % to 75 % of its height
        bx0, bx1 = int(X + 0.2 * W), int(X + 0.8 * W); by0, by1 = int(Y + 0.25 * H), int(Y + 0.75 * H)
        lifts = [lift(a0, np.asarray(im), bx0, bx1, by0, by1) for im in ims]
        # top edge of the resting card in frame 00 (strongest row edge near the cell top)
        g = np.abs(np.diff(a0[int(Y) - 8:int(Y) + 30, bx0:bx1].astype(int).sum(2), axis=0)).mean(1)
        top0 = int(Y) - 8 + int(g.argmax()) + 1
        tiles = []
        for i, (im, L) in enumerate(zip(ims, lifts)):
            c = im.crop(box); d = ImageDraw.Draw(c)
            yl = top0 - box[1]
            for x in range(0, c.width, 8): d.line([(x, yl), (x + 4, yl)], fill=(255, 60, 60))
            if L: d.line([(0, yl - L), (c.width, yl - L)], fill=(80, 220, 255))
            lab = ("เฟรม %d" % i) if i < 10 else "นิ่งแล้ว"
            t = Image.new("RGB", (c.width, c.height + 30), (24, 26, 32)); t.paste(c, (0, 30))
            ImageDraw.Draw(t).text((6, 4), "%s · ยก %d px" % (lab, L), font=F, fill=(240, 240, 240))
            tiles.append(t)
        rows.append((case, tiles, lifts))
    tw, th = rows[0][1][0].size; tw = max(r[1][0].width for r in rows)
    COLS = 6; gap = 8
    hdr = 40
    blocks = []
    for case, tiles, lifts in rows:
        nr = (len(tiles) + COLS - 1) // COLS
        bw = COLS * (tw + gap) + gap; bh = hdr + nr * (tiles[0].height + gap)
        b = Image.new("RGB", (bw, bh), (14, 15, 19)); d = ImageDraw.Draw(b)
        tt = " ภาพละ 1/60 วิ (ล็อกเวลา)" if SUF else " (เวลาจริงห่าง > 1/60 วิ เพราะบันทึกภาพช้า)"
        d.text((gap, 8), ("%s · จอ %s · ภาพต่อกันทีละเฟรม" % (NAME[case], R)) + tt + " · เส้นแดงประ = ขอบบนการ์ดตอนนิ่ง · เส้นฟ้า = ขอบบนตอนยก", font=FB, fill=(255, 220, 140))
        for i, t in enumerate(tiles):
            b.paste(t, (gap + (i % COLS) * (tw + gap), hdr + (i // COLS) * (t.height + gap)))
        blocks.append(b)
        print(R, case, "lift px per frame:", lifts)
    sheet = Image.new("RGB", (max(b.width for b in blocks), sum(b.height for b in blocks)), (14, 15, 19))
    y = 0
    for b in blocks: sheet.paste(b, (0, y)); y += b.height
    sheet.save("%s/s339u4m%s-%s-pop-frames.png" % (OUT, SUF, R))
