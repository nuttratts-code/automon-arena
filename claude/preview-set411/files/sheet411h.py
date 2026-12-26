# set 411h: the 3 looks + 411g, full pictures and x3 zoom, same moment (+130 ms). arg: folder with look0..3.png
import sys
from PIL import Image, ImageDraw, ImageFont
k=sys.argv[1]; F=ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',30)
N=['เดิม 411g (ไม่ผ่าน)','แบบ 1 · เปลวแหลมเหลืองส้ม','แบบ 2 · ไฟพิกเซล 4 สี','แบบ 3 · ภาพไฟวาด (Gemini)']
def sheet(box,size,flt,out):
    w,h=size; s=Image.new('RGB',(w*2+10,(h+50)*2),(18,18,22)); d=ImageDraw.Draw(s)
    for i in range(4):
        x,y=(i%2)*(w+10),(i//2)*(h+50); im=Image.open(f'{k}/look{i}.png').convert('RGB')
        d.text((x+12,y+5),N[i],font=F,fill=(255,220,120)); s.paste((im.crop(box) if box else im).resize(size,flt),(x,y+50))
    s.save(f'{k}/{out}',quality=90)
sheet(None,(1366,768),Image.LANCZOS,'r8-fire-looks-full.jpg')
sheet((790,370,1090,670),(900,900),Image.NEAREST,'r8-fire-looks-x3.jpg')
