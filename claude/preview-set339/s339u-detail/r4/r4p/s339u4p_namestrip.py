# s339u-detail r4p: name strip r4o | C1a | C1b (×3, nearest) from s342h/out_s339u4p2 shots + S339U4P_NAME screen rects; numbers under each crop
import re, sys
from PIL import Image, ImageDraw, ImageFont
B = 'D:/GitHub/automon-scratch/s342h/'
OUT = sys.argv[1]
ST = [('n0', 'n0_r4o', 'r4o (ตอนนี้)'), ('n1', 'n1_C1a', 'C1a พิกเซลเต็ม ที่เดิม'), ('n2', 'n2_C1b', 'C1b + จุดเริ่มบนพิกเซลเต็ม')]
Z = 3
try: F = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 15)
except Exception: F = ImageFont.load_default()
for R in ['1920x1061', '1600x900']:
    L = open(B + f's339u4p2_names_{R}.log', encoding='utf-8', errors='ignore').read().splitlines()
    rect = {}
    for s in L:
        m = re.match(r'S339U4P_NAME (n\d) (\S+) text=(\S+) px_origin=\(([-\d.]+), ([-\d.]+)\) px_scale=\(([-\d.]+), ([-\d.]+)\)', s)
        if m and 'Card3D' not in m[2]:
            rect.setdefault(m[2], {})[m[1]] = (m[3], float(m[4]), float(m[5]), float(m[6]))
    rows = [k for k in rect if 'n0' in rect[k]]
    rows.sort(key=lambda k: ('DetailPanel' in k, 'Bench' in k, rect[k]['n0'][1]))
    shots = {st: Image.open(B + f'out_s339u4p2/c{R}_{f}.png').convert('RGB') for st, f, _ in ST}
    sc0 = rect[rows[0]]['n0'][3]
    cw, ch = int(70 * sc0), int(18 * sc0) + 4
    W = 170 + len(ST) * (cw * Z + 16); H = 40 + len(rows) * (ch * Z + 26)
    sheet = Image.new('RGB', (W, H), (24, 26, 30)); d = ImageDraw.Draw(sheet)
    d.text((8, 8), f'{R} · ชื่อบนการ์ด ×{Z} (ทุกใบ = การ์ด 3D ตอนวาง) · ตัวเลขใต้ภาพ: % พิกเซลตัวอักษรที่ขาว ≥235 · ขอบบนตัวอักษร (px)', fill=(230, 230, 230), font=F)
    for i, (st, f, lab) in enumerate(ST):
        d.text((170 + i * (cw * Z + 16), 24), lab, fill=(255, 220, 120), font=F)
    for r, k in enumerate(rows):
        txt, x, y, sc = rect[k]['n0']
        y0 = 40 + r * (ch * Z + 26)
        where = 'แผง' if 'DetailPanel' in k else ('ม้านั่ง' if 'Bench' in k else 'ร้าน')
        d.text((8, y0 + 30), f'{where}\n{txt}', fill=(220, 220, 220), font=F)
        box = (int(x) - 6, int(y) - 2, int(x) - 6 + cw, int(y) - 2 + ch)
        for i, (st, f, _) in enumerate(ST):
            c = shots[st].crop(box)
            g = c.convert('L'); px = g.load()
            ink = [(xx, yy, px[xx, yy]) for xx in range(g.width) for yy in range(g.height) if px[xx, yy] >= 180]
            hi = sum(1 for p in ink if p[2] >= 235) / max(1, len(ink))
            top = min((p[1] for p in ink), default=-1) + box[1]
            X = 170 + i * (cw * Z + 16)
            sheet.paste(c.resize((cw * Z, ch * Z), Image.NEAREST), (X, y0))
            d.text((X, y0 + ch * Z + 3), f'≥235: {hi:.0%} · บน {top}', fill=(200, 200, 200), font=F)
    sheet.save(f'{OUT}/s339u4p-{R}-names-C1.png')
    print(R, 'rows', len(rows))
