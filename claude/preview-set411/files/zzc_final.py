# 411zzc: final sheets, old (411zzb) above new (411zzc). Own pictures only.
from PIL import Image, ImageDraw, ImageFont
TT="C:/Windows/Fonts/tahomabd.ttf"; F=ImageFont.truetype(TT,26); L=ImageFont.truetype(TT,20); W=1800
def bar(t,c): 
    I=Image.new('RGB',(W,44),c); ImageDraw.Draw(I).text((12,5),t,font=F,fill='white'); return I
def grid(d,ms,box,cols):
    w=(W-4*(cols-1))//cols; h=round(w*(box[3]-box[1])/(box[2]-box[0])); n=-(-len(ms)//cols)
    I=Image.new('RGB',(W,n*(h+4)),(50,60,80)); D=ImageDraw.Draw(I)
    for i,m in enumerate(ms):
        x,y=(i%cols)*(w+4),(i//cols)*(h+4)
        I.paste(Image.open(f'{d}/a_{m}.png').convert('RGB').crop(box).resize((w,h),Image.LANCZOS),(x,y))
        D.text((x+6,y+3),f'{m:+d}',font=L,fill='#5f5',stroke_width=2,stroke_fill='black')
    return I
def save(rs,o):
    I=Image.new('RGB',(W,sum(r.height for r in rs))); y=0
    for r in rs: I.paste(r,(0,y)); y+=r.height
    I.save(o,quality=88); print(o,I.size)
A=(120,70,30); B=(20,100,60)
b1=(560,330,1110,680); b3=(760,60,1130,680)
save([bar('ร่าง 1 · เดิม (ตัวเลข = มิลลิวินาที, 0 = โดน)',A),grid('zzc0/v1',[-120,-80,-40,20,60,120],b1,6),bar('ร่าง 1 · ใหม่: หางเป็นเม็ดพิกเซล ระเบิดเป็นเม็ดพิกเซล ไม่มีเส้น',B),grid('zzc4/v1',[-120,-80,-40,0,20,40,60,90,120,160,220,300],b1,6)],'zzc4/r55-form1.jpg')
save([bar('ร่าง 3 · เดิม',A),grid('zzc0/v3',[-601,-403,-205,-7,26,59,125,191],b3,8),bar('ร่าง 3 · ใหม่: เส้นเล็กทั้งหมด ฟ้าผ่าเส้นเดียว ลูกบอลค้างก่อนผ่า แล้วแตกเป็นเม็ด',B),grid('zzc4/v3',[-700,-540,-380,-240,-120,-60,0,20,60,90,120,160,200,260,320,460],b3,8)],'zzc4/r55-form3.jpg')
