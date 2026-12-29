extends SceneTree
# read-only: real fight in the main sample; crops round every plain hit, with / without effects, with / without numbers
# args: <out> <speed> <seconds> <team> <round> <max hits>
const TEAMS := {
	"fire": ["PL-7", "PL-5", "PL-1", "PL-2", "PL-3", "PL-4"],
	"bolt": ["SF-7", "SF-8", "SF-1", "SF-2", "SF-3", "SF-4"],
	"mix": ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"],
}
const AT := [0.02, 0.05, 0.08, 0.12, 0.16, 0.21]
func grab() -> Image:
	RenderingServer.force_draw(false, 0.0)
	return root.get_texture().get_image()
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://hit-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids: Array = TEAMS[A[3]]
	var early := int(A[4]) < 6
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": 1.0 if early else [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = float(A[4])
	app.P["wins"] = 1.0 if early else 7.0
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
	var out := FileAccess.open("%s/hits.csv" % A[0], FileAccess.WRITE)
	out.store_line("pic,seed,at,h,cx,cy,bw,bh,nums_on_body,big_live")
	var pic := 0
	var seen := {}
	var total := {}
	var frames := {}
	while view.playing and not view.is_ended and pic < int(A[2]) * 60:
		if seen.size() >= int(A[5]) and seen.values().min() >= AT.size(): break
		await process_frame
		pic += 1
		if view.afx == null: continue
		for f in view.afx.hits:
			var h: float = float(f["t"]) - view.AFX.LEAD
			if h < 0.0: continue
			total[f["seed"]] = int(f["n"])
			var a: float = h - float(f["late"])
			if a >= 0.0 and a < 0.24: frames[f["seed"]] = int(frames.get(f["seed"], 0)) + 1
			if seen.size() >= int(A[5]) and not seen.has(f["seed"]): continue
			var i: int = int(seen.get(f["seed"], 0))
			if i >= AT.size() or a < AT[i]: continue
			seen[f["seed"]] = i + 1
			var v: Variant = app.stage.unit(f["g"], f["to"])
			if v == null or not is_instance_valid(v["spr"]): continue
			var s: Sprite3D = v["spr"]
			var vp := s.get_viewport()
			var cam := vp.get_camera_3d()
			var mid: Vector2 = f["mid"]
			var c := cam.unproject_position((v["home"] as Vector3) + Vector3.RIGHT * mid.x + Vector3.UP * mid.y)
			var e := cam.unproject_position((v["home"] as Vector3) + Vector3.RIGHT * (mid.x + float(f["wide"]) * 0.5) + Vector3.UP * (mid.y + float(f["tall"]) * 0.5))
			var sc := Vector2.ONE
			c *= sc
			e *= sc
			var full := grab()
			if seen.size() == 1 and i == 0: print("INFO sizes tex ", root.get_texture().get_size(), " img ", full.get_size(), " vis ", vp.get_visible_rect().size, " fin ", vp.get_final_transform(), " root ", root.size)
			var fk := float(full.get_width()) / vp.get_visible_rect().size.x
			c *= fk
			e *= fk
			var box := Rect2i(Vector2i(c) - Vector2i(150, 150), Vector2i(300, 300))
			var tag := "%s/h%06d_%d" % [A[0], int(f["seed"]), i]
			full.get_region(box).save_png(tag + "_a.png")
			if i == 2:
				full.save_jpg(tag + "_full.jpg", 0.93)
				if view.nums != null: view.nums.visible = false
				grab().get_region(box).save_png(tag + "_nonum.png")
				view.afx.visible = false
				grab().get_region(box).save_png(tag + "_none.png")
				view.afx.visible = true
				if view.nums != null: view.nums.visible = true
			var on := 0
			if view.nums != null:
				for q in view.nums.live:
					if q["id"] == f["to"]: on += 1
			out.store_line(",".join([pic, f["seed"], AT[i], snappedf(a, 0.001), int(c.x), int(c.y), int(2 * (e.x - c.x)), int(2 * (c.y - e.y)), on, view.afx.live.size()].map(func(x): return str(x))))
	out.close()
	print("INFO pictures ", pic, " plain hits ", total.size(), " saved ", seen.size(), " frames each ", frames.values())
	print("DONE")
	quit()
