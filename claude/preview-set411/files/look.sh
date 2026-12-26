# look.sh <out> <looks> : stills of the looks at +130 ms and a x3 zoom sheet
cd /d/GitHub/automon-scratch/s411fx
LIMIT=100 bash run.sh res://out/t411h.gd 1366x768 h411 D:/GitHub/automon-scratch/s411fx/$1 3 near $2 fire 2>&1 | grep -v 'sets\|from'
grep -A8 -E "SCRIPT ERROR|SHADER ERROR|Parse Error" logs/h411.log | head -24
python - $1 $2 <<'P'
import sys
from PIL import Image
k,l=sys.argv[1],sys.argv[2].split(',')
ims=[Image.open(f'{k}/look{i}.png').convert('RGB').crop((500,350,1180,690)) for i in l]
s=Image.new('RGB',(1360,680*len(ims)))
for i,im in enumerate(ims): s.paste(im.resize((1360,680),Image.LANCZOS),(0,680*i))
s.save(f'{k}/z.jpg',quality=92)
P
