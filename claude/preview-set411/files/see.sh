# see.sh <out> <detail 0-5> : look 8 (411n) at 12 moments, two runs side by side → <out>.jpg, 3 across
cd /d/GitHub/automon-scratch/s411fx
A=-160,-20,17,68,136,204
B=272,400,540,680,800,900
for p in a b; do
  [ $p = a ] && M=$A || M=$B
  LIMIT=60 bash run.sh res://out/t411k.gd 1366x768 see$2$p D:/GitHub/automon-scratch/s411fx/$1 3 near $M fire 8 $2 2>&1 | grep 'ERROR\|STOPPED' &
done
wait
grep -h -A6 -E "SCRIPT ERROR|SHADER ERROR|Parse Error" logs/see$2a.log logs/see$2b.log | head -${ERR:-24}
python - $1 $A,$B <<'P'
import sys
from PIL import Image,ImageDraw
k=sys.argv[1];l=sys.argv[2].split(',')
s=Image.new('RGB',(3*640,360*4))
for i,m in enumerate(l):
    im=Image.open(f'{k}/8_{m}.png').convert('RGB').crop((440,215,1240,665)).resize((640,360),Image.LANCZOS)
    ImageDraw.Draw(im).text((8,6),m,fill=(255,255,90),stroke_width=2,stroke_fill=(0,0,0))
    s.paste(im,(i%3*640,i//3*360))
s.save(f'{k}.jpg',quality=88)
P
