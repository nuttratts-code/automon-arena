# s339t: whole-shop lock button that holds its state (owner A1 B2 C2) — REAL mouse clicks.
# Args: <out dir> <tag>. Windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s339t_lock.gd -- <out> 1600
extends SceneTree
var out := ""
var tag := ""
var app: Node
var ctl: Node
var info := {}
var HV := Vector2(0.78, 0.25) # mouse spot on the hovered card (arg 3: "low" = near the chips, where the tilt light is strongest)
func _shot(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, n])
	var r := {}
	var row: Control = app.prep.shop_row
	for i in row.get_child_count():
		var g := (row.get_child(i) as Control).get_global_rect()
		r["s_%d" % i] = [g.position.x, g.position.y, g.size.x, g.size.y]
	for b in [app.prep.btn_lock, app.prep.btn_reroll]:
		var g: Rect2 = (b as Control).get_global_rect()
		r[str(b.name)] = [g.position.x, g.position.y, g.size.x, g.size.y, (b as BaseButton).disabled]
	var lt := app.prep.btn_lock.get_node_or_null("LockText") as Label
	r["lock_text"] = lt.text if lt != null else ""
	r["win"] = [root.size.x, root.size.y, root.get_final_transform().x.x]
	info[n] = r
func _st(t: String) -> void:
	var ids := []
	for s in app.P["shop"]:
		ids.append("%s%s" % [s.get("id"), "*" if s.get("locked", false) else ""])
	var lt := app.prep.btn_lock.get_node_or_null("LockText") as Label
	print("S339T ", t, " gold=", app.P["gold"], " shop=", ids, " on=", app.prep.lock_on(), " text=", lt.text if lt else "", " card=", app.prep.card.visible, " reroll_off=", app.prep.btn_reroll.disabled)
func _click(b: Control) -> void:
	var c: Vector2 = root.get_final_transform() * b.get_global_rect().get_center()
	var m := InputEventMouseMotion.new(); m.position = c; m.global_position = c
	Input.parse_input_event(m)
	await process_frame
	await process_frame
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = c; e.global_position = c
		Input.parse_input_event(e)
		for i in 3:
			await process_frame
	ctl.force_at = Vector2(5, 5) # no 3D card left over from the mouse
	await create_timer(0.5).timeout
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
		app.set(k, "user://s339t-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
	await create_timer(1.5).timeout
	var row: Control = app.prep.shop_row
	_st("0 none"); await _shot("0_none")
	await _click(app.prep.btn_lock)
	_st("1 lock pressed"); await _shot("1_locked")
	await _click(row.get_child(1)) # a tap opens the card as usual (no pick mode)
	print("S339T card open=", app.prep.card.visible)
	app.prep.card.visible = false; app.prep.sel = null; app.prep.render()
	app.do_buy(1, null)
	_st("2 bought 1"); await _shot("2_bought")
	await _click(app.prep.btn_reroll)
	_st("3 reroll"); await _shot("3_reroll")
	await _click(app.prep.btn_reroll)
	_st("3b reroll again")
	await _click(app.prep.btn_lock)
	_st("4 unlock pressed"); await _shot("4_unlocked")
	await _click(app.prep.btn_reroll)
	_st("5 reroll"); await _shot("5_reroll")
	await _click(app.prep.btn_lock)
	_st("6 lock again"); await _shot("6_lock_again")
	var f := FileAccess.open("%s/%s_info.json" % [out, tag], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339T DONE")
	quit()
