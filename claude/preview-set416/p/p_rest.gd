extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416: each press once: how long the picture of the press takes + the worst pictures of the 0.7 s after it (V-Sync on, nothing else touched). args: <out> <shop|speed>
func _press(n: String, c: Callable) -> void:
	for i in 40: await process_frame
	var was := Time.get_ticks_usec()
	var t0 := was
	var r: Variant = c.call()
	var own := (Time.get_ticks_usec() - was) / 1000.0
	var l := []
	while was - t0 < 700000:
		await process_frame
		var now := Time.get_ticks_usec()
		l.append((now - was) / 1000.0)
		was = now
	var s := l.duplicate()
	s.sort()
	s.reverse()
	print("INFO %s: press %.0f ms · worst pictures %.0f %.0f %.0f ms · over 20 ms: %d of %d %s" % [n, own, s[0], s[1], s[2], l.filter(func(x): return x > 20.0).size(), l.size(), "(refused)" if r == null or (r is Dictionary and r.get("ok") == false) else ""])
func _ok(c: Callable) -> Callable: return func() -> bool:
	c.call()
	return true
func _initialize() -> void:
	await _boot("")
	if A[1] == "shop":
		app.P["gold"] = 99.0
		app.P["board"][2][1] = null
		app.P["bench"][0] = {"uid": 950.0, "id": "PL-1", "level": 1.0, "perm": {}, "paid": 3.0}
		app.P["bench"][1] = {"uid": 951.0, "id": "PL-1", "level": 1.0, "perm": {}, "paid": 3.0}
		app.render()
		for i in 2: await _press("reroll %d" % (i + 1), func(): return app.do_reroll())
		await _press("buy to the bench", func(): return app.do_buy(0, {"at": "bench", "i": 3.0}))
		await _press("buy to the bench 2", func(): return app.do_buy(1, {"at": "bench", "i": 4.0}))
		await _press("move bench > board", func(): return app.do_move({"at": "bench", "i": 3.0}, {"at": "board", "row": 2.0, "lane": 1.0}))
		await _press("merge two alike", func(): return app.do_move({"at": "bench", "i": 1.0}, {"at": "bench", "i": 0.0}))
		await _press("sell", func(): return app.do_sell({"at": "bench", "i": 4.0}))
		await _press("pause menu", _ok(func(): app.sysm.open_pause()))
		await _press("pause menu closed", _ok(func(): app.sysm.close_all()))
		await _press("fight 1", _ok(func(): app._on_fight()))
		while not view.playing: await process_frame
		await _press("skip to the end", _ok(func(): app.battle.skip_now()))
		await create_timer(1.5).timeout
		await _press("next: back to the shop / food offer", _ok(func(): app._on_next()))
		await create_timer(1.0).timeout
		if app.P["rn"].get("offer") is Dictionary: await _press("take a food", _ok(func(): app._on_take(0, null)))
		await create_timer(1.0).timeout
		app.confirm_runes = true
		await _press("fight 2 (screen %s)" % app.screen, _ok(func(): app._on_fight()))
	else:
		app._on_fight()
		for sp in [4, 8]:
			if sp > 4: app.battle.replay_again()
			app.set_speed(sp, false)
			while not view.playing or view.clock <= 1.0: await process_frame
			await _pace("fight x%d" % sp, 3.0)
		var RBX: Object = load("res://scripts/runboss.gd")
		for id in ["B1", "B5"]:
			app.set_speed(1, false)
			var b: Dictionary = RBX.run_boss_by_id(id)
			var cm: Dictionary = app.cm.duplicate()
			cm[id] = RBX.run_boss_char(b, 3.0)
			app._show_battle(_sim(_team(["PL-7", "SF-7", "WN-7", "HL-7", "PT-4", "WY-7"], [3, 3, 3, 3, 3, 3]), RBX.run_boss_team(b, 3.0), {"seed": 700.0}), cm, "x", [], false)
			while not view.playing or view.clock <= 1.0: await process_frame
			await _pace("boss %s x1" % id, 4.0)
	print("DONE")
	quit()
