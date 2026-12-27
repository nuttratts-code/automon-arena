# 411zzj mock 2 (PIL): soft shadow of the tags (px_num.gd SHADOW: black 110/255, 1 dot right + down) on symbol + digits; one 1-dot edge on symbol + digits, heal buff number = the tones of the cross. run: python zzj_shadow.py <out.jpg>
exec(open('D:/GitHub/automon-arena/claude/preview-set411/files/zzi_three.py',encoding='utf-8').read().split("A = [(")[0])
old=sym
def new(im,kind,s,cx,cy,c,dot=2,white=False,tint=False):
    ic=Image.open(ICON%kind).convert('RGBA'); p=ic.load()
    for y in range(ic.height):
        for x in range(ic.width):
            if p[x,y][3]<128: p[x,y]=(0,0,0,0)          # its soft shadow off
    ic=ic.crop(ic.getbbox()); p=ic.load(); iw,ih=ic.size
    if tint and kind=='heal':
        L,M,D=[tuple(v[:3]) for v in (tones(c,False)[k] for k in 'LMD')]
        m={(0x96,0xf0,0xcd):L,(0x46,0xbe,0x96):M,(0x1e,0x6e,0x5a):D,(0xfa,0xfc,0xff):L}
        for y in range(ih):
            for x in range(iw):
                if p[x,y][3] and p[x,y][:3] in m: p[x,y]=m[p[x,y][:3]]+(255,)
    rows=digits(s); w=len(rows[0]); gap=3; x0=round(cx-(iw+gap+w)*dot/2); yi=round(cy-ih*dot/2)
    draw(im,rows,x0+(iw+gap+w/2)*dot,cy,c,dot,white)
    big=ic.resize((iw*dot,ih*dot),0); im.paste(big,(x0,yi),big)
CROSS={'L':(0x96,0xf0,0xcd),'M':(0x46,0xbe,0x96),'D':(0x1e,0x6e,0x5a)}
_t=tones
def tones(c,white=False): return dict(CROSS) if c=='cross' else _t(c,white)
draw2=draw
def draw1(im,rows,cx,cy,c,dot,white=False,plate=None):   # edge = 1 dot, 4 neighbours, like the icons
    w=len(rows[0]); t=tones(c,white); d=ImageDraw.Draw(im); x0=round(cx-w*dot/2); y0=round(cy-4*dot)
    on=lambda x,y: 0<=y<8 and 0<=x<w and rows[y][x]!='.'
    edge(d,on,x0,y0,w,8,dot,1)
    for y in range(8):
        for x in range(w):
            if on(x,y): d.rectangle([x0+x*dot,y0+y*dot,x0+x*dot+dot-1,y0+y*dot+dot-1],fill=t[rows[y][x]])
def put(im,k,s,cx,cy,c,dot,white,thin):
    global draw
    draw=draw1 if thin else draw2
    if k: new(im,k,s,cx,cy,c,dot,white)
    else: draw(im,digits(s),cx,cy,c,dot,white)
SH=1
_put=put
def put(im,k,s,cx,cy,c,dot,white,thin):
    if not SH: return _put(im,k,s,cx,cy,c,dot,white,1)
    a=Image.new('RGB',im.size,(255,0,255)); _put(a,k,s,cx,cy,c,dot,white,1)      # shape of symbol + digits with their edge
    p=a.convert('RGB').split(); from PIL import ImageChops as C
    m=C.lighter(C.lighter(C.invert(p[0]),p[1]),C.invert(p[2])).point(lambda v:110 if v else 0)
    m2=Image.new('L',im.size,0); m2.paste(m,(dot,dot)); im.paste((0,0,0),(0,0),m2)
    _put(im,k,s,cx,cy,c,dot,white,1)
H=(255,255,255)
R=[('ดาเมจ',[('atk','12',H,1),('burn','36',H,1),('shock','5',H,1)]),('ได้คืน',[('','8',COL['heal'],0),('','20',COL['armor'],0)]),
('บัฟ',[('atk','4',COL['atkUp'],0),('multi','1',COL['multiUp'],0),('burn','3',COL['burnUp'],0),('shock','5',COL['shockUp'],0),('armor','2',COL['armUp'],0),('heal','6','cross',0),('hp','30',COL['hp'],0)])]
im=Image.new('RGB',(1640,1010),(22,22,27)); d=ImageDraw.Draw(im); g=base.crop((0,165,114,185)).resize((1640,290),0)
for j,(t,thin) in enumerate([('r63b: ไม่มีเงา',0),('ใหม่: เงาจางแบบป้าย',1)]):
    SH=thin; y=j*262; d.text((8,y+4),t,font=F(24),fill=(255,214,90)); im.paste(g.crop((0,40,1640,250)),(0,y+42))
    for i,(k,s,c,w) in enumerate(R[0][1]+R[1][1]): put(im,k,s,150+i*330,y+95,c,6,bool(w),thin)
    for i,(k,s,c,w) in enumerate(R[2][1]): put(im,k,s,120+i*234,y+195,c,6,bool(w),thin)
for j,l in enumerate([[('atk','12',H,1),('shock','5',H,1),('','8',COL['heal'],0),('burn','36',H,1),('','20',COL['armor'],0)],[('atk','4',COL['atkUp'],0),('shock','5',COL['shockUp'],0),('heal','6','cross',0),('burn','3',COL['burnUp'],0),('armor','2',COL['armUp'],0)]]):
    p=base.copy()
    for (k,s,c,w),(x,yy) in zip(l,BODY): put(p,k,s,x,yy+UPLIFT,c,2,bool(w),1)
    d.text((8+j*824,528),['ใหม่ในฉาก: ดาเมจ + ได้คืน','ใหม่ในฉาก: บัฟ'][j],font=F(22),fill=(255,214,90))
    im.paste(p.resize((816,p.height*816//p.width),0).crop((0,0,816,448)),(j*824,562))
im.save(sys.argv[1],quality=93)
