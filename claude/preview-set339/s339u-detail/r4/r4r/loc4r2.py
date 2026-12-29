import sys
from PIL import Image
import numpy as np
from scipy import ndimage
d=sys.argv[1]; S="C:/Users/nuttr/AppData/Local/Temp/claude/s/747172031035/scratchpad/"
def L(p): return np.asarray(Image.open(p).convert("RGB")).astype(int)
for st in ["A_shop","B_bench","C_board"]:
  for i in [0,1,2,5]:
    pa=f"pre_03" if i==0 else f"post_{i-1:02d}"
    mc=np.abs(L(f"{d}/click_{st}_post_{i:02d}.png")-L(f"{d}/click_{st}_{pa}.png")).max(2)>8
    mn=np.abs(L(f"{d}/none_{st}_post_{i:02d}.png")-L(f"{d}/none_{st}_{pa}.png")).max(2)>8
    x=mc&~mn
    lab,n=ndimage.label(ndimage.binary_dilation(x,iterations=4))
    objs=ndimage.find_objects(lab)
    big=sorted([(int(x[o].sum()),o) for o in objs],key=lambda t:-t[0])[:5]
    print(st,i,[(c,(o[1].start,o[0].start,o[1].stop,o[0].stop)) for c,o in big if c>30])
    if i==0: Image.fromarray((x*255).astype(np.uint8)).save(S+f"x_{st}.png")
