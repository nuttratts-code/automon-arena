# s339u-detail r4q cont.: card names before (r4o SemiBold, out_s339u4q_b) | after (E1 faux bold 0.5, out_s339u4q_c).
# Name strip x3 nearest (shop row: flat card name rects from s339u4q_names_{R}.log) + whole screen before / after.
import re, sys
from PIL import Image, ImageDraw, ImageFont
B = 'D:/GitHub/automon-scratch/s342h/'
OUT = sys.argv[1]
Z = 3
F = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 16)
for R in ['1920x1061', '1600x900']:
    rect = []
    for s in open(B + f's339u4q_names_{R}.log', encoding='utf-8', errors='ignore'):
        m = re.match(r'S339U4Q_NAME n0 (\S+) text=.+? px_origin=\(([-\d.]+), ([-\d.]+)\) px_scale=\(([-\d.]+)', s)
        if m and 'Card3D' not in m[1] and '/Shop/' in m[1]:
            rect.append((float(m[2]), float(m[3]), float(m[4])))
    sc = rect[0][2]
    x0 = int(min(r[0] for r in rect)) - 8; x1 = int(max(r[0] for r in rect) + 94 * sc)
    y0 = int(rect[0][1]) - 4; y1 = int(rect[0][1] + 20 * sc)
    imgs = {}
    for lab, f in [('ก่อน: r4o SemiBold', f'out_s339u4q_b/c{R}_4_shop.png'), ('หลัง: E1 ตัวหนาเทียม 0.5 (ชื่อเท่านั้น)', f'out_s339u4q_c/c{R}_4_shop.png')]:
        imgs[lab] = Image.open(B + f).convert('RGB')
    w, h = (x1 - x0) * Z, (y1 - y0) * Z
    sheet = Image.new('RGB', (w + 20, 40 + 2 * (h + 34)), (24, 26, 30)); d = ImageDraw.Draw(sheet)
    d.text((10, 8), f'{R} · แถวชื่อการ์ดร้านค้า ×{Z} (พิกเซลจริง ขยายแบบไม่เบลอ)', fill=(230, 230, 230), font=F)
    for i, (lab, im) in enumerate(imgs.items()):
        y = 40 + i * (h + 34)
        d.text((10, y), lab, fill=(255, 220, 120), font=F)
        sheet.paste(im.crop((x0, y0, x1, y1)).resize((w, h), Image.NEAREST), (10, y + 24))
    sheet.save(f'{OUT}/s339u4q2-{R}-names-before-after.png')
    full = Image.new('RGB', (im.width, 2 * im.height + 80), (24, 26, 30)); d = ImageDraw.Draw(full)
    for i, (lab, im) in enumerate(imgs.items()):
        d.text((10, 8 + i * (im.height + 40)), f'{R} · {lab}', fill=(255, 220, 120), font=F)
        full.paste(im, (0, 34 + i * (im.height + 40)))
    full.save(f'{OUT}/s339u4q2-{R}-fullscreen-before-after.png')
    print(R, 'strip box', (x0, y0, x1, y1), 'cards', len(rect))
