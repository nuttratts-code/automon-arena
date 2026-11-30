# set 321 note 310c: visible-edge crossings on the flat-black shot (lum threshold T, subpixel), UI units
import sys
from PIL import Image
im=Image.open(sys.argv[1]).convert('RGB'); px=im.load(); W=im.size[0]; S=W/868; T=float(sys.argv[2])
L=lambda p:0.3*p[0]+0.59*p[1]+0.11*p[2]
for spec in sys.argv[3:]:
    a,rng=spec.split(':'); lo,hi=map(float,rng.split('-')); v=float(a[1:])
    g=(lambda t:L(px[t,int(v*S)])) if a[0]=='y' else (lambda t:L(px[int(v*S),t]))
    out=[]; t0=int(lo*S); prev=g(t0)
    for t in range(t0+1,int(hi*S)):
        c=g(t)
        if (prev<T)!=(c<T):
            f=(T-prev)/(c-prev); out.append(f"{(t-1+f+0.5)/S:.1f}{'+' if c>prev else '-'}")
        prev=c
    print(spec,' '.join(out))
