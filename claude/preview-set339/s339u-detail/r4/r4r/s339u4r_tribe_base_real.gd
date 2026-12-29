# s339u-detail r4r cont. 3 REAL check (owner I · A1 · B1 · C1 · D1 · J2 Jb): tribe name baseline on the icon's white bottom,
# skill text down with it, 12 UI gap + divider — built by detail_panel.gd (_tribe_line). Same states as s339u4r_tribe_real.gd
# + 4_wn6 (WN-6 อสูร + ภูติ: icon bottoms ~3 px apart → C1) + 5_pl2 (PL-2 fire + bolt) + 6_hl1 (HL-1, no skill, ★1 + ★2). Prints detail_panel _g["tline"] (screen rows the code computed).
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4q_check.gd"

const THM := preload("res://scripts/ui/theme.gd")

func _geo_line(n: String) -> void:
	var d: Control = app.prep.dpanel
	var g: Dictionary = d._g
	var hs: Array = []
	for ch in d.get_children():
		if ch is Node2D and (ch.name.begins_with("Tribe") or ch.name.begins_with("Divider") or ch.name.begins_with("SkillShift")):
			hs.append("%s@%s" % [ch.name, (ch as Node2D).position.y * d.px_s])
	var dh := d.find_child("DividerHold", false, false) as Node2D
	print("S339U4R_XF %s panel_gxc=%s panel_pos=%s parent=%s parent_gxc=%s canvas=%s final=%s div_gxc=%s" % [n, d.get_global_transform_with_canvas().origin, d.position, d.get_parent().name, (d.get_parent() as CanvasItem).get_global_transform_with_canvas().origin if d.get_parent() is CanvasItem else "-", d.get_canvas_transform(), d.get_viewport().get_final_transform(), dh.get_global_transform_with_canvas().origin if dh else "-"])
	print("S339U4R_BASE %s lang=%s px_s=%.4f prect=%s tline=%s tdrop=%s holders=%s" % [n, THM.lang, d.px_s, d.prect, g.get("tline"), g.get("tdrop"), hs])

func _state(n: String, ref: Dictionary) -> void:
	for en in [false, true]:
		THM.lang = "en" if en else "th"
		await _tap(ref); await create_timer(0.8).timeout
		_geo_line(n + ("_EN" if en else "_TH"))
		await _shot(n + ("_real_EN" if en else "_real_TH"))
		if (n == "2_hl5" or n == "6_hl1") and not en:
			app.prep.card.vl = 2
			app.prep._refresh_card()
			await create_timer(0.8).timeout
			_geo_line(n + "_TH_s2")
			await _shot(n + "_real_TH_s2")
			app.prep.card.vl = 1
		app.prep.dpanel.close()   # next tap builds it fresh
		app.prep.sel = null
		app.prep.card.visible = false
		await create_timer(0.3).timeout
	THM.lang = "th"

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"   # 2 tribes, longest TH name
	var u6: Dictionary = app.P["board"][2][1]
	u6["id"] = "WN-6"   # อสูร + ภูติ (C1: icon white bottoms differ)
	var u7: Dictionary = app.P["board"][2][0]
	u7["id"] = "PL-2"   # เพลิงเผา + สายฟ้า (bolt icon on screen)
	var u8: Dictionary = app.P["board"][0][1]
	u8["id"] = "HL-1"   # no skill: "no skill" label stays centred on the whole box (C2) + ★2 switch path
	app.prep.render(); await create_timer(0.6).timeout
	await _state("1_board1", {"at": "board", "row": 0, "lane": 0})
	await _state("2_hl5", {"at": "board", "row": 1, "lane": 0})
	await _state("3_shop", {"at": "shop", "i": 1})
	await _state("4_wn6", {"at": "board", "row": 2, "lane": 1})
	await _state("5_pl2", {"at": "board", "row": 2, "lane": 0})
	await _state("6_hl1", {"at": "board", "row": 0, "lane": 1})
