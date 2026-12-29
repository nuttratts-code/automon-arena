# set 411k: look 7 at 4 moments. args: folder with 7_<ms>.png
import sys
from PIL import Image,ImageDraw,ImageFont
k=sys.argv[1]; F=ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',28)
N=[('0','1 · โดนตี 0'),('70','2 · พุ่งขึ้น +0.07'),('130','3 · พีค +0.13'),('400','4 · ไฟที่เหลือ +0.40')]
def sheet(box,size,flt,out):
    w,h=size; s=Image.new('RGB',(w*2+10,(h+46)*2),(18,18,22)); d=ImageDraw.Draw(s)
    for i,(m,t) in enumerate(N):
        x,y=i%2*(w+10),i//2*(h+46)
        d.text((x+12,y+5),t,font=F,fill=(255,220,120)); s.paste(Image.open(f'{k}/7_{m}.png').convert('RGB').crop(box).resize(size,flt),(x,y+46))
    s.save(f'{k}/{out}',quality=90)
sheet((440,250,1240,700),(1200,675),Image.LANCZOS,'r11-fire-4beats.jpg')
sheet((790,370,1090,670),(900,900),Image.NEAREST,'r11-fire-4beats-x3.jpg')
