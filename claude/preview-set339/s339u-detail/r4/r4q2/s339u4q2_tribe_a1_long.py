# s339u-detail r4q cont. (A1 long line, owner: 'why leave a gap'): L1 heart→panel border · L2 card edge→panel border; icon+name centred on each line.
# from: tribe label A1 (owner: divider line, icon + name centred, no count) — PIL mock 1920 + 1600, TH + EN.
from PIL import Image, ImageDraw, ImageFont
FONT = 'D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-SemiBold.ttf'
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 20)
def m(R):  # 1920 coords -> R coords (via the badge px + UI scale ratio)
    if R == '1920x1061': return lambda x, y: (x, y), 1.0
    k = 1.875 / 2.2104
    return lambda x, y: (round(1320 + (x - 1575) * k), round(222 + (y - 262) * k)), k
def build(R):
    base = Image.open(f's339u4q2-{R}-after.png').convert('RGB'); px = base.load()
    f, k = m(R)
    a, b = f(1675, 325); c, d_ = f(1805, 372)
    pts = [(x, y) for x in range(a, c) for y in range(b, d_) if sum(px[x, y]) / 3 > 170]
    lx0, ly0 = min(p[0] for p in pts) - 2, min(p[1] for p in pts) - 2
    lx1, ly1 = max(p[0] for p in pts) + 3, max(p[1] for p in pts) + 3
    iw = next(x - lx0 for x in range(lx0 + 9, lx1) if not any(sum(px[x, y]) / 3 > 170 for y in range(ly0, ly1)))
    icon = base.crop((lx0, ly0, lx0 + iw, ly1))
    out = {}
    PR = {'1920x1061': 1876, '1600x900': 1580}[R]; CR = {'1920x1061': 1557, '1600x900': 1305}[R]; HX = f(1587, 0)[0]
    for lang, name, (x0, x1) in [('L1 TH', 'ภูติ', (HX, PR)), ('L2 TH', 'ภูติ', (CR, PR)), ('L2 EN', 'Spirit', (CR, PR))]:
        im = base.copy(); w = lx1 - lx0
        im.paste(im.crop((lx1 + 4, ly0, lx1 + 4 + w, ly1)), (lx0, ly0))
        dr = ImageDraw.Draw(im); F = ImageFont.truetype(FONT, max(10, round(16 * k)))
        cy = (ly0 + ly1) // 2
        tw = icon.width + round(6 * k) + dr.textlength(name, font=F)
        sx = round((x0 + x1) / 2 - tw / 2)
        im.paste(icon, (sx, cy - icon.height // 2))
        dr.text((sx + icon.width + round(6 * k), cy), name, font=F, fill=(242, 240, 235), anchor='lm')
        dr.line((x0, ly1 + round(4 * k), x1, ly1 + round(4 * k)), fill=(96, 110, 128), width=1)
        out[lang] = im
    bx0, by0 = f(1236, 300); bx1, by1 = f(1880, 600)
    return base, out, (bx0, by0, bx1, by1)
rows = []
for R in ['1920x1061', '1600x900']:
    base, out, box = build(R); Z = 2 if R.startswith('1920') else 2
    rows.append([(f'{R} L1 หัวใจ→ขอบแผง', out['L1 TH'], box, Z), (f'{R} L2 ขอบการ์ด→ขอบแผง', out['L2 TH'], box, Z), (f'{R} L2 อังกฤษ (Spirit สมมุติ)', out['L2 EN'], box, Z)])
W = sum((r[2][2] - r[2][0]) * r[3] + 10 for r in rows[0]) + 10
H = sum((r[0][2][3] - r[0][2][1]) * r[0][3] + 40 for r in rows) + 10
sheet = Image.new('RGB', (W, H), (24, 26, 30)); dr = ImageDraw.Draw(sheet); y = 10
for row in rows:
    x = 10
    for lab, im, box, Z in row:
        cw, ch = (box[2] - box[0]) * Z, (box[3] - box[1]) * Z
        dr.text((x, y), f'{lab} ×{Z}', fill=(255, 220, 120), font=T)
        sheet.paste(im.crop(box).resize((cw, ch), Image.NEAREST), (x, y + 28)); x += cw + 10
    y += ch + 40
sheet.save('s339u4q2-tribe-A1-longline.png'); print(sheet.size)
