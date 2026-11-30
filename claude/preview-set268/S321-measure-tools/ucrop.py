# crop a UI-unit rect, zoom so 1 UI = Z px, ruler every 1 UI (ticks) labels every 10
import sys
from PIL import Image, ImageDraw, ImageFont
src,S,x0,y0,x1,y1,Z,out=sys.argv[1],float(sys.argv[2]),*map(float,sys.argv[3:7]),float(sys.argv[7]),sys.argv[8]
im=Image.open(src).convert('RGB').crop((int(x0*S),int(y0*S),int(x1*S),int(y1*S)))
W,H=int((x1-x0)*Z),int((y1-y0)*Z)
im=im.resize((W,H),Image.NEAREST)
c=Image.new('RGB',(W+40,H+30),(0,0,0)); c.paste(im,(40,30)); d=ImageDraw.Draw(c)
f=ImageFont.truetype('arial.ttf',13)
import math
for u in range(math.ceil(x0),int(x1)+1):
    X=40+(u-x0)*Z; L=12 if u%10==0 else (7 if u%5==0 else 3)
    d.line([(X,30-L),(X,30)],fill=(255,255,0))
    if u%10==0: d.text((X-8,1),str(u),fill=(255,255,0),font=f); d.line([(X,30),(X,30+H)],fill=(255,0,255))
for u in range(math.ceil(y0),int(y1)+1):
    Y=30+(u-y0)*Z; L=12 if u%10==0 else (7 if u%5==0 else 3)
    d.line([(40-L,Y),(40,Y)],fill=(255,255,0))
    if u%10==0: d.text((2,Y-7),str(u),fill=(255,255,0),font=f); d.line([(40,Y),(40+W,Y)],fill=(255,0,255))
c.save(out)
