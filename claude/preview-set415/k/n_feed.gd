extends SceneTree
# 415n (read only): what the screen shows when burn / shock is put on, in a real fight by the normal game path.
# args: <out> <speed> <seconds> <puts to film> ; run with --fixed-fps 60. Saves the whole window 0.02 / 0.12 / 0.40 s after a put + prints what else happens then.
const IDS := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://nfeed-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": IDS[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(int(A[1]), false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	# the whole fight: how many events of each kind, and how often a put comes with a hit on the same creature
	var kinds := {}
	var with_hit := 0
	var puts := 0
	for e in view.events:
		kinds[e["k"]] = int(kinds.get(e["k"], 0)) + 1
		if e["k"] == "burn" or e["k"] == "shock":
			puts += 1
			for d in view.events:
				if d["k"] == "dmg" and int(d["to"]) == int(e["to"]) and absf(float(d["t"]) - float(e["t"])) < 150.0:
					with_hit += 1
					break
	print("INFO kinds ", kinds, " length ms ", view.result["timeMs"])
	print("INFO puts ", puts, " with a hit on the same creature within 0.15 s: ", with_hit)
	var idx := 0
	var left := int(A[3])
	var film := [] # [name, pictures since]
	var pic := 0
	while view.playing and not view.is_ended and pic < int(A[2]) * 60:
		await process_frame
		while idx < int(view.idx):
			var e: Dictionary = view.events[idx]
			idx += 1
			if (e["k"] == "burn" or e["k"] == "shock") and left > 0 and film.is_empty():
				left -= 1
				var v: Dictionary = view.units[int(e["to"])]
				film.append(["%s_%02d_%s" % [e["k"], int(A[3]) - left, "own" if int(v["side"]) == 0 else "foe"], 0])
				var c: Vector2 = view.stage.on_screen(view.stage.unit("battle", v["uid"])["spr"].position)
				print("INFO put ", film[0][0], " t ", e["t"], " amount ", e["amount"], " total ", e["total"], " at ", c)
		for f in film:
			if f[1] in [1, 7, 24]:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s_%02d.png" % [A[0], f[0], f[1]])
			f[1] += 1
		if not film.is_empty() and film[0][1] > 24: film.clear()
		pic += 1
	print("DONE ", pic)
	quit()
