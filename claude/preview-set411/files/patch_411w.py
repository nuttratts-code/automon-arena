# set 411w: a creature jerks back when damage takes life off it (owner: B2 every damage the same, C1 back and home again, D3 none when the shield takes it all) (on bak-411v)
import io
U='g/scripts/ui/'
def rd(p): return io.open(p,encoding='utf-8',newline='').read()
def wr(p,s): io.open(p,'w',encoding='utf-8',newline='').write(s)
def sub(p,pairs):
    s=rd(p); crlf='\r\n' in s; s=s.replace('\r\n','\n')
    for a,b in pairs:
        assert s.count(a)==1,(p,s.count(a),a[:70])
        s=s.replace(a,b)
    wr(p,s.replace('\n','\r\n') if crlf else s)

sub(U+'attack_fx.gd',[
('var tinted := {} ','''var jerks: Array = []       # 411w: creatures jerking back because they were hurt
const JERK := 0.22          # s, there and home again (proposed)
const JERK_FAR := 0.17      # world units at the peak (proposed), rounded to whole picture pixels
var tinted := {} '''),
('"wide": b.size.x, "off": s.offset, "run": null})','"wide": b.size.x, "off": _rest(s), "run": null})'),
("# the attacker's way to the target: it stops",'''# 411w: hurt = pushed away from the other team and home again, once per beat. A big strike shakes its own target: nothing is added at that moment
static func _rest(s: Sprite3D) -> Vector2: # the offset it stands on when nothing moves it
	if not s.has_meta("off411"): s.set_meta("off411", s.offset)
	return s.get_meta("off411")

func jerk(group: String, id: Variant, away: float) -> void: # away: -1 = to the left, 1 = to the right
	var v: Variant = stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]) or v.get("down") == true:
		return
	for f in live:
		if f["to"] == id and f["g"] == group and absf(float(f["t"]) - LEAD) < 0.30: return
	for j in jerks:
		if j["to"] == id and j["g"] == group:
			if float(j["t"]) >= 0.05: j["t"] = 0.0
			return
	_rest(v["spr"])
	jerks.append({"g": group, "to": id, "t": 0.0, "px": away * maxf(1.0, roundf(JERK_FAR / (v["spr"] as Sprite3D).pixel_size))})

func _jerk_home() -> void:
	for j in jerks:
		var v: Variant = stage.unit(j["g"], j["to"])
		if v != null and is_instance_valid(v["spr"]): (v["spr"] as Sprite3D).offset = _rest(v["spr"])

static func _jerk_at(t: float) -> float: # out at once, a short stop, home slower
	return smoothstep(-0.02, 0.03, t) * (1.0 - smoothstep(0.06, JERK, t))

func _jerk_draw() -> void: # after _draw(): on top of what a strike did to the same creature
	for j in jerks:
		var v: Variant = stage.unit(j["g"], j["to"])
		if v != null and is_instance_valid(v["spr"]): (v["spr"] as Sprite3D).offset.x += roundf(float(j["px"]) * _jerk_at(j["t"]))

# the attacker's way to the target: it stops'''),
('''func clear() -> void:
''','''func clear() -> void:
	_jerk_home()
	jerks = []
'''),
('or not after.is_empty() or not ticks.is_empty()):','or not after.is_empty() or not ticks.is_empty() or not jerks.is_empty()):'),
('	ticks = ticks.filter(','''	for j in jerks: j["t"] = float(j["t"]) + dt
	_jerk_home()
	jerks = jerks.filter(func(j: Dictionary) -> bool:
		var v: Variant = stage.unit(j["g"], j["to"])
		return float(j["t"]) < JERK and v != null and v.get("down") != true)
	ticks = ticks.filter('''),
('''float(f["t"]) - LEAD))
	_draw()
''','''float(f["t"]) - LEAD))
	_draw()
	_jerk_draw()
'''),
('''func _exit_tree() -> void:
''','''func _exit_tree() -> void:
	if stage != null and is_instance_valid(stage): _jerk_home()
'''),
])
sub(U+'battle_view.gd',[
('''"bolt" if why == "shock" else "fire")
''','''"bolt" if why == "shock" else "fire")
					if amount - ab > 0.0 and speed < 8.0 and afx != null and is_instance_valid(afx): # set 411w: life lost = it jerks back, whatever the damage
						afx.jerk("battle", int(e["to"]), -1.0 if int(v["side"]) == 0 else 1.0)
'''),
])
sub('g/scripts/fx411_demo.gd',[
('· 7 ช็อตทำงาน · 8 ไฟเผา ·','· 7 ช็อตทำงาน · 8 ไฟเผา · 9 ตีธรรมดา (กระตุก) ·'),
('''	fx.tick("battle", to, k)
''','''	if k != "hit": fx.tick("battle", to, k)
	fx.jerk("battle", to, 1.0) # 411w
'''),
('''		if k == "bolt": app''','''		if k in ["bolt", "hit"]: app'''),
('''		app.battle.view._num(to, 7.0, "shock"''','''		if k != "hit": app.battle.view._num(to, 7.0, "shock"'''),
('''		KEY_8: tick("fire")
''','''		KEY_8: tick("fire")
		KEY_9: tick("hit")
'''),
])
