# s342zg PROBE (measuring only, owner: "where did the merge effect go?"): which merge effects fire after the s342zf rule
# (merge result goes to the board). Cases: bench target / board target buy-merge, bench → bench drag-merge.
# Logs fly orbs, summon lights (style 3 = summon, 2 = merge) and bench-card merge lights over time + shots.
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zg_probe.gd -- <out> <id>
extends SceneTree
const SUMMON := preload("res://scripts/ui/summon_fx.gd")
var out := ""
var app: Node

func _shot(n: String) -> void:
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _cardfx(n: Node) -> int:
	var k := 1 if n.has_meta("merge_card_fx") else 0
	for c in n.get_children():
		k += _cardfx(c)
	return k

func _state(tag: String) -> void:
	var fly := 0
	if app.prep._fly_layer != null and is_instance_valid(app.prep._fly_layer):
		fly = app.prep._fly_layer.get_child_count()
	var sm := []
	for n in SUMMON._live:
		if is_instance_valid(n):
			sm.append(int(n.st))
	print("ZG %s fly=%d summon_styles=%s cardfx=%d wait=%s" % [tag, fly, str(sm), _cardfx(app.prep), str(app.prep._merge_wait.keys())])

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var id: String = a[1] if a.size() > 1 else "PT-2"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zg-%s.json" % k)
	var b0 := {"at": "board", "row": 1.0, "lane": 0.0}
	var n0 := {"at": "bench", "i": 0.0}
	var n1 := {"at": "bench", "i": 1.0}
	for case in ["benchtarget_buy", "boardtarget_buy", "bench_drag"]:
		app.start_new_run(4242)
		for i in 10:
			await process_frame
		var sh: Array = app.P["shop"]
		for i in 3:
			if sh[i] is Dictionary:
				sh[i]["id"] = id
		app.P["gold"] = 99
		var r: Variant
		if case == "benchtarget_buy":
			app.do_buy(0, n0)
			app.do_buy(1, n1)
		elif case == "boardtarget_buy":
			app.do_buy(0, b0)
			app.do_buy(1, n1)
		else:
			app.do_buy(0, n0)
			app.do_buy(1, n1)
			app.do_buy(2, {"at": "bench", "i": 2.0})
		app.prep.render()
		await create_timer(1.5).timeout
		_state(case + " before")
		if case == "benchtarget_buy":
			r = app.do_buy_merge(2, n0)
		elif case == "boardtarget_buy":
			r = app.do_buy_merge(2, b0)
		else:
			r = app.do_move(n1, n0)
		print("ZG %s result ref=%s" % [case, str(r.get("ref") if r is Dictionary else r)])
		var seen := {}
		var cf_seen := false
		var fly_max := 0
		var rf: Dictionary = r.get("ref") if r is Dictionary else {}
		var key := "x" if rf.get("at") == "xslot" else "b_%d_%d" % [int(rf.get("row", 0)), int(rf.get("lane", 0))]
		var last_vis: Variant = "?"
		for f in 150: # ~5 s at 30 fps: every frame, log each effect when it STARTS
			if f > 0:
				await process_frame
			for n in SUMMON._live:
				if is_instance_valid(n) and not seen.has(n.get_instance_id()):
					seen[n.get_instance_id()] = true
					print("ZG %s frame %d START summon style %d" % [case, f, int(n.st)])
			var cf := _cardfx(app.prep) > 0
			if cf and not cf_seen:
				print("ZG %s frame %d START bench-card merge light" % [case, f])
			cf_seen = cf
			var fl: int = app.prep._fly_layer.get_child_count() if app.prep._fly_layer != null and is_instance_valid(app.prep._fly_layer) else 0
			if fl != fly_max:
				print("ZG %s frame %d fly nodes %d" % [case, f, fl])
				fly_max = fl
			var v: Variant = app.stage.unit("prep", key)
			var ch: Variant = app.prep.unit_chips.get_node_or_null("Chips_" + key)
			var vis: Variant = [v["spr"].visible, v["shadow"].visible, ch.visible if ch != null else null] if v is Dictionary and is_instance_valid(v["spr"]) else null
			if str(vis) != str(last_vis):
				print("ZG %s frame %d target [sprite, shadow, chips] visible %s" % [case, f, str(vis)])
				last_vis = vis
			if f in [3, 10, 17, 24, 32]:
				_shot("%s_f%d" % [case, f])
	print("S342ZG done")
	quit()
