# set 411x: a hurt creature shakes the way FF Re does it (owner: A1 0.5 s, B1 also under the big strikes). Run on bak-411w
exec(open('patch_411w.py',encoding='utf-8').read().split("sub(U+'attack_fx.gd'")[0])
sub(U+'attack_fx.gd',[
('''const JERK := 0.22          # s, there and home again (proposed)
const JERK_FAR := 0.17      # world units at the peak (proposed), rounded to whole picture pixels
''','''# 411x, measured (FF Re: amplitude 0.20 m, sin(100 t), dying out evenly to 0; 1 s there, 0.5 s with its x2)
const JERK := 0.50          # s of fight time (owner A1)
const JERK_FAR := 0.20      # world units to each side, rounded to whole picture pixels
const JERK_W := 100.0       # rad per real second = 16 times there and back; never faster at x2 x4 (the screen could not show it)
'''),
('# 411w: hurt = pushed away from the other team and home again, once per beat. A big strike shakes its own target: nothing is added at that moment',
 '# 411x: hurt = a fast shake left and right that dies out, once per beat, the same for every damage and under the big strikes too (owner B1)'),
('''	for f in live:
		if f["to"] == id and f["g"] == group and absf(float(f["t"]) - LEAD) < 0.30: return
	for j in jerks:
''','''	for j in jerks:
'''),
('jerks.append({"g": group, "to": id, "t": 0.0, "px"','jerks.append({"g": group, "to": id, "t": 0.0, "w": 0.0, "px"'),
('''static func _jerk_at(t: float) -> float: # out at once, a short stop, home slower
	return smoothstep(-0.02, 0.03, t) * (1.0 - smoothstep(0.06, JERK, t))
''','''static func _jerk_at(j: Dictionary) -> float: # -1..1, the first swing goes away from the other team
	return sin(float(j["w"])) * maxf(0.0, 1.0 - float(j["t"]) / JERK)
'''),
('roundf(float(j["px"]) * _jerk_at(j["t"]))','roundf(float(j["px"]) * _jerk_at(j))'),
('	for j in jerks: j["t"] = float(j["t"]) + dt\n','''	for j in jerks:
		j["t"] = float(j["t"]) + dt
		j["w"] = float(j["w"]) + JERK_W * dt / clampf(rate, 1.0, 4.0)
'''),
('''	# the body shakes by whole picture pixels
	var s: Sprite3D = v["spr"]
	var sh := 0
	if h < (0.24 if big else 0.10):
		sh = (2 if lv == 3 else 1) * (1 if int(h / 0.035) % 2 == 0 else -1)
	s.offset = f["off"] + Vector2(sh, 0)
''','''	(v["spr"] as Sprite3D).offset = f["off"] # 411x: the shake is jerk(), the same for every damage
'''),
])
sub(U+'afx_fire.gd',[
('''	# the body shakes by whole picture pixels, as with lightning
	var sh := 0
	if h < (0.24 if lv > 1 else 0.10):
		sh = (2 if lv == 3 else 1) * (1 if int(h / 0.035) % 2 == 0 else -1)
	(v["spr"] as Sprite3D).offset = f["off"] + Vector2(sh, 0)
''','''	(v["spr"] as Sprite3D).offset = f["off"] # 411x: the shake is jerk(), the same for every damage
'''),
])
sub(U+'battle_view.gd',[('it jerks back, whatever the damage','it shakes, whatever the damage')])
sub('g/scripts/fx411_demo.gd',[
('''	if num_on:
		var to: Variant = foes[(n - 1) % foes.size()]
		await get_tree().create_timer(AFX.LEAD).timeout
		if fx == null: return
''','''	var to: Variant = foes[(n - 1) % foes.size()]
	await get_tree().create_timer(AFX.LEAD).timeout
	if fx == null: return
	fx.jerk("battle", to, 1.0) # 411x
	if num_on:
'''),
])
