# zo_sheet.py <out.jpg> <case> <ms,..> <look ..> : rows = looks, columns = moments
import sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf',22)
out,case,ms=sys.argv[1],sys.argv[2],sys.argv[3].split(','); looks=sys.argv[4:]
B={'f3':(780,230,1160,630)}; box=B.get(case,(560,130,1240,690) if case[0]!='r' else (130,130,810,690)); W=380; H=int(W*(box[3]-box[1])/(box[2]-box[0]))
N={'5':'แบบ 5 (เดิม)','6':'แบบ 6 แผ่นเปลว','7':'แบบ 7 ริ้วมีเปลวงอก'}
s=Image.new('RGB',(W*len(ms)+5*(len(ms)-1),len(looks)*(H+34)),(22,24,28));d=ImageDraw.Draw(s)
for r,k in enumerate(looks):
    for i,m in enumerate(ms):
        x,y=i*(W+5),r*(H+34)
        s.paste(Image.open(f'zm/{k}/{case}/a_{m}.png').convert('RGB').crop(box).resize((W,H),0),(x,y+32)); d.text((x+6,y+3),N.get(k,k)+'  '+m+' ms',font=F,fill=(250,215,110))
s.save(out,quality=92); print(s.size)
