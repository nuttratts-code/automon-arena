# set 411k: hooks for look 7 in the SAMPLE g (each text must be found exactly once)
R='D:/GitHub/automon-scratch/s411fx/g/'
def edit(p,pairs):
    s=open(R+p,encoding='utf-8',newline='').read()
    nl='\r\n' if '\r\n' in s else '\n'
    for a,b in pairs:
        a=a.replace('\n',nl); b=b.replace('\n',nl)
        assert s.count(a)==1,(p,s.count(a),a[:70])
        s=s.replace(a,b)
    open(R+p,'w',encoding='utf-8',newline='').write(s)
edit('scripts/ui/afx_look3.gd',[
 ('static var look := 0','const V7 := preload("res://scripts/ui/afx_look7.gd") # 411k sample\nstatic var look := 0'),
 ('\tV5.mats(fx)\n','\tV5.mats(fx)\n\tV7.mats(fx)\n'),
 ('["1", "2", "5", "6", "big"','["1", "2", "5", "6", "7", "big"'),
 ('\tif look > 4:\n\t\tV5.fire(','\tif look == 7:\n\t\tV7.fire(fx, f, foot, hw, h)\n\t\treturn\n\tif look > 4:\n\t\tV5.fire('),
 ('\tif look > 4:\n\t\tV5.way(','\tif look == 7:\n\t\tV7.way(fx, f, foot, along, h)\n\t\treturn\n\tif look > 4:\n\t\tV5.way('),
])
edit('scripts/ui/afx_fire.gd',[
 ('\t\tif lv == 3:\n\t\t\t_mass(fx, "u6", low, b.size.x','\t\tif lv == 3 and LOOK.look == 7: LOOK.V7.runner(fx, f, low, b.size, h, k) # 411k\n\t\telif lv == 3:\n\t\t\t_mass(fx, "u6", low, b.size.x'),
 ('(0.55 if lv == 3 and LOOK.look > 4 else 1.0)','(0.55 if lv == 3 and LOOK.look > 4 and LOOK.look < 7 else 1.0)'),
])
s=open(R+'out/t411h.gd',encoding='utf-8').read()
a=s.index('\tview.nums.seek(0.13)'); b=s.index('\tfx.seek(3.0)')
s=s[:a]+'''	AFX.FIRE.LOOK.look = 7 if A.size() < 6 else int(A[5]) # 411k: one look, several moments (A[3] = ms, ascending)
	var was := -float(AFX.LEAD)
	var seen := 0.0
	for ms in A[3].split(","):
		var h := float(ms) / 1000.0
		fx.seek(h - was)
		was = h
		if h > seen:
			view.nums.seek(h - seen)
			seen = h
		for i in 20: await process_frame
		await _snap("%s/%d_%s.png" % [A[0], AFX.FIRE.LOOK.look, ms])
'''+s[b:]
open(R+'out/t411k.gd','w',encoding='utf-8',newline='\n').write(s)
