extends SceneTree
# set 415p: plays real fights in the real battle screen and notes, for EVERY event, whether the field really drew a picture and a number for it.
# args: <out dir> <speed> <mode chars|boss|food> <part> <of> ; run with --fixed-fps 60. Shots: p_shots.gd
# A picture counts only when an entry for that creature is really alive in attack_fx.gd at the right moment (not "the code should").
const T := preload("res://scripts/team.gd")
const R := preload("res://scripts/rules.gd")
const RN := preload("res://scripts/runes.gd")
const RR := preload("res://scripts/runrunes.gd")
const RB9 := preload("res://scripts/runboss.gd")
var app: Control
var view: Node
var sum := {} # "who | event" -> [events, with picture, with number, creature already down]
var procs := {} # "id L skill" -> times it fired
var miss := []
var fights := 0

func _boot(out: String) -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://plive-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	app.P["rn"]["offer"] = null
	view = app.battle.view

const SLOTS := [[0, 0], [0, 1], [1, 0], [1, 1], [2, 0], [2, 1]]
func _team(ids: Array, lvs: Array) -> Array:
	var out := []
	for i in ids.size(): out.append({"id": ids[i], "level": float(lvs[i]), "row": float(SLOTS[i][0]), "lane": float(SLOTS[i][1]), "perm": {}})
	return T.build_team(out, app.cm, R.RULES())

func _sim(a: Array, b: Array, more: Dictionary = {}) -> Dictionary:
	var o := {"rules": R.RULES(), "detail": true, "live": true, "cdlog": true}
	o.merge(more, true)
	return load("res://scripts/battle.gd").simulate(a, b, o)

func _run(res: Dictionary, cm: Dictionary, speed: int, who: String) -> void:
	fights += 1
	app.set_speed(speed, false)
	app._show_battle(res, cm, "x", [], true)
	var k := 0
	while not view.playing and k < 600:
		await process_frame
		k += 1
	var seen := {}
	var pics := [] # [to, sort, ms of its hit]
	var nums := [] # [to, why, ms]
	var idx := 0
	var evs := []
	while not view.is_ended:
		await process_frame
		var fx: Node = view.afx
		if fx != null and is_instance_valid(fx):
			for f in fx.live: _note(seen, pics, f, [f["to"], str(f["kind"]) + (" small" if f.has("k") else ""), view.clock + (fx.LEAD - float(f["t"])) * 1000.0])
			for f in fx.hits: _note(seen, pics, f, [f["to"], "slash", view.clock + (fx.LEAD - float(f["t"])) * 1000.0])
			for f in fx.bufs: _note(seen, pics, f, [f["to"], "buf " + str(f["kind"]), view.clock - float(f["t"]) * 1000.0])
			for f in fx.revs: _note(seen, pics, f, [f["to"], "revive", view.clock])
			for f in fx.falls: _note(seen, pics, f, [f["to"], "fall", view.clock - float(f["t"]) * 1000.0])
		if view.nums != null and is_instance_valid(view.nums):
			for f in view.nums.live: _note(seen, nums, f, [f["id"], str(f["why"]), view.clock])
		while idx < int(view.idx):
			var e: Dictionary = view.events[idx]
			idx += 1
			var to: Variant = e.get("to", e.get("who"))
			evs.append([e, to != null and view.units.has(int(to)) and view.units[int(to)]["down"] and e["k"] != "down"])
	for x in evs: _judge(x[0], x[1], pics, nums, who)

func _note(seen: Dictionary, list: Array, f: Dictionary, x: Array) -> void: # the entry itself carries the mark: a Dictionary is one object
	if f.has("p415"): return
	f["p415"] = true
	list.append(x)

func _has(list: Array, to: int, sorts: Array, t: float, tol: float) -> bool:
	for x in list:
		if x[0] != null and int(x[0]) == to and absf(float(x[2] if x.size() > 2 else 0.0) - t) <= tol and (sorts.is_empty() or x[1] in sorts): return true
	return false

func _judge(e: Dictionary, down: bool, pics: Array, nums: Array, who: String) -> void:
	var k: String = e["k"]
	if k in ["start", "end", "stat", "cdl", "set", "burnLeft"]: return
	var t := float(e["t"])
	var f: Variant = view.units.get(int(e["from"])) if e.get("from") != null else null
	var by := "-" if f == null else ("%s L%d" % [f["id"], int(f["level"])] if not f["boss"] else "boss " + str(f["id"]))
	if k == "proc":
		var pu: Dictionary = view.units[int(e["who"])]
		var pk := "%s L%d #%s %s %s" % [pu["id"], int(pu["level"]), e.get("si"), e.get("when"), e.get("what")]
		procs[pk] = int(procs.get(pk, 0)) + 1
		return
	var to := int(e.get("to", e.get("who", -1)))
	var tol := 420.0
	var pic := false
	var num := false
	var name_ := k
	match k:
		"burn", "shock":
			pic = _has(pics, to, ["fire" if k == "burn" else "bolt"], t, 1000.0) # 415u: form 3 lightning lands 0.9 s after
			num = pic # its number = the total that jumps at the marks (415n)
		"dmg":
			name_ = "dmg " + str(e["why"])
			if float(e["amount"]) <= 0.0: name_ += " (0)"
			elif float(e["amount"]) - float(e.get("absorbed", 0.0)) <= 0.0: name_ += " (shield took all)"
			pic = _has(pics, to, [], t, tol) if e["why"] == "hit" else (_has(pics, to, ["fire small" if e["why"] == "burn" else "bolt small"], t, 120.0) if e["why"] in ["burn", "shock"] else _has(pics, to, ["slash"], t, tol))
			num = _has(nums, to, [str(e["why"])], t, tol)
		"armor", "heal", "atkUp", "cdPct", "buff", "cleanse":
			var what := str(e.get("what", "")) if k == "buff" else k
			name_ = k if what == k else "buff " + what
			if k == "cleanse": name_ += " " + str(e.get("what"))
			var w: Variant = view.AFX.BUF.WHAT.get(what)
			pic = w != null and _has(pics, to, ["buf " + str(w)], t, 1300.0)
			num = _has(nums, to, ["+" + what], t, tol)
		"revive":
			pic = _has(pics, to, ["revive"], t, tol)
			num = _has(nums, to, ["+revive"], t, tol)
		"down": pic = _has(pics, to, ["fall"], t, tol)
	var why := "" if not e.has("r") else " rule " + str(e["r"])
	var key := "%s | %s%s%s" % [by, name_, why, " (nobody)" if e.get("from") == null and k in ["dmg", "burn", "shock"] else ""]
	var s: Array = sum.get_or_add(key, [0, 0, 0, 0])
	s[0] += 1
	if pic: s[1] += 1
	if num: s[2] += 1
	if down: s[3] += 1
	if not pic and not num and not down and k in ["burn", "shock", "dmg"] and miss.size() < 60: miss.append([who, key, t, to])

func _initialize() -> void:
	var A := OS.get_cmdline_user_args()
	await _boot(A[0])
	var part := int(A[3])
	var of := int(A[4])
	var n := 0
	if A[2] == "chars":
		# a whole tribe per team, both sides are looked at: 6 tribes x 2 halves x 3 forms = every creature at every form at least twice
		var tribes := {}
		for c in app.chars: (tribes.get_or_add(c["tribe"], []) as Array).append(str(c["id"]))
		var names := tribes.keys()
		for ti in names.size():
			for half in 2:
				for lv in [1, 2, 3]:
					n += 1
					if n % of != part: continue
					var ours: Array = tribes[names[ti]].slice(half * 2, half * 2 + 6)
					var foes: Array = tribes[names[(ti + 1 + lv + half) % names.size()]].slice(2 - half * 2, 8 - half * 2)
					if half == 1: ours.reverse()
					if lv % 2: foes.reverse()
					await _run(_sim(_team(ours, [lv, lv, lv, lv, lv, lv]), _team(foes, [lv, lv, lv, lv, lv, lv]), {"seed": float(500 + n)}), app.cm, int(A[1]), "%s half %d L%d" % [names[ti], half, lv])
	elif A[2] == "boss":
		for id in ["B1", "B2", "B3", "B4", "B5", "B6"]:
			var b: Dictionary = RB9.run_boss_by_id(id)
			for way in 4:
				n += 1
				if n % of != part: continue
				var ours: Array = [["HL-5", "HL-8", "WY-4", "PL-6", "PT-2", "SF-1"], ["SF-2", "WY-2", "SF-8", "PL-4", "PT-4", "WY-7"], ["HL-7", "WY-6", "SF-7", "PL-7", "PT-7", "WN-7"], ["HL-1", "WN-3", "WY-5", "SF-6", "PT-5", "WN-5"]][way]
				var tm := _team(ours, [3, 3, 3, 3, 3, 3])
				for u in tm:
					u["maxHp"] = float(u["maxHp"]) * 3.0
					u["atk"] = float(u["atk"]) * (6.0 if way % 2 else 2.0)
				var kk := float(1 + way % 3)
				var cm: Dictionary = app.cm.duplicate()
				cm[id] = RB9.run_boss_char(b, kk)
				await _run(_sim(tm, RB9.run_boss_team(b, kk), {"seed": float(700 + n)}), cm, int(A[1]), "%s way %d" % [id, way])
	else:
		var all: Array = RR.rn_all()
		for g in range(0, all.size(), 3): # three foods in one fight
			n += 1
			if n % of != part: continue
			var ours := _team(["HL-5", "WY-4", "PL-6", "SF-2", "PT-2", "WN-3"], [2, 3, 2, 2, 2, 3])
			var eq := []
			for q in range(g, mini(g + 3, all.size())): eq.append({"r": all[q], "n": 1.0, "slot": [float(q - g), 0.0], "partner": [float(q - g), 1.0]})
			var e: Dictionary = RN.equip_runes(ours, eq, {"winStreak": 2.0})
			var more := {"seed": float(900 + n)}
			if e["tribeExtra"].size() > 0: more["tribeExtra"] = e["tribeExtra"]
			await _run(_sim(e["units"], _team(["WY-7", "PT-2", "PL-1", "SF-1", "HL-3", "WY-1"], [3, 2, 2, 2, 2, 2]), more), app.cm, int(A[1]), "food " + str(eq.map(func(x): return x["r"]["id"])))
	var fo := FileAccess.open("%s/live-%s-%d.json" % [A[0], A[2], part], FileAccess.WRITE)
	fo.store_string(JSON.stringify({"fights": fights, "sum": sum, "procs": procs, "miss": miss}, " "))
	fo.close()
	print("DONE fights ", fights, " kinds ", sum.size())
	quit()
