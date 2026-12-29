# set 415z-3: builds the picks of order-415z.md into a game folder. python -I z3_build.py <game root>   (runs twice = no change; stops if a spot is not found once)
import sys, pathlib, shutil
root = pathlib.Path(sys.argv[1]); here = pathlib.Path(__file__).parent
out = {}
def edit(name, pairs):
    p = root / 'scripts/ui' / name
    s = p.read_bytes().decode('utf-8'); nl = '\r\n' if '\r\n' in s else '\n'
    for a, b in pairs:
        a, b = a.replace('\n', nl), b.replace('\n', nl)
        if b in s: continue
        assert s.count(a) == 1, (name, s.count(a), a)
        s = s.replace(a, b)
    out[p] = s
edit('px_num.gd', [('\t"9": [', '\t"+": ["......", "..WW..", "..WW..", "WWWWWW", "WWWWWW", "..WW..", "..WW..", "......"],\n\t"9": [')])
edit('stage3d.gd', [('func lens_now() -> Array: # [zoom, centre] at the current k\n',
  'var last_lens: Variant = null # 415z: [zoom, centre] of the last fall (battle_view.gd _last_step)\nfunc lens_now() -> Array: # [zoom, centre] at the current k\n\tif last_lens != null and k >= 1.0: return last_lens\n')])
edit('dmg_num.gd', [
 ('\tn.text = text\n', '\tn.text = ("+" + text) if good else text # 415z (owner E3): everything gained has a plus\n'),
 ('func clear() -> void:\n\tfor f in live: (f["n"] as Node).queue_free()\n\tlive = []\n',
  '''func clear() -> void:
	for f in live: (f["n"] as Node).queue_free()
	live = []
	for f in foods: (f["n"] as Node).queue_free()
	foods = []

# 415z (owner): a hit survived by a food = that food's picture comes up over the creature
const FOOD_T := 0.8
var foods: Array = []
func food(group: String, id: Variant, tex: Texture2D) -> void:
	if tex == null or stage == null or stage.unit(group, id) == null: return
	var n := TextureRect.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.texture = tex
	add_child(n)
	foods.append({"n": n, "g": group, "id": id, "t": -0.10, "y": null}) # comes with the number (battle_view.gd LATER), after the slash
	_foods(0.0)

func _foods(dt: float) -> void:
	var one := get_viewport().get_final_transform().get_scale().x
	var tall := float(get_viewport().get_visible_rect().size.y) * one
	var inv := get_global_transform().affine_inverse()
	var keep := []
	for f in foods:
		f["t"] = float(f["t"]) + dt
		var v: Variant = stage.unit(f["g"], f["id"])
		var n: TextureRect = f["n"]
		if v == null or not is_instance_valid(v["spr"]) or float(f["t"]) >= FOOD_T:
			n.queue_free()
			continue
		keep.append(f)
		var dot := maxf(1.0, roundf(2.0 * tall / 1061.0)) / one
		n.size = n.texture.get_size() * dot
		var b: Rect2 = AFX.body(v["spr"])
		var p: Vector2 = inv * (stage.on_screen(v["home"] + Vector3.RIGHT * b.get_center().x + AFX._up() * b.end.y) as Vector2)
		var y := p.y - 6.0 * dot * (1.0 - pow(1.0 - clampf(float(f["t"]) / 0.18, 0.0, 1.0), 2.0))
		for o in live: # it stands on top of the numbers, never under one (415z-4)
			if o["g"] == f["g"] and o["id"] == f["id"]: y = minf(y, (o["n"] as Control).position.y - 2.0 * dot)
		f["y"] = y if f["y"] == null or float(f["t"]) <= 0.0 else minf(f["y"], maxf(y, float(f["y"]) - 400.0 * dt)) # a number that comes later pushes it up, no jump
		n.position = (Vector2(p.x - n.size.x * 0.5, float(f["y"]) - n.size.y) * one).round() / one
		n.modulate.a = 0.0 if float(f["t"]) < 0.0 else 1.0 - smoothstep(FOOD_T - 0.18, FOOD_T, f["t"])
	foods = keep
'''),
 ('func _process(delta: float) -> void:\n', 'func _process(delta: float) -> void:\n\tif not hold and not foods.is_empty(): _foods(delta * clampf(rate, 0.0, 2.0))\n')])
edit('attack_fx.gd', [
 ('var after := [] # 411o', 'const BAR := preload("res://scripts/ui/afx_bar.gd") # 415z\nvar breaks := []\nvar brk_node: Variant = null\nvar after := [] # 411o'),
 ('func jerk(group: String, id: Variant, away: float) -> void:', 'func jerk(group: String, id: Variant, away: float, part: float = 1.0) -> void: # part (415z F1): burn / shock = half\n\t_jerk(group, id, away, part)\nfunc _jerk(group: String, id: Variant, away: float, part: float) -> void:'),
 ('\t\t\tif float(j["t"]) >= 0.05: j["t"] = 0.0\n', '\t\t\tvar far := maxf(1.0, roundf(JERK_FAR * part / (v["spr"] as Sprite3D).pixel_size))\n\t\t\tif float(j["t"]) >= 0.05:\n\t\t\t\tj["t"] = 0.0\n\t\t\t\tj["px"] = away * far\n\t\t\telse: j["px"] = away * maxf(absf(j["px"]), far) # the stronger one of the moment\n'),
 ('"px": away * maxf(1.0, roundf(JERK_FAR / (v', '"px": away * maxf(1.0, roundf(JERK_FAR * part / (v'),
 ('\tREV.clear(self)\n\tFALL.clear(self)\n', '\tREV.clear(self)\n\tBAR.clear(self)\n\tFALL.clear(self)\n'),
 ('not falls.is_empty() or not dull', 'not falls.is_empty() or not breaks.is_empty() or not dull'),
 ('\tFALL.step(self, dt)\n\t_draw()\n\t_jerk_draw()\n', '\tFALL.step(self, dt)\n\tBAR.step(self, dt)\n\t_draw()\n\t_jerk_draw()\n\tBAR.draw(self)\n'),
 ('\tfor f in after: FIRE.V8.mark(self, f, float(f["t"]) - LEAD)\n', '\tfor f in after: FIRE.V8.mark(self, f, float(f["t"]) - LEAD)\n\tdark = maxf(dark, BAR.dark(self))\n'),
 ('\tm.material_overlay = FALL.white(null)\n', '\tm.material_overlay = FALL.white(null)\n\tBAR.warm(self)\n')])
edit('battle_view.gd', [
 ('\tevents = _opening(res["events"])\n', '\tevents = _opening(res["events"])\n\t_last_find()\n'),
 ('func apply(e: Dictionary) -> void:\n', '''# ---------- 415z: what the fight did not show ----------
var _last: Variant = null # {t, uid}: the last fall, the fight ends with it
var _last_n := 0.0        # real s since its start
var _slow := false
var _soon: Array = []     # pictures that wait: [clock, uid, amount]
var _zero := {}
var _gone := {}           # uid -> clock until which it cannot be hit
const L_EARLY := 200.0    # ms of the fight: camera and slow motion start so long before the fall (clip t415z-zoom3.mp4, passed)
const L_FALL := 550.0     # ms after it that stay slow
const L_SLOW := 0.3
const L_COME := 2.0       # real s of the camera's way
const L_ZOOM := 2.0
const L_WAIT := 1000.0    # ms of the fight from the fall to the result card

func _last_find() -> void:
	_last_off()
	_last = null
	_last_n = 0.0
	_soon = []
	_zero = {}
	_gone = {}
	if events.is_empty() or events[-1]["k"] != "end": return
	for i in range(events.size() - 1, -1, -1):
		if float(events[i]["t"]) < float(events[-1]["t"]) - 1.0: return
		if events[i]["k"] == "down":
			_last = {"t": float(events[i]["t"]), "uid": int(events[i]["who"])}
			return

func _last_on() -> bool: # from a little before the last fall on, never at x8 x16
	return _last != null and speed < 8.0 and not fast and stage != null and is_inside_tree() and _beats.is_empty() and not _beat_on and clock >= float(_last["t"]) - L_EARLY

func _rate() -> float: # the last moment looks the same at x1 x2 x4
	return 1.0 if _last_on() else speed

func _set_slow(on: bool) -> void:
	if on == _slow: return
	_slow = on
	Engine.time_scale = L_SLOW if on else 1.0

func _last_off() -> void:
	_set_slow(false)
	if stage != null and is_instance_valid(stage) and stage.last_lens != null:
		stage.last_lens = null
		stage._apply_lens()
		stage.moved.emit()

func _exit_tree() -> void:
	_last_off()

func _last_step(delta: float) -> void:
	if not _last_on():
		if _slow or (speed >= 8.0 and _last_n > 0.0): _last_off()
		return
	if not playing and not is_ended: # pause: the picture stands, the rest of the game runs at its own speed
		_set_slow(false)
		return
	_last_n += delta / maxf(0.01, Engine.time_scale)
	_set_slow(not is_ended and clock < float(_last["t"]) + L_FALL)
	var u: Variant = stage.unit("battle", _last["uid"])
	if u == null: return
	var half: Vector2 = stage.vp / 2.0
	if not _last.has("mid"):
		var full: Vector2 = half * (1.0 - 1.0 / L_ZOOM)
		stage.last_lens = null
		_last["mid"] = (stage.on_screen(u["home"] + Vector3(0, 0.45, 0)) as Vector2).clamp(half - full, half + full)
	var x := smoothstep(0.0, 1.0, _last_n / L_COME)
	var s := lerpf(1.0, L_ZOOM, x)
	stage.last_lens = [s, half + ((_last["mid"] as Vector2) - half) / (1.0 - 1.0 / L_ZOOM) * (1.0 - 1.0 / s)]
	stage._apply_lens()
	stage.moved.emit()

func _missed(e: Dictionary) -> void: # a hit that does nothing: the number 0, the body stays still
	if fast or speed >= 8.0 or not units.has(int(e["to"])): return
	if e["k"] == "avoid":
		_num(int(e["to"]), 0.0, "hit", LATER)
		if nums != null and is_instance_valid(nums): nums.food("battle", int(e["to"]), TH.art("rune", _avoid_food()))
		return
	if str(e.get("why")) != "hit": return
	var key := "%s>%s" % [e.get("from"), e["to"]]
	if _zero.has(key) and absf(float(_zero[key]) - float(e["t"])) <= 1.0: return
	_zero[key] = float(e["t"])
	_num(int(e["to"]), 0.0, "hit", LATER)

func _blind(e: Dictionary, i: int) -> Dictionary: # 415z-4: "hits all" while the boss cannot be hit has no target in the log, but it does strike: at the one that blocks it
	for j in range(i + 1, events.size()):
		var x: Dictionary = events[j]
		if float(x["t"]) > float(e["t"]) + 1.0: break
		if x["k"] == "ruleBlock" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(e["who"]): return e.merged({"target": int(x["to"])}, true)
	return e

func _hide(id: int, until: float) -> void: # cannot be hit = see-through (415z-4, owner A1: B5 and B3, also at the start of their last phase)
	if stage == null or fast or not units.has(id): return
	var q: Array = _gone.get(id, [0.0, false])
	_gone[id] = [maxf(q[0], until), q[1]]

func _avoid_food() -> String:
	return "X4" # the only food with this effect (avoidDeath)

func _soon_step() -> void:
	for q in _soon.duplicate():
		if clock < float(q[0]): continue
		_soon.erase(q)
		if speed >= 8.0 or not units.has(q[1]): continue # WN-2 itself lies there, the picture comes on it (z-5-wn2.jpg)
		if afx != null and is_instance_valid(afx): afx.buf("battle", q[1], AFX.BUF.WHAT["atkUp"])
		_num(q[1], q[2], "+atkUp")
	for id in _gone.keys():
		if clock >= float(_gone[id][0]) or units[id]["down"]:
			_gone.erase(id)
			if stage != null: AFX.BAR.faint(stage, "battle", id, false)
		elif not _gone[id][1] and not (afx != null and is_instance_valid(afx) and AFX.BAR.busy(afx, "battle", id)): # 415z-5: first the whole picture of the phase change, then see-through
			_gone[id][1] = true
			AFX.BAR.faint(stage, "battle", id, true)

func _boss_break(e: Dictionary, who: Variant, big: bool) -> void:
	if fast or speed >= 8.0 or float(e["t"]) <= 0.0 or afx == null or not is_instance_valid(afx): return
	afx.BAR.add(afx, "battle", int(who), big)

func apply(e: Dictionary) -> void:
	match e["k"]:
		"avoid", "ruleBlock": _missed(e)
		"perm": if str(e.get("key")) == "atk" and not fast and speed < 8.0: _soon.append([float(e["t"]) + maxf(800.0, 300.0 * speed), int(e["to"]), float(e["amount"])]) # after the fall's slash and shake
		"vanish": _hide(int(e["who"]), float(e["t"]) + float(e["ms"]))
		"phase":
			_boss_break(e, e["who"], true)
			for x in e.get("fx", []):
				if str(x["id"]) == "untargetable": _hide(int(e["who"]), float(e["t"]) + float(x["v"]) * 1000.0)
		"cleanse": if str(e.get("what")) == "bar": _boss_break(e, e["to"], false)
'''),
 ('afx.jerk("battle", int(e["to"]), -1.0 if int(v["side"]) == 0 else 1.0)', 'afx.jerk("battle", int(e["to"]), -1.0 if int(v["side"]) == 0 else 1.0, 0.5 if str(e.get("why")) in ["burn", "shock"] else 1.0)'),
 ('\tif playing:\n\t\tadvance(delta * 1000.0 * speed)\n', '\t_last_step(delta)\n\tif playing:\n\t\tadvance(delta * 1000.0 * _rate())\n'),
 ('\twhile idx < events.size() and float(events[idx]["t"]) <= clock:\n\t\tapply(events[idx])\n\t\tidx += 1\n\tif flog != null: flog.flush() # set 415g',
  '\twhile idx < events.size() and float(events[idx]["t"]) <= clock:\n\t\tif events[idx]["k"] == "end" and _last_on() and clock < float(_last["t"]) + L_WAIT: break # 415z: the card waits\n\t\tapply(events[idx])\n\t\tidx += 1\n\t_soon_step()\n\tif flog != null: flog.flush() # set 415g'),
 ('\tafx.rate = speed\n\tif speed >= 8.0: # x8', '\tafx.rate = _rate()\n\tif speed >= 8.0: # x8'),
 ('\tnums.rate = speed\n', '\tnums.rate = _rate()\n'),
 ('\t\tif e["k"] != "set" or e.get("target") == null:\n\t\t\tcontinue\n', '''		if e["k"] == "carry" and e.get("target") != null: # 415z: a friend's follow-up hit has the plain hit's lean and slash
			var ck := "carry %d>%d@%d" % [int(e["who"]), int(e["target"]), int(e["t"])]
			if not carry.has(ck): carry[ck] = [int(e["who"]), int(e["target"]), 0, _hit_steps(_fx_i - 1, int(e["who"]), "hit")]
			carry[ck][2] += 1
		if e["k"] == "set" and e.get("target") == null: e = _blind(e, _fx_i - 1)
		if e["k"] != "set" or e.get("target") == null:
			continue
'''),
 ('\tvar back := {}\n\tvar plain := [] # 411za', '\tvar back := {}\n\tvar carry := {}\n\tvar plain := [] # 411za'),
 ('\tfor p in plain: afx.plain("battle", p[0], p[1], p[2], true, false, p[3])\n', '\tfor p in plain: afx.plain("battle", p[0], p[1], p[2], true, false, p[3])\n\tfor p in carry.values(): afx.plain("battle", p[0], p[1], {p[1]: p[2]}, true, false, p[3])\n'),
 ('\t\tif x["k"] == "dmg" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(e["who"]):\n\t\t\talso',
  '\t\tif ((x["k"] in ["dmg", "ruleBlock"] and str(x.get("why")) == "hit") or x["k"] == "avoid") and x.get("from") != null and int(x["from"]) == int(e["who"]): # 415z: a hit that does nothing has its lean and slash too\n\t\t\talso'),
 ('func skip() -> void:\n', 'func skip() -> void:\n\t_last_off()\n\t_last = null\n\t_soon = []\n\tfor id in _gone: AFX.BAR.faint(stage, "battle", id, false)\n\t_gone = {}\n')])
for p, s in out.items(): p.write_bytes(s.encode('utf-8'))
shutil.copy(here / 'afx_bar.gd', root / 'scripts/ui/afx_bar.gd')
print('built', len(out) + 1, 'files')
