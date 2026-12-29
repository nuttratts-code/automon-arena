# 411f sheets: r6-fire-form3.jpg (411e above, 411f below, same moments; goes in the repo) and r6-ff-vs-ours.jpg (with the reference; stays outside)
from PIL import Image,ImageDraw,ImageFont
R='D:/GitHub/automon-scratch/s411fx/'
F=ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',22)
def lab(im,t):
    ImageDraw.Draw(im).text((10,im.height-36),t,font=F,fill=(255,240,90),stroke_width=3,stroke_fill=(0,0,0)); return im
def shot(k,m,box,w,t):
    im=Image.open(f'{R}{k}/f3/3_near_{m}.png').convert('RGB').crop(box); return lab(im.resize((w,round(im.height*w/im.width)),Image.LANCZOS),t)
def grid(rows,o):
    W=sum(i.width for i in rows[0]);H=sum(max(i.height for i in r) for r in rows)
    s=Image.new('RGB',(W,H));y=0
    for r in rows:
        x=0
        for i in r: s.paste(i,(x,y));x+=i.width
        y+=max(i.height for i in r)
    s.save(R+o,quality=88)
B=(520,60,1200,720);M=[(-60,'ก่อนโดน'),(30,'โดนตี'),(130,'+0.13'),(230,'+0.23'),(400,'+0.40')]
grid([[shot(k,m,B,480,f'{n}  {t}') for m,t in M] for k,n in (('k5','411e เดิม'),('m5','411f ใหม่'))],'r6-fire-form3.jpg')
a=Image.open(R+'ff2/ref_fire.jpg').convert('RGB')
def ff(c,r,t):
    x=[2,342,684][c]; im=a.crop((x,192*r+14,x+324,192*r+190)); return lab(im.resize((640,round(im.height*640/im.width)),Image.LANCZOS),t)
C=(340,150,1240,639)
def row(k,n): return [shot(k,-60,C,640,n+' ไฟวิ่งตามพื้น'),shot(k,130,C,640,n+' ไฟขึ้นสูง +0.13'),shot(k,30,C,640,n+' โดนตี')]
grid([[ff(0,2,'FF ไฟวิ่งตามพื้น'),ff(2,0,'FF เปลวไฟ'),ff(2,2,'FF ระเบิด')],row('m5','411f ใหม่'),row('k5','411e เดิม')],'r6-ff-vs-ours.jpg')
