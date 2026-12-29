extends "res://tests/click.gd"
# set 415k: a boss fight started by the Fight button itself: the boss has no food button, our creatures keep the list of the shop
func _pages() -> void:
	app.player_name = "ทดสอบ"
	app.start_new_run(4242)
	app.P["rn"]["offer"] = null
	var ids := ["PL-7", "SF-7", "PT-2", "HL-3", "PL-1", "WY-1"]
	for i in 6: app.P["board"][i >> 1][i & 1] = {"uid": 500.0 + i, "id": ids[i], "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	for r in range(1, 40):
		app.P["round"] = float(r)
		if app.run_boss_at() != null: break
	for id in ["T6", "S5", "X10"]: app.P["rn"]["bag"][id] = 1.0
	app.screen = "prep"
	app.render()
	await _fr(20)
	var shop: Array = app.foods_on(app.P["board"][0][1])
	app.set_speed(1, false)
	await _click(app.prep.btn_fight)
	var b: Node = app.battle
	var k := 0
	while (not b.visible or not b.view.playing) and k < 600:
		await process_frame
		k += 1
	while b.view.clock < 800.0: await process_frame
	b.view.pause()
	check(b.fight_info.get("boss") is Dictionary, "a boss round")
	for u in b.view.units.values():
		if not (int(u["side"]) == 1 or (int(u["row"]) == 0 and int(u["lane"]) == 1)): continue
		b.view.unit_tapped.emit(u["uid"])
		await create_timer(0.4).timeout
		var p: Node = b._panel()
		check(p.uid() == int(u["uid"]), "panel of %s" % u["id"])
		print("INFO round ", app.P["round"], " ", u["id"], " foods ", p._foods, " button ", p._hits["food"].is_visible_in_tree())
		if int(u["side"]) == 1: check(not p._hits["food"].is_visible_in_tree(), "a boss has no food button")
		else: check(p._foods == shop and shop.size() == 2, "ours = the shop: %s %s" % [p._foods, shop])
		await _shot("boss-%s" % u["id"])
