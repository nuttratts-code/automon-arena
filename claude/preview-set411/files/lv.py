# lv.py <folder> <out.jpg> <ms,ms> : rows = moments, columns = form 1 2 3, with mean brightness
import sys
from PIL import Image,ImageDraw,ImageStat
d,o,ms=sys.argv[1],sys.argv[2],sys.argv[3].split(','); W=560
s=None
for r,m in enumerate(ms):
    for c in (1,2,3):
        im=Image.open(f'{d}/f{c}/{c}_near_{m}.png').convert('RGB'); b=ImageStat.Stat(im.convert('L')).mean[0]
        im=im.resize((W,round(im.height*W/im.width)),Image.LANCZOS)
        ImageDraw.Draw(im).text((8,4),f'form {c}  {m} ms  mean {b:.0f}',fill=(255,240,90),stroke_width=2,stroke_fill=(0,0,0))
        if s is None: s=Image.new('RGB',(3*W,len(ms)*im.height)); H=im.height
        s.paste(im,((c-1)*W,r*H))
s.save(o,quality=88)
