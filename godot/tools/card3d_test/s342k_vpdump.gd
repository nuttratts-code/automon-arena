# s342k measure: shop card 3 at rest — dump the 2x card viewport (vp) and the 1x one (vp_lo) to compare glyph positions. Measuring only.
extends SceneTree
func _initialize() -> void:
	var out := OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10: await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342k-%s.json" % k)
	app.start_new_run(4242)
	var ctl: Node = app.prep.get_node("ShopCard3D")
	var cell := app.prep.shop_row.get_child(2) as Control
	for i in 30:
		ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.5, 0.55))
		await process_frame
	var c3 := cell.get_node("Card3D")
	var nm := (c3.get("card") as Node).get_node("Card/Name") as Control
	var fo := nm.get_theme_font("font")
	print("FONT ", fo, " ", fo.get_class(), " hint=", fo.get("hinting"), " sub=", fo.get("subpixel_positioning"), " base=", fo.get("base_font"), " has_ov=", nm.has_theme_font_override("font"))
	(c3.get("vp") as SubViewport).get_texture().get_image().save_png(out + "/vp2x.png")
	(c3.get("vp_lo") as SubViewport).get_texture().get_image().save_png(out + "/vp1x.png")
	print("VP ", (c3.get("vp") as SubViewport).size, " LO ", (c3.get("vp_lo") as SubViewport).size, " os ", (c3.get("vp") as SubViewport).oversampling_override, " ", (c3.get("vp_lo") as SubViewport).oversampling_override)
	quit()
