import sys
from PIL import Image
import numpy as np
d=sys.argv[1]
def L(p): return np.asarray(Image.open(p).convert("RGB")).astype(int)[300:830,150:1300]
for run in ["click","none"]:
    for st in ["A_shop","B_bench","C_board"]:
        fs=[f"{d}/{run}_{st}_pre_{i:02d}.png" for i in range(4)]+[f"{d}/{run}_{st}_post_{i:02d}.png" for i in range(16)]
        prev=L(fs[0]); out=[]
        for f in fs[1:]:
            cur=L(f); m=np.abs(cur-prev).max(2)>8; out.append(str(int(m.sum()))); prev=cur
        print(run,st," ".join(out))
