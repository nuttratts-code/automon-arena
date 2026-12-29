extends SceneTree
# set 415k: the fight log against the events, for bosses and for a real storm fall. args: <out> <speed> <case,case…>  case = boss id (B1:3 = its 3rd round) or s1 s2 s3 (storm)
const STORM := {"s1": [["PT-1", "PT-2"], ["HL-3", "WN-1"]], "s2": [["HL-3", "PL-6"], ["PT-1", "WY-4"]], "s3": [["SF-5", "SF-3"], ["WN-3", "PT-3"]], "s4": [["PL-1", "WN-5"], ["SF-4", "HL-3"]]}
const OWN := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func _t(ids: Array, lv: Array) -> Array:
	var o := []
	for i in ids.size(): o.append({"id": ids[i], "level": float(lv[i]), "row": float(i / 2), "lane": float(i % 2)})
	return o

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://klog-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for c in A[2].split(","): await _one(app, c, A)
	print("DONE")
	quit()

func _one(app: Control, c: String, A: PackedStringArray) -> void:
	app.battle.visible = false
	app.screen = "prep"
	app.render()
	await create_timer(0.3).timeout
	app.set_speed(int(A[1]), false)
	var storm := STORM.has(c)
	var own := _t(STORM[c][0], [1, 1]) if storm else _t(OWN, [3, 3, 1, 2, 2, 1])
	var foe: Variant = _t(STORM[c][1], [1, 1]) if storm else {"boss": c.split(":")[0], "k": float(c.split(":")[1])}
	var ps: Dictionary = app.player_side(own, [], 0.0)
	var fo: Dictionary = app.foe_units(foe, 100.0, 12.0, [], 0.0)
	if ps.has("error") or fo.has("error"):
		print("INFO ERROR ", c, " ", ps.get("error"), fo.get("error"))
		return
	var res: Dictionary = app._sim(ps, fo, {})
	var boss: Variant = null if storm else {"boss": load("res://scripts/runboss.gd").run_boss_by_id(foe["boss"]), "k": foe["k"]}
	app._show_battle(app.show_result_of(own, foe, res, [], 0.0, 100.0, 12.0, [], 0.0), app.view_map(foe), c, [app._rn_battle([], own), [] if boss != null else app._rn_battle([], foe)], false, {"team": own, "boss": boss})
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	var flog: Node = view.flog
	flog.set_process(false)
	var made := []
	var seen := {}
	var shots := {}
	var wait := 0.0
	while wait < 5.0 and (view.playing or not flog._new.is_empty() or not flog.rows.is_empty()):
		await process_frame
		flog._step(root.get_process_delta_time())
		if not view.playing: wait += root.get_process_delta_time()
		for r in flog.rows:
			if not seen.has(r["n"]):
				seen[r["n"]] = true
				made.append([int(r["from"]), int(r["to"]), r["burn"]])
			var kind := "%s%s" % ["solo" if r["solo"] else "pair", "-us" if r["us"] else "-foe"]
			if r["age"] > 0.55 and r["age"] < 1.5 and not shots.has(kind) and shots.size() < 3:
				shots[kind] = true
				await _shot("%s/log-%s-%s.png" % [A[0], c.replace(":", "_"), kind])
	flog.set_process(true)
	var want := []
	var last := {}
	var kinds := {}
	for e in view.events:
		if e["k"] == "dmg" and float(e["amount"]) > 0.0: last[int(e["to"])] = e
		elif e["k"] == "down":
			var b: Dictionary = last.get(int(e["who"]), {})
			var f := -1
			if b.get("from") != null and view.units[int(b["from"])]["side"] != view.units[int(e["who"])]["side"]: f = int(b["from"])
			want.append([f, int(e["who"]), f < 0 and str(b.get("why", "")) == "burn"])
			var w := str(b.get("why", "none")) + ("" if f >= 0 else " (no striker)")
			kinds[w] = int(kinds.get(w, 0)) + 1
	print("INFO ", c, " x", A[1], " ms ", res["timeMs"], " winner ", res["winner"], " falls ", want.size(), " rows ", made.size(), " same ", str(want) == str(made), " kinds ", kinds)
	if str(want) != str(made): print("INFO   want ", want, " made ", made)
