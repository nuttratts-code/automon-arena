# s339u-detail r4k SAMPLE check (9 Dec): the real game screen (main.tscn) with the new detail_panel.gd — taps through
# prep.tapped() like a player: shop · bench · board unit with runes + perm · ★★ tab · WN-8 Lv2 · no-skill · tap away.
# Args: <out dir> <tag> check
extends "res://tools/card3d_test/s339u3_panel.gd"
const RR := preload("res://scripts/runrunes.gd")

func _cell(ref: Dictionary) -> Control:
	for k in app.prep.cells:
		var c: Control = app.prep.cells[k]
		var r: Dictionary = c.ref
		var same := true
		for kk in ref:
			if str(r.get(kk)) != str(ref[kk]) and not ((ref[kk] is int or ref[kk] is float) and float(r.get(kk, -1)) == float(ref[kk])):
				same = false
		if same: return c
	return null

func _tap(ref: Dictionary) -> void:
	app.prep.tapped(ref, _cell(ref))
	await create_timer(0.4).timeout

func _say(n: String) -> void:
	var d: Control = app.prep.dpanel
	print("S339U4K ", n, " visible=", d.visible, " a=", d.modulate.a, " rect=", d.get_global_rect(), " kids=", d.get_child_count(), " card=", app.prep.card.visible, " ", app.prep.card.position)

func _mock() -> void:
	await _fill_all()
	ctl.force_at = Vector2(-1, -1)
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	# board (0,0): 2 runes + a permanent bonus · board (0,1) = WN-8 Lv2
	var u0: Dictionary = app.P["board"][0][0]
	u0["perm"] = {"hp": 5.0, "atk": 1.0}
	var ids := []
	for r in RR.rn_all():
		ids.append(r["id"])
	print("S339U4K runes ", ids.slice(0, 6))
	for id in ids.slice(0, 2):
		app.P["rn"]["bag"][id] = 1.0
		app.P["rn"]["at"][id] = [0.0, 0.0]
	var u1: Dictionary = app.P["board"][0][1]
	u1["id"] = "WN-8"
	u1["level"] = 2.0
	app.prep.render()
	await create_timer(0.5).timeout
	await _tap({"at": "shop", "i": 0}); _say("1_shop"); await _shot("1_shop")
	await _tap({"at": "bench", "i": 0}); _say("2_bench"); await _shot("2_bench")
	await _tap({"at": "board", "row": 0, "lane": 0}); _say("3_board_runes"); print("S339U4K runes_on ", app.runes_on(u0), " rb ", app.rune_bonus_at({"at": "board", "row": 0.0, "lane": 0.0})); await _shot("3_board_runes")
	app.prep.card.vl = 2; app.prep._refresh_card(); await create_timer(0.4).timeout; _say("4_board_tab2"); await _shot("4_board_tab2")
	await _tap({"at": "board", "row": 0, "lane": 1}); _say("5_WN8_lv2"); await _shot("5_WN8_lv2")
	var nos := ""
	for id in app.cm:
		var gq: Variant = TH.labels().get("skills", {}).get(str(id))
		if not (gq is Array and gq.size() > 0):
			nos = str(id); break
	if nos != "":
		app.P["shop"][1]["id"] = nos
		app.prep.render()
		await create_timer(0.3).timeout
		await _tap({"at": "shop", "i": 1}); _say("6_noskill_" + nos); await _shot("6_noskill")
	# tap empty space → closes (prep._input path)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true; ev.position = Vector2(root.size.x * 0.5, 8); ev.global_position = ev.position
	root.push_input(ev)
	await create_timer(0.4).timeout
	_say("7_closed"); await _shot("7_closed")
