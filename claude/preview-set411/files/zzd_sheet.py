# zzd_sheet.py <out.jpg> <x0,y0,x1,y1> <scale> <ms,..> <label=folder> ... : rows = folders, columns = moments
import sys
from PIL import Image, ImageDraw, ImageFont
out, box, sc, ms = sys.argv[1], tuple(map(int, sys.argv[2].split(','))), float(sys.argv[3]), sys.argv[4].split(',')
rows = [a.split('=', 1) for a in sys.argv[5:]]
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 20)
w, h = int((box[2]-box[0])*sc), int((box[3]-box[1])*sc)
im = Image.new('RGB', (len(ms)*(w+4), len(rows)*(h+32)), (24, 24, 28)); d = ImageDraw.Draw(im)
for j, (lab, fo) in enumerate(rows):
    for i, m in enumerate(ms):
        p = Image.open(f'{fo}/{m if m in ("before","after") else "a_"+m}.png').convert('RGB').crop(box).resize((w, h), Image.NEAREST)
        im.paste(p, (i*(w+4), j*(h+32)+28))
        d.text((i*(w+4)+4, j*(h+32)+2), (lab+' · ' if i == 0 else '') + (m+' ms' if m.lstrip('-').isdigit() else m), font=f, fill=(255, 255, 255))
im.save(out, quality=90); print(im.size)
