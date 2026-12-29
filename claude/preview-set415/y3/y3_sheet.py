# set 415y-3: python -I y3_sheet.py <out.jpg> <part:first:step:count> ... : the creature to look at, picture by picture
import sys, re
from PIL import Image, ImageDraw
B = 'D:/GitHub/automon-scratch/s415y3'
rows = []
for a in sys.argv[2:]:
    p, f, s, n = a.split(':'); f, s, n = int(f), int(s), int(n)
    m = re.search(r'FOCUS \S+ uid \d+ \S+ at (-?\d+) (-?\d+)', open(f'{B}/logs/{p}.log', encoding='utf8').read())
    x0, y0 = min(max(int(m[1]) - 150, 0), 1620), min(max(int(m[2]) - 190, 0), 780)
    r = Image.new('RGB', (n * 240, 240))
    for i in range(n):
        try: im = Image.open(f'{B}/{p}/{p}_{f + i * s:04d}.jpg').crop((x0, y0, x0 + 300, y0 + 300)).resize((238, 238), 1)
        except FileNotFoundError: break
        ImageDraw.Draw(im).text((4, 4), f'{p} {f + i * s}', fill=(255, 255, 0), stroke_width=2, stroke_fill=(0, 0, 0))
        r.paste(im, (i * 240, 0))
    rows.append(r)
o = Image.new('RGB', (max(r.width for r in rows), 240 * len(rows)))
for i, r in enumerate(rows): o.paste(r, (0, i * 240))
o.save(sys.argv[1], quality=88)
