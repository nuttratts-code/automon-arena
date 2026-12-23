# s339r: M3 locked-card look (dark + big padlock) on the flat + 3D shop card, and A1 (button frames dim when off).
# Args: <out dir> <tag>. Windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s339r_m3.gd -- <out> 1600
extends SceneTree
var out := ""
var tag := ""
var app: Node
var ctl: Node
var rects := {}
func _shot(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, n])
	var row: Control = app.prep.shop_row
	var r := {}
	for i in row.get_child_count():
		var c := row.get_child(i) as Control
		var g := c.get_global_rect()
		r["s_%d" % i] = [g.position.x, g.position.y, g.size.x, g.size.y]
	for b in [app.prep.btn_lock, app.prep.btn_reroll]:
		var g: Rect2 = (b as Control).get_global_rect()
		r[str(b.name)] = [g.position.x, g.position.y, g.size.x, g.size.y, (b as BaseButton).disabled]
	r["win"] = [root.size.x, root.size.y, root.get_final_transform().x.x]
	rects[n] = r
func _st(t: String) -> void:
	var ids := []
	for s in app.P["shop"]:
		ids.append("%s%s" % [s.get("id"), "*" if s.get("locked", false) else ""])
	print("S339R ", t, " gold=", app.P["gold"], " shop=", ids, " reroll_off=", app.prep.btn_reroll.disabled, " lock_off=", app.prep.btn_lock.disabled)
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	tag = OS.get_cmdline_user_args()[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339r-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
	await create_timer(1.5).timeout
	_st("0 none"); await _shot("0_none")
	app.do_lock(1); app.do_lock(3); app.prep.render()
	await create_timer(0.8).timeout
	_st("1 lock13"); await _shot("1_lock13")
	var cell := app.prep.shop_row.get_child(1) as Control
	ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * Vector2(0.78, 0.25))
	await create_timer(0.9).timeout
	print("S339R hover1 card3d=", cell.get_node_or_null("Card3D") != null); await _shot("2_hover1")
	ctl.force_at = Vector2(5, 5)
	await create_timer(1.2).timeout
	app.prep._lock_all(); app.prep.render()
	await create_timer(0.8).timeout
	_st("3 alllocked"); await _shot("3_alllocked")
	app.prep._lock_all(); app.P["gold"] = 0; app.prep.render()
	await create_timer(0.8).timeout
	_st("4 gold0"); await _shot("4_gold0")
	var f := FileAccess.open("%s/%s_rects.json" % [out, tag], FileAccess.WRITE)
	f.store_string(JSON.stringify(rects))
	f.close()
	print("S339R DONE")
	quit()
