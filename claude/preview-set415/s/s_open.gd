extends "D:/GitHub/automon-arena/claude/preview-set415/k/p_live.gd"
# set 415s: the opening in beats. args: <out> <mode run|all|ctl> [speed] ; --fixed-fps 60 (1 picture = 1/60 s)
# run = named fights with a list of what every beat shows + shots · all = every food, creature, tribe, boss: the life / shield / marks after the opening
# must be what the fight says (the same events without beats) · ctl = pause, speed change, skip, replay in the middle of a beat
var A := OS.get_cmdline_user_args()
var bad := 0

func _fail(s: String) -> void:
	bad += 1
	print("FAIL ", s)

func _food(ids: Array) -> Array:
	var out := []
	var all: Array = RR.rn_all()
	for i in ids.size():
		for r in all:
			if r["id"] == ids[i]: out.append({"r": r, "n": 1.0, "slot": [float(i % 3), 0.0], "slot2": [float((i + 1) % 3), 0.0], "partner": [float(i % 3), 1.0]})
	return out

func _fight(ours: Array, foes: Array, f0: Array, f1: Array, lv := 2, seed_ := 77.0) -> Dictionary:
	var l := []
	for i in 6: l.append(lv)
	var a: Dictionary = RN.equip_runes(_team(ours, l), _food(f0), {"winStreak": 2.0})
	var b: Dictionary = RN.equip_runes(_team(foes, l), _food(f1), {"winStreak": 2.0})
	var o := {"seed": seed_}
	if a["tribeExtra"].size() > 0: o["tribeExtra"] = a["tribeExtra"]
	return _sim(a["units"], b["units"], o)

func _state(v: Node) -> Dictionary:
	var out := {}
	for k in v.units:
		var u: Dictionary = v.units[k]
		var s: Dictionary = u["stat"] if u["stat"] is Dictionary else {}
		out[int(k)] = [u["hp"], u["maxHp"], u["armor"], u["burn"], u["shock"], u["down"], s.get("atk"), s.get("maxHp"), s.get("cdMult"), s.get("multi")]
	return out

func _plain(res: Dictionary, cm: Dictionary) -> Dictionary: # the same events in the fight's own order, no beats
	var v: Node = load("res://scripts/ui/battle_view.gd").new()
	root.add_child(v)
	v.load_result(res, cm)
	v.events = res["events"]
	v._beats = []
	v.playing = true
	v.advance(0.0)
	var s := _state(v)
	v.queue_free()
	return s

# every opening: the reordered list without the screen (x16 way, no waiting); 1 in 15 also with the beats on the field
var cnt := 0
func _both(tag: String, res: Dictionary, cm: Dictionary) -> void:
	var v: Node = load("res://scripts/ui/battle_view.gd").new()
	root.add_child(v)
	v.load_result(res, cm)
	v.playing = true
	v.advance(0.0)
	var got := _state(v)
	v.queue_free()
	var want := _plain(res, cm)
	for u in want:
		if str(want[u]) != str(got[u]): _fail("%s uid %d reordered %s, the fight says %s" % [tag, u, got[u], want[u]])
	cnt += 1
	if cnt % 20 == 0: await _play(tag, res, cm, 4, [], false)

func _wait_start() -> void:
	var n := 0
	while not view.playing and n < 600:
		await process_frame
		n += 1

func _kinds() -> Dictionary:
	var fx: Node = view.afx
	var o := {}
	for f in fx.bufs: o.get_or_add(f["kind"], {})[f["to"]] = true
	for f in fx.live: o.get_or_add(f["kind"], {})[f["to"]] = true
	for f in fx.hits: o.get_or_add("slash", {})[f["to"]] = true
	for f in fx.revs: o.get_or_add("revive", {})[f["to"]] = true
	for f in fx.falls: o.get_or_add("fall", {})[f["to"]] = true
	return o

func _play(tag: String, res: Dictionary, cm: Dictionary, sp: int, shots: Array, say := true) -> void:
	app.set_speed(sp, false)
	app._show_battle(res, cm, "x", [], true)
	await _wait_start()
	var beat := -2
	var t := 0.0
	var seen := {}
	var len_ := []
	var shot := 0
	var k := 0
	while (k == 0 or view._beat_on or not view._beats.is_empty()) and k < 900:
		await process_frame
		k += 1
		if view._beat_end != beat:
			if beat >= 0:
				len_.append(snappedf(t, 0.01))
				if say: print("INFO %s x%d beat %.2f s: %s" % [tag, sp, t, seen])
			beat = view._beat_end
			t = 0.0
			seen = {}
			shot = 0
		t += 1.0 / 60.0
		if not view._beat_on:
			if view._beats.is_empty(): break
			continue
		if view.clock != 0.0: _fail(tag + " clock moves in a beat")
		var now := _kinds()
		for q in now: seen[q] = now[q].keys()
		if shot < shots.size() and t >= float(shots[shot]):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s_x%d_b%d_%d.png" % [A[0], tag, sp, len_.size(), shot])
			shot += 1
	var want := _plain(res, cm)
	var got := _state(view)
	for u in want:
		if str(want[u]) != str(got[u]): _fail("%s uid %d after the opening %s, the fight says %s" % [tag, u, got[u], want[u]])
	if say: print("INFO %s x%d opening %.2f s in %d beats %s" % [tag, sp, len_.reduce(func(a, b): return a + b, 0.0), len_.size(), len_])

func _initialize() -> void:
	await _boot(A[0])
	var sp := int(A[2]) if A.size() > 2 else 1
	var six := ["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"]
	if A[1] == "run":
		var sh := [0.12, 0.3, 0.5, 0.7] if sp == 1 else [0.2]
		await _play("mix", _fight(["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], ["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], ["C8", "X10", "T6"], ["X11", "X10", "T6"]), app.cm, sp, sh)
		await _play("steel", _fight(["HL-1", "HL-2", "HL-3", "HL-4", "HL-5", "HL-6"], six, [], []), app.cm, sp, sh)
		await _play("fire", _fight(["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"], six, [], []), app.cm, sp, sh)
		await _play("bolt", _fight(["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"], six, [], []), app.cm, sp, sh)
		await _play("fall", _fight(["SF-6", "WN-7", "PT-1", "PT-2", "PT-3", "PT-4"], ["SF-6", "PT-1", "PT-2", "PT-3", "PT-4", "HL-1"], [], ["C5"], 3), app.cm, sp, sh)
		await _play("nofx", _fight(six, six, ["T5"], ["F1"]), app.cm, sp, [])
		await _play("empty", _fight(six, six, [], []), app.cm, sp, [])
	elif A[1] == "all": # args 4 + 5 = part, of
		var pt := int(A[3])
		var of := int(A[4])
		var ids: Array = app.chars.map(func(c): return str(c["id"]))
		var n := 0
		for r in RR.rn_all():
			for foe in [[], ["X10"], ["X11"], ["C8"]]:
				var res := _fight(["WN-7", "WY-1", "SF-6", "HL-1", "HL-2", "PT-4"], ["WN-7", "HL-1", "PT-1", "SF-6", "PL-1", "WY-7"], [r["id"]] + (["X11"] if n % 2 else []), foe + ["T6", "C5", "S1"], 1 + n % 3)
				n += 1
				if n % of != pt: continue
				await _both("food %s %s" % [r["id"], foe], res, app.cm)
		for i in ids.size():
			var l := []
			for j in 6: l.append(ids[(i + j) % ids.size()])
			n += 1
			if n % of != pt: continue
			await _both("from " + ids[i], _fight(l, ["WN-7", "SF-6", "HL-1", "HL-2", "PL-1", "PL-2"], ["S1"], ["X11"], 3), app.cm)
		for id in ["B1", "B2", "B3", "B4", "B5", "B6"]:
			var b: Dictionary = RB9.run_boss_by_id(id)
			var cm: Dictionary = app.cm.duplicate()
			cm[id] = RB9.run_boss_char(b, 1.0)
			var e: Dictionary = RN.equip_runes(_team(["WN-7", "HL-1", "HL-2", "SF-6", "PL-1", "WY-7"], [2, 2, 2, 2, 2, 2]), _food(["C8", "X10", "X11"]), {})
			n += 1
			if n % of != pt: continue
			await _both("boss " + id, _sim(e["units"], RB9.run_boss_team(b, 1.0), {"seed": 7.0}), cm)
		print("INFO ", n, " openings in the list, part ", pt, " of ", of, ": ", cnt, " compared")
	else:
		var res := _fight(["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], ["WN-7", "HL-1", "HL-2", "HL-3", "PT-4", "WY-7"], ["C8", "X10", "T6"], ["X11", "X10", "T6"])
		var want := _plain(res, app.cm)
		for way in ["pause", "to4", "to16", "skip", "replay"]:
			app.set_speed(1, false)
			app._show_battle(res, app.cm, "x", [], true)
			await _wait_start()
			for i in 80: await process_frame # in the 2nd beat
			var end0: int = view._beat_end
			print("INFO %s: in beat to %d of %d, idx %d, clock %s" % [way, end0, view.events.size(), view.idx, view.clock])
			if not view._beat_on: _fail(way + " not in a beat")
			match way:
				"pause":
					app.battle._on_stop()
					for i in 200: await process_frame
					if view._beat_end != end0 or view.clock != 0.0: _fail("runs on while it is paused")
					app.battle._on_stop()
				"to4": app.set_speed(4, false)
				"to16": app.set_speed(16, false)
				"skip":
					app.battle.skip_now()
					await process_frame
					if not view.is_ended or view._beat_on or not view._beats.is_empty(): _fail("skip")
					var ref: Dictionary = {}
					for u in res["units"]: ref[int(u["uid"])] = u
					for u in ref: # who is down at the end
						if view.units.has(u) and bool(view.units[u]["down"]) != bool(ref[u]["down"]): _fail("skip: down of %d" % u)
					continue
				"replay":
					app.battle.replay_again()
					await process_frame
					await process_frame
					if view._beat_end < 0 or view.clock != 0.0: _fail("replay does not start with a beat")
			var k := 0
			while (view._beat_on or not view._beats.is_empty()) and k < 600:
				await process_frame
				k += 1
			print("INFO %s: opening over after %d more pictures, clock %.0f" % [way, k, view.clock])
			if way != "to16" and str(_state(view)) != str(want): _fail(way + " other values after the opening")
			while not view.is_ended: 
				await process_frame
				if way == "replay" or k > 3000: break
				k += 1
	print("DONE fails ", bad)
	quit()
