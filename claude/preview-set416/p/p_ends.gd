extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_card.gd"
# set 416e: pictures of the run end and its details, old and new game (p_cmp.py), fixed step (p_ends.sh). args: <out> <slow|fast|giveup|extra>
func _some(n: String, at: Array) -> void:
	for i in at[-1] + 1:
		await process_frame
		if i in at: await _snap("%s-%03d" % [n, i])
func _initialize() -> void:
	seed(416)
	DirAccess.make_dir_recursive_absolute(A[0])
	await _boot("")
	app.zoom_s = 0.6
	_team_of(19, 14)
	seed(417)
	var k: String = A[1]
	if k == "giveup":
		app.sysm._show("giveup")
		await _some("ask", [0, 1, 2, 3, 4, 30])
		app.sysm._pick("giveup")
	else:
		app.P["round"] = 4.0
		app.P["wins"] = float(load("res://scripts/rules.gd").RULES()["shop"]["winsToFinish"]) - 1.0
		app.set_speed(1, false)
		app.render()
		app._on_fight()
		while not view.playing: await process_frame
		if k == "fast": for i in 2: await process_frame # the run end is being laid out unseen right now
		else: await _some("fight", [0, 1, 2, 3, 4, 5, 6, 8, 12, 20, 40, 80])
		app.battle.skip_now()
		while not view.is_ended: await process_frame
		if k == "slow": await _some("card", [0, 3, 40])
		app._on_next()
	await _some("end", [0, 1, 2, 3, 6, 40])
	app.run_end.show_details(true)
	await _some("details", [0, 1, 2, 3, 30])
	app.run_end.show_details(false)
	await _some("closed", [1, 5])
	if k == "extra":
		app._on_extra()
		await _some("extra", [1, 5, 40])
	else:
		app.start_new_run(5)
		await _some("newrun", [1, 5, 40])
	print("INFO screen %s over %s" % [app.screen, app.P["over"]])
	print("DONE")
	quit()
