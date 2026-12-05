import sys, json, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
SRC='D:/GitHub/automon-scratch/r38port/godot/data/ui_shop/card_body_%s.png'
OUT='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r10/'
# sign: +1 lighter than surroundings, -1 darker. blur = local-background radius. t0/t1 soft edge. big = px for "main" piece
CFG={
 'bolt':  dict(sign=1, blur=6,  t0=0.008,t1=0.04, tlab=0.014, dil=5, minpx=60,  big=400, ymax=0.74, bigkind='bolt', bitkind='bit', pivot='top'),
 'wind':  dict(sign=1, blur=22, t0=0.010,t1=0.045,tlab=0.022, dil=5, minpx=120,  big=500, ymax=0.74, bigkind='wisp', bitkind='leaf', pivot='low', bits=dict(chan='gb',blur=8,tlab=0.05,t0=0.015,minpx=40,maxpx=400,maxasp=3.0,grow=4)),
 'spirit':dict(sign=1, blur=22, t0=0.010,t1=0.05, tlab=0.022, dil=2, minpx=15,  big=500, ymax=0.74, bigkind='wisp', bitkind='orb',  pivot='low', bits=dict(blur=10,tlab=0.045,t0=0.012,minpx=8,maxpx=900,maxasp=2.0,grow=7)),
 'fiend': dict(sign=-1,blur=(10,60), t0=0.006,t1=0.035,tlab=0.014, dil=3, minpx=150, big=500, ymax=0.74, bigkind='wisp', bitkind='bit',  pivot='low'),
 'steel': dict(gears={'R':(425.5,50.0,60.0,94.0),'L':(21.5,253.0,51.5,82.0)}, root={'R':79.0,'L':67.0}, n=12),
}
def nblur(v,s,w):
    return nd.gaussian_filter(v*w,s)/np.maximum(nd.gaussian_filter(w,s),1e-6)
def interior(A): return nd.binary_erosion(A[...,3]>0.9,iterations=2).astype(float)
def lumof(a): return a[...,:3]@[0.3,0.55,0.15]
def fill(O,m,wi=None):
    # normalised-blur fill of region m (0..1) from pixels outside it, multi-scale
    w=(1-m)*(1 if wi is None else wi); B=O.copy(); got=np.zeros(m.shape)
    acc=np.zeros_like(O); accw=np.zeros(m.shape)
    for s in (4,8,16,32,64):
        num=np.stack([nd.gaussian_filter(O[...,c]*w,s) for c in range(O.shape[2])],-1)
        den=nd.gaussian_filter(w,s)
        est=num/np.maximum(den,1e-6)[...,None]
        take=np.clip(den*4,0,1)*(1-got)
        acc+=est*take[...,None]; got+=take
    B=acc/np.maximum(got,1e-6)[...,None]
    return O*(1-m[...,None])+B*m[...,None]
def unmix(O,Bs,al):
    a=al[...,None]
    P=np.where(a>0.02,(O-(1-a)*Bs)/np.maximum(a,1e-3),O)
    return np.clip(P,0,1)
def save_piece(path,P,al,x0,y0,x1,y1):
    rgba=np.dstack([P[y0:y1,x0:x1],al[y0:y1,x0:x1]])
    Image.fromarray((rgba*255+0.5).astype(np.uint8),'RGBA').save(path)
def run(t):
    c=CFG[t]; od=OUT+t+'/'; os.makedirs(od,exist_ok=True)
    im=Image.open(SRC%t).convert('RGBA'); A=np.asarray(im).astype(float)/255
    O=A[...,:3]; H,W=O.shape[:2]; rig={'size':[W,H],'source':'card_body_%s.png'%t,'pieces':[]}
    if 'gears' in c: return run_steel(t,c,O,A,od,rig)
    wi=interior(A)
    lum=lumof(O); d=c['sign']*(lum-nblur(lum,c['blur'],wi))
    yy,xx=np.mgrid[0:H,0:W]
    inner=(wi>0)&nd.binary_erosion(wi>0,iterations=3)&(yy>6)&(yy<H*c['ymax'])
    core=(d>c['tlab'])&inner
    core=nd.binary_opening(core,iterations=1) if c['minpx']>40 else core
    lab,n=nd.label(nd.binary_dilation(core,iterations=c['dil']))
    sizes=nd.sum(core,lab,range(1,n+1))
    keep=[i+1 for i,s in enumerate(sizes) if s>=c['minpx']]
    soft=np.clip((d-c['t0'])/(c['t1']-c['t0']),0,1); soft=soft*soft*(3-2*soft)
    alphas=[]; bitsal=[]
    if 'bits' in c:   # compact bright bits first (leaves / orbs), carved out of the wisps
        bb=c['bits']; sig=(O[...,1]-O[...,2]) if bb.get('chan')=='gb' else lum; d2=sig-nblur(sig,bb['blur'],wi)
        cb=(d2>bb['tlab'])&inner
        lb,nb_=nd.label(cb)
        for k in range(1,nb_+1):
            mk=lb==k; ar=mk.sum()
            if ar<bb['minpx'] or ar>bb['maxpx']: continue
            ys,xs=np.where(mk); asp=max(xs.ptp()+1,ys.ptp()+1)/max(1,min(xs.ptp()+1,ys.ptp()+1))
            if asp>bb['maxasp']: continue
            reg=nd.binary_dilation(mk,iterations=bb['grow'])&(wi>0)
            s2=np.clip((d2-bb['t0'])/(bb['tlab']-bb['t0']),0,1)
            al=np.clip(nd.gaussian_filter(nd.grey_dilation(nd.gaussian_filter(s2*reg,0.7)*reg,size=3)*1.6,0.7),0,1)
            bitsal.append(al)
        carve=np.clip(sum(bitsal),0,1) if bitsal else 0
        core=core&~(nd.grey_dilation(carve,size=5)>0.05)
        lab,n=nd.label(nd.binary_dilation(core,iterations=c['dil']))
        sizes=nd.sum(core,lab,range(1,n+1))
        keep=[i+1 for i,s in enumerate(sizes) if s>=c['minpx']]
        soft=soft*(1-np.clip(nd.grey_dilation(carve,size=3)*2,0,1)) if bitsal else soft
    for k in keep:
        reg=nd.binary_dilation(lab==k,iterations=4)&(wi>0)
        al=nd.gaussian_filter(soft*reg,0.7)*reg
        al=np.clip(nd.gaussian_filter(nd.grey_dilation(al,size=3)*1.6,0.7),0,1)
        alphas.append(al)
    alphas=alphas+bitsal
    tot=np.clip(sum(alphas),0,1) if alphas else np.zeros((H,W))
    m=tot
    Bs=fill(O,m,wi)
    pieces=[]
    for al in alphas:
        ys,xs=np.where(al>0.02)
        if len(xs)==0: continue
        x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
        area=float((al>0.5).sum()) if not any(al is b for b in bitsal) else -float((al>0.5).sum())
        pieces.append(dict(al=al,box=(x0,y0,x1,y1),area=area,cx=float((al*xx).sum()/al.sum()),cy=float((al*yy).sum()/al.sum())))
    pieces.sort(key=lambda p:-p['area'] if p['area']>=0 else 1e9-p['area'])
    nb=nbit=0
    for p in pieces:
        x0,y0,x1,y1=p['box']; al=p['al']; isbig=p['area']>=c['big'] if 'bits' not in c else p['area']>=150
        if isbig: nb+=1; name=f'{t}_piece_{nb}.png'; kind=c['bigkind']
        else: nbit+=1; name=f'{t}_{c["bitkind"]}_{nbit}.png'; kind=c['bitkind']
        if 'bits' in c and p['area']<0: p['area']=-p['area']
        P=unmix(O,Bs,al)
        save_piece(od+name,P,al,x0,y0,x1,y1)
        if isbig and c['pivot']=='low':
            ys,xs=np.where(al[y0:y1,x0:x1]>0.3); i=ys.argmax(); pv=[int(xs[i]),int(ys[i])]
        elif isbig and c['pivot']=='top':
            ys,xs=np.where(al[y0:y1,x0:x1]>0.3); i=ys.argmin(); pv=[int(xs[i]),int(ys[i])]
        else: pv=[int(round(p['cx']-x0)),int(round(p['cy']-y0))]
        rig['pieces'].append(dict(file=name,x=int(x0),y=int(y0),w=int(x1-x0),h=int(y1-y0),pivot=pv,kind=kind))
    finish(t,od,O,A,Bs,rig)
def run_steel(t,c,O,A,od,rig):
    H,W=O.shape[:2]; wi=interior(A); lum=lumof(O); d=lum-nblur(lum,25,wi)
    n=c['n']; TH=1440; th=np.linspace(0,2*np.pi,TH,endpoint=False)
    yy,xx=np.mgrid[0:H,0:W]
    vis=lambda x,y:(x>14)&(x<W-14)&(y>12)&(y<H-44)
    gears=[]; mall=np.zeros((H,W))
    for gi,(gk,(cx,cy,rin,rtip)) in enumerate(c['gears'].items()):
        R=int(np.ceil(rtip+3)); rs=np.arange(0,R+0.01,0.5)
        X=cx+rs[:,None]*np.cos(th); Y=cy+rs[:,None]*np.sin(th)
        Pd=nd.map_coordinates(d,[Y,X],order=1,mode='nearest')
        Pc=np.stack([nd.map_coordinates(O[...,ch],[Y,X],order=1,mode='nearest') for ch in range(3)],-1)
        v=vis(X,Y)
        colv=v[(rs>=rin-3)&(rs<=rtip+2)].all(0)
        if gk=='L': colv&=~(np.arange(TH)<400)   # floor-glow side: faded, don't learn from it
        per=TH//n; fold=np.zeros((len(rs),per)); cnt=np.zeros(per); foldc=np.zeros((len(rs),per,3))
        for j in np.where(colv)[0]:
            fold[:,j%per]+=Pd[:,j]; foldc[:,j%per]+=Pc[:,j]; cnt[j%per]+=1
        ok=cnt>0
        fold[:,ok]/=cnt[ok]; foldc[:,ok]/=cnt[ok][None,:,None]
        # missing phase columns: interpolate along phase
        for arr in (fold,):
            idx=np.where(ok)[0]
            for r in range(arr.shape[0]): arr[r]=np.interp(np.arange(per),idx,arr[r,idx],period=per)
        for ch in range(3):
            idx=np.where(ok)[0]
            for r in range(foldc.shape[0]): foldc[r,:,ch]=np.interp(np.arange(per),idx,foldc[r,idx,ch],period=per)
        a_t=np.clip((fold-0.008)/(0.016),0,1); a_t=a_t*a_t*(3-2*a_t)
        a_t[rs<rin-1.5]=0; a_t[rs>rtip+2]=0
        # r11 clean tooth shape: ring rows solid, each tooth row = one solid run, tooth mirrored around its centre (no holes, no hook)
        band=(rs>=rin)&(rs<=rtip+2); rroot=c['root'][gk]
        a_t[(rs>=rin)&(rs<=rroot)]=1.0                      # ring = solid
        teethrows=band&(rs>rroot)
        # tooth centre = circular mean of the tooth band; width per row = share of the period that is gear
        tb=a_t[teethrows].sum(0); ang=np.arange(per)/per*2*np.pi
        c0=int(round((np.angle((tb*np.exp(1j*ang)).sum())%(2*np.pi))/(2*np.pi)*per))%per; sh=per//2-c0
        a_t=np.roll(a_t,sh,axis=1)
        rows=np.where(teethrows)[0]; ws=[]
        for r in rows: ws.append(float((a_t[r]>0.5).sum()))
        ws=np.array(ws); ws=nd.uniform_filter1d(ws,5,mode='nearest')
        for i in range(1,len(ws)): ws[i]=min(ws[i],ws[i-1])   # narrower (or same) outward
        for r,w in zip(rows,ws):
            x=np.arange(per)-per/2+0.5
            a_t[r]=np.clip(w/2-np.abs(x)+0.5,0,1)            # anti-aliased symmetric run
        a_t=nd.gaussian_filter(a_t,(1.0,1.0),mode=('nearest','wrap'))
        a_t=np.roll(a_t,-sh,axis=1)
        # cartesian piece
        S=2*R+1; py,px=np.mgrid[0:S,0:S]; gx=px-R; gy=py-R
        rr=np.hypot(gx,gy); tt=np.mod(np.arctan2(gy,gx),2*np.pi)
        ri=rr/0.5; ti=np.mod(tt/(2*np.pi)*TH,TH)%per
        alg=nd.map_coordinates(a_t,[ri,ti],order=1,mode='nearest'); alg[rr>R]=0
        alg=np.clip(alg,0,1)
        colt=np.stack([nd.map_coordinates(foldc[...,ch],[ri,ti],order=1,mode='nearest') for ch in range(3)],-1)
        # image coords of piece pixels
        ix=np.round(cx).astype(int)-R+px; iy=np.round(cy).astype(int)-R+py
        inimg=(ix>=0)&(ix<W)&(iy>=0)&(iy<H)
        seen=inimg.copy(); seen[inimg]=wi[iy[inimg],ix[inimg]]>0
        gears.append(dict(k=gk,cx=cx,cy=cy,R=R,S=S,al=alg,col=colt,ix=ix,iy=iy,inimg=inimg,seen=seen))
        mm=np.zeros((H,W)); mm[iy[inimg],ix[inimg]]=alg[inimg]; mm*=wi
        mall=np.maximum(mall,mm)
    m=mall
    Bs=fill(O,m,wi)
    for gi,g in enumerate(gears):
        S=g['S']; al=g['al']; P=g['col'].copy()
        sx,sy=g['ix'][g['inimg']],g['iy'][g['inimg']]
        Oi=np.zeros((S,S,3)); Bi=np.zeros((S,S,3)); Oi[g['inimg']]=O[sy,sx]; Bi[g['inimg']]=Bs[sy,sx]
        Pu=unmix(Oi,Bi,al)
        P[g['seen']]=Pu[g['seen']]
        # blend seam between seen and rebuilt over 6 px
        wseen=nd.gaussian_filter(g['seen'].astype(float),2.0)
        P=P*(1-wseen[...,None])+Pu*wseen[...,None]
        P[g['seen']]=Pu[g['seen']]
        name=f'steel_gear_{gi+1}.png'
        Image.fromarray((np.dstack([np.clip(P,0,1),al])*255+0.5).astype(np.uint8),'RGBA').save(od+name)
        x0=int(np.round(g['cx']))-g['R']; y0=int(np.round(g['cy']))-g['R']
        rig['pieces'].append(dict(file=name,x=x0,y=y0,w=S,h=S,pivot=[g['R'],g['R']],kind='gear',teeth=12))
    finish(t,od,O,A,Bs,rig)
def finish(t,od,O,A,Bs,rig):
    H,W=O.shape[:2]
    base=np.dstack([Bs,A[...,3]])
    Image.fromarray((base*255+0.5).astype(np.uint8),'RGBA').save(od+f'card_body_{t}_base.png')
    json.dump(rig,open(od+f'{t}_rig.json','w'),indent=1)
    # recomposite check
    comp=Bs.copy()
    for p in rig['pieces']:
        pi=np.asarray(Image.open(od+p['file'])).astype(float)/255
        x,y=p['x'],p['y']; h,w=pi.shape[:2]
        xa,ya=max(x,0),max(y,0); xb,yb=min(x+w,W),min(y+h,H)
        s=pi[ya-y:yb-y,xa-x:xb-x]; a=s[...,3:]
        comp[ya:yb,xa:xb]=comp[ya:yb,xa:xb]*(1-a)+s[...,:3]*a
    diff=np.abs(comp-O).max(-1)*255*(A[...,3]>0.5)
    print(t,'pieces',len(rig['pieces']),[p['file'] for p in rig['pieces']],'rest diff max %.0f  >8: %d px'%(diff.max(),(diff>8).sum()))
for t in (sys.argv[1:] or CFG): run(t)
