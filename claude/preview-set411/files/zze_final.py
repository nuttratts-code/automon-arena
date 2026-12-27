# the owner's sheets of 411zze: left = true game size, right = zoom
from PIL import Image, ImageDraw, ImageFont
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
R="D:/GitHub/automon-scratch/main/claude/preview-set411/"
big=(780,345,1366,660); b=(840,480,1160,650); zw,zh=448,238
def sheet(out,title,case,rows,ms,peak):
    W=586+3*(zw+6); H=100+4*(315+42)
    im=Image.new('RGB',(W,H),(22,22,27)); d=ImageDraw.Draw(im)
    d.text((8,8),title,font=F(28),fill=(255,214,90))
    d.text((8,58),f'ขนาดจริงในเกม ({peak/1000:.2f} วิ)',font=F(20),fill=(170,170,180)); d.text((592,58),'ซูม',font=F(20),fill=(170,170,180))
    for j,(p,lab) in enumerate(rows):
        y=94+j*(315+42); d.text((8,y),lab,font=F(23),fill=(255,255,255)); y+=36
        g=lambda m: Image.open(f'zze1/p{p}/{case}/a_{m}.png').convert('RGB')
        im.paste(g(peak).crop(big),(0,y))
        for i,m in enumerate(ms):
            x=592+i*(zw+6); im.paste(g(m).crop(b).resize((zw,zh),Image.NEAREST),(x,y))
            d.text((x+6,y+4),f'{m/1000:.2f} วิ',font=F(18),fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0))
    im.save(R+out,quality=92); print(out,im.size)
sheet('r58-burn.jpg','โดนเผา: เบาลง 2 ระดับ','tickfire',[(0,'เดิม (ที่ใช้อยู่ตอนนี้)'),(4,'A5 แบบล่าสุดที่บอกว่าเวอร์'),(6,'A7 เบาลง: เปลวเตี้ย 2 ลิ้น + เม็ดเล็ก 14 เม็ด'),(7,'A8 เบามาก: เปลวเล็กลิ้นเดียว + เม็ดเล็ก 8 เม็ด')],[60,120,200],120)
sheet('r58-shock.jpg','โดนช็อต: เบาลง 2 ระดับ','tickbolt',[(0,'เดิม (ที่ใช้อยู่ตอนนี้)'),(3,'B4 แบบล่าสุดที่บอกว่าเวอร์'),(6,'B6 เบาลง: เส้นสั้น 4 เส้นออกจากข้างตัว + เม็ดเล็ก 12 เม็ด'),(7,'B7 เบามาก: เส้นสั้นกว่า 3 เส้น + เม็ดเล็ก 8 เม็ด')],[60,120,200],60)
