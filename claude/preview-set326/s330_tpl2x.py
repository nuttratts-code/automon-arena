from PIL import Image, ImageDraw
names=['mute','unc','rare','epic','legend']
hues=[(0xd8,0xdd,0xe3),(0x9d,0xdf,0xab),(0x58,0xc0,0xf9),(0xff,0x91,0xff),(0xf6,0xe8,0x48)]
W,H=1536,1024; cw,ch=920,800; e=16; c=60; band=128; x,y=(W-cw)//2,(H-ch)//2
def poly(x,y,w,h,c): return [(x+c,y),(x+w,y),(x+w,y+h-c),(x+w-c,y+h),(x,y+h),(x,y+c)]
M1=Image.open('gptM1.png').convert('RGB')
pos=[(58,74),(538,74),(1018,74),(298,550),(778,550)]
for n,hu,(px,py) in zip(names,hues,pos):
    T=Image.new('RGB',(W,H),(0,255,0)); d=ImageDraw.Draw(T)
    d.polygon(poly(x,y,cw,ch,c),fill=hu); d.polygon(poly(x+e,y+e,cw-2*e,ch-2*e,c-6),fill=(0,255,0))
    by=y+ch-band; d.rectangle([x+e,by,x+cw-e,by+e-1],fill=hu)
    for i in range(cw-2*e):
        t=i/(cw-2*e); col=tuple(int(h*(0.25+0.7*t)) for h in hu)
        d.line([(x+e+i,by+e),(x+e+i,y+ch-e)],fill=col)
    d.polygon([(x+cw-e,y+ch-c),(x+cw,y+ch-c),(x+cw,y+ch),(x+cw-c,y+ch),(x+cw-c,y+ch-e)],fill=(0,255,0))
    d.polygon([(x+cw,y+ch-c),(x+cw-c,y+ch),(x+cw-c,y+ch-e),(x+cw-e,y+ch-c)],fill=hu)
    T.save(f't2_{n}.png')
    M1.crop((px-6,py-6,px+466,py+406)).resize((944,824),Image.LANCZOS).save(f'look_{n}.png')
print(x,y)
