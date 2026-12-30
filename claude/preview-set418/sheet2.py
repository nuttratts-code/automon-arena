# set 418c: both dishes in the SAME fixed frame (never cropped per dish), big + angle proof + 72 / 36 px. python sheet2.py <tag>
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd
D="D:/GitHub/automon-scratch/s418-food/c/"; tag=sys.argv[1]
BOX=(80,120,944,984); CARD=(80,170,944,860)           # one frame for every dish
f=ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf",26); g=ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf",22)
bg=Image.new("RGB",(1500,1260),(13,22,31)); d=ImageDraw.Draw(bg)
for n,(k,dish,t) in enumerate((("tomyum","bowl","ต้มยำกุ้ง"),("mango","plate","ข้าวเหนียวมะม่วง"))):
    im=Image.open(D+f"{k}-{tag}.png"); im.crop(CARD).save(D+f"card-{k}-{tag}.png")
    x=40+n*730
    d.text((x,16),t,font=f,fill=(230,225,210))
    b=im.crop(CARD).resize((690,551),Image.LANCZOS); bg.paste(b,(x,60),b)
    # proof: Blender outline (green) over the finished picture
    m=np.asarray(Image.open(D+f"mask-{dish}.png"))>127
    e=nd.binary_dilation(m,iterations=2)&~nd.binary_erosion(m,iterations=2)
    q=np.asarray(im.convert("RGBA")).copy(); q[e]=(60,255,120,255); q=Image.fromarray(q).crop(CARD).resize((345,276),Image.LANCZOS)
    d.text((x,640),"เส้นเขียว = ขอบจานจากกล้องต้นฉบับ",font=g,fill=(150,160,170)); bg.paste(q,(x,680),q)
    sq=im.crop(BOX)
    for s,dx in ((72,390),(36,500)):
        z=sq.resize((s,s),Image.LANCZOS); bg.paste(z,(x+dx,720),z); d.text((x+dx,680),f"{s} px",font=g,fill=(150,160,170))
    z=sq.resize((36,36),Image.LANCZOS).resize((216,216),Image.NEAREST); bg.paste(z,(x,1010),z); d.text((x,975),"36 px ขยาย 6 เท่า",font=g,fill=(150,160,170))
bg.save(D+f"sheet-{tag}.png")
