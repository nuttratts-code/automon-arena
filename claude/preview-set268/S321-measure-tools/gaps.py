# set 321 note 310c measure rule ("main line"): on the flat-black shot, in a window that holds [thing A] gap [thing B],
# take the brightest point each side of the gap's darkest point; the edge is where the light falls to half way between that
# peak and the gap floor, walking from the peak toward the gap (dark outlines and faint thin highlight lines do not count).
# Usage: python gaps.py <png> <spec>   spec lines: name ax(x|y) at lo hi    (name S6:* target 6, P8:* target 8)
import sys
from PIL import Image
im=Image.open(sys.argv[1]).convert('RGB'); px=im.load(); S=im.size[0]/868
L=lambda p:0.3*p[0]+0.59*p[1]+0.11*p[2]
def prof(ax,v,lo,hi):
    if ax=='y': return [(t,L(px[t,int(v*S)])) for t in range(int(lo*S),int(hi*S)+1)]
    return [(t,L(px[int(v*S),t])) for t in range(int(lo*S),int(hi*S)+1)]
def gap(ax,v,lo,hi):
    p=prof(ax,v,lo,hi); n=len(p)
    m=min(range(n),key=lambda i:p[i][1]); base=p[m][1]
    ia=max(range(0,m+1),key=lambda i:p[i][1]); ib=max(range(m,n),key=lambda i:p[i][1])
    ha=(p[ia][1]+base)/2; hb=(p[ib][1]+base)/2
    i=ia
    while i<m and p[i+1][1]>=ha: i+=1
    fa=p[i][0]+(p[i][1]-ha)/(p[i][1]-p[i+1][1]+1e-9)
    j=ib
    while j>m and p[j-1][1]>=hb: j-=1
    fb=p[j][0]-(p[j][1]-hb)/(p[j][1]-p[j-1][1]+1e-9)
    return (fa+0.5)/S,(fb+0.5)/S
bad=0
for l in open(sys.argv[2],encoding='utf-8'):
    sp=l.split('#')[0].split()
    if len(sp)<5: continue
    nm,ax,v,lo,hi=sp[:5]
    a,b=gap(ax,float(v),float(lo),float(hi)); d=b-a; t=6 if nm.startswith('S6') else 8
    ok=abs(d-t)<=0.5; bad+=not ok
    print(f"{nm:13s} {a:7.2f} -> {b:7.2f} = {d:5.2f}  {'OK' if ok else 'XX'} {d-t:+.2f}")
print('off-pattern:',bad)
