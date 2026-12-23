# s339u-detail r4n SAMPLE check: A no white line while dragging · B1 header gem/tribes in equal slots · C tab ★ measure (cause)
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4m_check.gd"

func _mats(n: String) -> void:
	var g: Dictionary = app.stage.groups.get("prep", {})
	var s := ""
	for k in g:
		s += " %s=%s" % [k, "LINE" if (g[k]["spr"] as Sprite3D).material_override != null else "-"]
	print("S339U4N_OL %s dragging=%s drag_from=%s panel=%s%s" % [n, root.gui_is_dragging(), app.prep._drag_from, app.prep.dpanel.visible, s])

var _last := Vector2.ZERO
func _mouse(btn: bool, pressed: bool, p: Vector2, mask: int) -> void:   # motion carries relative (Godot starts a drag after 10 px of summed relative)
	var ev: InputEvent
	if btn:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT; b.pressed = pressed; b.button_mask = mask
		ev = b
	else:
		var m := InputEventMouseMotion.new()
		m.button_mask = mask
		m.relative = p - _last
		ev = m
	(ev as InputEventMouse).position = p
	(ev as InputEventMouse).global_position = p
	_last = p
	root.push_input(ev)
	await process_frame

func _header(n: String) -> void:   # B1: slot width vs every tribe item (TH real names; EN names do not exist yet → test words)
	var d: Control = app.prep.dpanel
	var cw: float = d._cell_w()
	var hw: float = 2.0 * cw + d.CGAP
	var s := ""
	for nm in ["เหล็กกล้า", "เพลิงเผา", "สายฟ้า", "วายุ", "ภูติ", "อสูร", "Steel", "Flame", "Thunder", "Wind", "Spirit", "Fiend", "Lightning"]:
		s += " %s=%.1f" % [nm, 11.0 + d._tw(nm, 8)]
	print("S339U4N_HDR %s px_s=%s table_w=%.1f slot2=%.1f slot3=%.1f items:%s" % [n, d.px_s, hw, hw / 2.0, hw / 3.0, s])
	for ch in d.get_children():
		if ch.name.begins_with("Divider") or ch is ColorRect:
			print("S339U4N_DIV %s screen_x=%s" % [n, ch.get_global_rect().position.x * d.px_s])

func _stars(n: String) -> void:   # C: tab ★ label vs its tab rect (UI + screen px), font metrics
	var d: Control = app.prep.dpanel
	for sl: Label in d.stars_tab:
		var tr: Rect2 = sl.get_meta("tab")
		var tp: Control = sl.get_meta("plate")
		var f: Font = sl.get_theme_font("font")
		var fs: int = sl.get_theme_font_size("font_size")
		var gr := sl.get_global_rect()
		var sc := sl.get_global_transform().get_scale()
		print("S339U4N_INK %s n=%d ink_d=%s src=%s" % [n, sl.text.length(), sl.get_meta("ink_d", null), sl.get_meta("ink_src", "")])
		print("S339U4N_STAR %s n=%d k=%.4f tab=%s plate_g=%s plate_screen=%s lbl_pos=%s lbl_size=%s want_size=%s min_size=%s lbl_screen=[%s %s %s %s] font=%s fallbacks=%d fs=%d asc=%.2f desc=%.2f h=%.2f char=%s" % [
			n, sl.text.length(), sl.scale.x, tr, tp.get_global_rect(), Rect2(tp.get_global_rect().position * d.px_s, tp.get_global_rect().size * d.px_s),
			sl.position, sl.size, tr.size / sl.scale.x, sl.get_minimum_size(),
			gr.position.x * d.px_s, gr.position.y * d.px_s, (gr.position.x + sl.size.x * sc.x) * d.px_s, (gr.position.y + sl.size.y * sc.y) * d.px_s,
			f.get_font_name(), f.fallbacks.size() if f is FontFile else -1, fs, f.get_ascent(fs), f.get_descent(fs), f.get_height(fs), f.get_char_size(0x2605, fs)])

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u1: Dictionary = app.P["board"][0][1]
	u1["id"] = "PL-2"   # 2 tribes: เพลิงเผา + สายฟ้า (owner crop r4l ③)
	app.prep.render(); await create_timer(0.6).timeout
	# B1 + C: 1-tribe unit (board 0,0) and 2-tribe unit (board 0,1)
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.6).timeout
	_header("1_board1"); _stars("1_board1"); _mats("1_board1_open"); await _shot("1_board1")
	# C evidence shots: stars hidden (diff = star + outline + shadow ink) · shadow off (diff = star + outline ink)
	for sl: Label in app.prep.dpanel.stars_tab: sl.visible = false
	await _shot("1_board1_nostar")
	for sl: Label in app.prep.dpanel.stars_tab:
		sl.visible = true
		sl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	await _shot("1_board1_noshadow")
	for sl: Label in app.prep.dpanel.stars_tab: sl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	await _tap({"at": "board", "row": 0, "lane": 1}); await create_timer(0.6).timeout
	_header("2_board2"); _stars("2_board2"); _mats("2_board2_open"); await _shot("2_board2")
	# A: real mouse drag of the picked board unit (panel open, white line on) → no line while dragging
	var c := _cell({"at": "board", "row": 0, "lane": 1})
	var p0 := c.get_global_rect().get_center() * (float(root.size.y) / 480.0)
	print("S339U4N_DRAGFROM ", p0, " cell=", c.get_global_rect())
	await _mouse(true, true, p0, MOUSE_BUTTON_MASK_LEFT)
	for i in 8:
		await _mouse(false, false, p0 + Vector2(-6.0 * (i + 1), -4.0 * (i + 1)), MOUSE_BUTTON_MASK_LEFT)
	await create_timer(0.3).timeout
	_mats("3_dragging"); await _shot("3_dragging")
	await _mouse(true, false, p0, 0)
	await create_timer(0.6).timeout
	_mats("4_dropped"); await _shot("4_dropped")
	# A: drag a bench card while a board unit's panel is open
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.6).timeout
	_mats("5_board_open")
	var cb := _cell({"at": "bench", "i": 0})
	var pb := cb.get_global_rect().get_center() * (float(root.size.y) / 480.0)
	await _mouse(true, true, pb, MOUSE_BUTTON_MASK_LEFT)
	for i in 8:
		await _mouse(false, false, pb + Vector2(-8.0 * (i + 1), -8.0 * (i + 1)), MOUSE_BUTTON_MASK_LEFT)
	await create_timer(0.3).timeout
	_mats("6_bench_dragging"); await _shot("6_bench_dragging")
	await _mouse(true, false, pb, 0)
	await create_timer(0.6).timeout
	_mats("7_dropped")
	# B1 worst case: 2 tribes with the longest TH name (HL-5 เหล็กกล้า + เพลิงเผา)
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 1, "lane": 0}); await create_timer(0.6).timeout
	_header("8_hl5"); await _shot("8_hl5")
