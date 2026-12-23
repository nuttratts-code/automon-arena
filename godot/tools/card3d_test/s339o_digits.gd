# s339o: gold value changes digit count (9 → 13, 13 → 9, 95 → 103) — does the value grow into the float?
# per case: shots at 0.03 s (value still old) and 0.30 s (value counted to new) + twin with the float hidden; rects in window px.
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s339o_digits.gd -- <out dir> <tag>
extends SceneTree
var out := ""
var tag := ""
var app: Node
var info := {}

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	tag = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339o-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	app.prep.shop3d.force_at = Vector2(4, 4)
	for c in [[9, 13], [13, 9], [95, 103]]:
		app.P["gold"] = c[0]
		app.prep.render()
		await create_timer(1.5).timeout
		app.P["gold"] = c[1]
		app.prep.render()
		var nm := "%d_%d" % c
		await create_timer(0.03).timeout
		await _pair(nm + "_t0")
		await create_timer(0.27).timeout
		await _pair(nm + "_t1")
		await create_timer(1.2).timeout
	var f := FileAccess.open("%s/%s_digits.json" % [out, tag], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339O digits done")
	quit()

func _rect(c: Control) -> Array:
	var r := c.get_global_rect()
	var m: Transform2D = c.get_viewport().get_final_transform()
	var p0: Vector2 = m * r.position
	var p1: Vector2 = m * r.end
	return [p0.x, p0.y, p1.x - p0.x, p1.y - p0.y]

func _pair(name: String) -> void:
	var gf: Label = app.prep._gf
	var tw: Tween = app.prep._gf_tw
	var gt: Tween = app.prep._gold_tw
	for t in [tw, gt]:
		if t != null and t.is_valid():
			t.pause()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, name])
	info[name] = {"float": _rect(gf), "value": _rect(app.prep.chip_gold), "text": app.prep.chip_gold.text, "ftext": gf.text}
	gf.visible = false
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s_off.png" % [out, tag, name])
	gf.visible = true
	for t in [tw, gt]:
		if t != null and t.is_valid():
			t.play()
