# s342x check: REAL mouse drag (press → motion → release through Input) of an own board unit, released on the reroll
# button, the lock button, a shop card, an empty dock slot and just below the shop → every release must sell AND spawn
# the pixel break-up (sell_fx layer 120). Also: shop cards stay still during the sell drag (no allowed hover card).
# Run windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342x_drag.gd -- <out>
extends SceneTree
var out := ""
var app: Node
var prep: Node

func _win(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

func _mouse_btn(p: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.position = _win(p)
	e.global_position = e.position
	Input.warp_mouse(e.position)
	Input.parse_input_event(e)

func _mouse_move(a: Vector2, p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = _win(p)
	e.global_position = e.position
	e.relative = _win(p) - _win(a)
	Input.warp_mouse(e.position)
	Input.parse_input_event(e)

func _fx_count() -> int:
	var n := 0
	for c in root.get_children():
		if c is CanvasLayer and (c as CanvasLayer).layer == 120:
			n += 1
	return n

func _shot(n: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _allowed_shop_cards() -> String: # shop row cards whose Card3D may hover (allow) / lifted (hover > 0)
	for n in root.find_children("*", "", true, false):
		if n.get("force_sell") != null and n.get("row") != null:
			var on: Dictionary = n.get("_on")
			var al := 0
			var hv := 0
			for cell in on:
				if is_instance_valid(cell) and cell.get_parent() == n.get("row"):
					al += 1 if on[cell].get("allow") else 0
					hv += 1 if float(on[cell].get("hover")) > 0.0 else 0
			return "allow=%d hover=%d" % [al, hv]
	return "no shop3d"

func _drag(name: String, to: Vector2) -> void:
	var src: Control = prep.cells["b_1_0"]
	var a: Vector2 = src.get_global_rect().get_center()
	_mouse_btn(a, true)
	await process_frame
	var p := a
	for i in 24:
		var q := a.lerp(to, float(i + 1) / 24.0)
		_mouse_move(p, q)
		p = q
		await process_frame
	for i in 12:
		_mouse_move(p, p)
		await process_frame
	print("S342X ", name, " dragging=", root.gui_is_dragging(), " drag_sell=", prep._drag_sell, " shop_cards_allowed=", _allowed_shop_cards())
	await _shot("x_%s_hold" % name)
	var gold0: float = float(app.P["gold"])
	var fx0 := _fx_count()
	_mouse_btn(p, false)
	await process_frame
	await process_frame
	var sold: bool = prep.unit_at({"at": "board", "row": 1.0, "lane": 0.0}) == null
	print("S342X ", name, " sold=", sold, " gold+", float(app.P["gold"]) - gold0, " fx=", _fx_count() - fx0)
	await create_timer(0.09).timeout
	await _shot("x_%s_fx" % name)
	await create_timer(0.6).timeout

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342x-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	prep = app.prep
	app.P["gold"] = 99
	var zone: Rect2 = prep.shop_zone().get_global_rect()
	var targets := {
		"reroll": prep.btn_reroll.get_global_rect().get_center(),
		"lock": prep.btn_lock.get_global_rect().get_center(),
		"card": Vector2.ZERO, # filled per round (a shop card still there)
		"empty_slot": Vector2.ZERO,
		"below_shop": Vector2(zone.get_center().x + 120, zone.end.y + 45),
	}
	for name in ["reroll", "lock", "card", "empty_slot", "below_shop"]:
		var free_i := -1
		for i in 5:
			if prep.shop_id({"at": "shop", "i": float(i)}) != null:
				free_i = i
				break
		app.P["gold"] = 99
		app.do_buy(free_i, {"at": "board", "row": 1.0, "lane": 0.0})
		prep.render()
		await create_timer(0.5).timeout
		var to: Vector2 = targets[name]
		if name == "card":
			for i in 5:
				if prep.shop_id({"at": "shop", "i": float(i)}) != null:
					to = prep.cells["s_%d" % i].get_global_rect().get_center()
					break
		elif name == "empty_slot":
			for i in 5:
				if prep.shop_id({"at": "shop", "i": float(i)}) == null:
					to = prep.cells["s_%d" % i].get_global_rect().get_center()
					break
		await _drag(name, to)
	quit()
