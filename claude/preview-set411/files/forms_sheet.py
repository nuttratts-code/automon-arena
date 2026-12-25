# forms_sheet.py <shots folder> <out.jpg> : rows = moments, columns = form 1 2 3, Thai labels
import sys
from PIL import Image,ImageDraw,ImageFont
d,o=sys.argv[1:3]; W=660; F=ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf',24)
R=[(-60,'ก่อนโดน 0.06 วิ'),(0,'โดนตี'),(70,'+0.07 วิ'),(130,'+0.13 วิ'),(230,'+0.23 วิ'),(400,'+0.40 วิ'),(600,'+0.60 วิ')]
s=None
for r,(m,t) in enumerate(R):
    for c in (1,2,3):
        im=Image.open(f'{d}/f{c}/{c}_near_{m}.png').convert('RGB').resize((W,371),Image.LANCZOS)
        ImageDraw.Draw(im).text((10,336),f'ร่าง {c}  {t}',font=F,fill=(255,235,90),stroke_width=2,stroke_fill=(0,0,0))
        if s is None: s=Image.new('RGB',(3*W+8,len(R)*375))
        s.paste(im,((c-1)*(W+4),r*375))
s.save(o,quality=88)
