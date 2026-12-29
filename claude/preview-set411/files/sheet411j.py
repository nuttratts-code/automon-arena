# set 411j: looks 1-4 beside 5A / 5B, same moment (+130 ms). args: folder with look1..6.png. all6 = look 4 inside -> stays OUTSIDE the repo
import sys
from PIL import Image, ImageDraw, ImageFont
k=sys.argv[1]; F=ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',30)
N={1:'แบบ 1',2:'แบบ 2',3:'แบบ 3',4:'แบบ 4',5:'แบบ 5A · ตามคลิป เส้นละเอียด',6:'แบบ 5B · ตามคลิป เม็ดพิกเซล'}
def sheet(ids,cols,box,size,flt,out):
    w,h=size; rows=(len(ids)+cols-1)//cols; s=Image.new('RGB',(w*cols+10*(cols-1),(h+50)*rows),(18,18,22)); d=ImageDraw.Draw(s)
    for i,n in enumerate(ids):
        x,y=(i%cols)*(w+10),(i//cols)*(h+50); im=Image.open(f'{k}/look{n}.png').convert('RGB')
        d.text((x+12,y+5),N[n],font=F,fill=(255,220,120)); s.paste((im.crop(box) if box else im).resize(size,flt),(x,y+50))
    s.save(f'{k}/{out}',quality=90)
sheet([5,6],1,None,(1366,768),Image.LANCZOS,'r10-fire-5ab-full.jpg')
sheet([5,6],2,(790,370,1090,670),(900,900),Image.NEAREST,'r10-fire-5ab-x3.jpg')
sheet([1,2,3,4,5,6],3,(790,370,1090,670),(600,600),Image.NEAREST,'r10-all6-x2.jpg')
