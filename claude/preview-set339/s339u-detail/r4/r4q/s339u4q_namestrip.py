# s339u-detail r4q: name strip r4o | faux bold | Bold file (x3, nearest) from s342h/out_s339u4q shots + S339U4Q_NAME screen rects,
# then the shop row with the longest names (TH + EN) per font (x2). Numbers: % letter pixels >= 235 white.
import re, sys
from PIL import Image, ImageDraw, ImageFont
B = 'D:/GitHub/automon-scratch/s342h/'
OUT = sys.argv[1]
ST = [('n0', 'n0_r4o', 'r4o (ตอนนี้ SemiBold)'), ('n1', 'n1_emb', 'ตัวหนาเทียม (embolden 0.5)'), ('n2', 'n2_bold', 'Bold จริง (ไฟล์ใหม่)')]
Z = 3
F = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 15)
def white(c):
    g = c.convert('L'); px = g.load()
    ink = [px[x, y] for x in range(g.width) for y in range(g.height) if px[x, y] >= 180]
    return sum(1 for p in ink if p >= 235) / max(1, len(ink))
for R in ['1920x1061', '1600x900']:
    L = open(B + f's339u4q_names_{R}.log', encoding='utf-8', errors='ignore').read().splitlines()
    rect = {}
    for s in L:
        m = re.match(r'S339U4Q_NAME (n\dL?) (\S+) text=(.+?) fs=(\d+) room=\S+ w=\S+ px_origin=\(([-\d.]+), ([-\d.]+)\) px_scale=\(([-\d.]+), ([-\d.]+)\)', s)
        if m and 'Card3D' not in m[2]:
            rect.setdefault(m[2], {})[m[1]] = (m[3], int(m[4]), float(m[5]), float(m[6]), float(m[7]))
    rows = [k for k in rect if 'n0' in rect[k]]
    rows.sort(key=lambda k: ('DetailPanel' in k, 'Bench' in k, rect[k]['n0'][2]))
    shots = {st: Image.open(B + f'out_s339u4q/c{R}_{f}.png').convert('RGB') for st, f, _ in ST}
    longs = {st: Image.open(B + f'out_s339u4q/c{R}_{f}_long.png').convert('RGB') for st, f, _ in ST}
    sc0 = rect[rows[0]]['n0'][4]
    cw, ch = int(70 * sc0), int(18 * sc0) + 4
    shop = [k for k in rows if 'DetailPanel' not in k and 'Bench' not in k]
    xs = [rect[k]['n0'][2] for k in shop]; y = rect[shop[0]]['n0'][3]
    lbox = (int(min(xs)) - 20, int(y) - int(60 * sc0), int(max(xs)) + int(96 * sc0), int(y) + int(22 * sc0))
    lw, lh = lbox[2] - lbox[0], lbox[3] - lbox[1]
    W = max(170 + len(ST) * (cw * Z + 16), lw + 20); H = 40 + len(rows) * (ch * Z + 26) + 40 + len(ST) * (lh + 34)
    sheet = Image.new('RGB', (W, H), (24, 26, 30)); d = ImageDraw.Draw(sheet)
    d.text((8, 8), f'{R} · ชื่อบนการ์ด ×{Z} · ใต้ภาพ: % พิกเซลตัวอักษรที่ขาว ≥235 · ขนาดฟอนต์ที่การ์ดเลือก (7 = ไม่ถูกย่อ)', fill=(230, 230, 230), font=F)
    for i, (st, f, lab) in enumerate(ST):
        d.text((170 + i * (cw * Z + 16), 24), lab, fill=(255, 220, 120), font=F)
    for r, k in enumerate(rows):
        txt, fs, x, yy, sc = rect[k]['n0']
        y0 = 40 + r * (ch * Z + 26)
        where = 'แผง' if 'DetailPanel' in k else ('ม้านั่ง' if 'Bench' in k else 'ร้าน')
        d.text((8, y0 + 30), f'{where}\n{txt}', fill=(220, 220, 220), font=F)
        box = (int(x) - 6, int(yy) - 2, int(x) - 6 + cw, int(yy) - 2 + ch)
        for i, (st, f, _) in enumerate(ST):
            c = shots[st].crop(box)
            X = 170 + i * (cw * Z + 16)
            sheet.paste(c.resize((cw * Z, ch * Z), Image.NEAREST), (X, y0))
            d.text((X, y0 + ch * Z + 3), f'≥235: {white(c):.0%} · ขนาด {rect[k][st][1]}', fill=(200, 200, 200), font=F)
    y0 = 40 + len(rows) * (ch * Z + 26) + 10
    d.text((8, y0), 'ชื่อยาวสุดบนการ์ดร้าน (ทดสอบ: ไทยยาวสุด ป้อมปราการเหล็ก · อังกฤษยาวสุด) ขนาดจริง ×1', fill=(230, 230, 230), font=F)
    y0 += 30
    for i, (st, f, lab) in enumerate(ST):
        d.text((10, y0), lab, fill=(255, 220, 120), font=F)
        sheet.paste(longs[st].crop(lbox), (10, y0 + 18))
        y0 += lh + 34
    sheet.save(f'{OUT}/s339u4q-{R}-names-bold.png')
    print(R, 'rows', len(rows), 'size', sheet.size)
