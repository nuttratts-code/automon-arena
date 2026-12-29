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
n=0;C=collections.Counter();who=collections.defaultdict(collections.Counter);carryf=0
for l in open(sys.argv[1],encoding='utf-8'):
    if n>=330:break
    r=json.loads(l);e=find(r)
    if not e or r.get('src')!='run':continue
    n+=1;ids={}
    def walk(o):
        if isinstance(o,dict):
            if "uid"in o and"id"in o:ids[o["uid"]]=o["id"]
            for v in o.values():walk(v)
        elif isinstance(o,list):
            for v in o:walk(v)
    walk(e);seen=set()
    sets=collections.defaultdict(set);car=collections.defaultdict(set)
    for x in e:
        if x["k"]=="set":sets[x["t"]].add(x["who"])
        if x["k"]=="carry":car[x["t"]].add(x["who"])
    for x in e:
        k=x["k"];t=x["t"]
        if k=="dmg":
            C["dmg "+str(x.get("why"))]+=1
            if x.get("why")=="hit" and x.get("from")not in sets[t]:
                C["hit without an attack of its own"]+=1
                C["  of it: carry" if x.get("from")in car[t] else "  of it: other"]+=1
        if k in("buff","atkUp","armor","heal","maxhp","cdPct")and t>0:
            w=x.get("what",k);key=(x.get("to"),w)
            C["gain"]+=1
            if key in seen:C["gain: same creature, same kind again"]+=1
            seen.add(key);who["gain kinds"][w]+=1
        if k=="avoid":who["avoid"][ids.get(x["to"])]+=1
        if k=="perm":who["perm "+str(x["key"])][ids.get(x["to"])]+=1
        if k=="carry":who["carry by"][ids.get(x["by"])]+=1
print(n,'fights');print({k:round(v/n,2)for k,v in C.items()})
for k,v in who.items():print(k,v.most_common(7))
