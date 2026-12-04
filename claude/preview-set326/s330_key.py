import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
names=['mute','unc','rare','epic','legend']; X,Y,CW,CH=308,112,920,800
F=ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf',22); FB=ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',28)
def key(A,n):
    r,g,b=A[...,0],A[...,1],A[...,2]; mx=np.maximum(r,b)
    if n=='unc': al=np.clip((mx/np.maximum(g,1)-0.25)/0.15,0,1); al=np.where(g<40,1,al)
    else:
        ge=g-mx; al=np.clip(1-(ge-15)/60,0,1)
        A=A.copy(); A[...,1]=np.where(ge>0,mx,g)   # remove all green spill
    return A,al
res={}; report=[]
for n in names:
    A=np.asarray(Image.open(f'g2x_{n}.png').convert('RGB')).astype(float)
    A,al=key(A,n)
    rgba=np.dstack([A*al[...,None],al*255]).astype(np.uint8)
    box=Image.fromarray(rgba,'RGBA').crop((X,Y,X+CW,Y+CH)).resize((460,400),Image.LANCZOS)
    b=np.asarray(box).astype(float); a=b[...,3:]/255; b[...,:3]=np.where(a>0.01,np.clip(b[...,:3]/np.maximum(a,1e-3),0,255),0)
    out=Image.fromarray(b.astype(np.uint8),'RGBA'); out.save(f'final2_{n}.png'); res[n]=out
    vis=b[...,3]>40; ge=b[...,1]-np.maximum(b[...,0],b[...,2])
    report.append(f'{n}: เขียวค้าง {int((vis&(ge>30)).sum())} px')
print(report)
S=Image.new('RGB',(1900,1180),(26,28,34)); d=ImageDraw.Draw(S)
d.text((20,14),'G3 J1 ตัดพื้นใหม่ — แถวบน: แบบเดิม (มีเส้นเขียว) · แถวล่าง: แบบใหม่ · ขนาดจริงในเกม 216×188',font=FB,fill=(240,240,240))
d.rectangle([14,58,14+5*226,58+2*200],fill=(27,32,42))
for i,n in enumerate(names):
    o=Image.open(f'final_{n}.png').resize((216,188),Image.LANCZOS); S.paste(o,(20+i*226,66),o)
    c=res[n].resize((216,188),Image.LANCZOS); S.paste(c,(20+i*226,266),c)
d.text((20,480),'ซูม 4× มุมซ้ายบน (การ์ดฟ้า · เขียว) — ซ้าย: เดิม · ขวา: ใหม่ · บน: เห็นทีละพิกเซล · ล่าง: เกลี่ยแบบที่เกมแสดง',font=F,fill=(200,210,220))
x=20
for n in ['rare','unc']:
    for src in [f'final_{n}.png',f'final2_{n}.png']:
        im=Image.open(src); dark=Image.new('RGBA',(480,420),(27,32,42,255)); dark.paste(im,(10,10),im); cr=dark.crop((4,4,94,94))
        S.paste(cr.resize((216,216),Image.NEAREST),(x,516)); S.paste(cr.resize((216,216),Image.BICUBIC),(x,744)); x+=226
    x+=20
ty=980
for l in ['ใหม่: ลบเงาเขียวเข้มที่ GPT ระบายรอบขอบ + ล้างสีเขียวทุกพิกเซล (ไม่ใช่แค่ขอบโปร่ง)']+[' · '.join(report)]:
    d.text((20,ty),l,font=F,fill=(220,225,230)); ty+=34
S.save('G3-J1-key2.png')
