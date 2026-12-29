extends SceneTree
# 411zzp check: real fights by the normal game path. Every burn / shock put on must show one jump at the marks, first picture big.
# args: <out> <speed> <seconds> <fire|bolt|mix> <crops to save> [round] ; run with --fixed-fps 60
const TEAMS := {
	"fire": ["PL-7", "PL-5", "PL-1", "PL-2", "PL-3", "PL-4"],
	"bolt": ["SF-7", "SF-8", "SF-1", "SF-2", "SF-3", "SF-4"],
	"mix": ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"],
}
var tb: Control
var view: Node

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://zzp-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids: Array = TEAMS[A[3]]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = float(A[5]) if A.size() > 5 else 12.0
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
	view = app.battle.view
	tb = view.team_board
	var crops := int(A[4])
	var pic := 0
	var idx := 0
	var put := 0
	var seen := 0
	var big := 0
	var late := 0
	var covered := 0
	var cover := []
	var cur := {}       # mark -> the entry on screen
	var watch := {}     # mark -> pictures left to save
	var tag := {}
	var saved := {}
	var wait := {}      # mark -> puts not seen yet
	while view.playing and not view.is_ended and pic < int(A[2]) * 60:
		await process_frame
		while idx < int(view.idx):
			var e: Dictionary = view.events[idx]
			idx += 1
			if (e["k"] == "burn" or e["k"] == "shock") and view.units.has(int(e["to"])):
				put += 1
				var key := "%d:%s" % [int(e["to"]), e["k"]]
				wait[key] = int(wait.get(key, 0)) + 1
		for uid in view.units:
			var v: Dictionary = view.units[uid]
			for kd in ["burn", "shock"]:
				var q: Array = v.get("jump_" + kd, [])
				var key := "%d:%s" % [int(uid), kd]
				if q.is_empty() or float(q[0]["t"]) < 0.0: continue
				if cur.has(key) and is_same(cur[key], q[0]): continue
				cur[key] = q[0]
				seen += 1
				if float(q[0]["t"]) < 0.06: big += 1
				var c := _covered(v, kd)
				cover.append(c)
				if c > 0.3: covered += 1
				var kind := "%s_%s_lane%d_%s" % [kd, "own" if int(v["side"]) == 0 else "foe", int(v["lane"]), "first" if absf(float(q[0]["total"]) - _amount(uid, kd)) < 0.01 else "more"]
				if crops > 0 and int(saved.get(kind, 0)) < 2 and not watch.has(key) and _rect(v, kd, 20.0).size.x > 0.0:
					saved[kind] = int(saved.get(kind, 0)) + 1
					crops -= 1
					watch[key] = 0
					tag[key] = "%s_%d" % [kind, pic]
		if not watch.is_empty():
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			for key in watch.keys():
				var n := int(watch[key])
				if n in [0, 1, 4, 5, 8, 14]:
					var v: Variant = view.units.get(int(key.split(":")[0]))
					if v != null:
						var r := _rect(v, key.split(":")[1], 20.0)
						var c := Vector2i(r.get_center())
						var w := Rect2i(c - Vector2i(150, 110), Vector2i(300, 220)).intersection(Rect2i(Vector2i.ZERO, im.get_size()))
						im.get_region(w).save_png("%s/%s_n%02d.png" % [A[0], tag[key], n])
				watch[key] = n + 1
				if n >= 14: watch.erase(key)
		pic += 1
	cover.sort()
	print("INFO zzp %s x%s r%s: put on %d, jumps seen %d, first picture big %d, covered > 30 %% by a number %d, pictures %d, ended %s" % [A[3], A[1], A[5] if A.size() > 5 else "12", put, seen, big, covered, pic, view.is_ended])
	print("DONE")
	quit()

func _amount(uid: int, kd: String) -> float:   # what the newest put-on event added
	for i in range(int(view.idx) - 1, -1, -1):
		var e: Dictionary = view.events[i]
		if e["k"] == kd and int(e["to"]) == uid: return float(e["amount"])
	return 0.0

# where _marks_of draws it, in px of the window (same sums as battle_team.gd)
func _rect(v: Dictionary, kd: String, px: float) -> Rect2:
	var box: Variant = tb._body407(int(v["uid"]))
	if box == null: return Rect2()
	var num: Array = tb._row1(v).filter(func(q: Array) -> bool: return tb.MK_COL.has(q[0]))
	var i := -1
	for j in num.size(): if num[j][0] == kd: i = j
	if i < 0: return Rect2()
	var top := 0 if tb._effects(v).is_empty() else 1
	var line: float = tb._px407(24.0)
	var end: float = box.position.y + line * (num.size() + top) - tb._px407(2.0)
	var y0: float = box.position.y - maxf(0.0, end + tb._px407(1.0) - float(tb._tagtop.get(int(v["uid"]), 1.0e9)))
	var cy: float = y0 + tb._px407(11.0) + line * (i + top)
	var own := int(v["side"]) == 0
	var tw: float = load("res://scripts/ui/theme.gd").font("mono").get_string_size(String(num[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x if ResourceLoader.exists("res://scripts/ui/theme.gd") else 16.0
	var half: float = tb._px407(px * 0.5)
	var x: float = box.position.x if own else box.end.x
	var r := Rect2(x - tb._px407(px + 2.0), cy - half, tb._px407(px + 2.0) + tw, half * 2.0) if own else Rect2(x - tw, cy - half, tb._px407(px + 2.0) + tw, half * 2.0)
	return root.get_final_transform() * (tb.get_global_transform_with_canvas() * r)

func _covered(v: Dictionary, kd: String) -> float:   # share of the mark behind damage numbers
	if view.nums == null or not is_instance_valid(view.nums): return 0.0
	var r := _rect(v, kd, 20.0)
	if r.size.x <= 0.0: return 0.0
	var best := 0.0
	for f in view.nums.live:
		if not is_instance_valid(f["n"]) or float(f["t"]) < 0.0: continue
		var o := r.intersection(root.get_final_transform() * (f["n"] as Control).get_global_rect())
		best = maxf(best, o.get_area() / r.get_area())
	return best
