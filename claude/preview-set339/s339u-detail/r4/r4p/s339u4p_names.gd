# s339u-detail r4p SAMPLE test v2 (owner pick C1, test method C1 + jump check D1, 9 Dec): card names "crisp on whole pixels" vs r4o.
# Test only — no game file changes. v1 made Label copies in Node2D holders: the shop showed no change (resting 3D cards
# have their viewports frozen: shop_card3d set_live(false) = UPDATE_DISABLED) and the copies sat 2–3 px low.
# v2 changes the REAL Name labels in place (font override only; C1b also nudges position) and wakes every Card3D
# so vp + vp_lo render again. Per state it dumps vp (2x, hover/tilt picture) + vp_lo (1x, resting picture)
# of every 3D card and logs each Name's px rect in both → the sheet script measures the hover "jump".
#   n0 = r4o (unhinted, 1/4 px — set 342k G1) · n1 = C1a (subpixel OFF + hinting NORMAL, same place) · n2 = C1b (C1a + label origin on a whole px)
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4o_check.gd"

var _labels: Array = []
var _orig := {}
var _c1b: Array = []

func _c1font(f: Font) -> Font:
	var fv := f as FontVariation
	var base: FontFile = (fv.base_font if fv else f) as FontFile
	var d: FontFile = base.duplicate()
	d.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	d.hinting = TextServer.HINTING_NORMAL
	if fv:
		var n := fv.duplicate() as FontVariation
		n.base_font = d
		return n
	return d

func _collect() -> void:
	_labels.clear()
	for l: Label in root.find_children("Name", "Label", true, false):
		if l.get_parent() == null or l.get_parent().name != "Card" or not l.is_inside_tree():
			continue
		_labels.append(l)
		if not _orig.has(l):
			_orig[l] = [l.position, l.get_theme_font("font")]

func _wake() -> void:
	for c3 in app.prep.find_children("Card3D", "", true, false):
		c3.set_meta("wake", 3)
		c3.set_meta("live", true)
		c3.set_live(true)
	for i in 6:
		await process_frame

func _apply(mode: String) -> void:
	for l: Label in _labels:
		var o: Array = _orig[l]
		l.position = o[0]
		if mode == "n0":
			l.add_theme_font_override("font", o[1])
			continue
		l.add_theme_font_override("font", _c1font(o[1]))
		if mode == "n2": # Controls are floored to whole UI units (gui_snap_controls_to_pixels) → a sub-unit nudge on the Label is lost;
			# card3d reads Card/Name every frame, so the real label stays (invisible) and an exact duplicate of it goes into a
			# Node2D holder (not snapped) at the same place; the holder takes the nudge
			var m: Transform2D = SC.px_xform(l)
			var p := m.origin
			var par := l.get_parent()
			var h := Node2D.new()
			h.name = "S339U4P_Hold"
			par.add_child(h)
			par.move_child(h, l.get_index() + 1)
			var c := l.duplicate() as Label
			c.name = "NameC1b"
			h.add_child(c)
			c.set_anchors_preset(Control.PRESET_TOP_LEFT)
			c.position = o[0]
			c.size = l.size
			h.position = (p.round() - p) / m.get_scale()
			l.self_modulate.a = 0.0
			_c1b.append(c)
	await _wake()

func _dump(state: String) -> void:
	for c3 in app.prep.find_children("Card3D", "", true, false):
		var cell := c3.get_parent() as Control
		var key := "%s_%s" % [cell.get_parent().name, cell.name]
		for pair in [["hi", c3.get("vp"), c3.get("card")], ["lo", c3.get("vp_lo"), c3.get("card_lo")]]:
			var vp := pair[1] as SubViewport
			var nm := (pair[2] as Node).get_node_or_null("Card/S339U4P_Hold/NameC1b") as Label
			if nm == null: nm = (pair[2] as Node).get_node("Card/Name") as Label
			var m: Transform2D = SC.px_xform(nm)
			vp.get_texture().get_image().save_png("%s/%s_%s_%s_%s.png" % [out, tag, state, key, pair[0]])
			print("S339U4P_VP %s %s %s text=%s px_origin=%s px_scale=%s size=%s vp=%s" % [state, key, pair[0], nm.text, m.origin, m.get_scale(), nm.size, vp.size])

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 1, "lane": 0}); await create_timer(0.6).timeout
	_collect()
	for st in [["n0", "n0_r4o"], ["n1", "n1_C1a"], ["n2", "n2_C1b"]]:
		await _apply(st[0])
		await create_timer(0.4).timeout
		await _shot(st[1])
		await _dump(st[0])
		for l: Label in (_c1b if st[0] == "n2" else _labels):
			var m: Transform2D = SC.px_xform(l)
			print("S339U4P_NAME %s %s text=%s px_origin=%s px_scale=%s" % [st[0], l.get_path(), l.text, m.origin, m.get_scale()])
