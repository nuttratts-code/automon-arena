# s342zc: style 3 orb only, dense frames (every 0.03 s) for the owner zoom strip — copy of s342zb_fly_shot.gd
# bench), the 3rd copy bought from the shop (buy-merge), frames over the fly + the light after. Run windowed:
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zb_fly_shot.gd -- <out> <id>
extends SceneTree
const MFLY := preload("res://scripts/ui/merge_fly_fx.gd")
const TIMES := [0.0, 0.03, 0.06, 0.09, 0.12, 0.15, 0.18, 0.21, 0.24, 0.27, 0.3, 0.38]
var out := ""
var app: Node
func _shot(n: String) -> void:
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var uid: String = a[1] if a.size() > 1 else "PT-2"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zc-%s.json" % k)
	var board := {"at": "board", "row": 1.0, "lane": 0.0}
	var bench := {"at": "bench", "i": 0.0}
	for st in [3]:
		for case in ["board", "bench"]:
			app.start_new_run(4242)
			for i in 10:
				await process_frame
			var sh: Array = app.P["shop"]
			for i in 3:
				if sh[i] is Dictionary:
					sh[i]["id"] = uid
			app.P["gold"] = 99
			var tgt: Dictionary = board if case == "board" else bench
			var other: Dictionary = bench if case == "board" else board
			app.do_buy(0, tgt)
			app.do_buy(1, other)
			app.prep.render()
			await create_timer(1.5).timeout # summon light over + positions saved
			var r: Variant = app.do_buy_merge(2, tgt)
			print("DIAG bm=", r, " gold=", app.P["gold"], " bench0=", app.P["bench"][0], " shop2=", app.P["shop"][2])
			app.prep.render()
			var ft := 0.0 # fly time as merge_fly_fx counts it (dt capped at 1/30)
			var t0 := Time.get_ticks_msec()
			for k in TIMES.size():
				while true: # at least one frame per shot, every frame counted
					var m := Time.get_ticks_msec()
					await process_frame
					ft += minf((Time.get_ticks_msec() - m) / 1000.0, 1.0 / 30.0)
					if ft >= TIMES[k]:
						break
				if k == 0 and app.prep._fly_layer != null:
					for f in app.prep._fly_layer.get_children():
						print("DIAG fly from=", f._from, " to=", f._to, " wait=", f._wait)
				_shot("s%d_%s_f%d" % [st, case, k])
				print("DIAG t ", k, " ", snappedf(ft, 0.01))
			print("DIAG frames wall ", Time.get_ticks_msec() - t0)
			print("DIAG style ", st, " ", case, " lv=", app.prep.unit_at(tgt).get("level") if app.prep.unit_at(tgt) != null else "none")
	print("S342ZC_ORB done")
	quit()
