import sys, glob, os
from PIL import Image, ImageChops
import numpy as np
d=sys.argv[1]
for st in ["A_shop","B_bench","C_board"]:
    for ph,n in [("pre",4),("post",16)]:
        row=[]
        for i in range(n):
            a=np.asarray(Image.open(f"{d}/click_{st}_{ph}_{i:02d}.png").convert("RGB")).astype(int)
            b=np.asarray(Image.open(f"{d}/none_{st}_{ph}_{i:02d}.png").convert("RGB")).astype(int)
            m=(np.abs(a-b).max(2)>8)
            if m.sum()==0: row.append("0"); continue
            ys,xs=np.nonzero(m)
            row.append(f"{m.sum()}@x{xs.min()}-{xs.max()},y{ys.min()}-{ys.max()}")
        print(st,ph," | ".join(row[:6]), "..." , row[-1])
