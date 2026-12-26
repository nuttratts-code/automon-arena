# beat.sh <out> <ms,ms,...> [look] : one fire look at several moments + a zoom sheet (2 across)
cd /d/GitHub/automon-scratch/s411fx
LIMIT=100 bash run.sh res://out/t411k.gd 1366x768 k411 D:/GitHub/automon-scratch/s411fx/$1 3 near $2 fire ${3:-7} 2>&1 | grep -v 'sets\|from'
grep -A8 -E "SCRIPT ERROR|SHADER ERROR|Parse Error" logs/k411.log | head -24
python - $1 $2 ${3:-7} <<'P'
import sys
from PIL import Image,ImageDraw
k,l,n=sys.argv[1],sys.argv[2].split(','),sys.argv[3]
s=Image.new('RGB',(2*960,540*((len(l)+1)//2)))
for i,m in enumerate(l):
    im=Image.open(f'{k}/{n}_{m}.png').convert('RGB').crop((560,300,1200,660)).resize((960,540),Image.LANCZOS)
    ImageDraw.Draw(im).text((8,6),m,fill=(255,255,90),stroke_width=2,stroke_fill=(0,0,0))
    s.paste(im,(i%2*960,i//2*540))
s.save(f'{k}/z.jpg',quality=90)
P
