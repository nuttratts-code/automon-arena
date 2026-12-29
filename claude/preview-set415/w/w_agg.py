import re,sys,collections
tot=collections.Counter(); bad=collections.Counter(); done=0; to=[]
for l in open(sys.argv[1],encoding='utf-8',errors='replace'):
    if l.startswith('DONE'): done+=1
    if 'GODOT-RUN' in l and 'exit 0' not in l: to.append(l.strip()[:160])
    m=re.match(r'INFO CHIP (\w+): events (\d+), chip (\d+), big (\d+), body coloured (\d+), down at once (\d+)',l)
    if m:
        for i,n in enumerate(('ev','chip','big','body','down')): tot[(m[1],n)]+=int(m[2+i])
    m=re.match(r'INFO (.*\| )(.*?): (\d+), picture (\d+), number (\d+), already down (\d+)',l)
    if m:
        k=re.sub(r' (on side|by a food|rule).*','',m[2])
        for i,n in enumerate(('n','pic','num','down')): tot[('S '+k,n)]+=int(m[3+i])
    if l.startswith('FAIL') or 'SCRIPT ERROR' in l: bad[re.sub(r'\d+\.\d+','T',l.strip())[:170]]+=1
print('done',done,to)
ks=sorted({k for k,_ in tot})
for k in ks: print(k,{n:tot[(k,n)] for kk,n in tot if kk==k})
for b,n in bad.most_common(25): print(n,b)
