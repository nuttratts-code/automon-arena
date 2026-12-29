# set 415v: icon choices for the chips "slower" and "cooldown stop", pictures only (same drawing as _mkchip: red box, icon, plus, dim veil for used time)
import sys
from PIL import Image, ImageDraw, ImageFont, ImageOps
D="D:/GitHub/automon-scratch/s339zzf/g/data/ui_icons/r35d/"
def ic(k):
    if k=="nosk": return Image.open("D:/GitHub/automon-scratch/s415u/alt/n_nosk.png").convert("RGBA")
    if k=="rew": return ImageOps.mirror(ic("ff"))
    im=Image.open(D+k+".png").convert("RGBA")
    return im
def fit(im,box=78):   # icons that are drawn larger than the n_ ones: same size as n_stun
    b=im.getbbox(); c=im.crop(b); r=box/max(c.size); c=c.resize((round(c.width*r),round(c.height*r)),Image.LANCZOS)
    o=Image.new("RGBA",(128,128)); o.paste(c,(64-c.width//2,64-c.height//2)); return o
def chip(k,plus=False,left=None,s=128):
    N=512; m=Image.new("L",(N,N)); c=int(N*3/20); ImageDraw.Draw(m).polygon([(c,0),(N,0),(N,N-c),(N-c,N),(0,N),(0,c)],fill=255)
    a=Image.new("RGBA",(N,N),(184,52,58,255))
    i=ic(k); i=fit(i,74) if k in("ff","rew","pause") else i
    i=i.resize((N,N),Image.LANCZOS); a.alpha_composite(i)
    if plus: a.alpha_composite(ic("n_plus").resize((N,N),Image.LANCZOS))
    if left is not None:
        v=Image.new("RGBA",(N,int(N*(1-left))),(15,18,20,158)); a.alpha_composite(v)
    e=Image.new("RGBA",(N+52,N+52)); mm=m.resize((N+52,N+52)); e.paste((18,20,26,255),(0,0),mm); e.paste(a,(26,26),m)
    return e.resize((s,s),Image.LANCZOS)
f=ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf",24); g=ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf",18)
rows=[("Q1","นาฬิกาทราย + / นาฬิกาทราย",("n_cd",True),("n_cd",False)),("Q2","นาฬิกาทราย + / หยุดชั่วคราว",("n_cd",True),("pause",False)),("Q3","ลูกศรถอยหลัง / หยุดชั่วคราว",("rew",False),("pause",False))]
W,H=1290,96+190*3
im=Image.new("RGB",(W,H),(196,172,128)); d=ImageDraw.Draw(im)
d.rectangle([0,0,W,84],fill=(24,28,34)); d.rectangle([0,0,250,H],fill=(24,28,34))
for x,t in((270,"คูลดาวน์ช้าลง"),(470,"หยุดคูลดาวน์"),(650,"หยุดคูลดาวน์\nเหลือครึ่งเวลา"),(850,"เทียบ: มึนงง"),(1010,"เทียบ: ห้ามใช้สกิล"),(1180,"ขนาดจริง")): d.multiline_text((x,14),t,font=g,fill="white",spacing=4)
for j,(n,t,a,b) in enumerate(rows):
    y=100+190*j
    d.text((14,y+20),n,font=f,fill="white"); d.multiline_text((14,y+58),t.replace(" / ","\n"),font=g,fill=(215,220,226),spacing=6)
    for x,c in((280,chip(a[0],a[1])),(470,chip(b[0],b[1],1.0)),(660,chip(b[0],b[1],0.5)),(850,chip("n_stun",False,1.0)),(1030,chip("nosk",False,1.0))): im.paste(c,(x,y+20),c)
    for i,c in enumerate((chip(a[0],a[1],None,28),chip(b[0],b[1],0.8,28))): im.paste(c,(1186+34*i,y+70),c)
im.save(sys.argv[1],quality=93)
