# set 342b scratch (not for commit): screen-px rects of every Control under still ShopCard vs the Card3D copy, pointer at card centre
extends SceneTree
func _scr_still(n: Control, p: Vector2) -> Vector2:
	return root.get_final_transform() * (n.get_global_transform_with_canvas() * p)
func _initialize() -> void:
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342b-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var cell: Control = app.prep.shop_row.get_child(0)
	var sc: Control = cell.get_node("ShopCard")
	var ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * 0.5)
	await create_timer(1.2).timeout
	var c3: Control = cell.get_node("Card3D")
	var vc: Control = c3.card
	var vp: SubViewport = c3.vp
	var plane: Vector2 = c3.size + Vector2(10, 10) * 2.0
	print("CMP final ", root.get_final_transform(), " cell scr ", _scr_still(cell, Vector2.ZERO), " c3 size ", c3.size, " sc size ", sc.size, " vp ", vp.size, " ct ", vp.canvas_transform, " os ", vp.oversampling_override, " tilt ", c3.tilt, " hover ", c3.hover)
	print("CMP sc theme ", sc.theme, " vc theme ", vc.theme, " sc.Card scale ", sc.get_node("Card").scale, " vc.Card scale ", vc.get_node("Card").scale, " sc.Card pos ", sc.get_node("Card").position, " vc.Card pos ", vc.get_node("Card").position, " sizes ", sc.get_node("Card").size, vc.get_node("Card").size)
	for n in sc.find_children("*", "Control", true, false):
		var path := sc.get_path_to(n)
		var m := vc.get_node_or_null(path) as Control
		if m == null:
			print("CMP missing ", path)
			continue
		var a := _scr_still(n, Vector2.ZERO)
		# copy: vp canvas px → card3d local (plane starts at -PAD) → screen
		var vpx: Vector2 = m.get_global_transform_with_canvas() * Vector2.ZERO
		var loc: Vector2 = vpx * plane / Vector2(vp.size) - Vector2(10, 10)
		var b := _scr_still(c3, loc)
		var ms := ""
		if n is Label:
			ms = " fs %d/%d minh %.2f/%.2f" % [n.get_theme_font_size("font_size"), m.get_theme_font_size("font_size"), n.get_combined_minimum_size().y, m.get_combined_minimum_size().y]
		print("CMP %-28s still (%.2f,%.2f) copy (%.2f,%.2f) d (%.2f,%.2f) lsz %s/%s lpos %s/%s%s" % [path, a.x, a.y, b.x, b.y, b.x - a.x, b.y - a.y, n.size, m.size, n.position, m.position, ms])
	quit()
