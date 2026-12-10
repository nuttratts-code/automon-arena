# s339u-detail r4r cont. 4 sheet: lifted-card drop shadow cut at the shop frame's gold line (owner A1 · B1 · D2).
# Same frame (time frozen) shot twice by s342h/g tools/card3d_test/s339u4r_drop_shot.gd: cut off (= old) | cut on (= new) | diff ×4.
# Run: python s339u4r4_drop_sheet.py <out_s339u4r4 dir> <sheet.png>
import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
src, dst = sys.argv[1], sys.argv[2]
S = 3
F = ImageFont.truetype("C:/Windows/Fonts/tahoma.ttf", 22)
rows = [  # (label, size tag, state, crop box, gold line row)
    ("1920 · วางเมาส์ (ยก 5)", "1920", "1_hover2", (1030, 150, 1375, 292), 250),
    ("1920 · กดเปิดแผง + วางเมาส์ (ยก 8)", "1920", "3_pick2_hover", (1030, 150, 1375, 292), 250),
    ("1600 · วางเมาส์ (ยก 5)", "1600", "1_hover2", (865, 128, 1150, 248), 212),
    ("1600 · กดเปิดแผง + วางเมาส์ (ยก 8)", "1600", "3_pick2_hover", (865, 128, 1150, 248), 212),
]
tiles = []
for lab, t, st, box, line in rows:
    a = Image.open(f"{src}/a{t}_{st}_cutoff.png").convert("RGB").crop(box)
    b = Image.open(f"{src}/a{t}_{st}_cuton.png").convert("RGB").crop(box)
    d = ImageChops.difference(a, b).point(lambda v: min(255, v * 4))
    w, h = a.size
    big = [im.resize((w * S, h * S), Image.NEAREST) for im in (a, b, d)]
    gap = 12
    tile = Image.new("RGB", (3 * w * S + 2 * gap, h * S + 40), (24, 24, 28))
    dr = ImageDraw.Draw(tile)
    for i, (im, cap) in enumerate(zip(big, ("ก่อน (ไม่ตัด)", "หลัง (ตัดที่เส้นทอง)", "ต่าง ×4"))):
        x = i * (w * S + gap)
        tile.paste(im, (x, 40))
        dr.text((x + 6, 8), f"{lab} · {cap}", font=F, fill=(235, 235, 235))
        y = 40 + (line - box[1]) * S
        dr.line([(x, y), (x + 14, y)], fill=(255, 60, 60), width=2)  # red tick = first gold-line row
    tiles.append(tile)
# bench hand: no frame → nothing cut (after shot, hover n_1)
bh = Image.open(f"{src}/a1920_6_bench_hover.png").convert("RGB").crop((800, 940, 1130, 1061))
bh = bh.resize((bh.width * 2, bh.height * 2), Image.NEAREST)
bt = Image.new("RGB", (tiles[0].width, bh.height + 40), (24, 24, 28))
bt.paste(bh, (0, 40))
ImageDraw.Draw(bt).text((6, 8), "1920 · ม้านั่ง (การ์ดในมือ) วางเมาส์ ×2 · ไม่มีกรอบ เงาตกบนฉาก → ไม่ตัด (B1 เช็กแล้ว)", font=F, fill=(235, 235, 235))
tiles.append(bt)
W = max(t.width for t in tiles)
H = sum(t.height for t in tiles) + 16 * (len(tiles) - 1)
sheet = Image.new("RGB", (W, H), (12, 12, 14))
y = 0
for t in tiles:
    sheet.paste(t, (0, y))
    y += t.height + 16
sheet.save(dst)
print(sheet.size)
