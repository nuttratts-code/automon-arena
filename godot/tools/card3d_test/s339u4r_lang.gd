# s339u-detail r4r fix ① CHECK (owner A1): shop_card.fill() skips a fill with the same args + language.
# ① render() with nothing changed → no card redraws · ② gold 0 (shop prices turn "can't buy") → only the shop cards redraw,
# their 3D cards follow · ③ UI language flipped mid-game (theme lang) → every card redraws, 3D cards follow · ④ back.
# Args: <out dir> <tag> lang   (run with AM_LANG=th and AM_LANG=en)
extends "res://tools/card3d_test/s339u4k_check.gd"

const THM := preload("res://scripts/ui/theme.gd")

func _ns() -> Array:
	var a := []
	for cell in ctl._on.keys(): a.append(int(ctl._card(cell).get("fill_n")))
	return a

func _n3() -> Array: # the fill each 3D card shows (meta n)
	var a := []
	for cell in ctl._on.keys(): a.append(int(ctl._on[cell].get_meta("n", -1)))
	return a

func _where() -> Array:
	var a := []
	for cell in ctl._on.keys(): a.append("shop" if (cell as Control).get_parent() == ctl.row else "bench")
	return a

func _diff(a: Array, b: Array) -> String:
	var w := _where()
	var s := 0
	var bn := 0
	for i in a.size():
		if a[i] != b[i]:
			if w[i] == "shop": s += 1
			else: bn += 1
	return "shop %d/%d bench %d/%d" % [s, w.count("shop"), bn, w.count("bench")]

func _step() -> void:
	app.prep.render()
	for i in 4: await process_frame

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.card.visible = false
	app.prep.sel = null
	app.prep.render()
	await create_timer(1.0).timeout
	THM.ui_text("title") # make sure the language is read
	print("S339U4R_LANG start lang='%s' env AM_LANG='%s'" % [THM.lang, OS.get_environment("AM_LANG")])
	_shot(tag + "_1_start")
	var n0 := _ns()
	await _step()
	var n1 := _ns()
	print("S339U4R_LANG 1_same_args redrawn: ", _diff(n0, n1), " · 3d_follow=", _n3() == n1)
	var p: Dictionary = app.prep.P()
	var g0: Variant = p["gold"]
	p["gold"] = 0
	await _step()
	var n2 := _ns()
	print("S339U4R_LANG 2_gold0 redrawn: ", _diff(n1, n2), " · 3d_follow=", _n3() == n2)
	_shot(tag + "_2_gold0")
	p["gold"] = g0
	await _step()
	var n3 := _ns()
	print("S339U4R_LANG 2b_gold_back redrawn: ", _diff(n2, n3), " · 3d_follow=", _n3() == n3)
	var l0: String = THM.lang
	THM.lang = "en" if l0 == "" or l0 == "th" else "th"
	await _step()
	var n4 := _ns()
	print("S339U4R_LANG 3_lang '%s'->'%s' redrawn: " % [l0, THM.lang], _diff(n3, n4), " · 3d_follow=", _n3() == n4)
	THM.lang = l0
	await _step()
	var n5 := _ns()
	print("S339U4R_LANG 4_lang_back redrawn: ", _diff(n4, n5), " · 3d_follow=", _n3() == n5)
	await _step()
	print("S339U4R_LANG 5_same_again redrawn: ", _diff(n5, _ns()))
