# s342l check (owner, 6 Dec): every shop card — still vs landed 1x picture (hi_mix 0) vs 2x picture (hi_mix 1). Measuring only.
extends SceneTree
const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342l-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var ctl: Node = app.prep.get_node("ShopCard3D")
	var ft := root.get_final_transform()
	var ids := ["HL-1", "HL-2", "PL-1", "PT-1", "SF-1", "WN-1", "WY-1"]
	var n: int = app.prep.shop_row.get_child_count()
	for ci in n:
		var cell := app.prep.shop_row.get_child(ci) as Control
		var sc := cell.get_node_or_null("ShopCard") as Control
		if sc == null or (sc.get("last_fill") as Array).is_empty():
			continue
		var lf: Array = (sc.get("last_fill") as Array).duplicate()
		var cd: Dictionary = (lf[0] as Dictionary).duplicate()
		if ci < ids.size():
			cd["id"] = ids[ci]
		sc.call("fill", cd, lf[1], lf[2], lf[3], lf[4])
		ctl.force_at = Vector2(5, 5)
		for i in 30:
			await process_frame
		root.get_texture().get_image().save_png("%s/c%d_rest.png" % [out, ci])
		for i in 60:
			ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.5, 0.55))
			await process_frame
		ctl.force_at = Vector2(5, 5)
		for i in 40:
			await process_frame
		var c3 := cell.get_node_or_null("Card3D")
		print("CELL %d id=%s rect=%s c3=%s" % [ci, cd.get("id"), ft * cell.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, cell.size), c3 != null])
		if c3 == null:
			continue
		c3.set_process(false)
		var mb: ShaderMaterial = (c3.get("view") as Control).material
		for hv in [0.0, 1.0]:
			mb.set_shader_parameter("hi_mix", hv)
			for i in 3:
				await process_frame
			root.get_texture().get_image().save_png("%s/c%d_hm%d.png" % [out, ci, int(hv)])
		c3.set_process(true)
	quit()
