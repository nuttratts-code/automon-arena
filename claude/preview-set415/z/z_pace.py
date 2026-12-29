import json,sys,collections,statistics as S
def find(o,d=0):
    if isinstance(o,dict):
        for k in("log","events"):
            v=o.get(k)
            if isinstance(v,list) and v and isinstance(v[0],dict) and "k" in v[0]: return v
        for v in o.values():
            if d<4:
                r=find(v,d+1)
                if r:return r
    return None
src=collections.defaultdict(list);kinds=collections.defaultdict(collections.Counter)
N=int(sys.argv[2]);n=0
for l in open(sys.argv[1],encoding='utf-8'):
    if n>=N:break
    r=json.loads(l);e=find(r)
    if not e:continue
    n+=1
    boss=any(x["k"]in("phase","bar")for x in e); g='boss' if boss else str(r.get('src'))
    T=max(x["t"]for x in e)/1000 or .001
    c=collections.Counter(x["k"]for x in e); kinds[g].update(c); kinds[g]['_n']+=1
    for k in c: kinds[g]['has_'+k]+=1
    vis=[x["t"]for x in e if x["t"]>0 and x["k"]in("set","armor","heal","buff","atkUp","maxhp","burn","shock","steal","cdPct","down","revive")or(x["k"]=="dmg" and x["t"]>0)]
    w=collections.Counter(int(t//1000)for t in vis)
    q=T-len(w)
    dn=[x["t"]for x in e if x["k"]=="down"]
    same=sum(1 for a,b in zip(dn,dn[1:])if b-a<300)
    src[g].append((T,c["set"]/T,len(vis)/T,max(w.values(),default=0),len(dn),same))
for g,v in src.items():
    print(g,len(v),'| len s med',round(S.median(a[0]for a in v),1),'p90',round(sorted(a[0]for a in v)[int(len(v)*.9)],1),'| attacks/s',round(S.mean(a[1]for a in v),2),'| happenings/s',round(S.mean(a[2]for a in v),2),'| busiest second med',S.median(a[3]for a in v),'| falls',round(S.mean(a[4]for a in v),1),'falls <0.3s apart',round(S.mean(a[5]for a in v),2),'| >180s',sum(a[0]>180 for a in v))
    k=kinds[g];print('   silent kinds (fights with it / total events):',{x:(k['has_'+x],k[x])for x in('overtime','overload','rage','plating','flameShell','shellBreak','curse','vanish','avoid','ruleBlock','reflectDebuff','barRefill','perm','carry','cdCut','phase','bar','bossMove','proc')if k[x]})
