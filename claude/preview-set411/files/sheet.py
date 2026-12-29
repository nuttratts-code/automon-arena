# sheet.py <out.jpg> <cols> <x0,y0,x1,y1 or full> <tile width> <png...>
import sys
from PIL import Image, ImageDraw
o,c,box,w=sys.argv[1],int(sys.argv[2]),sys.argv[3],int(sys.argv[4]); fs=sys.argv[5:]
ims=[]
for f in fs:
    im=Image.open(f).convert('RGB')
    if box!='full': im=im.crop(tuple(map(int,box.split(','))))
    im=im.resize((w,round(im.height*w/im.width)),Image.LANCZOS)
    ImageDraw.Draw(im).text((8,6),f.replace('\\','/').split('/')[-1][:-4],fill=(255,240,90),stroke_width=2,stroke_fill=(0,0,0)); ims.append(im)
h=ims[0].height; r=-(-len(ims)//c)
s=Image.new('RGB',(c*w,r*h))
for i,im in enumerate(ims): s.paste(im,((i%c)*w,(i//c)*h))
s.save(o,quality=90)
