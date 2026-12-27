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
R='D:/GitHub/automon-arena/claude/preview-set411/'
b=(840,500,1160,650)
sheet(R+'r56-burn.jpg','จังหวะโดนเผา',[('A1 ของเดิม','zzd5/p0/tickfire'),('A2 เปลวเล็ก แล้วแตกเป็นเม็ดพิกเซลลอยขึ้น','zzd5/p1/tickfire'),('A3 เม็ดพิกเซลล้วน','zzd5/p2/tickfire'),('A1 ตัวเล็กสีขาว','zzd5/p0/tickfire_s'),('A2 ตัวเล็กสีขาว','zzd5/p1/tickfire_s'),('A3 ตัวเล็กสีขาว','zzd5/p2/tickfire_s')],['60','120','200','320','420','560'],b,1.25)
sheet(R+'r56-shock.jpg','จังหวะโดนช็อต',[('B1 ของเดิม','zzd5/p0/tickbolt'),('B2 เส้นเล็ก แล้วแตกเป็นเม็ดพิกเซล','zzd5/p1/tickbolt'),('B3 เม็ดพิกเซลล้วน','zzd5/p2/tickbolt'),('B1 ตัวเล็กสีขาว','zzd5/p0/tickbolt_s'),('B2 ตัวเล็กสีขาว','zzd5/p1/tickbolt_s'),('B3 ตัวเล็กสีขาว','zzd5/p2/tickbolt_s')],['20','60','120','200','320','420'],b,1.25)
sheet(R+'r56-cleanse.jpg','ล้างบัฟ = ทรงเดียวกับฮีล สีขาวเงินขอบเทาฟ้า',[('ฮีล (ไม่เปลี่ยน)','zzd3/heal'),('ล้างบัฟ ใหม่','zzd3/clean'),('ล้างบัฟ ใหม่ บนตัวสีขาว','zzd3/clean_s')],['200','420','560','700'],(840,470,1160,650),1.7)
