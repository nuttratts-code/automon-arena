import json,sys,numpy as np
from PIL import Image, ImageDraw, ImageFont
OUT='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r10/'
SRC='D:/GitHub/automon-scratch/r38port/godot/data/ui_shop/card_body_%s.png'
try: F=ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf',18); f2=ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf',13)
except: F=f2=None
COLS=[(255,80,80),(80,200,255),(255,220,60),(120,255,120),(255,120,255),(255,160,60),(160,120,255),(60,255,220),(255,255,255),(200,200,120)]
TH={'steel':'เหล็ก','bolt':'สายฟ้า','wind':'ลม','spirit':'วิญญาณ','fiend':'ปีศาจ'}
def checker(w,h,s=8):
    y,x=np.mgrid[0:h,0:w]; v=np.where(((x//s)+(y//s))%2,90,60).astype(np.uint8)
    return Image.fromarray(np.dstack([v,v,v,np.full_like(v,255)]),'RGBA')
for t in (sys.argv[1:] or TH):
    d=OUT+t+'/'; rig=json.load(open(d+f'{t}_rig.json'))
    O=Image.open(SRC%t).convert('RGBA'); B=Image.open(d+f'card_body_{t}_base.png').convert('RGBA')
    W,H=O.size
    ov=O.copy(); dr=ImageDraw.Draw(ov)
    tint=Image.new('RGBA',(W,H),(0,0,0,0))
    for i,p in enumerate(rig['pieces']):
        pi=Image.open(d+p['file']).convert('RGBA'); a=np.asarray(pi)[...,3]
        c=COLS[i%len(COLS)]
        layer=Image.fromarray(np.dstack([np.full_like(a,c[0]),np.full_like(a,c[1]),np.full_like(a,c[2]),(a*0.6).astype(np.uint8)]),'RGBA')
        tint.alpha_composite(layer,(max(p['x'],0),max(p['y'],0)),(max(-p['x'],0),max(-p['y'],0)))
    ov.alpha_composite(tint); dr=ImageDraw.Draw(ov)
    for i,p in enumerate(rig['pieces']):
        px,py=p['x']+p['pivot'][0],p['y']+p['pivot'][1]
        dr.ellipse((px-4,py-4,px+4,py+4),fill=(255,255,255),outline=(0,0,0))
        dr.text((px+6,py-8),str(i+1),fill=(255,255,255),font=f2,stroke_width=2,stroke_fill=(0,0,0))
    # pieces strip
    pcs=[Image.open(d+p['file']).convert('RGBA') for p in rig['pieces']]
    sc=[min(1.0,150/max(im.size)) if max(im.size)>150 else (2.0 if max(im.size)<40 else 1.0) for im in pcs]
    cells=[]
    for i,(im,s) in enumerate(zip(pcs,sc)):
        im2=im.resize((max(1,int(im.width*s)),max(1,int(im.height*s))),Image.LANCZOS)
        c=checker(im2.width+12,im2.height+30); c.alpha_composite(im2,(6,24))
        p=rig['pieces'][i]; pv=(6+int(p['pivot'][0]*s),24+int(p['pivot'][1]*s))
        dd=ImageDraw.Draw(c); dd.ellipse((pv[0]-3,pv[1]-3,pv[0]+3,pv[1]+3),fill=(255,255,255),outline=(0,0,0))
        dd.text((4,2),f"{i+1} {p['kind']}",fill=COLS[i%len(COLS)],font=f2)
        cells.append(c)
    gap=10; SW=W*3+gap*2
    rows=[];row=[];rw=0
    for c in cells:
        if rw+c.width>SW and row: rows.append(row);row=[];rw=0
        row.append(c);rw+=c.width+gap
    if row: rows.append(row)
    sh=sum(max(c.height for c in r)+gap for r in rows)
    S=Image.new('RGBA',(SW,30+H+gap+sh+10),(28,28,32,255)); D=ImageDraw.Draw(S)
    D.text((0,4),f"{t} ({TH[t]}) · ภาพเดิม | ฐานที่ถมรูแล้ว | ชิ้นที่ตัด (สี = ชิ้น · จุดขาว = จุดหมุน)",fill=(230,230,230),font=F)
    for i,im in enumerate([O,B,ov]): S.alpha_composite(im,(i*(W+gap),30))
    y=30+H+gap
    for r in rows:
        x=0
        for c in r: S.alpha_composite(c,(x,y)); x+=c.width+gap
        y+=max(c.height for c in r)+gap
    S.convert('RGB').save(OUT+f's339t-r10-{t}-cut-sheet.png')
    print(t,S.size)
