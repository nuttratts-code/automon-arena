import re,sys
from PIL import Image
base='D:/GitHub/automon-scratch/s342h/'
def ink(R,st,key,lay):
    L=open(base+f's339u4p2_names_{R}.log',encoding='utf-8',errors='ignore').read()
    m=re.search(rf'S339U4P_VP {st} {key} {lay} text=\S+ px_origin=\(([-\d.]+), ([-\d.]+)\) px_scale=\(([-\d.]+), ([-\d.]+)\) size=\(([-\d.]+), ([-\d.]+)\)',L)
    if not m: return None
    ox,oy,sx,sy,w,h=map(float,m.groups())
    im=Image.open(base+f'out_s339u4p2/c{R}_{st}_{key}_{lay}.png').convert('L')
    x0,y0=int(ox)-2,int(oy)-2; x1,y1=int(ox+w*sx)+3,int(oy+h*sy)+3
    c=im.crop((x0,y0,x1,y1)); px=c.load(); W,H=c.size
    pts=[(x,y,px[x,y]) for x in range(W) for y in range(H) if px[x,y]>=180]
    if not pts: return None
    tw=sum(p[2] for p in pts)
    cx=sum(p[0]*p[2] for p in pts)/tw+x0; cy=sum(p[1]*p[2] for p in pts)/tw+y0
    xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
    hi=sum(1 for p in pts if p[2]>=235)/len(pts)
    return dict(cx=cx/sx, cy=cy/sy, sx=sx, top=(min(ys)+y0), bot=(max(ys)+y0), left=min(xs)+x0, hi=hi, n=len(pts))
R=sys.argv[1]
keys=sorted(set(re.findall(r'S339U4P_VP n0 (\S+) lo',open(base+f's339u4p2_names_{R}.log',encoding='utf-8',errors='ignore').read())))
for k in keys:
    a=ink(R,'n0',k,'lo'); b=ink(R,'n1',k,'lo'); ah=ink(R,'n0',k,'hi'); bh=ink(R,'n1',k,'hi')
    if not(a and b): print(k,'none'); continue
    print(f"{k:16} lo n0->n1 shift UI dx={b['cx']-a['cx']:+.2f} dy={b['cy']-a['cy']:+.2f} | top px {a['top']}->{b['top']} | hi235 {a['hi']:.0%}->{b['hi']:.0%} | jump(hi-lo, lo px) n0 dx={(ah['cx']-a['cx'])*a['sx']:+.2f} dy={(ah['cy']-a['cy'])*a['sx']:+.2f}  n1 dx={(bh['cx']-b['cx'])*b['sx']:+.2f} dy={(bh['cy']-b['cy'])*b['sx']:+.2f}")

import numpy as np
def jump(R,st,key,part=0):
    L=open(base+f's339u4p2_names_{R}.log',encoding='utf-8',errors='ignore').read()
    g={}
    for lay in ['hi','lo']:
        m=re.search(rf'S339U4P_VP {st} {key} {lay} text=\S+ px_origin=\(([-\d.]+), ([-\d.]+)\) px_scale=\(([-\d.]+), ([-\d.]+)\) size=\(([-\d.]+), ([-\d.]+)\)',L)
        g[lay]=list(map(float,m.groups()))
    lo=Image.open(base+f'out_s339u4p2/c{R}_{st}_{key}_lo.png').convert('L')
    hi=Image.open(base+f'out_s339u4p2/c{R}_{st}_{key}_hi.png').convert('L')
    k=g['lo'][2]/g['hi'][2]
    hi=hi.resize((round(hi.width*k),round(hi.height*k)),Image.LANCZOS)
    U=4
    ox,oy,sx,sy,w,h=g['lo']
    box=(int(ox),int(oy),int(ox+w*sx),int(oy+h*sy))
    if part: 
        # ink extent of the name in lo, then left/right halves
        c=np.asarray(lo.crop(box),float); cols=np.where((c>=180).any(axis=0))[0]
        a0,a1=box[0]+cols.min()-1,box[0]+cols.max()+2; mid=(a0+a1)//2
        box=(a0,box[1],mid,box[3]) if part==1 else (mid,box[1],a1,box[3])
    A=np.asarray(lo.crop(box).resize(((box[2]-box[0])*U,(box[3]-box[1])*U),Image.BICUBIC),float)
    best=None
    for dy in range(-6*U,6*U+1):
        for dx in range(-10*U,10*U+1):
            b=(box[0]*U+dx,box[1]*U+dy)
            # crop from upsampled hi lazily
            pass
    HU=np.asarray(hi.resize((hi.width*U,hi.height*U),Image.BICUBIC),float)
    H,W=A.shape
    for dy in range(-6*U,6*U+1):
        y=box[1]*U+dy
        for dx in range(-10*U,10*U+1):
            x=box[0]*U+dx
            B=HU[y:y+H,x:x+W]
            if B.shape!=A.shape: continue
            e=np.mean((A-B)**2)
            if best is None or e<best[0]: best=(e,dx/U,dy/U)
    return best
if len(sys.argv)>2:
    for k in keys:
        print(k, *[ (st, jump(R,st,k,1)[1:], jump(R,st,k,2)[1:]) for st in ['n0','n1','n2'] if re.search(rf'S339U4P_VP {st} {k} hi',open(base+f's339u4p2_names_{R}.log',encoding='utf-8',errors='ignore').read())])
