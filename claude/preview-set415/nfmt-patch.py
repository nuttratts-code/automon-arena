p='D:/GitHub/automon-scratch/s415r5/g/scripts/ui/battle_view.gd'
s=open(p,encoding='utf-8').read()
def rep(a,b,n=1):
    global s
    assert s.count(a)==n,(a,s.count(a)); s=s.replace(a,b)
rep('\t\told["n"].text = fmt(old["sum"])','\t\told["n"].text = nfmt(old["sum"])')
rep('nums.pop("battle", id, fmt(amount), why,','nums.pop("battle", id, nfmt(amount), why,')
rep('\t\tsteps.append(fmt(sum))','\t\tsteps.append(nfmt(sum))')
rep('static func fmt(x: float) -> String:','''# 415e (owner D1): a fight number is written in full up to 9999, from 10000 on 15K / 1.2M / 90M (px_num has 0-9 K M . and ×)
static func nfmt(x: float) -> String:
	if x < 10000.0: return fmt(x)
	if x < 1000000.0: return "%dK" % int(x / 1000.0)
	if x < 10000000.0: return ("%.1fM" % (floorf(x / 100000.0) / 10.0)).replace(".0M", "M")
	return "%dM" % int(x / 1000000.0)

static func fmt(x: float) -> String:''')
open(p,'w',encoding='utf-8',newline='\n').write(s)
q='D:/GitHub/automon-scratch/s415r5/g/project.godot'; t=open(q,encoding='utf-8').read()
t='\n'.join(l for l in t.split('\n') if not l.startswith('MCPRuntimeServer=')); open(q,'w',encoding='utf-8',newline='\n').write(t)
