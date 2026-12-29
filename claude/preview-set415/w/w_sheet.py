# set 415w: python -I w_sheet.py <out.jpg> <folder/name> ... : one row per creature, the moments of w_shots.gd side by side
import sys, glob
from PIL import Image
rows = [sorted(glob.glob(a + '_[0-9]*.png')) for a in sys.argv[2:]]
W = max(map(len, rows))
o = Image.new('RGB', (W * 262, len(rows) * 262))
for y, r in enumerate(rows):
    for x, p in enumerate(r): o.paste(Image.open(p).convert('RGB'), (x * 262, y * 262))
o.save(sys.argv[1], quality=92)
