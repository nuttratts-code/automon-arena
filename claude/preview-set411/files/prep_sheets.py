# set 411b: Gemini sheets -> one row of equal cells, black cleaned, centre / base line aligned, soft cell edges
import numpy as np
from PIL import Image
S='D:/GitHub/automon-scratch/s411fx/gemini/';O='D:/GitHub/automon-scratch/s411fx/g/data/fx411/'
def load(n):
    a=np.asarray(Image.open(S+n+'.jpg').convert('RGB')).astype(float); return np.clip((a-10)*255/245,0,255)
def win(a,cx,cy,w,h,x0,x1,y0,y1,soft):
    out=np.zeros((h,w,3)); X=np.arange(w)+int(round(cx-w/2)); Y=np.arange(h)+int(round(cy))
    ok=np.ix_((Y>=y0)&(Y<y1),(X>=x0)&(X<x1)); src=a[np.ix_(Y[(Y>=y0)&(Y<y1)],X[(X>=x0)&(X<x1)])]
    fx=np.clip(np.minimum(X-x0,x1-1-X)/soft,0,1);fy=np.clip(np.minimum(Y-y0,y1-1-Y)/soft,0,1)
    out[ok]=src; return out*(fx[None,:,None]*fy[:,None,None])
def save(cells,n,size):
    r=np.hstack([np.asarray(Image.fromarray(c.astype(np.uint8)).resize(size,Image.LANCZOS)) for c in cells]);Image.fromarray(r).save(O+n+'.png');print(n,r.shape)
a=load('burst');H,W=a.shape[:2];cw,ch=W//4,H//2;c=[]
for i in range(8):
    x0,y0=(i%4)*cw,(i//4)*ch;s=a[y0:y0+ch,x0:x0+cw].min(2);cx,cy=cw/2,ch/2
    if i<3:
        yy,xx=np.nonzero(s>235);cx,cy=np.median(xx),np.median(yy)
    print('burst',i+1,round(float(cx)),round(float(cy)),'of',cw,ch); c.append(win(a,x0+cx,y0+cy-cw/2,cw,cw,x0,x0+cw,y0,y0+ch,16))
save(c,'burst',(512,512))
a=load('splash');H,W=a.shape[:2];cw,ch=W//3,H//2;c=[]
for i in range(6):
    x0,y0=(i%3)*cw,(i//3)*ch;s=a[y0:y0+ch,x0:x0+cw].max(2);rows=np.nonzero((s>110).sum(1)>3)[0];base=rows.max()
    if i==5: base=prev
    prev=base
    b=s[max(0,base-40):base];w=b.sum(0);cx=(w*np.arange(cw)).sum()/w.sum()
    if i==5: cx=cw/2
    print('splash',i+1,round(float(cx)),base,'of',cw,ch); c.append(win(a,x0+cx,y0+base-0.92*cw,cw,cw,x0,x0+cw,y0,y0+ch,6))
save(c,'splash',(512,512))
a=load('bolts');H,W=a.shape[:2];cw=W//4;c=[]
for i in range(4):
    x0=i*cw;end=a[H-30:,x0:x0+cw].min(2);cx=(end.sum(0)*np.arange(cw)).sum()/end.sum();print('bolt',i+1,'foot x',round(float(cx)),'of',cw)
    c.append(win(a,x0+cx,0,cw,H,x0,x0+cw,-99,H+99,16))
save(c,'bolts',(256,1024))
