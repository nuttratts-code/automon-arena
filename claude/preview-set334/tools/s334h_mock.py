import json, sys
sys.path.insert(0,'main/claude/preview-set334/tools')
from PIL import Image, ImageDraw
import pxdigits
J=json.load(open('gui327/out/s334h/chips.json')); BG=Image.open('gui327/out/s334h/bg.png').convert('RGBA')
S=BG.width/J['vw']; F=2/((7/12)*S); BG=BG.resize((round(BG.width*F),round(BG.height*F)),Image.LANCZOS); S=S*F;
cs=sorted(J['chips'],key=lambda c:c['icon'][0]); ci=0
for i,c in enumerate(cs):
    if i and c['icon'][0]-cs[i-1]['num'][0]>30: ci+=1
    c['card']='s_%d'%ci
DIG=[False]; KIND=['']
from collections import Counter
def main_col(k):
    im=Image.open(f'gui327/data/ui_icons/px12_{k}.png').convert('RGBA')
    c=Counter(px[:3] for px in im.getdata() if px[3]>200 and sum(px[:3])>150); return c.most_common(1)[0][0]
MAIN={'hp':(84,196,98),'atk':(232,74,80),'armor':(110,168,226),'heal':(70,190,150),'burn':(240,120,40),'shock':(240,200,50),'multi':(185,155,255)}
DOT=7/12; P=round(DOT*S)   # screen px per dot (=2)
CARDDARK={'s_0':(30,36,44),'s_1':(10,44,22),'s_2':(12,24,62),'s_3':(42,14,62),'s_4':(64,40,6)}
def icon_mask(k):   # (fill RGBA img, solid mask incl outline) at 1px per dot
    im=Image.open(f'gui327/data/ui_icons/px12_{k}.png').convert('RGBA'); return im
def digits(t):
    g=pxdigits.grid(t); w=len(g[0]); im=Image.new('RGBA',(w+2,10)); px=im.load()
    on=lambda x,y:0<=x<w and 0<=y<8 and g[y][x]!='.'
    for y in range(-1,9):
        for x in range(-1,w+1):
            if on(x,y): px[x+1,y+1]=(255,255,255,255) if y<6 else (196,204,216,255)
            elif any(on(x+a,y+b) for a,b in((1,0),(-1,0),(0,1),(0,-1))): px[x+1,y+1]=(12,16,22,255)
    return im
DARK=(12,16,22)
def recolor(im,col):   # outline pixels (very dark) -> col
    im=im.copy(); px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=px[x,y]
            if a>200 and r+g+b<90: px[x,y]=col+(255,)
    return im
def ring(im,col):  # 1-dot ring outside the solid shape
    w,h=im.size; out=Image.new('RGBA',(w+2,h+2)); a=im.split()[3]; po=out.load(); pa=a.load()
    for y in range(h+2):
        for x in range(w+2):
            if 0<=x-1<w and 0<=y-1<h and pa[x-1,y-1]>0: continue
            if any(0<=x-1+dx<w and 0<=y-1+dy<h and pa[x-1+dx,y-1+dy]>0 for dx,dy in((1,0),(-1,0),(0,1),(0,-1))): po[x,y]=col
    return out
def shadow(im):
    sh=Image.new('RGBA',im.size); m=im.split()[3].point(lambda v:255 if v>0 else 0); sh.paste(Image.new('RGBA',im.size,(0,0,0,110)),(0,0),m); return sh
def piece(im,variant,card):
    w,h=im.size; c=Image.new('RGBA',(w+3,h+3))
    if variant=='A4': im=recolor(im,CARDDARK[card])
    if variant in ('C1','C2') and DIG[0]:
        base=MAIN[KIND[0]]
        if variant=='C1': base=tuple(int(v+(255-v)*0.45) for v in base)
        low=tuple(int(v*0.78) for v in base)
        im=im.copy(); px=im.load()
        for y in range(im.height):
            for x in range(im.width):
                r,g,b,a=px[x,y]
                if a>200 and (r,g,b)==(255,255,255): px[x,y]=base+(255,)
                elif a>200 and (r,g,b)==(196,204,216): px[x,y]=low+(255,)
    if variant=='INV':
        im=im.copy(); px=im.load()
        for y in range(im.height):
            for x in range(im.width):
                r,g,b,a=px[x,y]
                if a>200 and r+g+b<90: px[x,y]=(255,255,255,255)          # outline -> white
                elif a>200 and DIG[0] and (r,g,b)==(255,255,255): px[x,y]=(16,18,24,255)   # digit fill -> black
                elif a>200 and DIG[0] and (r,g,b)==(196,204,216): px[x,y]=(58,64,76,255)  # digit low rows -> dark grey
    c.alpha_composite(shadow(im),(2,2))
    if variant=='A1': c.alpha_composite(ring(im,(255,255,255,120)),(0,0))
    c.alpha_composite(im,(1,1)); return c
def render(variant):
    out=BG.copy(); d=ImageDraw.Draw(out)
    if variant=='A2':
        cards={}
        for ch in J['chips']: cards.setdefault(ch['card'],[]).append(ch)
        for k,cs in cards.items():
            y=cs[0]['icon'][1]; x0=min(c['icon'][0] for c in cs); x1=max(c['num'][0] for c in cs)+12; cx=(x0+x1)/2
            L,R=int((cx-48)*S),int((cx+48)*S); T,B=int((y-9)*S),int((y+12)*S)
            band=Image.new('RGBA',(R-L,B-T)); bd=ImageDraw.Draw(band)
            for yy in range(B-T):
                t=yy/(B-T); a=int(170*min(1,t/0.55))
                bd.line([(0,yy),(R-L,yy)],fill=(8,10,14,a))
            out.alpha_composite(band,(L,T))
    for ch in J['chips']:
        KIND[0]=ch['kind']
        for DIG[0],im,(x,y) in [(False,icon_mask(ch['kind']),ch['icon']),(True,digits(ch['text']),(ch['num'][0],ch['num'][1]+(ch['num'][2]-11*DOT)/2))]:
            p=piece(im,variant,ch['card']); p=p.resize((p.width*P,p.height*P),Image.NEAREST)
            out.alpha_composite(p,(round(x*S)-P,round(y*S)-P))
    return out
rows=[]
for v in ['x','C1','C2']:
    rows.append(render(v).crop((int(BG.width*0.33),int(BG.height*0.035),int(BG.width*0.93),int(BG.height*0.215))))
W=rows[0].width; H=rows[0].height
sheet=Image.new('RGBA',(W,H*3+20),(18,18,22,255))
for i,r in enumerate(rows): sheet.alpha_composite(r,(0,i*(H+10)))
sheet.save('main/claude/preview-set334/S334j-statcolour.png')
z=Image.new('RGBA',(1360,420),(18,18,22,255))
for i in range(3):
    y=i*(H+10); z.alpha_composite(sheet.crop((360,y+200,1040,y+265)).resize((1360,130),Image.NEAREST),(0,i*140))
z.save('main/claude/preview-set334/S334j-statcolour-zoom.png'); print('ok')
