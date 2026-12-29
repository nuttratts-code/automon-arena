extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-3: the built picks, played by the game itself (nothing is called by hand). args: <out> <case> [speed]
var shot := 0
func _pic(tag: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [A[0], tag])

func _at(t: float, offs: Array) -> void: # ms after the event
	for o in offs:
		while view.clock < t + float(o) and not view.is_ended: await process_frame
		await _pic("%05d" % (5000 + int(o)))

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
	var sp := float(A[2]) if A.size() > 2 else 1.0
	var ok := func(_x): return false
	var res := {}
	var cm: Dictionary = app.cm
	var offs := [-30, 20, 100, 220, 380]
	match p:
		"bar", "phase", "vanish", "block", "bosslast":
			var r := _boss("B5" if p in ["vanish", "block"] else ("B1" if A.size() < 4 else A[3]), 400.0 if p in ["vanish", "block"] else 30.0, 1.4 if p in ["vanish", "block"] else (3.0 if p != "bosslast" else 40.0))
			res = r[0]
			cm = r[1]
			if p == "bar": ok = func(x): return x["k"] == "cleanse" and str(x.get("what")) == "bar"
			if p == "phase": ok = func(x): return x["k"] == "phase" and float(x["t"]) > 0.0
			if p == "vanish": ok = func(x): return x["k"] == "vanish"
			if p == "block": ok = func(x): return x["k"] == "ruleBlock" and str(x.get("why")) == "hit"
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
