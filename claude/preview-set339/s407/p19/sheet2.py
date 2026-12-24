# labelled sheet: python -I sheet2.py <out.jpg> <cols> <png|[@]crop|title|note>...
import sys,glob
from PIL import Image,ImageDraw,ImageFont
fp=[f for f in glob.glob('D:/GitHub/automon-scratch/s339zzf/g/**/*.ttf',recursive=True) if 'Thai' in f]
B=ImageFont.truetype(next(f for f in fp if 'Bold' in f or 'SemiBold' in f),26); R=ImageFont.truetype(next((f for f in fp if 'Regular' in f),fp[0]),20)
out,cols=sys.argv[1],int(sys.argv[2]); W,H=620,580; it=sys.argv[3:]; rows=-(-len(it)//cols)
S=Image.new('RGB',(10+cols*(W+10),rows*(H+50)+10),(26,28,36)); d=ImageDraw.Draw(S)
for i,a in enumerate(it):
    p,t,n=(a.split('|')+['',''])[:3]; foe=p.startswith('@'); im=Image.open(p.lstrip('@')).convert('RGB')
    x=10+(i%cols)*(W+10); y=(i//cols)*(H+50)
    S.paste(im.crop((20 if foe else 1290,250,(20 if foe else 1290)+W,250+H)),(x,y+50)); d.text((x+4,y+8),t,font=B,fill=(255,213,112)); d.text((x+14+d.textlength(t,font=B),y+14),n,font=R,fill=(190,196,208))
S.save(out,quality=92)
