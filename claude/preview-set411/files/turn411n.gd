# set 411n: whole-frame time of fire form 3, 411m (look 7) / look 8 plain / look 8 with every detail, taking turns strike by strike in ONE run (drift of the PC cancels). args[5] = one|two fires
extends SceneTree
const AFX := preload("res://scripts/ui/attack_fx.gd")
var app: Control
func _kind() -> String:
	var a := OS.get_cmdline_user_args()
	return a[4] if a.size() > 4 else "bolt"
func _own() -> Array: return ["PL-7", "PL-5", "PL-1"] if _kind() == "fire" else ["SF-7", "SF-8", "SF-1"]
func _wait(s: float) -> void: await create_timer(s).timeout
func _t(ids: Array) -> Array:
	var o := []
	for i in 6:
		if ids[i] != "": o.append({"id": ids[i], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o
func _snap(path: String) -> void:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var n := 0
	for e in _t(["HL-1", "PT-2", "WY-1"] + _own()):
		app.P["board"][int(e["row"])][int(e["lane"])] = {"uid": 500.0 + n, "id": e["id"], "level": {"SF-7": 3.0, "SF-8": 2.0, "PL-7": 3.0, "PL-5": 2.0}.get(e["id"], 1.0), "perm": {}, "paid": 3.0}
		n += 1
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": 12.0, "team": _t(["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"]), "pct": 100.0, "rn": [], "s": 0.0})
	app.screen = "prep"
	app.render()
	await _wait(0.35)
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 400:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	view.advance(60.0)
	view.playing = false
	await _wait(0.45)
	app.battle.unpick()
	var procs := {}
	for i in view.events.size():
		var e: Dictionary = view.events[i]
		if e["k"] == "set": procs["set"] = int(procs.get("set", 0)) + 1
		if i < 60 and e["k"] in ["set", "proc", "dmg"]: print("EV ", snappedf(float(e["t"]), 0.1), " ", e["k"], " who ", e.get("who"), " to ", e.get("to", e.get("target")), " si ", e.get("si"))
	print("INFO sets ", procs, " fight ms ", view.result["timeMs"])
	var from: Variant = null
	var to: Variant = null
	for u in view.units.values():
		if int(u["side"]) == 0 and u["id"] == _own()[3 - int(A[1])]: from = u["uid"]
		if int(u["side"]) == 1 and int(u["row"]) == 0 and int(u["lane"]) == (0 if A[2] == "far" else 1): to = u["uid"]
	print("INFO from ", from, " to ", to)
	Engine.time_scale = 0.0
	var to2: Variant = null
	for u in view.units.values():
		if int(u["side"]) == 1 and u["uid"] != to and int(u["row"]) == 1: to2 = u["uid"]
	var all := {}
	var names := ["old", "now", "full"]
	var per := {"old": [], "now": [], "full": []} # mean frame time of each strike
	var fxs := {}
	for v in names:
		all[v] = {"frame": [], "draw": []}
		var x: Node3D = AFX.new()
		x.stage = app.stage
		x.hold = true
		app.stage.add_child(x)
		fxs[v] = x
	for rep in 16:
		for vi in 3:
			var v: String = names[(vi + rep) % 3] if rep % 2 == 0 else names[(rep - vi + 3) % 3] # the order turns, nobody always comes first
			var t0 := Time.get_ticks_usec()
			var fx: Node3D = fxs[v]
			AFX.FIRE.LOOK.look = 7 if v == "old" else 8
			AFX.FIRE.LOOK.V8.detail = 5 if v == "full" else 0
			if v != "idle":
				fx._n = rep # the same seeds for everyone
				fx.hit("battle", from, to, 3, true, "fire")
				if A[5] == "two": fx.hit("battle", from, to2, 3, true, "fire")
			for i in 74:
				var a := Time.get_ticks_usec()
				if v != "idle": fx.seek(1.0 / 60.0)
				var b := Time.get_ticks_usec()
				await process_frame
				var c := Time.get_ticks_usec()
				if rep > 0 and i > 1: # round 0 warms up
					all[v]["frame"].append((c - a) / 1000.0)
					all[v]["draw"].append((b - a) / 1000.0)
			if rep > 0: per[v].append((Time.get_ticks_usec() - t0) / 74000.0)
			fx.clear()
			await process_frame
	for v in ["now", "full"]:
		var df := []
		var su := 0.0
		for i in per[v].size():
			df.append(per[v][i] - per["old"][i])
			su += df[-1]
		var me := su / df.size()
		var sq := 0.0
		for d in df: sq += (d - me) * (d - me)
		print("INFO ", A[5], " frame ", v, " minus old: %.2f ms, +- %.2f" % [me, 2.0 * sqrt(sq / (df.size() - 1) / df.size())])
	for v in names:
		var o := ""
		for kk in ["frame", "draw"]:
			var y: Array = all[v][kk]
			y.sort()
			var t := 0.0
			for q in y: t += q
			o += " | %s mean %.2f median %.2f p95 %.2f p99 %.2f" % [kk, t / y.size(), y[y.size() / 2], y[int(y.size() * 0.95)], y[int(y.size() * 0.99)]]
		print("INFO ", A[5], " ", v, " n ", all[v]["frame"].size(), o)
	print("DONE")
	quit()
