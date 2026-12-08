# s339o sheet: float frame strip (1600 + 1920) with exact vs drawn rise, + digit-change crops. usage: <out_339o> <fonts> <png>
import json,sys
from PIL import Image, ImageChops, ImageDraw, ImageFont
O,FD,OUTP=sys.argv[1:4]
AFTER=len(sys.argv)>4
RT=sys.argv[4] if AFTER else ''
F=ImageFont.truetype(FD+'/IBMPlexSansThai-SemiBold.ttf',26); FS=ImageFont.truetype(FD+'/IBMPlexSansThai-Regular.ttf',18)
W=1900; parts=[]
def title(t,s=None,h=44):
    im=Image.new("RGB",(W,h+(26 if s else 0)),(24,24,28)); d=ImageDraw.Draw(im); d.text((12,6),t,font=F,fill=(240,240,240))
    if s: d.text((12,h),s,font=FS,fill=(190,190,200))
    return im
for R in ["1600x900","1920x1080"]:
    rows=[r for r in json.load(open(f"{O}/r{R}_shots.json")) if r["act"]=="buy"][:45]
    sc=1600/854 if R[0:4]=="1600" else 1920/854
    x0=int(rows[0]["x_px"])-6; y0=int(rows[-1]["y_px"])-6; cw,ch=60,int(rows[0]["y_px"]-rows[-1]["y_px"])+44
    Z=2; tiles=[]; prev=None; drawn=[]
    for r in rows:
        f=r["f"]; a=Image.open(f"{O}/r{R}_buy_{f:02d}.png").convert("RGB"); b=Image.open(f"{O}/r{R}_buy_{f:02d}_off.png").convert("RGB")
        box=(x0,y0,x0+cw,y0+ch); c=a.crop(box)
        g=ImageChops.difference(c,b.crop(box)).convert("L"); bb=g.point(lambda q:255 if q>24 else 0).getbbox()
        top=bb[1] if bb else None; drawn.append(top)
        t=c.resize((cw*Z,ch*Z),Image.NEAREST); d=ImageDraw.Draw(t)
        for k in range(0,ch,4): pass
        moved= prev is not None and top is not None and top!=prev
        d.rectangle([0,0,cw*Z-1,ch*Z-1],outline=(255,80,80) if moved else (70,70,80),width=3 if moved else 1)
        lab=Image.new("RGB",(cw*Z,22),(24,24,28)); ImageDraw.Draw(lab).text((4,0),f"{f}  {f/60:.2f}s",font=FS,fill=(255,120,120) if moved else (200,200,200))
        tl=Image.new("RGB",(cw*Z,ch*Z+22)); tl.paste(lab,(0,0)); tl.paste(t,(0,22)); tiles.append(tl)
        if top is not None: prev=top
    per=15; tw,th=tiles[0].size
    grid=Image.new("RGB",(W,(th+6)*3),(24,24,28))
    for i,tl in enumerate(tiles): grid.paste(tl,(8+(i%per)*(tw+4),(i//per)*(th+6)))
    parts.append(title(f"{R}  ·  {'หลังแก้ (A1) ' if AFTER else ''}เลขลอย −3 (ซื้อ) ทีละเฟรม 60 fps  ·  ซูม ×2  ·  กรอบแดง = เฟรมที่ตัวเลขขยับ",
        ("ขยับทีละ 1 px บนพิกเซลจอ เกือบทุกเฟรมช่วงแรก ช่วงท้ายชะลอตามเดิม (ไม่มีกระโดดทีละ 1.87/2.25 px แล้ว) · ตัวทดสอบนี้ล็อก 60 fps จึงไม่เห็นการรอเฟรมหนัก (B1 ดูบรรทัดเล่นจริงด้านล่าง)" if AFTER else
        f"1 หน่วยเกม = {sc:.2f} px · ตัวเลขควรขยับ ~0.6 px ทุกเฟรม แต่ถูกวาดค้างอยู่ที่เดิมหลายเฟรม แล้วกระโดดทีละ {sc:.2f} px (= 1 หน่วยพอดี)")))
    parts.append(grid)
    # chart exact vs drawn
    CH=230; cv=Image.new("RGB",(W,CH),(18,18,22)); d=ImageDraw.Draw(cv)
    ex=[r["y_px"] for r in rows]; base=ex[0]; lo=ex[-1]
    def Y(v): return 20+(v-lo)/(base-lo+0.001)*(CH-60)
    X=lambda i:80+i*(W-140)/44
    d.text((10,4),"เส้นฟ้า = ตำแหน่งที่ควรเป็น (ลื่น)   ·   ขั้นบันไดส้ม = ที่วาดจริงบนจอ (ขอบบนหมึก)",font=FS,fill=(220,220,220))
    for i in range(1,45): d.line([X(i-1),Y(ex[i-1]),X(i),Y(ex[i])],fill=(110,190,255),width=3)
    off=ex[0]-(drawn[0] if drawn[0] else 0)
    for i in range(1,45):
        if drawn[i] is None or drawn[i-1] is None: continue
        d.line([X(i-1),Y(drawn[i-1]+off),X(i),Y(drawn[i-1]+off)],fill=(255,160,60),width=3)
        d.line([X(i),Y(drawn[i-1]+off),X(i),Y(drawn[i]+off)],fill=(255,160,60),width=3)
    for i in range(0,45,5): d.text((X(i)-8,CH-26),f"{i}",font=FS,fill=(160,160,170))
    d.text((10,CH-26),"เฟรม",font=FS,fill=(160,160,170))
    parts.append(cv)
parts.append(title(RT if AFTER else "เล่นจริง (ไม่ล็อก 60 fps): เฟรมแรกหลังกดซื้อ/สุ่มใหม่ ใช้เวลา 53–70 ms (ปกติ 16.7) → ค้าง ~3 เฟรม แล้วเลขลอยกระโดดไกลทีเดียว 2–4 px ตอนเริ่ม"))
# digits
parts.append(title("หลังแก้ (E1): ตำแหน่งเลขลอยคิดจากเลขเงินตัวที่กว้างกว่า (ก่อน/หลัง) · ซ้าย = 0.03 วิ · ขวา = 0.30 วิ · ซูม ×3" if AFTER else "เงินเปลี่ยนจำนวนหลัก: ตำแหน่งเลขลอยคิดจากความกว้างเลขเงิน 'ก่อน' เปลี่ยน · ซ้าย = 0.03 วิ · ขวา = 0.30 วิ (นับเลขเสร็จ) · ซูม ×3",
   "9 → 13 และ 95 → 103: ไม่ชนแล้ว ห่าง 11–14 px หลังนับเสร็จ · 13 → 9: เลขลอยอยู่ขวาของ '13' เดิม (ห่าง 28–33 px หลังนับลงเสร็จ)" if AFTER else "9 → 13 และ 95 → 103: เลขเงินยาวขึ้นแล้วชนเลขลอย (ซ้อน 5–6 px) · 13 → 9: เลขเงินหดสั้น เลขลอยห่างออกไป 28–34 px"))
for R in ["1600x900","1920x1080"]:
    d=json.load(open(f"{O}/r{R}_digits.json")); row=[]
    for cs in ["9_13","95_103","13_9"]:
        for t in ["t0","t1"]:
            v=d[f"{cs}_{t}"]; vx,vy,vw,vh=v["value"]; a=Image.open(f"{O}/r{R}_{cs}_{t}.png").convert("RGB")
            box=(int(vx)-30,int(vy)-34,int(vx)+130,int(vy+vh)+6); c=a.crop(box); c=c.resize((c.width*3,c.height*3),Image.NEAREST)
            lab=Image.new("RGB",(c.width,24),(24,24,28)); ImageDraw.Draw(lab).text((4,0),f"{R} {cs.replace('_',' → ')} {'0.03' if t=='t0' else '0.30'}s",font=FS,fill=(220,220,220))
            tl=Image.new("RGB",(c.width,c.height+24)); tl.paste(lab,(0,0)); tl.paste(c,(0,24)); row.append(tl)
    sc=(W-20)/sum(t.width+6 for t in row)
    if sc<1: row=[t.resize((int(t.width*sc),int(t.height*sc)),Image.LANCZOS) for t in row]
    im=Image.new("RGB",(W,row[0].height+8),(24,24,28)); x=8
    for t in row: im.paste(t,(x,4)); x+=t.width+6
    parts.append(im)
H=sum(p.height for p in parts); out=Image.new("RGB",(W,H),(24,24,28)); y=0
for p in parts: out.paste(p,(0,y)); y+=p.height
out.save(OUTP); print(OUTP,out.size)
