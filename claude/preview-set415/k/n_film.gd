extends SceneTree
# 415n: films burn / shock put on, HP losses and falls in a real fight (the normal game path) + checks the whole fight.
# args: <out> <speed> <puts to film> <falls to film> [from ms] [to ms]: x16 up to "from", stops at "to" (parts of one fight run side by side); run with --fixed-fps 60. Pictures = whole window; the INFO lines say where.
const IDS := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
const PUT_AT := [1, 12, 22, 40, 46, 56]
const FALL_AT := [1, 6, 11, 16, 22, 40]
var fails := 0
var total := 0
func check(ok: bool, what: String) -> void:
	total += 1
	if not ok:
		fails += 1
		if fails < 12: print("FAIL ", what)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://nfilm-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": IDS[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	var from := float(A[4]) if A.size() > 4 else 0.0
	var to := float(A[5]) if A.size() > 5 else 1.0e9
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(16 if from > 0.0 else int(A[1]), false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	var tm: Node = view.team_board
	var st: Node = view.stage
	var idx := 0
	var left := {"put": int(A[2]), "fall": int(A[3])}
	var film := {}
	var puts := 0
	var falls := 0
	var jumps := 0
	var was_hold := {}
	var maxgap := 0
	var gap := {}
	var tail := 0
	var trails := 0
	var ff := from > 0.0
	var downs := []
	for e in view.events:
		if e["k"] == "down": downs.append(int(e["t"]))
	print("INFO falls at ms ", downs, " fight ms ", view.result["timeMs"])
	while tail < 60 and view.clock < to:
		await process_frame
		if ff and view.clock >= from:
			ff = false
			app.set_speed(int(A[1]), false)
		if view.is_ended: tail += 1
		while idx < int(view.idx):
			var e: Dictionary = view.events[idx]
			idx += 1
			var kd := "put" if e["k"] in ["burn", "shock"] else "fall" if e["k"] == "down" else ""
			if kd == "": continue
			if kd == "put": puts += 1
			else: falls += 1
			if ff or int(left[kd]) <= 0 or not film.is_empty(): continue
			if st.unit("battle", int(e.get("to", e.get("who")))) == null: continue # gone from the field in the same picture (summon)
			left[kd] = int(left[kd]) - 1
			var v: Dictionary = view.units[int(e.get("to", e.get("who")))]
			film = {"n": "%s_%02d_x%s" % [kd, int(A[2 if kd == "put" else 3]) - int(left[kd]), A[1]], "f": 0, "at": PUT_AT if kd == "put" else FALL_AT}
			print("INFO film ", film["n"], " ", e["k"], " side ", v["side"], " t ", e["t"], " total ", e.get("total"), " at ", st.on_screen(st.unit("battle", v["uid"])["spr"].global_position))
		await RenderingServer.frame_post_draw
		if not film.is_empty():
			film["f"] = int(film["f"]) + 1
			if int(film["f"]) in film["at"]: root.get_texture().get_image().save_png("%s/%s_%02d.png" % [A[0], film["n"], film["f"]])
			if int(film["f"]) > int(film["at"][-1]): film = {}
		for v in view.units.values():
			var u: Variant = st.unit("battle", v["uid"])
			for kd in ["burn", "shock"]:
				var id := "%s %s" % [v["uid"], kd]
				var q: Variant = v.get("mk_" + kd)
				var h: float = -1.0 if q == null else float(q["hold"])
				if h >= 0.0 and h < float(was_hold.get(id, -1.0)) + 0.00001 or h >= 0.0 and float(was_hold.get(id, -1.0)) < 0.0: jumps += 1
				was_hold[id] = h
				var sh := 0.0
				for r in tm._shown(v):
					if r[0] == kd: sh = 1.0
				if q == null: check((sh > 0.0) == (float(v[kd]) > 0.0), "mark %s shows while %s" % [id, v[kd]])
				else: check(float(q["shown"]) <= float(v[kd]) + 0.001, "mark %s above the real total" % id)
				gap[id] = int(gap.get(id, 0)) + 1 if q != null and float(q["shown"]) != float(v[kd]) else 0
				maxgap = maxi(maxgap, int(gap[id]))
			check(v.has("trail") and float(v["trail"]["at"]) >= maxf(0.0, float(v["hp"])) - 0.01, "trail under the HP %s" % v["uid"])
			if v.has("trail") and float(v["trail"]["at"]) > float(v["hp"]) + 0.01: trails += 1
	var dark := Color(0.32, 0.32, 0.36)
	for v in view.units.values():
		var u: Variant = st.unit("battle", v["uid"])
		if u == null or tail < 60: continue
		var s: Sprite3D = u["spr"]
		check(float(v["trail"]["at"]) - maxf(0.0, float(v["hp"])) < 0.01, "trail still there at the end %s" % v["uid"])
		if v["down"]:
			check(s.modulate.is_equal_approx(dark), "fallen %s not dark %s" % [v["uid"], s.modulate])
			check(s.material_overlay == null, "fall never ended %s" % v["uid"])
			if s.has_meta("off411"): check(s.offset.is_equal_approx(s.get_meta("off411")), "fallen %s moved" % v["uid"])
	print("INFO speed x", A[1], " puts ", puts, " jumps ", jumps, " falls ", falls, " longest old total ", maxgap, " pictures, pictures with cream ", trails)
	print("DONE checks ", total, " fails ", fails)
	quit()
