extends "D:/GitHub/automon-scratch/s415z/scripts/z_shots.gd"
# set 415z-2: the last fall MOVING, whole screen, x1, 60 pictures per second. args: <out> <win|lose> <zoom, 1.12>
const IN := 0.45 # seconds the camera takes to come closer
const WAIT := 1000.0 # from the fall to the result card (his pick)

func _aim(uid: int, s: float) -> Array: # as in z_shots "last"
	var u: Dictionary = view.stage.unit("battle", uid)
	var at: Vector2 = view.stage.on_screen(u["home"] + Vector3(0, 0.8, 0))
	var half: Vector2 = view.stage.vp / 2.0
	var room: Vector2 = half * (1.0 - 1.0 / s)
	return [s, (half + (at - half) * minf(1.0, (1.0 - 1.0 / s) * 2.0)).clamp(half - room, half + room)]

func _card(win: bool) -> void: # the game's own result card, with made-up hearts / wins / gold
	var T: Variant = load("res://scripts/ui/battle.gd").TH
	app.battle.show_result({"title": T.ui_text("r_win" if win else "r_lose"), "win": 0 if win else 1, "sub": T.ui_text("r_sub", {"r": "7", "t": "79.8"}),
		"chips": {"hearts": "4" if win else T.ui_text("r_hearts_lost", {"n": "3"}), "wins": T.ui_text("r_wins", {"w": "5", "n": "10"}), "gold": T.ui_text("r_gold", {"n": "1"}) if win else ""},
		"msgs": [], "next_text": T.ui_text("n_prep")})

func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var a := ["PT-6", "HL-1", "PT-1", "WY-1", "SF-1", "PL-1"]
	var win: bool = A[1] == "win"
	var res := _sim(_team(a if win else FOES, TWO), _team(FOES if win else a, TWO), {"seed": 77.0})
	var d: Dictionary = (res["events"] as Array).filter(func(x): return x["k"] == "down")[-1]
	for e in res["events"]: if e["k"] == "end": e["t"] = float(e["t"]) + WAIT
	res["timeMs"] = float(res["timeMs"]) + WAIT
	print("INFO winner ", res.get("winner"), " last fall ", d)
	await _go(res, app.cm, A[1])
	await _to(float(d["t"]) - 1500.0)
	var t0 := float(d["t"])
	var uid := int(d["who"])
	var goal := _aim(uid, float(A[2]))
	var half: Vector2 = view.stage.vp / 2.0
	var shown := [0]
	await _rec(func():
		if view.clock >= t0:
			var x := clampf((view.clock - t0) / 1000.0 / IN, 0.0, 1.0)
			x = 1.0 - pow(1.0 - x, 3.0) # quick at first, soft stop
			var s := lerpf(1.0, goal[0], x)
			var room: Vector2 = half * (1.0 - 1.0 / s)
			var full: Vector2 = half * (1.0 - 1.0 / float(goal[0]))
			var q: Vector2 = (goal[1] - half) / full # the same share of the free room all the way: a straight path
			view.stage.z415 = [s, half + q * room]
			view.stage._apply_lens()
			view.stage.moved.emit()
		if view.is_ended:
			if shown[0] == 0: _card(win)
			shown[0] += 1
		return shown[0] > 75, 400)
	print("INFO BOX %s uid %d %s" % [A[1], uid, _box(uid)])
	print("DONE")
	quit()
