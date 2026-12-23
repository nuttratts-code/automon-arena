# s339s: lock pick mode (owner A1 B2 C1 D1 E1 F1 G1) — REAL mouse clicks on the lock button + shop cards.
# Args: <out dir> <tag>. Windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s339s_pick.gd -- <out> 1600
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
	print("S339S ", t, " gold=", app.P["gold"], " shop=", ids, " pick=", app.prep.lock_pick, " text=", lt.text if lt else "", " card=", app.prep.card.visible, " reroll_off=", app.prep.btn_reroll.disabled)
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
	if OS.get_cmdline_user_args().size() > 2 and OS.get_cmdline_user_args()[2] == "low":
		HV = Vector2(0.3, 0.85)
		tag += "low"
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
		app.set(k, "user://s339s-%s.json" % k)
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
	_st("1 pick on"); await _shot("1_pick")
	await _click(row.get_child(1)); await _click(row.get_child(3))
	_st("2 tapped 1+3"); await _shot("2_pick13")
	await _click(row.get_child(3))
	_st("2b tap 3 again (unlock)")
	await _click(row.get_child(3))
	_st("2c tap 3 again (lock)")
	await _click(app.prep.btn_lock)
	_st("3 done"); await _shot("3_done")
	await _click(row.get_child(0)) # outside pick mode a tap opens the card (no lock button on it, B2)
	var lb: Node = app.prep.card.find_child("CardLock", true, false)
	print("S339S card open=", app.prep.card.visible, " CardLock=", lb != null)
	await _shot("3b_cardopen")
	app.prep.card.visible = false; app.prep.sel = null; app.prep.render()
	app.do_buy(1, null)
	_st("4 bought 1")
	await _click(app.prep.btn_reroll)
	_st("5 reroll"); await _shot("5_reroll")
	# G1 evidence: hover the locked card 3 — chip light on (old) vs off (new) vs an unlocked card
	var cell := row.get_child(3) as Control
	ctl.force_at = cell.get_global_transform_with_canvas() * (cell.size * HV)
	await create_timer(0.9).timeout
	var c3: Node = cell.get_node_or_null("Card3D")
	print("S339S hover3 card3d=", c3 != null)
	await _shot("6_hover3_new")
	var c2 := row.get_child(2) as Control
	ctl.force_at = c2.get_global_transform_with_canvas() * (c2.size * HV)
	await create_timer(0.9).timeout
	await _shot("7_hover2_unlocked")
	ctl.force_at = Vector2(5, 5)
	await create_timer(0.9).timeout
	await _click(app.prep.btn_lock)
	_st("8 pick again"); await _shot("8_pick_again")
	await _click(app.prep.btn_fight)
	_st("9 fight pressed")
	var f := FileAccess.open("%s/%s_info.json" % [out, tag], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339S DONE")
	quit()
