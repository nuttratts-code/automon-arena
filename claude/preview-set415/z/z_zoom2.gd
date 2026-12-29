extends "D:/GitHub/automon-scratch/s415z/scripts/z_zoom.gd"
# set 415z-2 round 2 (his words: closer, straight to the one that falls, death in slow motion). args: <out> <win|lose> <zoom, 2.0> [real seconds of the camera, else 0.6]
const EARLY := 200.0 # ms of the fight before the fall: camera and slow motion start here, so the last hit is in it
const FALL := 550.0  # ms of the fight after the fall that stay slow
const SLOW := 0.3
const COME := 0.6    # real seconds the camera takes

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
	await _go(res, app.cm, A[1])
	await _to(float(d["t"]) - 1500.0)
	var t0 := float(d["t"])
	var uid := int(d["who"])
	var s1 := float(A[2])
	var come := float(A[3]) if A.size() > 3 else COME
	var half: Vector2 = view.stage.vp / 2.0
	var at: Vector2 = view.stage.on_screen(view.stage.unit("battle", uid)["home"] + Vector3(0, 0.45, 0))
	var full: Vector2 = half * (1.0 - 1.0 / s1)
	# the point of the plain picture that comes to the middle; the edge of the picture stays outside
	var mid: Vector2 = at.clamp(half - full, half + full)
	var n := [0, 0, -1, -1] # pictures since the start, since the card, start, card
	await _rec(func():
		if view.clock >= t0 - EARLY:
			if n[2] < 0: n[2] = num
			n[0] += 1
			Engine.time_scale = SLOW if view.clock < t0 + FALL else 1.0
			var x := clampf(n[0] / 60.0 / come, 0.0, 1.0)
			x = x * x * (3.0 - 2.0 * x)
			var s := lerpf(1.0, s1, x)
			var room: Vector2 = half * (1.0 - 1.0 / s)
			view.stage.z415 = [s, half + (mid - half) / full * room]
			view.stage._apply_lens()
			view.stage.moved.emit()
		if view.is_ended:
			if n[1] == 0:
				_card(win)
				n[3] = num
			n[1] += 1
		return n[1] > 60, 500)
	print("INFO start %d card %d of %d" % [n[2], n[3], num])
	print("DONE")
	quit()
