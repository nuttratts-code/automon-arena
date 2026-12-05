# set 339u (owner: every lightning line flashes, E1 own timing per line, F2 brightness by line strength).
# Re-cut of card_body_bolt.png: every line (trunks + faint branches) = one piece per connected line.
import json, os, random
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
R10='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r10/'
SRC='D:/GitHub/automon-scratch/r38port/godot/data/ui_shop/card_body_bolt.png'
OD='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r15/bolt/'
os.makedirs(OD,exist_ok=True)
exec(open(R10+'cut5.py',encoding='utf-8').read().split('def run(t):')[0])  # helpers only (nblur, interior, fill, unmix, save_piece)
A=np.asarray(Image.open(SRC%'bolt').convert('RGBA')).astype(float)/255
O=A[...,:3]; H,W=O.shape[:2]; wi=interior(A); lum=lumof(O)
d=lum-nblur(lum,5,wi)
yy,xx=np.mgrid[0:H,0:W]
inner=(wi>0)&nd.binary_erosion(wi>0,iterations=3)&(yy>6)&(yy<H*0.74)
T=0.006
core=(d>T)&inner
lab,n=nd.label(nd.binary_dilation(core,iterations=3))
soft=np.clip((d-0.002)/(0.016-0.002),0,1); soft=soft*soft*(3-2*soft)
alphas=[]
for k in range(1,n+1):
    m=(lab==k)&core; s=m.sum()
    if s<20: continue
    ys,xs=np.where(m)
    # blobby fog patches (not lines): low elongation via covariance
    cov=np.cov(np.vstack([xs,ys])) if s>2 else np.eye(2)
    ev=np.sort(np.linalg.eigvalsh(cov)); el=np.sqrt(ev[1]/max(ev[0],1e-3))
    if el<2.2 and s<400: continue
    reg=nd.binary_dilation(lab==k,iterations=3)&(wi>0)
    al=nd.gaussian_filter(soft*reg,0.6)*reg
    al=np.clip(nd.gaussian_filter(nd.grey_dilation(al,size=3)*1.5,0.6),0,1)
    strength=float(np.percentile(d[m],90))
    alphas.append(dict(al=al,m=m,s=int(s),el=float(el),st=strength))
# overlapping alphas (touching regions): give each pixel to the strongest
tot=np.clip(sum(p['al'] for p in alphas),0,1)
Bs=fill(O,tot,wi)
alphas.sort(key=lambda p:-p['s'])
smax=max(p['st'] for p in alphas)
rng=random.Random(339); ph=[(i+0.5)/len(alphas) for i in range(len(alphas))]; rng.shuffle(ph)
rig={'size':[W,H],'source':'card_body_bolt.png','pieces':[]}
rest=Bs.copy()
for i,p in enumerate(alphas):
    al=p['al']; ys,xs=np.where(al>0.02); x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
    P=unmix(O,Bs,al); name=f'bolt_line_{i+1}.png'
    save_piece(OD+name,P,al,x0,y0,x1,y1)
    sy,sx=np.where(p['m'][y0:y1,x0:x1]); j=sy.argmin(); pv=[int(sx[j]),int(sy[j])]
    rig['pieces'].append(dict(file=name,x=int(x0),y=int(y0),w=int(x1-x0),h=int(y1-y0),pivot=pv,kind='bolt',
        strength=round(max(0.25,p['st']/smax),3),phase=round(ph[i],3)))
    a=al[...,None]; rest=rest*(1-a)+P*a
Image.fromarray((np.dstack([Bs,A[...,3]])*255+0.5).astype(np.uint8),'RGBA').save(OD+'card_body_bolt_base.png')
json.dump(rig,open(OD+'bolt_rig.json','w'),indent=1)
diff=np.abs(rest-O).max(-1)*255*(A[...,3]>0)
print(len(alphas),'lines',[ (p['s'],round(p['el'],1),round(p['st']/smax,2)) for p in alphas]); print('rest diff max',diff.max(),'>8:',(diff>8).sum())
# sheet: original | base | pieces coloured + pivot + number, 2x
S=2; cols=[(255,80,80),(80,200,255),(255,220,60),(120,255,120),(220,120,255),(255,150,60),(60,255,220),(255,100,200),(180,180,255),(200,255,100),(255,255,255),(100,140,255)]
def big(a): return Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).resize((W*S,H*S),Image.LANCZOS)
ov=O*0.45
for i,p in enumerate(alphas):
    c=np.array(cols[i%len(cols)])/255; a=np.clip(p['al']*1.4,0,1)[...,None]; ov=ov*(1-a)+c*a
im=Image.new('RGB',(W*S*3+40,H*S+40),(28,28,32)); dr=ImageDraw.Draw(im)
im.paste(big(O),(0,40)); im.paste(big(Bs),(W*S+20,40)); im.paste(big(ov),(2*W*S+40,40))
for i,pc in enumerate(rig['pieces']):
    px=2*W*S+40+(pc['x']+pc['pivot'][0])*S; py=40+(pc['y']+pc['pivot'][1])*S
    dr.ellipse([px-4,py-4,px+4,py+4],fill=(255,255,255)); dr.text((px+6,py-6),str(i+1),fill=(255,255,255))
dr.text((6,8),'bolt r15: original | base (lines removed) | %d lines (colour = piece, dot = where the flash starts)'%len(alphas),fill=(230,230,230))
im.save('D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r15/s339u-bolt-all-lines-sheet.png')
