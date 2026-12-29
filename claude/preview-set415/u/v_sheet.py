import sys
from PIL import Image, ImageDraw, ImageFont
# v_sheet.py <out> <picture name> <w> <frames 002,011..> "folder|label" ...
D="D:/GitHub/automon-scratch/s415u/"
o,n,w,fr=sys.argv[1],sys.argv[2],int(sys.argv[3]),sys.argv[4].split(",")
rows=[x.split("|") for x in sys.argv[5:]]
f=ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf",22); g=ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf",18)
L=230
s=Image.new("RGB",(L+w*len(fr),34+w*len(rows)),(24,28,34)); d=ImageDraw.Draw(s)
for i,t in enumerate(fr): d.text((L+i*w+8,5),"%.2f วินาที"%(int(t)/60),font=g,fill=(220,225,230))
for j,(p,l) in enumerate(rows):
    d.multiline_text((10,34+j*w+20),l.replace("/","\n"),font=f,fill="white",spacing=8)
    for i,t in enumerate(fr):
        s.paste(Image.open(D+p+"/"+n+"_"+t+".png").convert("RGB").resize((w,w),Image.LANCZOS),(L+i*w,34+j*w))
s.save(o,quality=92)
