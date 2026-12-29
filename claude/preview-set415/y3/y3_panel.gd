extends "D:/GitHub/automon-arena/claude/preview-set415/y/y_time.gd"
# set 415y-3: the detail panel with burn, shock and five states: burn + shock are the first two. args: <out> <th|en, only the name of the file>
func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	app.set_speed(1, false)
	var l := [2, 2, 2, 2, 2, 2]
	app._show_battle(_sim(_team(["PT-1", "WY-1", "HL-1", "PL-1", "WN-1", "HL-2"], l), _team(["PT-1", "WY-1", "SF-1", "PL-1", "WN-1", "HL-1"], l), {"seed": 77.0}), app.cm, "x", [], true)
	while not view.playing: await process_frame
	view.playing = false
	for i in 40: await process_frame
	var u := 7
	for e in [{"k": "burn", "from": 0, "amount": 5.0, "total": 5.0}, {"k": "shock", "from": 0, "amount": 7.0, "total": 7.0}, {"k": "buff", "what": "cdSlowPct", "amount": 20.0},
			{"k": "buff", "what": "freeze", "amount": 1000.0, "r": "cdPulse"}, {"k": "buff", "what": "silence", "amount": 4000.0}, {"k": "buff", "what": "stun", "amount": 2000.0}]:
		e["t"] = view.clock
		e["to"] = u
		view.apply(e)
		for i in 30: await process_frame
	app.battle._on_unit_tapped(u)
	for i in 60: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/panel.png" % A[0])
	print("DONE")
	quit()
