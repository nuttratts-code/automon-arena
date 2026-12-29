# python zzc_strip.py <dir> <out.jpg> <x0,y0,x1,y1> <cols> <width of one> <from ms> <to ms> [every nth]
import glob, re, sys
from PIL import Image, ImageDraw, ImageFont
d, out, box, cols, w, lo, hi = sys.argv[1:8]; nth = int(sys.argv[8]) if len(sys.argv) > 8 else 1
box = tuple(map(int, box.split(','))); cols, w, lo, hi = int(cols), int(w), int(lo), int(hi)
F = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 15)
ms = sorted(int(re.findall(r'a_(-?\d+)\.png', p)[0]) for p in glob.glob(d + '/a_*.png'))
ms = [m for m in ms if lo <= m <= hi][::nth]
h = round(w * (box[3] - box[1]) / (box[2] - box[0]))
I = Image.new('RGB', (cols * (w + 3), -(-len(ms) // cols) * (h + 3)), (50, 60, 80)); D = ImageDraw.Draw(I)
for i, m in enumerate(ms):
    p = Image.open(f'{d}/a_{m}.png').convert('RGB').crop(box).resize((w, h), Image.LANCZOS)
    x, y = (i % cols) * (w + 3), (i // cols) * (h + 3); I.paste(p, (x, y))
    D.text((x + 3, y + 1), f'{m:+d}', font=F, fill='#5f5', stroke_width=2, stroke_fill='black')
I.save(out, quality=90); print(out, I.size, len(ms))
