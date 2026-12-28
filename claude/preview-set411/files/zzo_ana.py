import csv,sys,statistics as S
from collections import defaultdict
from PIL import Image,ImageDraw
def load(p):
    d=defaultdict(list)
    for r in csv.DictReader(open(p)):
        d[r['node']].append(r)
    return d
F=float
for sp in ('x1','x2','x4'):
    d=load(sp+'/nums.csv'); pics=max(int(r['pic']) for v in d.values() for r in v)
    life=[];read=[];trav=[];dx=[];still=[];w=defaultdict(int);vals=[]
    for v in d.values():
        vis=[r for r in v if F(r['alpha'])>0]
        if not vis: continue
        life.append(len(vis)/60);read.append(sum(F(r['alpha'])>=.8 for r in vis)/60)
        cy=[F(r['y'])+F(r['h'])/2 for r in vis];trav.append(max(cy)-min(cy))
        cx=[F(r['x'])+F(r['w'])/2 for r in vis];dx.append(max(cx)-min(cx))
        run=best=1
        for a,b in zip(cy,cy[1:]):
            run=run+1 if abs(a-b)<.6 else 1;best=max(best,run)
        still.append(best/60);w[v[0]['why']]+=1
        if v[0]['why'] in('hit','reflect','burn','shock'): vals.append((F(v[-1]['text']),v[0]['why'],v[0]['big'],round(F(v[-1]['h']))))
    by=defaultdict(list)
    for v in d.values():
        for r in v:
            if F(r['alpha'])>.3: by[int(r['pic'])].append(r)
    ov=0;mx=0
    for rs in by.values():
        mx=max(mx,len(rs)); hit=False
        for i,a in enumerate(rs):
            for b in rs[i+1:]:
                if a['to']!=b['to'] and F(a['x'])<F(b['x'])+F(b['w']) and F(b['x'])<F(a['x'])+F(a['w']) and F(a['y'])<F(b['y'])+F(b['h']) and F(b['y'])<F(a['y'])+F(a['h']): hit=True
        ov+=hit
    q=lambda l:(round(S.median(l),2),round(min(l),2),round(max(l),2))
    print(sp,'pics',pics,'numbers',len(life),'per s',round(len(life)/(pics/60),1),dict(w))
    print('  life',q(life),'readable',q(read),'still',q(still),'travel px',q(trav),'sideways',q(dx),'most at once',mx,'pics with overlap of 2 creatures %',round(100*ov/max(1,len(by))))
    vs=sorted(x[0] for x in vals);print('  damage min/med/max',vs[0],vs[len(vs)//2],vs[-1],'heights',sorted(set((x[2],x[3]) for x in vals)),'big',sum(x[2]=='4' for x in vals),'of',len(vals))
d=load('x1/nums.csv');c=[]
for k,v in d.items():
    p0=min(int(r['pic']) for r in v if F(r['alpha'])>0) if any(F(r['alpha'])>0 for r in v) else -1
    if v[0]['why']=='hit' and 246<=p0<=415: c.append((p0,k,v))
c.sort(key=lambda t:t[0]);print([(p,v[-1]['text'],v[0]['big'],v[0]['to']) for p,k,v in c])
pick=[t for t in c if t[2][0]['big']=='3'][:1]+[t for t in c if t[2][0]['big']=='4'][:1]
O=[-3,1,3,6,10,24,38,45,50]
sh=Image.new('RGB',(9*212,len(pick)*300),(20,20,24));dr=ImageDraw.Draw(sh)
for j,(p0,k,v) in enumerate(pick):
    m=v[len(v)//2];X=F(m['x'])+F(m['w'])/2;Y=F(m['y'])+F(m['h'])/2
    for i,o in enumerate(O):
        im=Image.open('x1/p%05d.jpg'%(p0+o)).crop((int(X-75),int(Y-100),int(X+75),int(Y+95))).resize((210,273),0)
        sh.paste(im,(i*212,j*300+22));dr.text((i*212+4,j*300+5),'%+.2f s'%(o/60),fill=(255,255,255))
sh.save('sheet.png')
