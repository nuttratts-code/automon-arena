# s342zj PROBE (sample only, measuring): style-2 Lv2 stars on PL-7 — star group centre vs feet / chip-row centre / head, per frame.
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zj_bounce.gd -- <out> [id]
extends SceneTree
const SH := preload("res://scripts/shop.gd")
const ST3D := preload("res://scripts/ui/stage3d.gd")
var out := ""
var app: Node

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var id: String = a[1] if a.size() > 1 else "PL-7"
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zj-%s.json" % k)
	app.start_new_run(4242)
	for i in 30:
		await process_frame
	app.prep._cheat_two_rows()
	if id != "PL-7":
		for x in SH.all_units(app.P):
			x["u"]["id"] = id
		app.P["shop"][0]["id"] = id
		app.prep.render()
	for i in 90:
		await process_frame
	var o: Vector2 = app.prep.board_grid.get_global_rect().position
	var feet: Vector2 = app.stage.on_screen(ST3D.slot_pos(0, 0, 0))
	var v: Variant = app.stage.unit("prep", "b_0_0")
	var s3: Sprite3D = v.get("spr")
	print("ZJ sprite flip_h=%s centered=%s offset=%s aabb=%s drawn=%s" % [s3.flip_h, s3.centered, s3.offset, s3.get_aabb(), app.prep._drawn_rect(s3)])
	root.get_texture().get_image().save_png("%s/f_before.png" % out)
	Engine.time_scale = 0.2
	app.do_buy_merge(0, {"at": "board", "row": 0.0, "lane": 0.0})
	var key := "b_0_0"
	var fx: Node = null
	var guard := 0
	while fx == null and guard < 3000:
		await process_frame
		guard += 1
		for c in app.prep.star_layer.get_children():
			if is_instance_valid(c) and not c.is_queued_for_deletion() and str(c.get("id")) == key:
				fx = c
	print("ZJ feet=%s head=%s burst=%s" % [feet, fx.get("head") + o, fx.get("burst") + o])
	var marks := [0.45, 0.6, 0.8, 1.0, 1.15, 1.25, 1.35, 1.5]
	var mi := 0
	while mi < marks.size():
		await process_frame
		if not is_instance_valid(fx):
			break
		var ft: float = float(fx.get("t"))
		if ft >= marks[mi]:
			var cs := []
			for l in fx.get("stars"):
				var lb := l as Label
				cs.append((lb.get_global_transform() * (lb.size / 2.0)).x)
			var sr := app.prep.unit_chips.get_node_or_null("Stars_" + key) as Control
			var rowc: float = (sr.get_global_transform() * (sr.size / 2.0)).x if sr != null else -1.0
			var gc: float = (cs[0] + cs[cs.size() - 1]) / 2.0
			print("ZJ t=%.2f stars_x=%s group_c=%.1f  row_c=%.1f feet=%.1f head=%.1f  | group-row=%.1f group-feet=%.1f" % [ft, str(cs.map(func(x): return snappedf(x, 0.1))), gc, rowc, feet.x, (fx.get("head") + o).x, gc - rowc, gc - feet.x])
			root.get_texture().get_image().save_png("%s/f_t%03d.png" % [out, int(marks[mi] * 100.0)])
			mi += 1
	Engine.time_scale = 1.0
	for i in 30:
		await process_frame
	root.get_texture().get_image().save_png("%s/f_after.png" % out)
	quit()
