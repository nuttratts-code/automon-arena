# s339u-detail r4l SAMPLE check (9 Dec): panel bottom = bench row top at bench 0 / 1 / 5 cards (owner F1) + r4l look
# (3D card swaying, card stars at the viewed Lv, rarity gem, card-style tab stars). Args: <out dir> <tag> check
extends "res://tools/card3d_test/s339u4k_check.gd"

func _say4(n: String) -> void:
	var d: Control = app.prep.dpanel
	var s := "S339U4L %s vis=%s a=%s rect=%s drop_top=%s" % [n, d.visible, d.modulate.a, d.get_global_rect(), app.prep.bench_hand.get_node("BenchDrop").get_global_rect().position.y]
	for g in d.get_children():
		if g is TextureRect and str((g as TextureRect).texture.resource_path).contains("gem_"):
			s += " gem=" + str(g.get_global_rect())
	for it in app.prep.find_children("Odds_*", "", true, false):
		s += " odds_gem=" + str((it.get_node("Gem") as Control).get_global_rect()); break
	for sl in d.get("stars_tab"):
		s += " tabstar=" + str((sl as Control).get_global_rect()); break
	var c3 := d.find_child("Card3D", true, false)
	if c3 != null:
		s += " sway_on=%s allow=%s up=%s" % [c3.get("_sway_on"), c3.get("allow"), (c3.get("card").get_node("Card/UpStar") as Control).visible]
		var us := (c3.get("card").get_node("Card/UpStar") as Control)
		s += " upstar_r=" + str(us.get_global_rect())
	print(s)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	for i in app.P["bench"].size(): app.P["bench"][i] = null
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "shop", "i": 0}); await create_timer(0.4).timeout; _say4("1_bench0_shop"); await _shot("1_bench0_shop")
	await _tap({"at": "shop", "i": 0}); app.prep.card.visible = false; await create_timer(0.3).timeout
	app.P["gold"] = 99; app.do_buy(0, null); app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "bench", "i": 0}); await create_timer(0.4).timeout; _say4("2_bench1_bench"); await _shot("2_bench1_bench")
	app.prep.card.visible = false; await create_timer(0.3).timeout
	await _fill_all()
	var mb2 := app.prep.find_child("MsgBar", true, false) as Control
	if mb2: mb2.visible = false
	var u1: Dictionary = app.P["board"][0][0]
	u1["level"] = 2.0
	app.prep.render(); await create_timer(0.5).timeout
	await _tap({"at": "shop", "i": 0}); await create_timer(0.4).timeout; _say4("3_bench5_shop"); await _shot("3_bench5_shop")
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.4).timeout; _say4("4_board_lv2"); await _shot("4_board_lv2")
	app.prep.card.vl = 3; app.prep._refresh_card(); await create_timer(0.6).timeout; _say4("5_tab3"); await _shot("5_tab3")
	await create_timer(0.5).timeout; await _shot("6_sway_b")
	await create_timer(0.5).timeout; await _shot("7_sway_c")
