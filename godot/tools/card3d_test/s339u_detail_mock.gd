# s339u (detail) MOCK ONLY (owner A1 B1 C2 D2): the unit card shown as a fixed battle-style panel on the empty right side.
# Game files are NOT changed: this probe moves the open card and swaps its plate at run time, then takes shots.
# Args: <out dir> <tag>. Windowed: <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s339u_detail_mock.gd -- <out> 1600
extends SceneTree
var out := ""
var tag := ""
var app: Node
var ctl: Node
var info := {}
var plate: Control
var tgt := Rect2()
const OWN_COL := Color(0.30, 0.56, 0.95)

func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, n])
	var c: Control = app.prep.card
	var g := c.get_global_rect()
	print("S339U shot ", n, " card=", [g.position.x, g.position.y, g.size.x, g.size.y], " fight_top=", app.prep.btn_fight.get_global_rect().position.y)
	info[n] = {"card": [g.position.x, g.position.y, g.size.x, g.size.y], "vis": c.visible, "win": [root.size.x, root.size.y, root.get_final_transform().x.x]}

func _click_at(c: Vector2) -> void:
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
	ctl.force_at = Vector2(5, 5)
	await create_timer(0.5).timeout

func _click(b: Control) -> void:
	await _click_at(root.get_final_transform() * b.get_global_rect().get_center())

func _rect(n: Control) -> Array:
	var g := n.get_global_rect()
	return [g.position.x, g.position.y, g.size.x, g.size.y]

# every visible Control on the right half between the shop frame and the Fight button (to find the book / skull row)
func _scan(n: Node, top: float, bot: float, W: float, acc: Array) -> void:
	for ch in n.get_children():
		if ch is Control and (ch as Control).is_visible_in_tree():
			var g := (ch as Control).get_global_rect()
			if g.size.x > 2 and g.size.y > 2 and g.size.y < 120 and g.position.x > W * 0.55 and g.position.y >= top - 1 and g.end.y <= bot + 1:
				var t := ""
				if ch is Label: t = (ch as Label).text
				acc.append([str(ch.get_path()).get_file(), ch.get_class(), t, g.position.x, g.position.y, g.end.x, g.end.y])
		_scan(ch, top, bot, W, acc)

static func _cut(r: Rect2, k: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(r.position.x + k, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - k),
		Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y), Vector2(r.position.x, r.position.y + k)])

# battle_team.gd _card299 recipe, P6 palette (owner pick): fill #16283a 0.84 top-lit · 1 px light edge #e6dcc0 0.45 · dark outer line · own L mark
func _draw_plate() -> void:
	if not app.prep.card.visible:
		return
	var r := Rect2(Vector2.ZERO, plate.size)
	var p := _cut(r, 5.0)
	var fill := Color(Color("#16283a"), 0.84)
	var cols := PackedColorArray()
	for q in p:
		var t := clampf(q.y / maxf(1.0, r.size.y), 0.0, 1.0)
		cols.append(Color(fill.lightened(0.16 * (1.0 - t)).darkened(0.18 * t), fill.a))
	plate.draw_polygon(p, cols)
	var po := _cut(r.grow(1.0), 6.0)
	plate.draw_polyline(po + PackedVector2Array([po[0]]), Color(0.05, 0.05, 0.06, 0.85), 1.0)
	plate.draw_polyline(p + PackedVector2Array([p[0]]), Color(Color("#e6dcc0"), 0.45), 1.0)
	var k := 5.0
	var m := PackedVector2Array([Vector2(1.0, r.end.y - 1.0), Vector2(1.0, k + 0.5), Vector2(k + 0.5, 1.0), Vector2(r.end.x - 1.0, 1.0)])
	plate.draw_polyline(m, Color(OWN_COL.lightened(0.1), 0.95), 2.0)

# the mock placement: card moved to the fixed spot, its own plate made see-through, the battle plate drawn under it
func _to_panel() -> void:
	var c: Control = app.prep.card
	for i in 3:
		await process_frame
	var st := (c.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
	st.bg_color = Color(0, 0, 0, 0); st.border_color = Color(0, 0, 0, 0); st.shadow_size = 0
	c.add_theme_stylebox_override("panel", st)
	c.custom_minimum_size = Vector2(tgt.size.x, 0)
	c.reset_size()
	for i in 3:
		await process_frame
	c.reset_size()
	var h := c.get_combined_minimum_size().y
	c.size = Vector2(tgt.size.x, h)
	# B1: top under the HUD button row; panel centred in the free band between that row and the Fight button (equal gaps)
	var band_top: float = tgt.position.y
	var band_bot: float = app.prep.btn_fight.get_global_rect().position.y
	c.global_position = Vector2(tgt.position.x, band_top + maxf(0.0, (band_bot - band_top - h) / 2.0))
	print("S339U h=", h, " band=", [band_top, band_bot], " gap=", (band_bot - band_top - h) / 2.0)
	plate.global_position = c.global_position
	plate.size = c.size
	plate.queue_redraw()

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
		app.set(k, "user://s339u-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	app.P["gold"] = 30
	app.P["rn"]["free"] = 0
	app.prep.render()
	await create_timer(1.5).timeout
	var W: float = app.prep.size.x
	var dock: Control = app.prep.dock
	var fight: Control = app.prep.btn_fight
	var acc := []
	_scan(app, dock.get_global_rect().end.y, fight.get_global_rect().position.y, W, acc)
	info["dock"] = _rect(dock); info["top_hold"] = _rect(app.prep.top_hold); info["fight"] = _rect(fight)
	info["scan"] = acc
	for a in acc:
		print("S339U scan ", a)
	print("S339U dock=", _rect(dock), " top=", _rect(app.prep.top_hold), " fight=", _rect(fight), " prep=", app.prep.size)
	# book / skull row = the lowest scanned item that sits in the top third of the gap
	var row_bot := dock.get_global_rect().end.y
	var row_top := INF
	for a in acc:
		if float(a[4]) < dock.get_global_rect().end.y + 120.0:
			row_bot = maxf(row_bot, float(a[6])); row_top = minf(row_top, float(a[4]))
	var gap: float = float(app.prep.shop_row.get_theme_constant("separation")) # same gap as between the shop cards
	var right: float = dock.get_global_rect().end.x # right edge = the shop frame's right edge (owner B1)
	var args := OS.get_cmdline_user_args()
	var w := float(args[2]) if args.size() > 2 else 330.0
	tgt = Rect2(right - w, row_bot, w, 0)
	info["tgt"] = [tgt.position.x, tgt.position.y, w, gap, row_top, row_bot]
	print("S339U tgt=", info["tgt"])
	var row: Control = app.prep.shop_row
	# before: the card as the game places it today
	await _click(row.get_child(1))
	await _shot("0_before_shop")
	plate = Control.new()
	plate.name = "S339UPlate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	app.prep.add_child(plate)
	app.prep.move_child(plate, app.prep.card.get_index())
	plate.draw.connect(_draw_plate)
	await _to_panel()
	await _shot("1_after_shop")
	# an owned unit: buy slot 0 to the bench, tap it
	app.prep.card.visible = false; app.prep.sel = null; plate.queue_redraw(); app.prep.render()
	app.do_buy(0, null)
	for i in 5:
		await process_frame
	var bc: Control = null
	for k in app.prep.cells:
		var cell: Control = app.prep.cells[k]
		if cell.is_visible_in_tree() and cell.ref["at"] == "bench" and app.prep.has_thing(cell.ref):
			bc = cell
			break
	if bc != null:
		await _click(bc)
		await _shot("2_before_bench")
		await _to_panel()
		await _shot("3_after_bench")
	else:
		print("S339U no bench cell")
	# bench full (5), mouse away: do the resting hand cards reach the panel?
	app.P["gold"] = 99
	for i in 4:
		if app.P["shop"][i + 1].get("id") != null:
			app.do_buy(i + 1, null)
	for i in 5:
		await process_frame
	await _click_at(root.get_final_transform() * Vector2(600, 60)) # far from the hand (shop strip right)
	app.prep.card.visible = false; app.prep.sel = null; app.prep.render()
	var mv := InputEventMouseMotion.new(); mv.position = Vector2(5, 5); mv.global_position = Vector2(5, 5)
	Input.parse_input_event(mv)
	await create_timer(0.8).timeout
	var hand := []
	for k in app.prep.cells:
		var cell: Control = app.prep.cells[k]
		if cell.is_visible_in_tree() and cell.ref["at"] == "bench" and app.prep.has_thing(cell.ref):
			hand.append(_rect(cell))
	print("S339U bench5 ", hand, " panel_bottom=", tgt.position.y + 204.0 + 6.85, " panel_left=", tgt.position.x)
	app.prep.card.vl = 1
	app.prep.card.fill({"c": app.cm["PL-1"], "level": 1, "perm": {}, "paid": 0, "shop": true, "locked": false, "gold": 30, "buy_merge_ok": false}, app.cm)
	app.prep.card.visible = true
	await _to_panel()
	await _shot("5_bench5")
	# worst case: the tallest card (PT-6) in the same spot
	app.prep.card.vl = 1
	app.prep.card.fill({"c": app.cm["PT-6"], "level": 1, "perm": {}, "paid": 0, "shop": true, "locked": false, "gold": 30, "buy_merge_ok": false}, app.cm)
	app.prep.card.visible = true
	await _to_panel()
	await _shot("4_tallest_PT6")
	# every character, shop card + owned card, Lv1..3: panel height at this width
	var c: Control = app.prep.card
	var hs := []
	for id in ([] if true else app.cm):
		for shop in [true, false]:
			for lv in [1, 2, 3]:
				c.vl = lv
				var ctx := {"c": app.cm[id], "level": lv, "perm": {}, "paid": 3, "shop": shop, "locked": false, "gold": 30, "buy_merge_ok": false, "merge_ok": false, "rb": null}
				c.fill(ctx, app.cm)
				c.custom_minimum_size = Vector2(w, 0)
				for i in 2:
					await process_frame
				c.reset_size()
				hs.append([c.get_combined_minimum_size().y, id, shop, lv])
	hs.sort_custom(func(a, b): return a[0] > b[0])
	if hs.size() > 0: print("S339U tallest ", hs.slice(0, 6), " median ", hs[hs.size() / 2])
	var over := {}
	var hist := {}
	for x in hs:
		hist[x[0]] = hist.get(x[0], 0) + 1
		if x[0] > 217.0: over[x[1]] = x[0]
	print("S339U hist ", hist, " total ", hs.size())
	print("S339U over217 ", over)
	var f := FileAccess.open("%s/%s_info.json" % [out, tag], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339U DONE")
	quit()
