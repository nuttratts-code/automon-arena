extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-3: the built picks, played by the game itself (nothing is called by hand). args: <out> <case> [speed]
var shot := 0
func _pic(tag: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [A[0], tag])

var _was := ""
func _see(t: float) -> void: # 415z-5: when the boss turns see-through and back, when its phase picture ends
	var u: Variant = view.stage.unit("battle", 6)
	if u == null or not is_instance_valid(u["spr"]) or not (u["spr"].material_override is StandardMaterial3D): return
	var now := "body %.2f, phase picture %s" % [u["spr"].material_override.albedo_color.a, view.afx.BAR.busy(view.afx, "battle", 6)]
	if now != _was: print("INFO see %5.0f ms: %s" % [view.clock - t, now])
	_was = now

func _at(t: float, offs: Array) -> void: # ms after the event
	for o in offs:
		while view.clock < t + float(o) and not view.is_ended:
			await process_frame
			_see(t)
		await _pic("%05d" % (5000 + int(o)))
		print("INFO shot %d taken at %.0f" % [int(o), view.clock - t])

func _kinds(res: Dictionary) -> Dictionary:
	var n := {}
	for e in res["events"]:
		var k := str(e["k"]) + ("/" + str(e.get("why")) if e["k"] == "ruleBlock" else "")
		if e["k"] in ["ruleBlock", "avoid", "carry", "perm", "vanish", "phase"]: n[k] = int(n.get(k, 0)) + 1
	return n

func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var p: String = A[1]
	if p == "find": # which real boss fights have a hit that does nothing
		for b in ["B3", "B5"]:
			for hp in [1.0, 3.0, 10.0]:
				for atk in [1.0, 2.0, 5.0]:
					for sd in 6:
						seed_ = 700.0 + sd
						var q: Dictionary = _boss(b, hp, atk)[0]
						for x in q["events"]:
							if x["k"] == "ruleBlock" or (x["k"] == "phase" and sd == 0): print("INFO %s hp %s atk %s seed %d: %s" % [b, hp, atk, sd, x])
		print("DONE")
		quit()
		return
	var sp := float(A[2]) if A.size() > 2 else 1.0
	var ok := func(_x): return false
	var res := {}
	var cm: Dictionary = app.cm
	var offs := [-30, 20, 100, 220, 380]
	match p:
		"block": # the one real blocked hit of the 2000 golden fights (battles-02.jsonl line 402, B5)
			var g: Dictionary = load("res://tests/golden_util.gd").decode(JSON.parse_string(FileAccess.get_file_as_string("D:/GitHub/automon-arena/claude/preview-set415/z3/blockfight.json")))
			res = _sim(g["a"], g["b"], g["o"].merged({"log": true}, true))
			cm = _boss("B5", 1.0, 1.0)[1]
			ok = func(x): return x["k"] == "ruleBlock" and str(x.get("why")) == "hit"
			offs = [-200, -30, 20, 120, 220, 380]
		"bar", "phase", "vanish", "bosslast":
			var r := _boss("B1" if A.size() < 4 and p != "vanish" else ("B5" if A.size() < 4 else A[3]), 400.0 if p == "vanish" else 30.0, 1.4 if p == "vanish" else (3.0 if p != "bosslast" else 40.0))
			res = r[0]
			cm = r[1]
			if p == "bar": ok = func(x): return x["k"] == "cleanse" and str(x.get("what")) == "bar"
			if p == "phase": ok = func(x): return x["k"] == "phase" and float(x["t"]) > 0.0 and (A.size() < 5 or int(x["i"]) == int(A[4]))
			if p == "phase" and A.size() > 4: offs = [-30, 20, 100, 220, 380, 640, 780, 1300, 1900, 2100, 2900, 3150] # 415z-5: until B5 (2 s) and B3 (3 s) can be hit again
			if p == "vanish": ok = func(x): return x["k"] == "vanish"
		"avoid":
			var q: Dictionary = RN.equip_runes(_team(SIX, TWO), _food(["X4"]), {"winStreak": 2.0})
			res = _sim(q["units"], _team(FOES, TWO), {"seed": 77.0})
			ok = func(x): return x["k"] == "avoid"
			offs = [-30, 20, 120, 300, 600]
		"carry", "last":
			res = _sim(_team(["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0})
			if p == "carry": ok = func(x): return x["k"] == "carry"
			offs = [-150, -30, 20, 100, 220]
		"perm":
			res = _sim(_team(["WN-2", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"], TWO), _team(FOES, TWO), {"seed": 77.0})
			ok = func(x): return x["k"] == "perm"
			offs = [100, 820, 950, 1150]
	print("INFO kinds ", _kinds(res))
	var last: bool = p in ["last", "bosslast"]
	var e: Dictionary = (res["events"] as Array).filter(func(x): return x["k"] == "down")[-1] if last else _first(res, ok)
	if e.is_empty():
		print("FAIL no such event")
		quit()
		return
	print("INFO event ", e, " end ", (res["events"] as Array)[-1]["t"])
	await _go(res, cm, p)
	await _to(float(e["t"]) - 1000.0)
	view.speed = sp
	var bu: Variant = view.stage.unit("battle", 6)
	if bu != null:
		var g0: Vector3 = (bu["shadow"] as Node3D).position
		print("INFO one unit = %.0f px across, %.0f px deep, %.0f px up; picture dot %.4f" % [(view.stage.on_screen(g0 + Vector3.RIGHT) - view.stage.on_screen(g0)).length(), (view.stage.on_screen(g0 + Vector3.BACK) - view.stage.on_screen(g0)).length(), (view.stage.on_screen(g0 + AF._up()) - view.stage.on_screen(g0)).length(), bu["spr"].pixel_size])
	if not last: await _at(float(e["t"]), offs)
	else:
		var n := 0
		var slow := 0
		var began := 0
		while not view.is_ended and n < 900:
			await process_frame
			n += 1
			if Engine.time_scale < 1.0:
				slow += 1
				if began == 0: began = n
			if began > 0 and (n - began) in [2, 40, 80, 120]: await _pic("last_%03d" % (n - began))
		var close: Variant = view.stage.last_lens
		await _pic("last_end")
		print("INFO speed %.0f" % view.speed)
		print("INFO slow pictures %d, start to card %d, scale at the end %.2f, lens %s, clock %d" % [slow, n - began, Engine.time_scale, close, view.clock])
	print("DONE")
	quit()
