# set 411h: hooks for afx_look3.gd into the 411g files (from bak-411g). look 0 = 411g unchanged.
B='D:/GitHub/automon-scratch/s411fx/bak-411g/'; O='D:/GitHub/automon-scratch/s411fx/g/scripts/ui/'
def rep(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:70]); return s.replace(a,b)
s=open(B+'afx_fire.gd',encoding='utf8').read()
s=rep(s,'const NIGHT := ','const LOOK := preload("res://scripts/ui/afx_look3.gd") # 411h sample\nconst NIGHT := ')
s=rep(s,'static func mats(fx: Node3D) -> void:\n','static func mats(fx: Node3D) -> void:\n\tLOOK.mats(fx)\n')
s=rep(s,'	if f["lv"] == 3: # 411g: no ring','	if f["lv"] == 3 and LOOK.look > 0: return # 411h: no pool\n	if f["lv"] == 3: # 411g: no ring')
s=rep(s,'			_q(fx, "f8", foot0','			if LOOK.look > 0: LOOK.way(fx, f, foot0, way, h)\n			else: _q(fx, "f8", foot0')
s=rep(s,'	var grow := lerpf(0.30, 1.0, smoothstep(0.0, 0.11, h))\n','	if LOOK.look > 0:\n		LOOK.fire(fx, f, foot, hw, h)\n		return\n	var grow := lerpf(0.30, 1.0, smoothstep(0.0, 0.11, h))\n')
s=rep(s,'Color(1.0, 0.27, 0.05, 0.80 * fade))','Color(1.0, 0.27, 0.05, (0.80 if LOOK.look == 0 else 0.20) * fade))')
s=rep(s,'_glow(0.75 * fade))','_glow((0.75 if lv < 3 or LOOK.look == 0 else 0.10) * fade))')
s=rep(s,'_glow(0.42 * fade))','_glow((0.42 if lv < 3 or LOOK.look == 0 else 0.20) * fade))')
s=rep(s,'if lv == 3 and h > 0.05:','if lv == 3 and h > 0.05 and LOOK.look == 0:')
open(O+'afx_fire.gd','w',encoding='utf8',newline='\n').write(s)
s=open(B+'attack_fx.gd',encoding='utf8').read()
s=rep(s,'"u0", "u6", "tu"])','"u0", "u6", "tu"] + FIRE.LOOK.order(true))')
s=rep(s,'"f0", "f5", "tf"])','"f0", "f5", "tf"] + FIRE.LOOK.order(false))')
open(O+'attack_fx.gd','w',encoding='utf8',newline='\n').write(s)
t=open('D:/GitHub/automon-scratch/s411fx/g/out/t411.gd',encoding='utf8').read()
t=rep(t,'	view.afx = fx\n','	view.afx = fx\n')
a=t.index('	fx.hit("battle"'); b=t.index('	fx.seek(3.0)')
t=t[:a]+'''	fx.hit("battle", from, to, 3, true, "fire")
	view._num(to, 38.0, "hit")
	view.nums.hold = true
	view.nums.seek(0.13)
	fx.seek(float(AFX.LEAD) + 0.13)
	for l in A[3].split(","):
		AFX.FIRE.LOOK.look = int(l)
		fx.seek(0.0)
		await _snap("%s/look%s.png" % [A[0], l])
	AFX.FIRE.LOOK.look = 0
'''+t[b:]
t=t.replace('	var fx: Node3D = AFX.new()\n','''	for nm in ["big", "s0", "s1", "s2", "s3", "s4", "s5"]:
		var p := "D:/GitHub/automon-scratch/s411fx/gem411h/%s.png" % nm
		if FileAccess.file_exists(p):
			var im := Image.load_from_file(p)
			im.generate_mipmaps()
			AFX.FIRE.LOOK.tex[nm] = ImageTexture.create_from_image(im)
	var fx: Node3D = AFX.new()
''')
open('D:/GitHub/automon-scratch/s411fx/g/out/t411h.gd','w',encoding='utf8',newline='\n').write(t)
