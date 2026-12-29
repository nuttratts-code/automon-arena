# s339u-detail r4r cont. REAL check (owner A1 · B1 · C2): the tribe line is now built by detail_panel.gd (_tribe_line) —
# same states as the sample probe s339u4r_tribe.gd, but no node moving. EN pass = TH.lang "en" set at run time (as the mock:
# Thai UI + EN tribe names). Extra: HL-5 on the ★2 tab (_switch_vl rebuilds the stat box + skill text).
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4q_check.gd"

const THM := preload("res://scripts/ui/theme.gd")

func _geo_line(n: String) -> void:
	var d: Control = app.prep.dpanel
	var g: Dictionary = d._g
	var items: Array = []
	for ch in d.get_children():
		if ch is Control and (ch.name.begins_with("TribeIcon") or (ch is Label and float((ch as Control).position.y) < float(g["sk_top"]) + 8.0 and float((ch as Control).position.y) > float(g["sk_top"]))):
			items.append("%s@%s" % [ch.name if not (ch is Label) else (ch as Label).text, (ch as Control).position])
	print("S339U4R_REAL %s lang=%s px_s=%.4f box_y=%s skill_y=%s sk_top=%s items=%s" % [n, THM.lang, d.px_s, g["box"].position.y if g.has("box") else -1, (g["skill"] as Control).position.y, g["sk_top"], items])

func _state(n: String, ref: Dictionary) -> void:
	for en in [false, true]:
		THM.lang = "en" if en else "th"
		await _tap(ref); await create_timer(0.8).timeout
		_geo_line(n + ("_EN" if en else "_TH"))
		await _shot(n + ("_real_EN" if en else "_real_TH"))
		if n == "2_hl5" and not en:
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
	app.prep.render(); await create_timer(0.6).timeout
	await _state("1_board1", {"at": "board", "row": 0, "lane": 0})
	await _state("2_hl5", {"at": "board", "row": 1, "lane": 0})
	await _state("3_shop", {"at": "shop", "i": 1})
