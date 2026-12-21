# set 339 audit round: Fight plate without the cyan glow edge (F1 = flat matte line, F2 = no line). Works on the painted piece itself.
import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
src,out=sys.argv[1],sys.argv[2]
im=np.asarray(Image.open(src).convert('RGBA')).astype(float); rgb=im[...,:3]
H,W=im.shape[:2]
R,G,B=rgb[...,0],rgb[...,1],rgb[...,2]
gold=(R>B+25)&(R>70)&(im[...,3]>200)
# inside = region enclosed by the gold ring
lab,n=nd.label(~nd.binary_closing(gold,iterations=2)); inside=lab==lab[H//2,W//2]
inside=nd.binary_fill_holes(inside)
d=nd.distance_transform_edt(np.pad(inside,1))[1:-1,1:-1]
D=46
core=d>=D
base=rgb.copy(); idx=nd.distance_transform_edt(~core,return_distances=False,return_indices=True)
base[~core]=rgb[idx[0],idx[1]][~core]
m=inside&~core
for _ in range(700):
    b=nd.uniform_filter(base,size=(5,5,1)); base[m]=b[m]
# soft dark step next to the gold (kept from the original idea: plate sits under the frame)
sh=np.clip((d-0)/9.,0,1)[...,None]; plate=base*(0.28+0.72*sh)
def save(line,name):
    o=rgb.copy(); p=plate.copy()
    if line is not None:
        a=np.clip(np.minimum(d-12.5,18.5-d)+.5,0,1)[...,None]; p=p*(1-a)+np.array(line)*a
    e=np.clip(d/1.5,0,1)[...,None]; o=np.where(inside[...,None],o*(1-e)+p*e,o)
    Image.fromarray(np.dstack([o,im[...,3]]).clip(0,255).astype('uint8'),'RGBA').save(f'{out}/{name}.png')
save((62,124,148),'fight_F1'); save(None,'fight_F2')
print('inside px',inside.sum(),'gold px',gold.sum(),'max d',d.max())
