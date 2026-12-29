# s339u-detail r4m: ② white line on the picked board unit b_0_0 — picked vs closed, crop 1:1 + x3 zoom, both sizes
import sys
from PIL import Image, ImageDraw, ImageFont
SRC = sys.argv[2]; OUT = sys.argv[1]
FB = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 22)
CELL = {"1600x900": (1.875, (405.2359, 135.0692, 85.98932, 119.3488)), "1920x1061": (2.21041666666667, (413.423, 135.0692, 85.98938, 119.3488))}
for R, (ks, (x, y, w, h)) in CELL.items():
    X, Y, W, H = x * ks, y * ks, w * ks, h * ks
    box = (int(X - 0.1 * W), int(Y + 0.2 * H), int(X + 1.25 * W), int(Y + 1.25 * H))
    tiles = []
    for st, lab in (("3_board", "เลือกตัวอยู่ (แผงเปิด)"), ("4_closed", "ปิดแผงแล้ว (แตะที่ว่าง)")):
        c = Image.open("%s/c%s_%s.png" % (SRC, R, st)).convert("RGB").crop(box)
        zb = (int(c.width * 0.35), int(c.height * 0.05), int(c.width * 0.75), int(c.height * 0.45))
        z = c.crop(zb); z = z.resize((z.width * 3, z.height * 3), Image.NEAREST)
        t = Image.new("RGB", (c.width + z.width + 24, max(c.height, z.height) + 40), (14, 15, 19))
        t.paste(c, (8, 40)); t.paste(z, (c.width + 16, 40))
        ImageDraw.Draw(t).rectangle([8 + zb[0], 40 + zb[1], 8 + zb[2], 40 + zb[3]], outline=(255, 60, 60))
        ImageDraw.Draw(t).text((8, 8), "%s · จอ %s · ขวา = ขยาย ×3 (กรอบแดง)" % (lab, R), font=FB, fill=(255, 220, 140))
        tiles.append(t)
    s = Image.new("RGB", (max(t.width for t in tiles), sum(t.height for t in tiles)), (14, 15, 19)); yy = 0
    for t in tiles: s.paste(t, (0, yy)); yy += t.height
    s.save("%s/s339u4m2-%s-outline.png" % (OUT, R))
