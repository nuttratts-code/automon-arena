# s339u-detail r4r cont.: mock (probe-moved nodes, s339u4r_tribe.gd) | real (detail_panel.gd _tribe_line, s339u4r_tribe_real.gd)
# | diff (>24 → red over a dimmed real) per state × TH/EN, per size · + ★2 tab row. Panel crop = the r4r sheet box.
from PIL import Image, ImageDraw, ImageFont, ImageChops
import sys
SRC = 'D:/GitHub/automon-scratch/s342h/out_s339u4r_t'
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 20)
BOX = {'1920x1061': (1310, 268, 1890, 830), '1600x900': (1090, 228, 1580, 700)}
ROWS = [('1_board1', '1 เผ่า (วายุ)'), ('2_hl5', '2 เผ่า (HL-5)'), ('3_shop', 'การ์ดร้านค้า (ภูติ)')]
def diff(a, b):
    d = ImageChops.difference(a, b).convert('L').point(lambda v: 255 if v > 24 else 0)
    base = Image.blend(b, Image.new('RGB', b.size, (0, 0, 0)), 0.6)
    base.paste(Image.new('RGB', b.size, (255, 40, 40)), (0, 0), d)
    return base, sum(1 for v in d.get_flattened_data() if v) if hasattr(d, 'get_flattened_data') else sum(1 for v in d.getdata() if v)
for R, b in BOX.items():
    w, h = b[2] - b[0], b[3] - b[1]
    cells = []
    for s, rl in ROWS:
        for L, ll in [('TH', 'ไทย'), ('EN', 'อังกฤษ (ชื่อสมมติ)')]:
            m = Image.open(f'{SRC}/c{R}_{s}_A1_{L}.png').convert('RGB').crop(b)
            r = Image.open(f'{SRC}/c{R}_{s}_real_{L}.png').convert('RGB').crop(b)
            dimg, n = diff(m, r)
            cells.append([(f'{R} · {rl} · {ll} · ตัวอย่าง', m), (f'ของจริง (detail_panel.gd)', r), (f'จุดต่าง (แดง) {n} px', dimg)])
    r1 = Image.open(f'{SRC}/c{R}_2_hl5_real_TH.png').convert('RGB').crop(b)
    r2 = Image.open(f'{SRC}/c{R}_2_hl5_real_TH_s2.png').convert('RGB').crop(b)
    d2, n2 = diff(r1, r2)
    cells.append([(f'{R} · HL-5 ไทย · ของจริง ★1', r1), ('ของจริง กด ★2', r2), (f'★1 vs ★2 ต่าง (แดง) {n2} px', d2)])
    sheet = Image.new('RGB', (10 + 3 * (w + 10), 10 + len(cells) * (h + 40)), (24, 26, 30)); dr = ImageDraw.Draw(sheet)
    for ri, row in enumerate(cells):
        for ci, (lab, im) in enumerate(row):
            x, y = 10 + ci * (w + 10), 10 + ri * (h + 40)
            dr.text((x, y), lab, fill=(255, 220, 120), font=T)
            sheet.paste(im, (x, y + 28))
    sheet.save(f'D:/GitHub/automon-scratch/main/claude/preview-set339/s339u-detail/r4/r4r/s339u4r-{R}-tribe-mock-vs-real.png'); print(R, sheet.size)
