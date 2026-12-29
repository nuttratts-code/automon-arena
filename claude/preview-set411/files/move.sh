# move.sh <out> : look 7 through time in steps, two runs side by side (own tag each) → <out>/m1.jpg, m2.jpg
cd /d/GitHub/automon-scratch/s411fx
A=-360,-310,-260,-210,-160,-110,-60,-20,0,34,68,102
B=136,170,204,238,272,306,340,400,470,540,610,680,750,820,890,950
LIMIT=100 bash run.sh res://out/t411k.gd 1366x768 mva D:/GitHub/automon-scratch/s411fx/$1/a 3 near $A fire 7 > $1.a.log 2>&1 &
LIMIT=100 bash run.sh res://out/t411k.gd 1366x768 mvb D:/GitHub/automon-scratch/s411fx/$1/b 3 near $B fire 7 > $1.b.log 2>&1 &
wait
grep -hA6 -E "SCRIPT ERROR|SHADER ERROR|Parse Error|WARNING: .*image" logs/mva.log logs/mvb.log | head -20
grep -h "GODOT-RUN\|geo" $1.a.log $1.b.log
python - $1 $A $B <<'P'
import sys
from PIL import Image,ImageDraw
k=sys.argv[1]
for n,(d,l) in enumerate([('a',sys.argv[2]),('b',sys.argv[3])],1):
    l=l.split(','); s=Image.new('RGB',(4*560,315*((len(l)+3)//4)))
    for i,m in enumerate(l):
        im=Image.open(f'{k}/{d}/7_{m}.png').convert('RGB').crop((440,230,1240,680)).resize((560,315),Image.LANCZOS)
        ImageDraw.Draw(im).text((8,6),m,fill=(255,255,90),stroke_width=2,stroke_fill=(0,0,0))
        s.paste(im,(i%4*560,i//4*315))
    s.save(f'{k}/m{n}.jpg',quality=88)
P
