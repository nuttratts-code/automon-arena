# set 402e spot 2 sheets + clip: python s402e2_sheet.py <shots root> <out dir> <IBM Plex Thai ttf>
import sys, os
from PIL import Image, ImageDraw, ImageFont
R, O, F = sys.argv[1:4]
f = ImageFont.truetype(F, 28)
ROWS = [('now', 'ตอนนี้ · การ์ดซ้ำ (ใบ 1, 2) โยก + แสงวูบวาบ เหมือนการ์ดอัปดาว (ใบ 3)'), ('a1', 'A1 · การ์ดซ้ำไม่โยก แสงนิ่ง · การ์ดอัปดาวเหมือนเดิม'), ('a2', 'A2 · การ์ดซ้ำไม่โยก แสงยังวูบวาบเบาๆ · การ์ดอัปดาวเหมือนเดิม')]
def shot(v, i, l='th', s='1920x1080'): return Image.open(f'{R}/{s}/{l}-{v}-{i:03d}.png').convert('RGB')
def sheet(name, cells, k=1, rows=ROWS):
    ims = {v: [shot(v, i, l, s).crop(b) if b else shot(v, i, l, s) for l, s, i, b in cells] for v, _ in rows}
    W = max(round(c.width * k) for c in ims[rows[0][0]]); H = sum(round(c.height * k) + 10 for c in ims[rows[0][0]]) + 48
    im = Image.new('RGB', (W + 40, len(rows) * H + 14), (20, 23, 28)); d = ImageDraw.Draw(im); y = 6
    for v, t in rows:
        d.text((20, y), t, font=f, fill=(240, 205, 100)); y += 48
        for c in ims[v]:
            c = c if k == 1 else c.resize((round(c.width * k), round(c.height * k)), Image.LANCZOS)
            im.paste(c, (20, y)); y += c.height + 10
    return im if name is None else (im.save(f'{O}/{name}.png'), print(name, im.size))
B = '1920x1080'
sheet('s402e-2-shop-th', [('th', B, 45, None)]); sheet('s402e-2-shop-en', [('en', B, 45, None)])
C = (515, 20, 1200, 236)
sheet('s402e-2-cards-zoom', [('th', B, 15, C), ('th', B, 45, C)], 2)
sheet('zoom-1600', [('th', '1600x900', 45, (430, 17, 1000, 197))], 3)
if len(sys.argv) > 4:
    os.makedirs(O + '/clip', exist_ok=True)
    for i in range(120): sheet(None, [('th', B, i, None)]).save(f'{O}/clip/{i:03d}.png')
