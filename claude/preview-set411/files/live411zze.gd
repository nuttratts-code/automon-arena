extends SceneTree
# set 411zzb: a real fight of a lightning team. args: <out> <speed> <bolts 1|4> <s real time> [x8 first for this many s]
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	d.team = ["SF-7", "SF-8", "SF-1", "SF-2", "SF-3", "SF-4"]
	d.forms = {"SF-7": 3.0, "SF-8": 3.0, "SF-1": 3.0, "SF-2": 3.0, "SF-3": 2.0, "SF-4": 1.0}
	d.foe_ids = ["WN-2", "HL-3", "HL-1", "PT-4", "SF-5", "WY-5"]
	if A.size() > 5 and A[5] == "fire": # 411zze
		d.team = ["PL-7", "PL-5", "PL-1", "PL-2", "PL-3", "PL-4"]
		d.forms = {"PL-7": 3.0, "PL-5": 3.0, "PL-1": 3.0, "PL-2": 3.0, "PL-3": 2.0, "PL-4": 1.0}
	var hurts := {}
	var shots := {}
	DirAccess.make_dir_recursive_absolute(A[0])
	root.add_child(d)
	while d.fx == null: await process_frame
	var view: Node = d.app.battle.view
	var first := float(A[4]) if A.size() > 4 else 0.0
	d.app.set_speed(8 if first > 0.0 else int(A[1]), false)
	view.playing = true
	var forms := {}
	var pre := {} # seed -> pictures before the hit
	var off := [] # ms (fight time) between the number and the strike of a form 3
	var was_idx := 0
	var far := 0.0
	var most := 0
	var ms := []
	var t0 := Time.get_ticks_msec()
	while view.playing and not view.is_ended and Time.get_ticks_msec() - t0 < int(A[3]) * 1000:
		if first > 0.0 and Time.get_ticks_msec() - t0 > first * 1000.0:
			first = 0.0
			d.app.set_speed(int(A[1]), false)
			await process_frame
			await process_frame
			print("INFO after x8 -> x", A[1], ": strikes started at once ", view.afx.live.size(), " plain ", view.afx.hits.size())
		var a := Time.get_ticks_usec()
		await process_frame
		ms.append((Time.get_ticks_usec() - a) / 1000.0)
		if ms[-1] > 60.0:
			var who := []
			if view.afx != null:
				for f in view.afx.live: who.append("%s%d h %.2f" % [f["kind"], f["lv"], float(f["t"]) - view.AFX.LEAD])
			print("INFO slow ", snappedf(ms[-1], 1.0), " ms, picture ", ms.size(), " clock ", int(view.clock), " live ", who, " idx ", view.idx)
		d.auto = 0.0
		if view.afx == null: continue
		for u in d.app.stage.groups["battle"].values():
			if u.get("down") != true and is_instance_valid(u["spr"]) and u.get("home") != null: far = maxf(far, (u["spr"] as Sprite3D).position.distance_to(u["home"]))
		most = maxi(most, view.afx.live.size())
		for f in view.afx.ticks:
			hurts["%s %d" % [f["kind"], f["seed"]]] = f["kind"]
			if float(f["t"]) > 0.05 and float(f["t"]) < 0.13 and int(shots.get(f["kind"], 0)) < 4 and not shots.has(f["seed"]):
				shots[f["seed"]] = 1
				shots[f["kind"]] = int(shots.get(f["kind"], 0)) + 1
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s_%d.png" % [A[0], f["kind"], shots[f["kind"]]])
		for f in view.afx.live:
			forms[f["seed"]] = "%s %d" % [f["kind"], f["lv"]]
			if f["lv"] == 3 and float(f["t"]) < view.AFX.LEAD: pre[f["seed"]] = int(pre.get(f["seed"], 0)) + 1
		for i in range(was_idx, view.idx):
			if not view._fx_done.has(i): continue
			var best := 9.0
			for f in view.afx.live:
				if f["from"] == int(view.events[i]["who"]) and f["to"] == int(view.events[i]["target"]) and absf(float(f["t"]) - view.AFX.LEAD) < absf(best): best = float(f["t"]) - view.AFX.LEAD
			off.append(snappedf(best, 0.001))
		was_idx = view.idx
	var kinds := {}
	for k in forms.values(): kinds[k] = int(kinds.get(k, 0)) + 1
	print("INFO x", A[1], " ended ", view.is_ended, " s ", (Time.get_ticks_msec() - t0) / 1000, " strikes ", kinds, " wanted form 3 ", view._fx_done.size(), " most at once ", most, " farthest from home ", snappedf(far, 0.01))
	var p := pre.values()
	p.sort()
	off.sort()
	if not p.is_empty(): print("INFO pictures before the hit, form 3: least ", p[0], " middle ", p[p.size() / 2])
	print("INFO number against strike, s: ", off.slice(0, 3), " .. ", off.slice(-3), " n ", off.size())
	ms.sort()
	print("INFO frame ms median ", snappedf(ms[ms.size() / 2], 0.1), " p95 ", snappedf(ms[int(ms.size() * 0.95)], 0.1), " max ", snappedf(ms[-1], 0.1))
	view.playing = false
	await create_timer(2.0).timeout
	var away := 0
	for u in d.app.stage.groups["battle"].values():
		if u.get("down") != true and is_instance_valid(u["spr"]) and u.get("home") != null and (u["spr"] as Sprite3D).position.distance_to(u["home"]) > 0.05: away += 1
	print("INFO hurts shown bolt ", hurts.values().count("bolt"), " fire ", hurts.values().count("fire"), " left ", view.afx.ticks.size())
	print("INFO after 2 s: live ", view.afx.live.size(), " night ", view.afx._night.visible, " away from home ", away)
	print("DONE")
	quit()
