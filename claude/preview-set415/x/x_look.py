# set 415x: contact sheet of the zoom crops. usage: python -I x_look.py <out.jpg> <part:first:step> ...
import sys, re
from PIL import Image, ImageDraw
B = 'D:/GitHub/automon-scratch/s415x'
rows = []
for a in sys.argv[2:]:
    p, f, st = a.split(':')
    m = re.search(r'FOCUS \S+ uid \d+ \S+ at (-?\d+) (-?\d+)', open(f'{B}/logs/{p}.log', encoding='utf8').read())
    x, y = map(int, m.groups())
    r = Image.new('RGB', (8 * 240, 264))
    for i in range(8):
        n = int(f) + i * int(st)
        try: im = Image.open(f'{B}/{p}/{p}_{n:04d}.jpg')
        except FileNotFoundError: continue
        c = im.crop((x - 160, y - 200, x + 160, y + 151)).resize((240, 263), 1)
        ImageDraw.Draw(c).text((4, 4), f'{p} {n}', fill='white')
        r.paste(c, (i * 240, 0))
    rows.append(r)
s = Image.new('RGB', (1920, 264 * len(rows)))
for i, r in enumerate(rows): s.paste(r, (0, i * 264))
s.save(sys.argv[1], quality=88)
