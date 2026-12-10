# s342zi measuring probe (scratchpad copy of s342zh_probe flow): style 2 lv2, frames around the fx end
extends SceneTree
const SH := preload("res://scripts/shop.gd")
const STAR_FX := preload("res://scripts/ui/board_star_fx.gd")
var out := ""
var app: Node
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file"]:
		app.set(k, "user://s342zi-%s.json" % k)
	var b0 := {"at": "board", "row": 1.0, "lane": 0.0}
	STAR_FX.style = 2
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var sh: Array = app.P["shop"]
	for i in 3:
		if sh[i] is Dictionary:
			sh[i]["id"] = OS.get_cmdline_user_args()[1]
	app.P["gold"] = 99
	app.do_buy(0, b0)
	app.do_buy(1, {"at": "bench", "i": 1.0})
	app.prep.render()
	await create_timer(1.5).timeout
	app.do_buy_merge(2, b0)
	Engine.time_scale = 0.1
	var fx: Node = null
	while fx == null:
		await process_frame
		for c in app.prep.star_layer.get_children():
			if is_instance_valid(c) and str(c.get("id")) == "b_1_0":
				fx = c
	var o: Vector2 = app.prep.star_layer.get_global_rect().position
	print("ZI star_w=%.2f" % STAR_FX.star_w())
	var k := 0
	var after := 0
	while after < 4:
		await process_frame
		var sr: Label = app.prep.unit_chips.get_node_or_null("Stars_b_1_0")
		var uo: Vector2 = app.prep.unit_chips.get_global_rect().position
		if is_instance_valid(fx):
			var ft: float = float(fx.get("t"))
			if ft > 1.45:
				var cs := ""
				for l in fx.get("stars"):
					cs += " (%.1f,%.1f s%.2f)" % [l.position.x + l.size.x / 2.0, l.position.y + l.size.y / 2.0, l.scale.x]
				print("ZI t=%.3f fx_layer_o=%s chips_o=%s row_pos=%s row_size=%s row_vis=%s stars:%s" % [ft, str(o), str(uo), str(sr.position), str(sr.size), str(sr.visible), cs])
				root.get_texture().get_image().save_png("%s/f%02d_fx.png" % [out, k])
				if ft > 1.46:
					var l0: Label = fx.get("stars")[0]
					var sb := l0.get_theme_stylebox("normal")
					var sb2 := sr.get_theme_stylebox("normal")
					print("ZI2 star0 grect=%s size=%s pivot=%s fxpos=%s | row grect=%s | sb star L%.1f R%.1f T%.1f | sb row L%.1f R%.1f | font star=%s row=%s" % [str(l0.get_global_rect()), str(l0.size), str(l0.pivot_offset), str(fx.position), str(sr.get_global_rect()), sb.get_margin(SIDE_LEFT), sb.get_margin(SIDE_RIGHT), sb.get_margin(SIDE_TOP), sb2.get_margin(SIDE_LEFT), sb2.get_margin(SIDE_RIGHT), str(l0.get_theme_font("font").resource_path), str(sr.get_theme_font("font").resource_path)])
				k += 1
		else:
			print("ZI after%d row_pos=%s row_size=%s row_vis=%s halign=%d" % [after, str(sr.position), str(sr.size), str(sr.visible), sr.horizontal_alignment])
			root.get_texture().get_image().save_png("%s/a%02d.png" % [out, after])
			after += 1
	Engine.time_scale = 1.0
	quit()
