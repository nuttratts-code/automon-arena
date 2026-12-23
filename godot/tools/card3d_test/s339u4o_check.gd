# s339u-detail r4o SAMPLE check: tab ★ without shadow · tribe icons (glyphol, card box, mipmaps) · header tribes only (E1)
# · panel top + content moved down by the gem badge rise (A1, badge itself = PIL mock) · card name / price white (D2)
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4n_check.gd"

func _geo(n: String) -> void:
	var d: Control = app.prep.dpanel
	var pm: Transform2D = SC.px_xform(d)
	var c: Dictionary = d._g["c"]
	print("S339U4O_GEO %s px_s=%s panel_ui=%s panel_px_origin=%s panel_px_scale=%s badge=%s top=%s rar=%s gem=%s card_sz=%s sk_top=%s sk_bot=%s" % [
		n, d.px_s, d.prect, pm.origin, pm.get_scale(), d._badge(), d._top, SC.RAR_FILE.get(str(c["rarity"]), "mute"),
		d.RAR_GEM.get(str(c["rarity"]), "mute"), d.card_sz, d._g.get("sk_top"), d._g.get("sk_bot")])
	for ch in d.get_children():
		if ch.name.begins_with("TribeIcon") or ch.name.begins_with("Divider"):
			var t: Transform2D = SC.px_xform(ch)
			print("S339U4O_PART %s %s px_origin=%s px_size=%s" % [n, ch.name, t.origin, (ch as Control).size * t.get_scale()])
	for sl: Label in d.stars_tab:
		print("S339U4O_STAR %s n=%d shadow=%s" % [n, sl.text.length(), sl.get_theme_color("font_shadow_color")])

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u1: Dictionary = app.P["board"][0][1]
	u1["id"] = "PL-2"   # 2 tribes
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"   # 2 tribes, longest TH name
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.6).timeout
	_geo("1_board1"); await _shot("1_board1")
	await _tap({"at": "board", "row": 0, "lane": 1}); await create_timer(0.6).timeout
	_geo("2_pl2"); await _shot("2_pl2")
	await _tap({"at": "board", "row": 1, "lane": 0}); await create_timer(0.6).timeout
	_geo("3_hl5"); await _shot("3_hl5")
	app.prep.card.visible = false; await create_timer(0.6).timeout
	await _shot("5_closed")   # arena behind the panel (badge mock background)
	await _tap({"at": "shop", "i": 1}); await create_timer(0.6).timeout
	_geo("4_shop"); await _shot("4_shop")
