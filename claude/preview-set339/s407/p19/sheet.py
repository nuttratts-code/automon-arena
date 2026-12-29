import sys
from PIL import Image, ImageDraw
# sheet.py <out> <dir> <own|foe> name... ; crops the panel (620x580) two per row
out,d=sys.argv[1:3]; names=sys.argv[3:]
o=Image.new('RGB',(1280,((len(names)+1)//2)*600),(24,27,33)); dr=ImageDraw.Draw(o)
for i,n in enumerate(names):
    foe=n.startswith('@'); n=n.lstrip('@'); im=Image.open(f'{d}/{n}.png').convert('RGB'); x=20 if foe else 1300
    dr.text((14+i%2*640,4+i//2*600),n,fill=(255,214,120)); o.paste(im.crop((x,260,x+620,840)),(10+i%2*640,18+i//2*600))
o.save(out)
