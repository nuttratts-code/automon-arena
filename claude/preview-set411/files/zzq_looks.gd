extends SceneTree
# 411zzq stills: a real fight in the COPY; at chosen moments of a plain hit the same picture is drawn with every look (nothing else moves between them)
# args: <out> <speed> <seconds> <team> <round> <max hits> <looks e.g. 0,1,2,3> <sizes e.g. 1 or 0,1,2> [only these targets, e.g. PT-1,WN-3> <most big strikes on the screen then>]
const TEAMS := {
	"fire": ["PL-7", "PL-5", "PL-1", "PL-2", "PL-3", "PL-4"],
	"mix": ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"],
	"look": ["PT-1", "PT-3", "PL-1", "WN-3", "PL-6", "WY-1"],
	"look2": ["WN-3", "PT-1", "PL-7", "PL-6", "PT-3", "PL-1"],
	"mix2": ["PT-2", "WY-1", "HL-3", "PT-5", "SF-2", "PL-3"],
}
const AT := [0.03, 0.06, 0.13, 0.18, 0.24, 0.30]
const LATER := 0.10 # B1: the number of a plain hit comes this much after the hit
const HALF := 170
func who(u: Dictionary, v: Dictionary) -> String:
	for d in [u, v]:
		for k in ["cid", "ch", "char", "pid", "art", "unit"]:
			if d.has(k): return str(d[k]).left(12)
	return " ".join(u.keys()).left(200)
func still() -> void: # time stands still: two pictures, so that places + texts are really the ones of this look
	await process_frame
	await process_frame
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
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://look-%s.json" % k)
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
	var HIT: GDScript = load("res://scripts/ui/afx_hit.gd")
	var out := FileAccess.open("%s/hits.csv" % A[0], FileAccess.WRITE)
	out.store_line("seed,id,at,h,bw,bh,numsize,leanpx,nth,big_live")
	var looks: Array = Array(A[6].split(","))
	var sizes: Array = Array(A[7].split(","))
	var pic := 0
	var seen := {}
	var got := {}
	while view.playing and not view.is_ended and pic < int(A[2]) * 60:
		if seen.size() >= int(A[5]) and seen.values().min() >= AT.size(): break
		await process_frame
		pic += 1
		if view.afx == null: continue
		for f in view.afx.hits.duplicate():
			var a: float = float(f["t"]) - view.AFX.LEAD - float(f["late"])
			if A[6] == "scan": # only a list: which creature is hit when
				if a >= 0.0 and not seen.has(f["seed"]):
					seen[f["seed"]] = 0
					var sv: Variant = app.stage.unit(f["g"], f["to"])
					if sv != null: print("HIT %d %s x%d nth%d live%d" % [pic, who(view.units.get(f["to"], {}), sv), int(f["n"]), int(f["nth"]), view.afx.live.size()])
				continue
			if a < 0.0 or int(f["nth"]) > 0 or int(f["n"]) > 1 or (seen.size() >= int(A[5]) and not seen.has(f["seed"])): continue
			if not seen.has(f["seed"]) and A.size() > 8: # only these creatures, each once, and no big strike on the screen
				var vv: Variant = app.stage.unit(f["g"], f["to"])
				if vv == null or view.afx.live.size() > int(A[9]): continue
				var w := who(view.units.get(f["to"], {}), vv)
				if not w in A[8].split(",") or got.get(w, f["seed"]) != f["seed"]: continue
				got[w] = f["seed"]
			var i: int = int(seen.get(f["seed"], 0))
			if i >= AT.size() or a < AT[i]: continue
			seen[f["seed"]] = i + 1
			var v: Variant = app.stage.unit(f["g"], f["to"])
			if v == null or not is_instance_valid(v["spr"]): continue
			var cam := (v["spr"] as Sprite3D).get_viewport().get_camera_3d()
			var vis: Vector2 = (v["spr"] as Sprite3D).get_viewport().get_visible_rect().size
			var mid: Vector2 = f["mid"]
			var stand: Vector3 = (v["spr"] as Sprite3D).position
			var up := Vector3.UP
			var c := cam.unproject_position((v["home"] as Vector3) + Vector3.RIGHT * mid.x + up * mid.y)
			var s_ := cam.unproject_position(stand + Vector3.RIGHT * mid.x + up * mid.y)
			var e := cam.unproject_position((v["home"] as Vector3) + Vector3.RIGHT * (mid.x + float(f["wide"]) * 0.5) + up * (mid.y + float(f["tall"]) * 0.5))
			var mine: Array = [] if view.nums == null else view.nums.live.filter(func(q): return q["id"] == f["to"] and q["why"] == "hit")
			var ks: int = 0 if mine.is_empty() else int(mine[-1]["k"])
			var tag := "%s/h%06d_%d" % [A[0], int(f["seed"]), i]
			var fk := 0.0
			Engine.time_scale = 0.0
			for lk in looks:
				for red in ([false] if int(lk) == 0 else [false, true]):
					for sz in (["1"] if int(lk) == 0 else sizes):
						HIT.LOOK = int(lk)
						HIT.RED = red
						HIT.STEP = int(sz)
						if int(lk) > 0:
							for q in mine: q["t"] = float(q["t"]) - LATER
						await still()
						var full := grab()
						fk = float(full.get_width()) / vis.x
						var box := Rect2i(Vector2i(c * fk) - Vector2i(HALF, HALF), Vector2i(HALF * 2, HALF * 2))
						full.get_region(box).save_png("%s_%s%s_s%s.png" % [tag, lk, "r" if red else "w", sz])
						if i == 1 and int(sz) == 1: full.save_jpg("%s_%s%s_full.jpg" % [tag, lk, "r" if red else "w"], 0.94)
						if int(lk) > 0:
							for q in mine: q["t"] = float(q["t"]) + LATER
			if i == 1: # without numbers, then without effects: for the measured share + brightness
				if view.nums != null: view.nums.visible = false
				for lk in looks:
					for red in ([false] if int(lk) == 0 else [false, true]):
						HIT.LOOK = int(lk)
						HIT.RED = red
						HIT.STEP = 1
						await still()
						grab().get_region(Rect2i(Vector2i(c * fk) - Vector2i(HALF, HALF), Vector2i(HALF * 2, HALF * 2))).save_png("%s_%s%s_nonum.png" % [tag, lk, "r" if red else "w"])
				view.afx.visible = false
				await still()
				grab().get_region(Rect2i(Vector2i(c * fk) - Vector2i(HALF, HALF), Vector2i(HALF * 2, HALF * 2))).save_png(tag + "_none.png")
				view.afx.visible = true
				if view.nums != null: view.nums.visible = true
			HIT.LOOK = 1
			Engine.time_scale = 1.0
			out.store_line(",".join([f["seed"], who(app.battle.view.units.get(f["to"], {}), v), AT[i], snappedf(a, 0.001), int(2 * fk * (e.x - c.x)), int(2 * fk * (c.y - e.y)), ks, int(fk * (s_.x - c.x)), f["nth"], view.afx.live.size()].map(func(x): return str(x))))
	out.close()
	print("INFO pictures ", pic, " hits saved ", seen.size())
	print("DONE")
	quit()
