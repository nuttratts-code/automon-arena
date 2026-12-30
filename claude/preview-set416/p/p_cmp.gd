extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_perf.gd"
# set 416b: the same moments as pictures, before and after, to compare them px by px (p_cmp.py). Run WITH --fixed-fps 60 (p_shot.sh); several may run at once.
# args: <out> <fight|end|boss|shop>
var jobs := []
func _snap(k: String) -> void:
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	jobs.append(WorkerThreadPool.add_task(func(): im.save_png("%s/%s.png" % [A[0], k])))
func _frames(tag: String, count: int, every: int, from := 0) -> void:
	for i in count:
		await process_frame
		if i % every == 0 and i >= from: await _snap("%s-%04d" % [tag, i])
func _initialize() -> void:
	seed(416)
	await _boot(A[0])
	view.fx_prepare()
	app.zoom_s = 0.6
	app.set_speed(1, false)
	app.P["round"] = 12.0
	app.P["op"] = true
	app.confirm_runes = true
	_board(["PL-7", "SF-7", "WN-7", "HL-7", "PT-4", "WY-7"], 3.0)
	app.render()
	if A[1] == "shop":
		await _frames("shop", 40, 10)
	if A[1] in ["fight", "fight2"]: # press, camera move, opening, 8 s of fight (in two halves)
		seed(417)
		app._on_fight()
		if A[1] == "fight": await _frames("fight", 456, 8)
		else: await _frames("fight", 900, 8, 456)
	if A[1] == "x4": # to the last picture and the card
		seed(417)
		app._on_fight()
		app.set_speed(4, false)
		await _frames("x4", 1000, 15)
	if A[1] == "skip": # skip, card, again, skip
		seed(417)
		app._on_fight()
		await _frames("go", 200, 50)
		app.battle.skip_now()
		await _frames("skip", 120, 20)
		app.battle.replay_again()
		await _frames("again", 300, 25)
		app.battle.skip_now()
		await _frames("skip2", 90, 30)
	if A[1] == "boss":
		seed(417)
		var RBX: Object = load("res://scripts/runboss.gd")
		var b: Dictionary = RBX.run_boss_by_id("B5")
		var cm: Dictionary = app.cm.duplicate()
		cm["B5"] = RBX.run_boss_char(b, 3.0)
		app._show_battle(_sim(_team(["PL-7", "SF-7", "WN-7", "HL-7", "PT-4", "WY-7"], [3, 3, 3, 3, 3, 3]), RBX.run_boss_team(b, 3.0), {"seed": 700.0}), cm, "x", [], false)
		await _frames("boss", 900, 14)
	if A[1] == "fx": # every form of every strike by itself, close together
		seed(417)
		app._on_fight()
		while not view.playing: await process_frame
		for i in 200: await process_frame
		view.pause()
		var ids := [[], []]
		for v in view.units.values(): ids[int(v["side"])].append(int(v["uid"]))
		for kind in ["fire", "bolt"]:
			for lv in [1, 2, 3]:
				view.afx.hit("battle", ids[0][lv], ids[1][lv], lv, true, kind)
				view.afx.put_on("battle", null, ids[0][0], kind, lv, true)
				view.afx.small("battle", ids[1][0], kind)
				await _frames("fx-%s%d" % [kind, lv], 66, 4)
	if A[1] == "pick": # a tapped creature, own and foe, its panel and outline
		seed(417)
		app._on_fight()
		while not view.playing: await process_frame
		for i in 260: await process_frame
		for u in [1, 8]:
			app.battle._team._pick(u)
			await _frames("pick%d" % u, 200, 14)
	if A[1] == "back": # the shop after a fight, bought, the next fight
		seed(417)
		app._on_fight()
		while not view.playing: await process_frame
		for i in 60: await process_frame
		app.battle.skip_now()
		await _frames("card", 100, 50)
		app._on_next()
		await _frames("next", 100, 10)
		if app.P["rn"].get("offer") is Dictionary: app._on_take(0, null)
		await _frames("shop", 100, 10)
		app.do_reroll()
		await _frames("reroll", 60, 10)
		app.confirm_runes = true
		app._on_fight()
		await _frames("again", 200, 20)
	for j in jobs: WorkerThreadPool.wait_for_task_completion(j)
	print("INFO shots done, clock %.0f events %d" % [view.clock, view.events.size()])
	print("DONE")
	quit()
