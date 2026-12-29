import json,sys,collections
def find(o,d=0):
    if isinstance(o,dict):
        for k in("log","events"):
            v=o.get(k)
            if isinstance(v,list) and v and isinstance(v[0],dict) and "k" in v[0]:return v
        for v in o.values():
            if d<4:
                r=find(v,d+1)
                if r:return r
ex={};pk=collections.Counter();n=0;gap=[];hitless=collections.Counter()
for l in open(sys.argv[1],encoding='utf-8'):
    if n>=400:break
    r=json.loads(l);e=find(r)
    if not e or r.get('src')!='run':continue
    n+=1;ids={}
    def walk(o):
        if isinstance(o,dict):
            if "uid"in o and"id"in o:ids[o["uid"]]=o["id"]
            for v in o.values():walk(v)
        elif isinstance(o,list):
            for v in o:walk(v)
    walk(e);walk(r.get('a'));walk(r.get('b'))
    by=collections.defaultdict(list)
    for x in e:by[x["t"]].append(x)
    for x in e:
        k=x["k"]
        if k in("avoid","carry","perm","phase","bar","overtime","ruleBlock","vanish")and k not in ex:ex[k]=x
        if k=="perm":pk[(x.get("key"),"with atkUp/buff same time" if any(y["k"]in("atkUp","buff","maxhp")and y.get("to")==x["to"]for y in by[x["t"]])else"ALONE")]+=1
        if k=="set":
            hitless["set"]+=1
            if x.get("target")is not None and not any(y["k"]=="dmg"and y.get("from")==x["who"]for y in by[x["t"]]+by.get(x["t"]+100,[])):hitless["set with no damage"]+=1
    d=[x["t"]for x in e if x["k"]=="down"];E=[x["t"]for x in e if x["k"]=="end"]
    if d and E:gap.append(E[0]-d[-1])
print(n);print(json.dumps(ex,ensure_ascii=False)[:1500]);print(pk);print(hitless);print('end minus last fall ms',collections.Counter(gap).most_common(5))
