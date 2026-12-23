# s342zo probe (sample only, measuring — owner A1 B1, 8 Dec): ONE PL-7 copy (no duplicate sway) so the 4-chip / 7-chip 3D
# cards rest flat → screen chip gaps (zo_measure.py) + B3 zoom; D1 = the same frame drawn by the 3D card vs the still card
# (window far layer); hover + drag frames with SIMULATED input only (shop3d.force_at + Input.parse_input_event, the real
# mouse is never moved), then the resting card again (zn_map.py: 0 px differ = back to 1:1).
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s342zo_probe.gd -- <out dir> <tag>
extends SceneTree
const SC := preload("res://scripts/ui/shop_card.gd")
const PREP := preload("res://scripts/ui/prep.gd")
var out := ""
var tag := ""
var app: Node
var s3: Node
var ptr := Vector2.ZERO # simulated pointer, screen px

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
		app.set(k, "user://s342zo-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var sh: Array = app.P["shop"]
	var ids := []
	for i in sh.size():
		if sh[i] is Dictionary:
			if i == 0:
				sh[i]["id"] = "PL-7"
			elif String(sh[i]["id"]) == "PL-7":
				sh[i]["id"] = "PT-2"
			ids.append(sh[i]["id"])
	print("S342ZO shop ", ids)
	app.P["gold"] = 99
	app.prep.render()
	s3 = app.prep.shop3d
	s3.force_at = Vector2(4, 4) # pointer off every card
	await create_timer(4.0).timeout
	await _shot("a_shop4")
	await _still("a_shop4")
	PREP.chip_test = true
	app.prep.render()
	await create_timer(2.5).timeout
	await _shot("b_shop7")
	PREP.chip_test = false
	app.do_buy(0, {"at": "bench", "i": 0.0})
	app.prep.render()
	await create_timer(3.0).timeout
	await _shot("c_bench4")
	await _still("c_bench4")
	PREP.chip_test = true
	app.prep.render()
	await create_timer(2.5).timeout
	await _shot("d_bench7")
	PREP.chip_test = false
	app.prep.render()
	await create_timer(2.5).timeout
	# ---- hover (shop s_1, then the bench PL-7 card): pointer spots in canvas units, frames at fixed times
	for nm in ["s_1", "n_0"]:
		var cell := _cell(nm)
		var r := _canvas_rect(cell)
		var spots := [r.position + r.size * Vector2(0.5, 0.5), r.position + r.size * Vector2(0.15, 0.2), r.position + r.size * Vector2(0.85, 0.8)]
		var fi := 0
		for sp in spots:
			s3.force_at = sp
			for t in [0.05, 0.15, 0.35, 0.9]:
				await _wait_until(t, t > 0.05)
				await _crop("h_%s_%02d" % [nm, fi], r, sp)
				fi += 1
		s3.force_at = Vector2(4, 4)
		for t in [0.05, 0.15, 0.35, 0.9, 2.0]:
			await _wait_until(t, t > 0.05)
			await _crop("h_%s_%02d" % [nm, fi], r, Vector2(-1, -1))
			fi += 1
	await create_timer(1.0).timeout
	await _shot("e_after_hover")
	# ---- drag the bench PL-7 card: up over the board (creature form), stop, back over the bench, drop on its own slot
	var bc := _cell("n_0")
	var br := _canvas_rect(bc)
	var ft := root.get_final_transform()
	var p0: Vector2 = ft * (br.position + br.size * Vector2(0.5, 0.45))
	var board_pt: Vector2 = ft * _canvas_rect(app.prep.cells["b_1_1"] as Control).get_center()
	var dc_t := 0
	ptr = p0
	s3.force_at = ft.affine_inverse() * ptr
	await create_timer(0.6).timeout
	_btn(true)
	await process_frame
	var path := [] # [target screen px, frames, shots at these step indices]
	path.append([p0 + Vector2(0, -60), 12])
	path.append([board_pt, 30])
	path.append([board_pt, 30]) # stop over the board
	path.append([p0 + Vector2(0, -40), 30])
	path.append([p0 + Vector2(0, -40), 30]) # stop over the bench (card form, eases flat)
	path.append([p0, 10])
	path.append([p0, 6])
	for seg in path:
		var to: Vector2 = seg[0]
		var n: int = seg[1]
		var from := ptr
		for i in n:
			_move(from.lerp(to, float(i + 1) / float(n)))
			await process_frame
			if i == n - 1 or i == (n >> 1):
				await _crop_screen("g_%02d" % dc_t)
				dc_t += 1
	_btn(false)
	for t in [0.05, 0.2, 0.5, 1.0]:
		await create_timer(t).timeout
		await _crop_screen("g_%02d" % dc_t)
		dc_t += 1
	s3.force_at = Vector2(4, 4)
	await create_timer(2.5).timeout
	await _shot("f_after_drag")
	print("S342ZO bench after drag ", app.P["bench"][0] != null, " board ", app.P["board"])
	print("S342ZO done")
	quit()

var _t0 := 0.0
func _wait_until(t: float, keep: bool) -> void: # frames at fixed times since the pointer moved to this spot
	if not keep:
		_t0 = Time.get_ticks_msec() / 1000.0
	var left := _t0 + t - Time.get_ticks_msec() / 1000.0
	if left > 0.0:
		await create_timer(left).timeout
	else:
		await process_frame

func _btn(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.position = ptr
	e.global_position = ptr
	Input.parse_input_event(e)

func _move(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.relative = p - ptr
	e.position = p
	e.global_position = p
	ptr = p
	Input.parse_input_event(e)
	s3.force_at = root.get_final_transform().affine_inverse() * p
	var dc = app.prep.get("_dc")
	if dc != null and is_instance_valid(dc): # its card/creature switch reads the real mouse → give it the simulated spot
		var inz := false
		for z in dc.get("_zones"):
			var zc := z as Control
			if zc != null and zc.is_visible_in_tree() and zc.get_global_rect().has_point(s3.force_at):
				inz = true
		dc.set("force_want", 0.0 if inz else 1.0)

func _cell(nm: String) -> Control:
	for c in root.find_children(nm, "Control", true, false):
		if c.get_node_or_null("ShopCard") != null:
			return c as Control
	return null

func _canvas_rect(c: Control) -> Rect2:
	return c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)

func _crop(nm: String, r: Rect2, sp: Vector2) -> void: # card area ±35 % on screen + the pointer spot
	await process_frame
	var ft := root.get_final_transform()
	var rr: Rect2 = ft * r.grow_individual(r.size.x * 0.35, r.size.y * 0.35, r.size.x * 0.35, r.size.y * 0.2)
	var img := root.get_texture().get_image()
	var ri := Rect2i(rr).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	img.get_region(ri).save_png("%s/%s_%s.png" % [out, tag, nm])
	var p: Vector2 = (ft * sp - Vector2(ri.position)) if sp.x >= 0.0 else Vector2(-1, -1)
	print("S342ZO crop %s ptr %d %d" % [nm, roundi(p.x), roundi(p.y)])

func _crop_screen(nm: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png("%s/%s_%s.png" % [out, tag, nm])
	var dc = app.prep.get("_dc")
	print("S342ZO drag %s ptr %d %d dragging %s want %s" % [nm, roundi(ptr.x), roundi(ptr.y), root.gui_is_dragging(), dc.get("_want") if dc != null and is_instance_valid(dc) else "-"])

# D1: the same frame drawn by the still cards (3D cards hidden, shop3d paused), then back
func _still(name: String) -> void:
	s3.set_process(false)
	var on: Dictionary = s3.get("_on")
	for cell in on.keys():
		(on[cell] as Control).visible = false
		var cn := (cell as Control).get_node_or_null("ShopCard") as Control
		if cn != null:
			cn.modulate.a = 1.0
	for i in 3:
		await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s_still.png" % [out, tag, name])
	var wins := []
	for cell in on.keys():
		var cn := (cell as Control).get_node_or_null("ShopCard") as Control
		var cm := cn.get_node_or_null("Card/ClipMask") as Control if cn != null else null
		if cm != null:
			var m: Transform2D = SC.px_xform(cm)
			var cr: Transform2D = SC.px_xform(cell as Control)
			wins.append({"cell": String((cell as Node).name), "win": [m.origin.x, m.origin.y, cm.size.x * m.x.x, cm.size.y * m.y.y],
				"card": [cr.origin.x, cr.origin.y, (cell as Control).size.x * cr.x.x, (cell as Control).size.y * cr.y.y]})
	var f := FileAccess.open("%s/%s_%s_still.json" % [out, tag, name], FileAccess.WRITE)
	f.store_string(JSON.stringify(wins))
	f.close()
	for cell in on.keys():
		(on[cell] as Control).visible = true
		(on[cell] as Control).set_meta("wake", 3)
	s3.set_process(true)
	await create_timer(1.5).timeout
	print("S342ZO still %s windows=%d" % [name, wins.size()])

func _rect(chip: Control) -> Array:
	var m: Transform2D = SC.px_xform(chip)
	return [m.origin.x, m.origin.y, chip.size.x * m.x.x, chip.size.y * m.y.y]

func _rows(box: Node) -> Dictionary:
	var rows := {}
	for h in box.get_children():
		if h is Node2D and h.has_meta("ri") and (h as Node2D).get_child_count() > 0:
			var ri := str(int(h.get_meta("ri")))
			if not rows.has(ri):
				rows[ri] = []
			rows[ri].append(_rect(h.get_child(0) as Control))
	return rows

func _shot(name: String) -> void: # = s342zn_probe._shot (card_lo groups: chip rects in vp_lo texels + where texel 0 lands)
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png("%s/%s_%s.png" % [out, tag, name])
	var groups := []
	var k3 := 0
	for c3 in root.get_tree().get_nodes_in_group(&"card3d"):
		if not (c3 is Control) or not (c3 as Control).is_visible_in_tree() or c3.get("card_lo") == null:
			continue
		var lo := c3.get("card_lo") as Control
		var box3 := lo.get_node_or_null("Card/Chips") as Control
		var fn := "%s_%s_c3_%d.png" % [tag, name, k3]
		(c3.get("vp_lo") as SubViewport).get_texture().get_image().save_png("%s/%s" % [out, fn])
		var c3c := c3 as Control
		var cm: Dictionary = (c3.get_script() as Script).get_script_constant_map()
		var plane: Vector2 = c3c.size + Vector2(cm["PAD"], cm["PAD"]) * 2.0
		var shown: Vector2 = plane * (1.0 + float(cm["MARGIN"]) * 2.0)
		var vx: Transform2D = SC.px_xform(c3.get("view") as Control)
		var pl: Vector2i = (c3.get("vp_lo") as SubViewport).size
		var vw := c3.get("view") as Control
		var mat := vw.material as ShaderMaterial
		var t0: Vector2 = vx * ((shown - plane) * 0.5 - _vv(mat.get_shader_parameter("snap_shift")))
		var lt: Transform2D = (c3.get("vp_lo") as SubViewport).canvas_transform
		var per := Vector2(vx.x.x / lt.x.x, vx.y.y / lt.y.y)
		var sx: Transform2D = c3c.get_viewport().get_final_transform() * c3.call("_drawn_xform", vw)
		groups.append({"kind": "card_lo", "name": str(c3.get_path()), "rows": _rows(box3) if box3 != null else {}, "img": fn, "tex0": [t0.x, t0.y], "px_per_texel": [per.x, per.y], "tilt_mix": c3.get("vp_mult"),
			"q": [sx.origin.x, sx.origin.y], "k": [sx.x.x, sx.y.y], "rot": [sx.x.y, sx.y.x], "ss": _v(mat.get_shader_parameter("snap_shift")),
			"plane": [plane.x, plane.y], "shown": [shown.x, shown.y], "pl": [pl.x, pl.y], "lo_origin": [lt.origin.x, lt.origin.y], "lo_scale": [lt.x.x, lt.y.y],
			"hi_mix": mat.get_shader_parameter("hi_mix"), "all_lo": mat.get_shader_parameter("all_lo"), "use_bg": mat.get_shader_parameter("use_bg"),
			"fade": mat.get_shader_parameter("fade"), "rot_xy": [mat.get_shader_parameter("rot_x"), mat.get_shader_parameter("rot_y")], "vscale": [vw.scale.x, vw.scale.y]})
		k3 += 1
	var f := FileAccess.open("%s/%s_%s.json" % [out, tag, name], FileAccess.WRITE)
	f.store_string(JSON.stringify({"size": [img.get_width(), img.get_height()], "groups": groups}))
	f.close()
	print("S342ZO shot %s %dx%d groups=%d" % [name, img.get_width(), img.get_height(), groups.size()])

func _v(x) -> Array:
	var v: Vector2 = x if x is Vector2 else Vector2.ZERO
	return [v.x, v.y]

func _vv(x) -> Vector2:
	return x if x is Vector2 else Vector2.ZERO
