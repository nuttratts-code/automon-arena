# set 339za: every popup kind on one sheet. python s339za_inventory.py <shots dir> <s342h/g> <out.png>
import sys,glob
from PIL import Image,ImageDraw,ImageFont
I,G,O=sys.argv[1:4]
fs=[f for f in glob.glob(G+'/data/fonts/*') if f.lower().endswith(('.ttf','.otf'))]
fp=next((f for f in fs if 'Bold' in f),fs[0])
F=lambda n:ImageFont.truetype(fp,n)
P='1920x1061-'
W=1920
A=[ # name, file, crop, scale
('1 แถบแดงเต็มจอ: เตือน / ผิดพลาด','x-err-empty',(20,292,1900,372),.48),
('2 แถบฟ้าเทาเต็มจอ: ข้อความปกติ','x-ok',(20,292,1900,372),.48),
('3 ป้ายดำเหนือปุ่มสู้','x-err-empty',(1530,780,1910,1070),1),
('4 ป้ายเดียวกัน แต่สีจางกว่า','x-xs',(1530,780,1910,1070),1),
('5 ป้าย "ช่องพัก"','x-xs',(1300,560,1660,730),1),
('6 ป้ายขาย (กรอบแดง)',P+'prep-drag',(790,80,1200,300),1),
('7 ชิปไฮไลต์เผ่า',P+'prep-highlight',(1440,300,1740,430),1)]
B=[('8 กล่องชี้ไอคอนชนะ / หัวใจ','x-roundtip',(60,840,400,1060),1),
('9 แผงรายละเอียดตัว',P+'card-shop',(1300,260,1900,840),.55),
('10 แถบข้อมูลตัวตอนสู้',P+'battle-live-you',(560,900,1300,1061),.7)]
C=[('11 หน้าต่างเมนูใหม่ (ตัดมุม ขอบทอง)','x-pause',(690,310,1220,1000),.42),
('12 ยืนยันยอมแพ้ (แบบเดียวกับ 11)','x-giveup',(600,500,1320,830),.55),
('13 ตั้งค่า (แบบเดียวกับ 11)','x-settings',(460,390,1460,950),.42),
('14 หน้าต่างเก่า ตัดเล็ก 4 มุม ขอบฟ้า',P+'pop-tribe',(310,290,1610,790),.42),
('15 เลือกรูนรางวัล ตัดเล็ก 4 มุม ขอบเหลือง',P+'offer-win',(270,240,1640,830),.42),
('16 ผลการสู้',P+'battle-end',(270,240,1660,830),.42),
('17 กรอกชื่อ / เล่นต่อ (ใกล้กับ 14)',P+'resume',(440,350,1480,1055),.42)]
im=Image.new('RGB',(W,2300),(24,28,34));d=ImageDraw.Draw(im);y=16
def sec(t,items):
    global y
    d.rectangle((0,y,W,y+52),fill=(52,62,76));d.text((20,y+6),t,font=F(28),fill=(255,214,120));y+=64
    x=20;rh=0
    for n,f,c,s in items:
        p=Image.open(f'{I}/{f}.png').convert('RGB').crop(c);p=p.resize((int(p.width*s),int(p.height*s)),Image.LANCZOS)
        w=max(p.width,int(d.textlength(n,font=F(21))))
        if x+w>W-16: x=20;y+=rh+18;rh=0
        d.text((x,y),n,font=F(21),fill='white');im.paste(p,(x,y+34));x+=w+26;rh=max(rh,p.height+34)
    y+=rh+26
sec('กลุ่ม A1 · ข้อความเตือนสั้น ๆ: ตอนนี้ 7 แบบ',A)
sec('กลุ่ม A2 · คำอธิบายตอนชี้ / แตะ: 3 แบบ',B)
sec('กลุ่ม A3 · หน้าต่างใหญ่ / ยืนยัน: 4 หน้าตา (11-13 เหมือนกัน · 14 กับ 17 ใกล้กัน)',C)
im.crop((0,0,W,y)).save(O)
