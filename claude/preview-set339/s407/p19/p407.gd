# frame cost of a fight: works on the sample before (base) and after set 407. args: <out>
extends SceneTree
var app: Control
var view: Node
func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await create_timer(0.5).timeout
	app.start_new_run(4244)
	var team := [["HL-1", 3.0], ["PL-5", 1.0], ["SF-3", 1.0], ["HL-8", 3.0], ["WN-8", 3.0], ["PL-4", 2.0]]
	for n in team.size(): app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
	app.P["uid"] = 506.0
	app.P["round"] = 12.0
	app.screen = "prep"
	app.render()
	await create_timer(1.0).timeout
	app.set_speed(1, false)
	app._on_fight()
	await create_timer(1.5).timeout
	view = app.battle.view
	view.advance(2000.0)
	view.playing = false
	await create_timer(0.5).timeout
	var tm: Control = app.battle._team
	for round in 2:
		for k in ["none", "states", "states+panel"]:
			for v in view.units.values():
				for q in ["burn", "shock", "armor"]: v[q] = 0.0 if k == "none" else 120.0
				if v.get("stat") is Dictionary:
					for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: v["stat"][bk[0]] = 0.0 if k == "none" else 25.0
			if k == "states+panel": app.battle._on_unit_tapped(int(view.units.keys()[4]))
			else: app.battle.unpick()
			await create_timer(0.8).timeout
			var t0 := Time.get_ticks_usec()
			var n := 0
			while Time.get_ticks_usec() - t0 < 2500000:
				await process_frame
				n += 1
			print("INFO ", round, " ", k, " ms per frame ", snappedf((Time.get_ticks_usec() - t0) / 1000.0 / n, 0.01), " script ms ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01), " draw calls ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	print("DONE")
	quit()
