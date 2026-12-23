# Set 342: prints the real shop card boxes (Card, ClipMask, Pic, Frame, Body rect, glyphs, name, price) of shop cell 0, in card units.
# Run: <godot> --path godot --resolution 1600x900 -s res://tools/card3d_test/card_dump.gd
extends SceneTree
func _initialize() -> void:
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var sc: Control = app.prep.shop_row.get_child(0).get_node("ShopCard")
	print("DUMP ShopCard size ", sc.size, " scale ", sc.get_global_transform_with_canvas().get_scale())
	for p in ["Card", "Card/Shadow", "Card/ClipMask", "Card/ClipMask/Body", "Card/ClipMask/Pic", "Card/Frame", "Card/Glyph", "Card/Glyph2", "Card/Name", "Card/Coin", "Card/Price", "Card/Chips"]:
		var n := sc.get_node(p) as Control
		print("DUMP ", p, " pos ", n.position, " size ", n.size)
	var b = sc.get_node("Card/ClipMask/Body")
	print("DUMP body frame_rect ", b.frame_rect(), " margin ", b.margin_px, " cs ", b.corner_scale)
	var pic = sc.get_node("Card/ClipMask/Pic")
	print("DUMP pic_rect ", pic.pic_rect(), " tex ", pic.texture.get_size() if pic.texture else null)
	var nm := sc.get_node("Card/Name") as Label
	print("DUMP name fs ", nm.get_theme_font_size("font_size"), " font ", nm.get_theme_font("font").resource_path, " text ", nm.text)
	quit()
