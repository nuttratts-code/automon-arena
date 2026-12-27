from PIL import Image, ImageDraw, ImageFont
import sys
S='C:/Users/nuttr/AppData/Local/Temp/claude/s/502775623183/scratchpad/'
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf',n)
o=Image.new('RGB',(1640,1700),(22,22,27)); d=ImageDraw.Draw(o)
def put(p,b,x,y,w,h): o.paste(Image.open(S+p).convert('RGB').crop(b).resize((w,h),0),(x,y))
def t(x,y,s): d.text((x,y),s,font=F(22),fill=(255,214,90))
t(8,4,'เลข: ดาเมจ (สัญลักษณ์ + ขาว) · ได้คืน (สีอย่างเดียว)'); put('o6/n1/a_300.png',(765,380,1306,640),0,36,814,391)
t(834,4,'เลข: บัฟ (สัญลักษณ์ + สีของค่านั้น)'); put('o6/n2/a_300.png',(765,380,1306,640),826,36,814,391)
t(8,436,'เปลวบัฟ: Max HP (บน) เทียบ ฮีลแรงขึ้น (ล่าง)')
for i,m in enumerate([560,700]): put(f'o3/flame/a_{m}.png',(850,390,1050,640),i*410,468,404,505)
t(834,436,'ตีธรรมดา: 3 รอยข่วน')
for i,m in enumerate([70,110]): put(f'o2/hit/a_{m}.png',(850,390,1050,640),826+i*410,468,404,505)
t(8,982,'สายฟ้า 2: เส้นบางลง 30 % (แสงและฉากมืดเท่าเดิม)')
for i,m in enumerate([20,50,100]): put(f'o2/v2/a_{m}.png',(760,150,1160,640),i*548,1014,540,661)
o.save(sys.argv[1],quality=92)
