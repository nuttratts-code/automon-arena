# s342zc C1 sample (no source change): bench ★★ star row + shop "UPGRADE" word, now (silver) vs warm white (★★ light colour),
# by overriding the UpStar labels' colour at runtime. <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zc_chip_shot.gd -- <out>
extends SceneTree
const SH := preload("res://scripts/shop.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
const DC := preload("res://scripts/ui/drag_card.gd")
func _walk(n: Node, out: Array) -> void:
	if n.name == "UpStar" and n is Label:
		out.append(n)
	for c in n.get_children():
		_walk(c, out)
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zc-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var st: Dictionary = app.P
	for i in 3:
		if st["shop"][i] is Dictionary:
			st["shop"][i]["id"] = "PT-2"
	SH.put(st, {"at": "bench", "i": 0.0}, {"uid": 100.0, "id": "PT-2", "level": 2.0, "perm": {}, "paid": 9.0})
	SH.put(st, {"at": "bench", "i": 1.0}, {"uid": 101.0, "id": "PT-2", "level": 1.0, "perm": {}, "paid": 3.0})
	SH.put(st, {"at": "bench", "i": 2.0}, {"uid": 102.0, "id": "PT-2", "level": 1.0, "perm": {}, "paid": 3.0})
	app.prep.render()
	await create_timer(1.5).timeout
	root.get_texture().get_image().save_png(out + "/chip_now.png")
	var labs := []
	_walk(app, labs)
	var n := 0
	for l in labs:
		if (l as Label).visible and (l as Label).get_theme_color("font_color") == SC.STAR_SILVER:
			(l as Label).add_theme_color_override("font_color", DC.FX_COL[1])
			n += 1
	print("DIAG upstar silver→warm: ", n, " of ", labs.size())
	for i in 3:
		await process_frame
	root.get_texture().get_image().save_png(out + "/chip_warm.png")
	print("S342ZC_CHIP done")
	quit()
