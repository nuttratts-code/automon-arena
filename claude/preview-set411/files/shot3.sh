# shot3.sh <out> : fire form 3 only, two runs at once
cd /d/GitHub/automon-scratch/s411fx
one() { : > logs/$2.log; LIMIT=100 bash run.sh res://out/t411.gd 1366x768 $2 D:/GitHub/automon-scratch/s411fx/$1/f3 3 near $3 fire 2>&1 | grep -v 'sets\|from'; grep -A6 -E "SCRIPT ERROR|SHADER ERROR|Parse Error" logs/$2.log | head -12; }
one $1 fire3a -200,-60,0,30,70 & one $1 fire3b 130,230,320,400,600,800 & wait
python - $1 <<'P'
import sys
from PIL import Image,ImageDraw
k=sys.argv[1]
def sh(ms,box,size,out,cols):
    ims=[]
    for m in ms:
        im=Image.open(f'{k}/f3/3_near_{m}.png').convert('RGB').crop(box).resize(size,Image.LANCZOS)
        ImageDraw.Draw(im).text((8,6),f'{m} ms',fill=(255,255,90),stroke_width=2,stroke_fill=(0,0,0));ims.append(im)
    s=Image.new('RGB',(cols*size[0],-(-len(ims)//cols)*size[1]))
    for i,im in enumerate(ims):s.paste(im,(i%cols*size[0],i//cols*size[1]))
    s.save(f'{k}/{out}',quality=90)
sh((-60,0,30,70,130,230,320,400,600),(400,30,1200,730),(640,560),'z3.jpg',3)
sh((70,130,230,400),(680,230,1130,660),(945,903),'zz.jpg',2)
P
