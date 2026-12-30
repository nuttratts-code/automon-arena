extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416f item 2: everything the player can do while the fight is counted beside the game. args: <out> keys | replay | close
func _k(code: int) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
func _snap() -> String: return "%s|%s|%s|%s|%s|%s" % [app.P["gold"], app.P["shop"], app.P["board"], app.P["bench"], app.P["round"], app.P["wins"]]
func _initialize() -> void:
	part = A[1]
	await _launch()
	_go_round(7, 0)
	await _wait(0.8)
	var was := _snap()
	var fights := [0]
	var seen := 0
	pr.btn_fight.pressed.emit()
	print("INFO counting right after the press: %s, screen %s" % [app.counting, app.screen])
	if part == "close":
		await process_frame
		print("INFO closed while counting: %s" % app.counting)
		print("DONE")
		quit()
		return
	var changed := 0
	while app.counting:
		seen += 1
		for c in [KEY_ESCAPE, KEY_SPACE, KEY_F, KEY_R, KEY_F2, KEY_F6]: _k(c)
		_at = _rect2(pr.btn_fight).get_center()
		_btn(true)
		_btn(false)
		_at = _rect2(_cell("s_0")).get_center()
		_btn(true)
		_btn(false)
		pr.btn_fight.pressed.emit()
		await process_frame
		if app.counting and _snap() != was: changed += 1
	print("INFO pictures while counting %d, shop changed in %d of them, pause menu open %s, popup %s, screen %s, input off %s, replays %d" % [seen, changed, app.sysm.visible, app.popups.is_open(), app.screen, root.gui_disable_input, app.replays.size()])
	for i in 5: await process_frame
	print("INFO five pictures later: screen %s, replays %d, pause menu %s, round %s" % [app.screen, app.replays.size(), app.sysm.visible, app.P["round"]])
	_k(KEY_ESCAPE)
	for i in 3: await process_frame
	print("INFO Esc after it works as before: pause menu %s" % app.sysm.visible)
	app.sysm.close_all()
	while not view.playing: await process_frame
	bt.skip_now()
	await _wait(1.0)
	await _click("next", bt.btn_next, 1.5)
	for i in 4:
		if not app.offer.visible: break
		app._on_offer_skip()
		await _wait(0.5)
	if part == "replay":
		app.watch_replay(app.replays.size() - 1, true)
		print("INFO replay: counting %s" % app.counting)
		var n := 0
		while app.counting:
			n += 1
			_k(KEY_ESCAPE)
			await process_frame
		for i in 3: await process_frame
		print("INFO replay: %d pictures, screen %s, tribes counted %s, popup %s" % [n, app.screen, bt.tribe_n, app.popups.is_open()])
		var r1 := str(view.result).sha256_text()
		var x: Dictionary = app.replays[-1]
		var ps: Dictionary = app.player_side(x["a"], x["n"], x.get("g", 0.0))
		var fo: Dictionary = app.foe_units(x["b"], x.get("d"), x["r"], x["fn"], x.get("fs", 0.0))
		var res: Dictionary = app._sim(ps, fo, {})
		var old: Dictionary = app.show_result_of(x["a"], x["b"], res, x["n"], x.get("g", 0.0), x.get("d"), x["r"], x["fn"], x.get("fs", 0.0)) # the way it was before
		print("INFO replay: the same fight as the old way counts it: %s" % (r1 == str(old).sha256_text()))
	print("DONE")
	quit()
