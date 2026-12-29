from PIL import Image, ImageDraw, ImageFont
import glob
B='D:/GitHub/automon-scratch/s339zzf/zzp_before/'
f=ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf',30)
L=[('now','ตอนนี้: ไม่รวมโบนัส'),('total','A1 + B1: ค่ารวม ตัวเลขสีขาวเหมือนเดิม'),('green','A1 + B2: ค่ารวม ตัวเลขเขียว (แดงถ้าแย่ลง)'),('split','A2: ค่าเดิม (+โบนัส)')]
bx=(455,425,1075,690); w,h=(bx[2]-bx[0])*2,(bx[3]-bx[1])*2
S=Image.new('RGB',(w*2+30,(h*2+0+44)*1+44+h*0+20+0),(18,22,28)); 
S=Image.new('RGB',(w*2+30,(h+44)*2+10),(18,22,28)); d=ImageDraw.Draw(S)
for i,(k,t) in enumerate(L):
    x=(i%2)*(w+30); y=(i//2)*(h+54)
    d.text((x+8,y+6),t,font=f,fill=(240,240,240))
    S.paste(Image.open(B+f'mock_{k}.png').convert('RGB').crop(bx).resize((w,h),Image.NEAREST),(x,y+44))
S.save(B+'mock_sheet.png'); print(S.size)
