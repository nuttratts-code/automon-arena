# z3_row.py <out.jpg> <x0,y0,x1,y1> <width of one> <folder> ...: every picture of each folder, cut out, one row per folder
import sys, pathlib
from PIL import Image, ImageDraw
box = tuple(map(int, sys.argv[2].split(','))); W = int(sys.argv[3]); rows = []
for d in sys.argv[4:]:
    rows.append([(f.parent.name + ' ' + f.stem, Image.open(f).convert('RGB').crop(box)) for f in sorted(pathlib.Path(d).glob('*.png'))])
H = W * (box[3] - box[1]) // (box[2] - box[0])
S = Image.new('RGB', (W * max(map(len, rows)), (H + 14) * len(rows)), (20, 22, 28)); d = ImageDraw.Draw(S)
for y, r in enumerate(rows):
    for x, (n, m) in enumerate(r):
        S.paste(m.resize((W, H), 0), (x * W, y * (H + 14) + 14)); d.text((x * W + 3, y * (H + 14) + 1), n, fill=(255, 220, 120))
S.save(sys.argv[1], quality=90)
