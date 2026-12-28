extends SceneTree
# 411zzq check of the BUILT plain hit in a real fight: size of the slash = step of its number, number LATER s after it, pictures of the cases
# args: <out> <speed> <max s> <team> <round, 0 = the next boss round>     prints CASE counts, BAD lines, INFO; run with zzq_look.sh GD=zzq_check.gd
const TEAMS := {
	"mix": ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"],
	"look": ["PT-1", "PT-3", "PL-1", "WN-3", "PL-6", "WY-1"],
	"look2": ["WN-3", "PT-1", "PL-7", "PL-6", "PT-3", "PL-1"],
	"mix2": ["PT-2", "WY-1", "HL-3", "PT-5", "SF-2", "PL-3"],
}
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://chk-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": TEAMS[A[3]][n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["wins"] = 5.0
	app.P["rn"]["bag"] = {}
	app.P["round"] = float(A[4])
	if int(A[4]) == 0:
		var RB: GDScript = load("res://scripts/runboss.gd")
		for r in range(3, 30):
			app.P["round"] = float(r)
			var rb: Variant = RB.run_boss_at(app.P)
			if rb != null and not RB.is_dummy(rb["boss"]):
				print("INFO boss ", rb["boss"]["id"], " round ", r)
				break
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
	var pic := 0
	var count := {}
	var shots := {}
	var seen := {}
	var nums := {} # number -> [target, k, start t, picture]
	var todo := [] # [seed, target, step, picture of the hit, back]
	while view.playing and not view.is_ended and pic < int(A[2]) * 60:
		await process_frame
		pic += 1
		if view.nums != null and is_instance_valid(view.nums):
			for q in view.nums.live:
				var id: int = (q["n"] as Node).get_instance_id()
				if not nums.has(id) and q["why"] in ["hit", "reflect"]: nums[id] = [q["id"], int(q["k"]), float(q["t"]), pic, q["why"], float(q.get("wait", -1.0)), false]
				if nums.has(id) and not nums[id][6] and float(q["t"]) >= 0.0:
					nums[id][6] = true
					var key := "shown after %d pictures, wait %.2f" % [pic - int(nums[id][3]), nums[id][5]]
					count[key] = int(count.get(key, 0)) + 1
		if view.afx == null: continue
		for f in view.afx.hits:
			var h: float = float(f["t"]) - view.AFX.LEAD - float(f["late"])
			if h + float(f["late"]) >= 0.0 and not seen.has(f["seed"]):
				seen[f["seed"]] = true
				todo.append([f["seed"], f["to"], int(f["step"]), pic, f["back"]])
				var v: Variant = view.units.get(f["to"])
				for c in ["size %d" % int(f["step"]), "side %d" % int(v["side"]), "boss" if v["bars"] > 1 else "", "several %d" % int(f["n"]) if int(f["n"]) > 1 else "", "crowd" if int(f["nth"]) > 0 else "", "reflect" if f["back"] else ""]:
					if c != "": count[c] = int(count.get(c, 0)) + 1
			for m in [0.07, 0.17]:
				var name_ := "%s%s%s%s_side%d_size%d_%03d" % ["boss_" if view.units[f["to"]]["bars"] > 1 else "", "several_" if int(f["n"]) > 1 else "", "crowd_" if int(f["nth"]) > 0 else "", "reflect_" if f["back"] else "", int(view.units[f["to"]]["side"]), int(f["step"]), int(m * 100)]
				if h >= m and h < m + 0.05 and not shots.has(name_) and shots.size() < 24:
					shots[name_] = true
					var vis: Vector2 = root.get_visible_rect().size
					var spr: Sprite3D = app.stage.unit(f["g"], f["to"])["spr"]
					var c: Vector2 = spr.get_viewport().get_camera_3d().unproject_position(view.BUF.stands(app.stage.unit(f["g"], f["to"])) + Vector3.RIGHT * f["mid"].x + Vector3.UP * f["mid"].y) if "BUF" in view else spr.get_viewport().get_camera_3d().unproject_position(spr.position + Vector3.UP * f["mid"].y)
					await RenderingServer.frame_post_draw
					var im := root.get_texture().get_image()
					var fk := im.get_width() / vis.x
					im.get_region(Rect2i(Vector2i(c * fk) - Vector2i(230, 200), Vector2i(460, 400))).save_jpg("%s/%s.jpg" % [A[0], name_], 0.9)
	var pairs := 0
	for t in todo:
		var best: Variant = null
		for q in nums.values():
			if q[0] == t[1] and (q[4] == "reflect") == t[4] and absi(int(q[3]) - int(t[3])) <= 3: best = q if best == null or absi(int(q[1]) - 3 - int(t[2])) < absi(int(best[1]) - 3 - int(t[2])) else best
		if best == null: count["hit without a number"] = int(count.get("hit without a number", 0)) + 1
		else:
			pairs += 1
			if int(best[1]) - 3 != int(t[2]): print("BAD step %d number %d target %s picture %d" % [t[2], best[1], t[1], t[3]])
	var ks := count.keys()
	ks.sort()
	for c in ks: print("INFO case ", c, " = ", count[c])
	print("INFO ", pic, " pictures, hits ", todo.size(), ", with their number ", pairs, ", numbers ", nums.size())
	print("DONE")
	quit()
