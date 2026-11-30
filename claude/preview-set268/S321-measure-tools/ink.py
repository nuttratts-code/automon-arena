# ink bbox inside UI boxes: name:x0,y0,x1,y1:mode  mode L<n> = lum>n ; S = lum>110 or sat>90
import sys
from PIL import Image
im=Image.open(sys.argv[1]).convert('RGB'); px=im.load(); S=float(sys.argv[2])
for spec in sys.argv[3:]:
    nm,b,mode=spec.split(':'); x0,y0,x1,y1=map(float,b.split(','))
    xs=[];ys=[]; cols={}
    for X in range(int(x0*S),int(x1*S)):
        for Y in range(int(y0*S),int(y1*S)):
            r,g,bb=px[X,Y]; L=0.3*r+0.59*g+0.11*bb; sat=max(r,g,bb)-min(r,g,bb)
            ok = L>int(mode[1:]) if mode[0]=='L' else (L>110 or (sat>90 and L>55))
            if ok: xs.append(X);ys.append(Y); cols.setdefault(X,[]).append(Y)
    if not xs: print(nm,'none'); continue
    # column runs (separate objects along x)
    runs=[];st=None;prev=None
    for X in sorted(cols):
        if prev is None or X>prev+int(2*S): 
            if st is not None: runs.append((st,prev))
            st=X
        prev=X
    runs.append((st,prev))
    rs=' '.join(f"[{a/S:.1f}-{(c+1)/S:.1f} y{min(min(cols[x]) for x in cols if a<=x<=c)/S:.1f}-{(max(max(cols[x]) for x in cols if a<=x<=c)+1)/S:.1f}]" for a,c in runs)
    print(f"{nm}: ink x{min(xs)/S:.1f}-{(max(xs)+1)/S:.1f} y{min(ys)/S:.1f}-{(max(ys)+1)/S:.1f} | {rs}")
