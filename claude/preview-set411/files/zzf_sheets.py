from PIL import Image, ImageDraw, ImageFont
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
b='C:/Users/nuttr/AppData/Local/Temp/claude/s/292885710980/scratchpad/o/'
R='D:/GitHub/automon-scratch/main/claude/preview-set411/'
g=lambda p,c,m: Image.open(b+f'{p}/{c}/a_{m}.png').convert('RGB')
Y=(255,214,90); W=(255,255,255); G=(170,170,180)
def new(w,h,t):
    im=Image.new('RGB',(w,h),(22,22,27)); d=ImageDraw.Draw(im); d.text((10,8),t,font=F(28),fill=Y); return im,d
# numbers
box=(770,390,1180,650); w,h=656,416
im,d=new(2*w+16,56+3*(h+44),'สัญลักษณ์หน้าตัวเลข')
rows=[[('1000','n1','S1 ไอคอนเดียวกับป้ายใต้ตัว (ดาเมจ / เกราะ / ฮีล)'),('1100','n2','S1 บัฟ "แรงขึ้น" มี + นำหน้า')],
      [('2000','n1','S2 รูปเล็กสีเดียวกับเลข (ดาเมจ / เกราะ / ฮีล)'),('2100','n2','S2 บัฟ "แรงขึ้น" มี + นำหน้า')],
      [('1000','n2','บัฟแบบไม่มี + (สายฟ้า 5 นี้คือบัฟ ไม่ใช่โดนช็อต)'),('1000','n3','S1 ตอนเลขขึ้นพร้อมกัน 2 ตัว')]]
for j,r in enumerate(rows):
    for i,(p,c,l) in enumerate(r):
        x,y=i*(w+16),56+j*(h+44); d.text((x+8,y+4),l,font=F(22),fill=W); im.paste(g(p,c,200).crop(box).resize((w,h),0),(x,y+38))
im.save(R+'r59-numbers.jpg',quality=93)
# lightning 2
box=(760,100,1240,680); w,h=336,406; ms=[20,50,80,110]
im,d=new(4*(w+6),52+3*(h+40),'สายฟ้าร่าง 2: ลดเฉพาะเส้น (แสงกับฉากมืดเท่าเดิม)')
for j,(p,l) in enumerate([('0000','เดิม'),('0010','L1 เส้นบางลง 30 % จำนวนเท่าเดิม'),('0020','L2 เส้นบางลงครึ่งหนึ่ง + เส้นข้างเหลือเส้นเดียว')]):
    y=52+j*(h+40); d.text((8,y+4),l,font=F(23),fill=W)
    for i,m in enumerate(ms):
        im.paste(g(p,'v2',m).crop(box).resize((w,h),Image.LANCZOS),(i*(w+6),y+36)); d.text((i*(w+6)+8,y+40),f'{m/1000:.2f} วิ',font=F(17),fill=W,stroke_width=2,stroke_fill=(0,0,0))
im.save(R+'r59-bolt2.jpg',quality=93)
# plain hit
big=(780,345,1366,660); z=(860,480,1160,650); zw,zh=450,255; ms=[60,100,160]
im,d=new(586+3*(zw+6),86+4*(315+40),'ตีธรรมดา: รอยข่วน 3 เส้น'); d.text((8,52),'ขนาดจริงในเกม (0.10 วิ)',font=F(19),fill=G); d.text((592,52),'ซูม',font=F(19),fill=G)
for j,(p,l) in enumerate([('1000','ตอนนี้ (ใบมีดโค้ง)'),('1001','K1 เส้นแสงเรียบ'),('1002','K2 เส้นพิกเซล ขอบเข้ม'),('1003','K3 เส้นบาง ปลายกางออก')]):
    y=84+j*355; d.text((8,y),l,font=F(23),fill=W); y+=34; im.paste(g(p,'hit',100).crop(big),(0,y))
    for i,m in enumerate(ms):
        x=592+i*(zw+6); im.paste(g(p,'hit',m).crop(z).resize((zw,zh),0),(x,y)); d.text((x+6,y+4),f'{m/1000:.2f} วิ',font=F(18),fill=W,stroke_width=2,stroke_fill=(0,0,0))
im.save(R+'r59-scratch.jpg',quality=93)
