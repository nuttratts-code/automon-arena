# edges along a line, coords in UI units; S = screen px per UI unit
import sys
from PIL import Image
im=Image.open(sys.argv[1]).convert('RGB'); px=im.load(); S=float(sys.argv[2]); T=int(sys.argv[3])
lum=lambda p:0.3*p[0]+0.59*p[1]+0.11*p[2]
for spec in sys.argv[4:]:
    a,rng=spec.split(':'); lo,hi=map(float,rng.split('-')); v=float(a[1:])
    out=[]; prev=None
    for t in range(int(lo*S),int(hi*S)):
        p=px[t,int(v*S)] if a[0]=='y' else px[int(v*S),t]
        L=lum(p)
        if prev is not None and abs(L-prev)>T: out.append(f"{t/S:.1f}{'+' if L>prev else '-'}")
        prev=L
    print(spec,' '.join(out))
