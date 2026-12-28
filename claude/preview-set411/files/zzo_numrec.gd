extends SceneTree
# read-only look at the main sample: one real fight by the normal game path, every picture 1/60 s (--fixed-fps 60).
# args: <out> <speed> <seconds> <fire|bolt|mix> <first picture to save> <how many>
const TEAMS := {
	"fire": ["PL-7", "PL-5", "PL-1", "PL-2", "PL-3", "PL-4"],
	"bolt": ["SF-7", "SF-8", "SF-1", "SF-2", "SF-3", "SF-4"],
	"mix": ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"],
}

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(A[0])
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://num-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids: Array = TEAMS[A[3]]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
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
	var out := FileAccess.open("%s/nums.csv" % A[0], FileAccess.WRITE)
	out.store_line("pic,time_ms,node,to,why,text,big,slot,t,alpha,x,y,w,h")
	var first := int(A[4])
	var many := int(A[5])
	var pic := 0
	var shots := {}
	while view.playing and not view.is_ended and pic < int(A[2]) * 60:
		await process_frame
		if view.nums != null and is_instance_valid(view.nums):
			for f in view.nums.live:
				var n: Control = f["n"]
				if not is_instance_valid(n): continue
				var r: Rect2 = n.get_viewport().get_final_transform() * n.get_global_rect()
				out.store_line(",".join([pic, snappedf(view.time_ms if "time_ms" in view else 0.0, 0.1), n.get_instance_id(), f["id"], f["why"], n.text, f.get("px", f.get("k", 0)), f.get("slot", 0), snappedf(f["t"], 0.001), snappedf(n.modulate.a, 0.01), snappedf(r.position.x, 0.1), snappedf(r.position.y, 0.1), snappedf(r.size.x, 0.1), snappedf(r.size.y, 0.1)].map(func(v): return str(v))))
		var tag := ""
		if view.nums != null and is_instance_valid(view.nums) and many > 0:
			var per := {}
			for f in view.nums.live:
				if float(f["t"]) < 0.0: continue
				per[f["id"]] = int(per.get(f["id"], 0)) + 1
				var a := float(f["t"])
				if int(f.get("k", 0)) == 5 and (a < 0.02 or absf(a - 0.2) < 0.009 or absf(a - 0.6) < 0.009): tag = "big"
				elif str(f["why"]).begins_with("+") and absf(a - 0.2) < 0.009 and tag == "": tag = "buff"
			for id in per: if int(per[id]) >= 3 and tag == "": tag = "pile"
		if tag != "" and int(shots.get(tag, 0)) < 14 and (tag != "pile" or pic % 9 == 0):
			shots[tag] = int(shots.get(tag, 0)) + 1
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/%s_%05d.jpg" % [A[0], tag, pic], 0.92)
		if pic >= first and pic < first + many:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/p%05d.jpg" % [A[0], pic], 0.92)
		pic += 1
	out.close()
	print("INFO pictures ", pic, " ended ", view.is_ended)
	print("DONE")
	quit()
