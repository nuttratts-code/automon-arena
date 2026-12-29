# means.py <folder> <prefix> <out.jpg> : sheet of every moment in time order + mean brightness
import sys,glob,os,re
from PIL import Image,ImageDraw,ImageStat
d,p,o=sys.argv[1:4]; W=int(sys.argv[4]) if len(sys.argv)>4 else 640
fs=[(int(re.search(r'_(-?\d+)\.png$',f).group(1)),f) for f in glob.glob(f'{d}/{p}_*.png') if re.search(r'_(-?\d+)\.png$',f)]
fs=[(-9999,f'{d}/{p}_before.png')]+sorted(fs)
ims=[]
for t,f in fs:
    im=Image.open(f).convert('RGB'); m=ImageStat.Stat(im.convert('L')).mean[0]
    im=im.resize((W,round(im.height*W/im.width)),Image.LANCZOS)
    ImageDraw.Draw(im).text((8,6),f'{"before" if t==-9999 else t} mean {m:.0f}',fill=(255,240,90),stroke_width=2,stroke_fill=(0,0,0)); ims.append(im)
h=ims[0].height; r=-(-len(ims)//3); s=Image.new('RGB',(3*W,r*h))
for i,im in enumerate(ims): s.paste(im,((i%3)*W,(i//3)*h))
s.save(o,quality=88)
