from PIL import Image,ImageDraw,ImageFont
F=lambda n:ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf',n)
def sheet(out,title,rows,box):
    W,H=box[2]-box[0],box[3]-box[1];P=14;lab=32
    im=Image.new('RGB',(P*2+W*2,58+len(rows)*(lab+H*2+6)+8),(24,26,32));d=ImageDraw.Draw(im)
    d.text((P,12),title,font=F(24),fill=(240,225,170));y=58
    for n,t in rows:
        d.text((P,y),t,font=F(19),fill=(255,255,255))
        im.paste(Image.open(f'shots/{n}.png').convert('RGB').crop(box).resize((W*2,H*2),Image.NEAREST),(P,y+lab));y+=lab+H*2+6
    im.save(out,quality=93);print(out,im.size)
U=(255,540,885,705);D=(15,700,730,882)
sheet('s407z-1-overlap-small.jpg','ซ้อนกันจริง · แถวบน ตัวเล็กร่าง 1 · เลขมาก · ซูม x2',[('z_small_real_old','ก่อน · แถวละ 4 ป้าย มีคูลดาวน์ ป้ายทับกัน'),('z_small_real_new','หลัง · ไม่มีคูลดาวน์ ทั้งคู่เป็นแถวละ 3 ไม่ทับแล้ว')],U)
sheet('s407z-2-overlap-big.jpg','ซ้อนกันจริง · แถวบน ตัวใหญ่ร่าง 3 · เลขมาก · ซูม x2',[('z_big_real_old','ก่อน · แถวละ 4 ป้าย มีคูลดาวน์ ป้ายทับกัน'),('z_big_real_new','หลัง · ไม่มีคูลดาวน์ ทั้งคู่เป็นแถวละ 3 ไม่ทับแล้ว')],U)
sheet('s407z-3-gap.jpg','ไม่ซ้อน (ช่องกลางว่าง) · เลขมากเท่ากัน · ซูม x2',[('z_smallgap_real_old','ก่อน · แถวละ 4 ป้าย มีคูลดาวน์'),('z_smallgap_real_new','หลัง · ไม่มีคูลดาวน์ ยังเรียงแถวละ 4 แบบเดิม')],U)
sheet('s407z-4-front.jpg','ไม่ซ้อน · แถวหน้ายืนติดกัน แต่ช่องกว้างกว่า · เลขมาก · ซูม x2',[('z_small_real_old','ก่อน · แถวละ 4 ป้าย มีคูลดาวน์'),('z_small_real_new','หลัง · ไม่มีคูลดาวน์ ยังเรียงแถวละ 4 แบบเดิม')],D)
