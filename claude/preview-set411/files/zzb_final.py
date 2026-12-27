# r54-lightning-shapes.jpg : forms 1, 2, 3 with one bolt / four
from PIL import Image, ImageDraw, ImageFont
F=ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf",26); S=ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf",18)
W=2400
def row(t,d,ms,box):
    n=len(ms); w=(W-6*(n-1))//n; z=w/(box[2]-box[0]); h=int((box[3]-box[1])*z)
    R=Image.new('RGB',(W,h+44),(24,24,28)); D=ImageDraw.Draw(R); D.text((8,5),t,font=F,fill='#ffd84a')
    for i,m in enumerate(ms):
        p=Image.open(f'zzb/{d}/a_{m}.png').convert('RGB').crop(box).resize((w,h),Image.LANCZOS); R.paste(p,(i*(w+6),40))
        D.text((i*(w+6)+6,44),f'{int(m):+d} ms',font=S,fill='white',stroke_width=2,stroke_fill='black')
    return R
def save(rs,o):
    I=Image.new('RGB',(W,sum(r.height+8 for r in rs)),(24,24,28)); y=0
    for r in rs: I.paste(r,(0,y)); y+=r.height+8
    I.save(o,quality=92); print(o,I.size)
A=(400,400,1100,660); T=(750,430,1110,680); U=(720,60,1130,680)
save([row('ร่าง 1 ลูกบอลสายฟ้า ลอยโค้งเข้าเป้า','f1/v1',['-200','-130','-50','20'],A),
      row('ร่าง 2 ฟ้าผ่าแบบเดิม: 2 เส้น แล้วตามด้วยเส้นหนา','f1/v2',['20','50','90','140','220'],(620,60,1200,680))],'r54-form12.jpg')
save([row('ร่าง 3 ลูกแก้ว 3 ลูกวนรอบเป้า มีสายฟ้าเชื่อม แล้วหุบเข้ากลาง','f1/v3',['-600','-420','-260','-150','-60'],T),
      row('แบบ 1 ฟ้าผ่าเส้นหนาเส้นเดียว','f1/v3',['-60','-20','30','140'],(560,60,1300,680)),
      row('แบบ 2 ฟ้าผ่า 4 เส้น แล้วตามด้วยเส้นหนา','f4/v3',['-20','10','80','140'],(560,60,1300,680))],'r54-form3.jpg')
