# s339u-detail r4p SAMPLE test (owner pick C1): card names "crisp on whole pixels" vs r4o. Test only — no game file changes.
# Each card Name label gets a copy (original hidden): same text / size / colours / outline, font = a copy of
# IBM Plex Sans Thai SemiBold with subpixel positioning OFF + full hinting; copy sits in a Node2D holder
#   C1a = holder at the label's own place · C1b = holder moved so the label origin lands on a whole screen px.
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4o_check.gd"

var _cps: Array = []

func _c1font(f: Font) -> Font:
	var fv := f as FontVariation
	var base: FontFile = (fv.base_font if fv else f) as FontFile
	var d: FontFile = base.duplicate()
	d.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	d.hinting = TextServer.HINTING_NORMAL
	var n := FontVariation.new()
	n.base_font = d
	if fv:
		n.opentype_features = fv.opentype_features
		n.spacing_top = fv.spacing_top
		n.spacing_bottom = fv.spacing_bottom
	return n

func _c1(snap: bool) -> void:
	for c in _cps:
		var h: Node2D = c[0]
		var l: Label = c[1]
		var base: Vector2 = (l.position + Vector2(0.5, 0.5)).floor() if l.get_viewport().gui_snap_controls_to_pixels else l.position
		h.position = base
		if snap:
			var m: Transform2D = SC.px_xform(h)
			var o := m.origin
			h.position = base + (o.round() - o) / m.get_scale()
		var m2: Transform2D = SC.px_xform(h)
		print("S339U4P_NAME %s snap=%s text=%s fs=%d px_origin=%s px_scale=%s" % [l.get_path(), snap, l.text, l.get_theme_font_size("font_size"), m2.origin, m2.get_scale()])

func _make() -> void:
	for l: Label in root.find_children("Name", "Label", true, false):
		if l.get_parent() == null or l.get_parent().name != "Card" or not l.is_visible_in_tree():
			continue
		var h := Node2D.new()
		h.name = "S339U4P_Hold"
		l.get_parent().add_child(h)
		var c := Label.new()
		c.text = l.text
		c.size = l.size
		c.vertical_alignment = l.vertical_alignment
		c.horizontal_alignment = l.horizontal_alignment
		c.add_theme_font_override("font", _c1font(l.get_theme_font("font")))
		c.add_theme_font_size_override("font_size", l.get_theme_font_size("font_size"))
		for k in ["font_color", "font_outline_color", "font_shadow_color"]:
			c.add_theme_color_override(k, l.get_theme_color(k))
		c.add_theme_constant_override("outline_size", l.get_theme_constant("outline_size"))
		c.add_theme_constant_override("shadow_offset_y", l.get_theme_constant("shadow_offset_y"))
		h.add_child(c)
		l.self_modulate.a = 0.0
		_cps.append([h, l])

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 1, "lane": 0}); await create_timer(0.6).timeout
	await _shot("n0_r4o")
	_make(); _c1(false); await create_timer(0.4).timeout
	await _shot("n1_C1a")
	_c1(true); await create_timer(0.4).timeout
	await _shot("n2_C1b")
