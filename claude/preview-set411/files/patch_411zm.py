# set 411zm: bak-411zl (+ bak-411zl-demo.gd) -> g: afx_swirl.gd + 2 hooks in afx_fire.gd + the demo keys. Look 0 = the fire as it was.
import shutil
B='bak-411zl/'; U='g/scripts/ui/'
rd=lambda p:open(p,encoding='utf-8',newline='').read()
def wr(p,s): open(p,'w',encoding='utf-8',newline='').write(s)
def once(s,a,b):
    assert s.count(a)==1,(s.count(a),a); return s.replace(a,b)
crlf='\r\n' in rd(B+'afx_fire.gd')
s=rd(B+'afx_fire.gd').replace('\r\n','\n')
s=once(s,'const LOOK := preload("res://scripts/ui/afx_look3.gd") # 411h sample\n','const LOOK := preload("res://scripts/ui/afx_look3.gd") # 411h sample\nconst SWIRL := preload("res://scripts/ui/afx_swirl.gd") # 411zm\n')
s=once(s,'	var lv: int = f["lv"]\n	if f["run"] == null: return\n','	var lv: int = f["lv"]\n	if lv == 3 and SWIRL.pick > 0: # 411zm: draws itself before and after the hit\n		SWIRL.draw(fx, f, h)\n		return\n	if f["run"] == null: return\n')
s=once(s,'static func strike(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:\n	var lv: int = f["lv"]\n','static func strike(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:\n	var lv: int = f["lv"]\n	if lv == 3 and SWIRL.pick > 0:\n		(v["spr"] as Sprite3D).offset = f["off"]\n		return\n')
wr(U+'afx_fire.gd',s.replace('\n','\r\n') if crlf else s)
c=rd(B+'attack_fx.gd'); nl='\r\n' if '\r\n' in c else '\n'
c=once(c,'	BUF.warm(self) # 411zc: needs _air'+nl,'	BUF.warm(self) # 411zc: needs _air'+nl+'	FIRE.SWIRL.warm(self) # 411zm'+nl)
wr(U+'attack_fx.gd',c)
shutil.copy('afx_swirl.src.gd',U+'afx_swirl.gd')
d=rd('bak-411zl-demo.gd').replace('\r\n','\n')
d=once(d,'const AFX := preload("res://scripts/ui/attack_fx.gd")\n','const AFX := preload("res://scripts/ui/attack_fx.gd")\nconst SWIRL := preload("res://scripts/ui/afx_swirl.gd") # 411zm\n')
d=once(d,'func _ready() -> void:\n','func _ready() -> void:\n	SWIRL.pick = 1\n')
d=once(d,'	lab.text += " · H','	lab.text = "ไฟร่าง 3: %s   ·   V แบบถัดไป (แล้วยิงให้ดู) · C ยิงแบบเดิมซ้ำ\\n" % SWIRL.NAMES[SWIRL.pick] + lab.text\n	lab.text += " · H')
d=once(d,'		KEY_7: tick("bolt")\n','		KEY_V: look(1)\n		KEY_C: look(0)\n		KEY_7: tick("bolt")\n')
d=once(d,'func plain(many: int)','''var only3 := true # 411zm: with nothing pressed only form 3 strikes, so the looks can be compared
func look(step: int) -> void: # 411zm: the next look of fire form 3, shown at once
	if fx == null or kind != "fire": return
	SWIRL.pick = (SWIRL.pick + step) % SWIRL.NAMES.size()
	_text()
	auto = 0.0
	strike(3)

func plain(many: int)''')
d=once(d,'# nothing pressed: a strike every 1.6 s, form 1, 2, 3 in turn','# nothing pressed: a strike every 1.6 s; fire = form 3 only (411zm), lightning = form 1, 2, 3 in turn')
d=once(d,'		strike(n % 3 + 1)','		strike(3 if only3 and kind == "fire" else n % 3 + 1)')
wr('g/scripts/fx411_demo.gd',d)
t=rd('g/out/chk411zl.gd').replace('\r\n','\n')
i=t.index('	if A.size() > 3 and A[3] != "old":'); j=t.index('	await process_frame\n	app = load(')
t=t[:i]+'	if A.size() > 3: load("res://scripts/ui/afx_swirl.gd").pick = int(A[3])\n'+t[j:]
wr('g/out/chk411zm.gd',t)
