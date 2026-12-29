# 411zzf: one family of signs for the popped numbers, drawn in the digits' own way (8 dots high, strokes of 2, three tones, dark edge of 2)
from PIL import Image, ImageDraw, ImageFont
import re
S='C:/Users/nuttr/AppData/Local/Temp/claude/s/292885710980/scratchpad/'
src=open('D:/GitHub/automon-scratch/s411fx/g/scripts/ui/px_num.gd',encoding='utf-8').read()
G={k:re.findall(r'"([W.]+)"',v) for k,v in re.findall(r'\t"([0-9])": \[(.*?)\]',src)}
# H near white, L light, M colour, D dark
SYM={
 'burn':["...L....","..LL....","..LMM.L.",".LMMMMM.","LMMHHMMM","MMHHHHMD","MMHHHHMD",".DMHHMD."],
 'shock':["...LLLL.","..LLMM..",".LLMM...",".LMMMMM.","...MMMD.","..MMD...",".MMD....",".MD....."],
 'atk':["......LL",".....LHM","....LHM.","M..LHM..","MMLHM...",".MMM....",".MDMM...","DD..D..."],
 'armor':["LLLMMMMM","LHLMMMMD","LHLMMMMD","LLLMMMMD","LLMMMMMD",".LMMMMD.","..MMMD..","...DD..."],
 'heal':["..LLMM..","..LMMM..","LLLMMMMM","LMMMMMMD","MMMMMMMD","MDMMMMDD","..MMMD..","..DDDD.."],
 'hp':[".LL..MM.","LHHMMMMM","LHMMMMMM","LMMMMMMD","MMMMMMDD",".MMMMDD.","..MMDD..","...DD..."],
 'multi':["LL....LL","LHL..LHM",".LHLLHM.","..LHMM..","..MMMM..",".MMDDMM.","DMD..DMD","DD....DD"]}
PLUS=["......","..LL..","..LL..","MMMMMM","MMMMMM","..DD..","..DD..","......"]
def mix(a,b,t): return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
LINE=(12,16,22)
def tones(c,white=False):
    return {'H':mix(c,(255,255,255),0.82),'L':(255,255,255) if white else mix(c,(255,255,255),0.30),'M':(222,226,232) if white else c,'D':tuple(round(x*0.55) for x in c)}
def join(parts,gap):
    out=['']*8
    for i,p in enumerate(parts):
        for r in range(8): out[r]+=('.'*gap[i-1] if i else '')+p[r]
    return out
def digits(t):
    g=join([G[ch] for ch in t],[1]*9); T=lambda y:'L' if y<2 else ('D' if y>=6 else 'M')
    return [''.join('.' if ch=='.' else T(y) for ch in row) for y,row in enumerate(g)]
def draw(im,rows,cx,cy,c,dot,white=False,plate=None):
    w=len(rows[0]); t=tones(c,white); d=ImageDraw.Draw(im); x0=round(cx-w*dot/2); y0=round(cy-4*dot)
    on=lambda x,y: 0<=y<8 and 0<=x<w and rows[y][x]!='.'
    if plate:
        P=3*dot; a,b,e,f=x0-P,y0-P+dot,x0+w*dot+P,y0+8*dot+P-dot; k=3*dot
        poly=lambda g:[(a-g+k,b-g),(e+g,b-g),(e+g,f+g-k),(e+g-k,f+g),(a-g,f+g),(a-g,b-g+k)]
        d.polygon(poly(dot),fill=LINE); d.polygon(poly(0),fill=mix(c,(255,255,255),0.25)); d.polygon(poly(-dot),fill=tuple(round(x*0.42) for x in c))
    else:
        for y in range(-2,10):
            for x in range(-2,w+2):
                if any(on(x+i,y+j) for i in range(-2,3) for j in range(-2,3) if abs(i)+abs(j)<=2):
                    d.rectangle([x0+x*dot,y0+y*dot,x0+x*dot+dot-1,y0+y*dot+dot-1],fill=LINE)
    for y in range(8):
        for x in range(w):
            if on(x,y): d.rectangle([x0+x*dot,y0+y*dot,x0+x*dot+dot-1,y0+y*dot+dot-1],fill=t[rows[y][x]])
COL={'hit':(255,255,255),'burn':(255,92,70),'shock':(255,226,92),'armor':(64,168,255),'heal':(80,240,110),'atkUp':(255,52,52),'burnUp':(255,117,20),'shockUp':(255,214,30),'armUp':(64,168,255),'healUp':(80,240,110),'multiUp':(158,110,255),'hp':(80,240,110)}
SPOT=[(55,52),(184,54),(312,44),(176,183),(336,178)]
base=Image.open(S+'o/2200/n2/before.png').convert('RGB').crop((770,390,1180,650))
dmg=[('hit','atk','12'),('shock','shock','5'),('heal','hp','8'),('burn','burn','36'),('armor','armor','20')]
buf=[('atkUp','atk','4'),('shockUp','shock','5'),('healUp','hp','6'),('burnUp','burn','3'),('multiUp','multi','1')]
def scene(lst,way):
    im=base.copy()
    for (col,sy,n),(x,y) in zip(lst,SPOT):
        up=col.endswith('Up')
        if not up: rows=join([SYM[sy],digits(n)],[1])
        elif way=='1': rows=join([PLUS,SYM[sy],digits(n)],[1,1])
        elif way=='2': rows=join([SYM[sy],PLUS,digits(n)],[1,1])
        else: rows=join([SYM[sy],PLUS,digits(n)],[1,1])
        draw(im,rows,x,y,COL[col],2,col=='hit',plate=(way=='3'))
    return im
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
def sheet(out):
    W=2*(820+8); im=Image.new('RGB',(W,56+2*(520+46)),(22,22,27)); d=ImageDraw.Draw(im)
    d.text((10,8),'ตัวเลข + สัญลักษณ์ วาดใหม่ให้เป็นชุดเดียวกัน',font=F(30),fill=(255,214,90))
    for j,(w,l) in enumerate([('1','T1  + แล้วสัญลักษณ์ แล้วเลข'),('2','T2  สัญลักษณ์ แล้ว + ติดเลข')]):
        y=56+j*566
        for i,(L,t) in enumerate([(dmg,'ดาเมจ / ฮีล / เกราะ'),(buf,'บัฟแรงขึ้น')]):
            d.text((i*828+8,y+4),l+'  ·  '+t,font=F(24),fill=(255,255,255)); im.paste(scene(L,w).resize((820,520),0),(i*828,y+40))
    im.save(out,quality=93)
sheet('D:/GitHub/automon-scratch/main/claude/preview-set411/r59-family.jpg')
# all signs at x5, to look at the drawing itself
im=Image.new('RGB',(1500,150),(140,125,100))
for i,(k,c) in enumerate([('atk','hit'),('burn','burn'),('shock','shock'),('armor','armor'),('heal','heal'),('hp','hp'),('atk','atkUp'),('multi','multiUp')]): draw(im,join([SYM[k],digits('28')],[1]),95+i*187,75,COL[c],7,c=='hit')
im.save(S+'q9.png')
