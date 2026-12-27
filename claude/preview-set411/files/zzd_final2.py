# the owner's sheets of 411zzd
from PIL import Image, ImageDraw, ImageFont
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
def sheet(out, title, rows, ms, box, sc):
    w,h=int((box[2]-box[0])*sc),int((box[3]-box[1])*sc); L=46
    im=Image.new('RGB',(len(ms)*(w+4)-4, 50+len(rows)*(h+L)),(22,22,27)); d=ImageDraw.Draw(im)
    d.text((8,8),title,font=F(26),fill=(255,214,90))
    for j,(lab,fo) in enumerate(rows):
        y=50+j*(h+L); d.text((8,y+8),lab,font=F(22),fill=(255,255,255))
        for i,m in enumerate(ms):
            im.paste(Image.open(f'{fo}/a_{m}.png').convert('RGB').crop(box).resize((w,h),Image.NEAREST),(i*(w+4),y+L-4))
            d.text((i*(w+4)+6,y+L),f'{int(m)/1000:.2f} วิ',font=F(17),fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0))
    im.save(out,quality=90); print(out,im.size)
R="D:/GitHub/automon-scratch/main/claude/preview-set411/"

b=(840,480,1160,650)
sheet(R+'r57-burn.jpg','จังหวะโดนเผา: ยืมของจริงจากไฟร่าง 1 2 3',[('A4 จากร่าง 1: ลูกไฟเล็กแตกเป็นเม็ด','zzd8/p3/tickfire'),('A5 จากร่าง 2: เปลวไฟลุกแวบขึ้นจากเท้า + เม็ดลอยขึ้น','zzd8/p4/tickfire'),('A6 จากร่าง 3: ริบบิ้นไฟวนรอบเท้า แบบย่อ + เม็ดลอยขึ้น','zzd8/p5/tickfire'),('A4 ตัวเล็กสีขาว','zzd8/p3/tickfire_s'),('A5 ตัวเล็กสีขาว','zzd8/p4/tickfire_s'),('A6 ตัวเล็กสีขาว','zzd8/p5/tickfire_s')],['20','60','120','200','320','420','560'],b,1.15)
sheet(R+'r57-shock.jpg','จังหวะโดนช็อต: ยืมประกายตอนร่าง 3 ระเบิด พุ่งออกจากตัว',[('B4 เส้นเล็ก + ประกายแหลม + เม็ด','zzd8/p3/tickbolt'),('B5 ประกายแหลม + เม็ด ไม่มีเส้นหยัก','zzd8/p4/tickbolt'),('B4 ตัวเล็กสีขาว','zzd8/p3/tickbolt_s'),('B5 ตัวเล็กสีขาว','zzd8/p4/tickbolt_s')],['20','60','120','200','320'],b,1.5)
