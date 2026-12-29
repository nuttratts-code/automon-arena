# set 402d spot 1 sheets: python s402d_sheet.py <shots root> <out dir> <a NotoSans/IBM Plex Thai ttf>
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
R, O, F = sys.argv[1:4]
f = ImageFont.truetype(F, 28)
ROWS = [('now', 'ตอนนี้'), ('a1', 'A1 · ธรรมดา เขียว ทอง เข้มลงเท่าการ์ดฟ้า'), ('a2', 'A2 · เข้มลงเฉพาะการ์ดธรรมดา')]
def shot(v, l='th', s='1920x1080'): return Image.open(f'{R}/{s}/{l}-{v}.png').convert('RGB')
def sheet(name, box, k, l='th', s='1920x1080', tails=('',), rows=ROWS):
    bw, bh = round((box[2] - box[0]) * k), round((box[3] - box[1]) * k)
    im = Image.new('RGB', (bw + 40, len(rows) * (len(tails) * (bh + 10) + 48) + 14), (20, 23, 28)); d = ImageDraw.Draw(im); y = 6
    for v, t in rows:
        d.text((20, y), t, font=f, fill=(240, 205, 100)); y += 48
        for tl in tails:
            c = shot(v + tl, l, s).crop(box)
            im.paste(c if k == 1 else c.resize((bw, bh), Image.LANCZOS), (20, y)); y += bh + 10
    im.save(f'{O}/{name}.png'); print(name, im.size)
sheet('s402d-1-shop-th', (110, 5, 1810, 340), 1)
sheet('s402d-1-shop-en', (110, 5, 1810, 340), 1, 'en')
sheet('s402d-1-footer-zoom', (640, 196, 1790, 240), 1.6, tails=('', '-red'))
sheet('zoom3', (640, 190, 1100, 240), 3, tails=('',))
sheet('zoom3b', (1320, 190, 1790, 240), 3, tails=('',))
sheet('zoom3-1600', (520, 158, 920, 200), 3, s='1600x900', tails=('', '-red'))
# contrast of the price against the footer beside it
def lum(c):
    c = np.asarray(c, float) / 255; c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); return c @ [.2126, .7152, .0722]
cr = lambda a, b: (max(a, b) + .05) / (min(a, b) + .05)
G = sys.argv[4]
for n in ['mute', 'r-unc', 'r-rare', 'r-epic', 'r-legend']:
    o = []
    for p in (f'{G}/data/ui_shop', f'{R}/frames'):
        b = lum(np.asarray(Image.open(f'{p}/card_frame_{n}.png').convert('RGB'))[368, 400]); o += [round(cr(lum(c), b), 1) for c in ((255, 255, 255), (255, 106, 90))]
    print(n, 'white, red now', o[:2], 'new', o[2:])
