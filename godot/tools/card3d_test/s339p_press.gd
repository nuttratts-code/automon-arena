# s339p: press look (C1) on Reroll / Lock / Fight + red reroll price when gold is short (E1 F2) — shots + button rects.
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s339p_press.gd -- <out dir> <tag>
extends SceneTree
var app: Node

func _shot(out: String, name: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var tag: String = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339p-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
	await create_timer(3.0).timeout
	var p = app.prep
	var rects := {}
	for b in [p.btn_reroll, p.btn_lock, p.btn_fight]:
		var m: Transform2D = b.get_viewport().get_final_transform() * b.get_global_transform()
		var r0: Vector2 = m * Vector2.ZERO
		var r1: Vector2 = m * b.size
		rects[b.name] = [r0.x, r0.y, r1.x, r1.y]
	await _shot(out, "%s_0_normal" % tag)
	for b in [p.btn_reroll, p.btn_lock, p.btn_fight]:
		b.button_down.emit()
	await _shot(out, "%s_1_held" % tag)
	for b in [p.btn_reroll, p.btn_lock, p.btn_fight]:
		b.button_up.emit()
	await _shot(out, "%s_2_released" % tag)
	app.P["gold"] = 0
	app.prep.render()
	await _shot(out, "%s_3_short" % tag)
	print("RECTS ", JSON.stringify(rects), " disabled=", p.btn_reroll.disabled, " cost=", app.S["rerollCost"] if "S" in app else "?", " col=", p.reroll_t.get_theme_color("font_color"))
	quit()
