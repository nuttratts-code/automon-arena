extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416g: the whole-game run of p_all.gd as pictures (p_look.sh, --fixed-fps 60): waits and mouse moves count pictures, the dice are set again before
# every press, so old and new game show the same thing at the same number. args as p_all.gd; EV = every how many pictures one is kept
var _nn := 0
var _evn := int(OS.get_environment("EV")) if OS.has_environment("EV") else 10
var jobs := []
func _wait(s: float) -> void:
	for i in maxi(roundi(s * 60.0), 1): await process_frame
func _go(to: Vector2, secs := 0.3, held := false) -> void:
	var from := _at
	var n := maxi(roundi(secs * 60.0), 1)
	for i in n + 1:
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
		super._ev(e, from.lerp(to, smoothstep(0.0, 1.0, float(i) / n)))
		await process_frame


func _on(n: String) -> void:
	super._on(n)
	seed(hash(n))
	if app != null and app.get("count_beside") != null: app.count_beside = false
func _rec_frame() -> void:
	_nn += 1
	if _nn % _evn == 0: _keep(_nn, tag)
func _keep(k: int, t: String) -> void:
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	var f := "%s/%05d %s.png" % [A[0], k, t.replace(":", "").replace("?", "").left(40)]
	while jobs.size() > 24: # not the whole memory full of pictures
		WorkerThreadPool.wait_for_task_completion(jobs.pop_front())
	jobs.append(WorkerThreadPool.add_task(func(): im.save_png(f), true))
func _launch() -> void:
	seed(1)
	await super._launch()
func _initialize() -> void: # shop · win · others = the part of p_all.gd
	part = A[1]
	if part not in ["shop", "win"]:
		await super._initialize()
		return
	await _launch()
	if part == "shop":
		for i in 2: await _click("reroll %d" % i, pr.btn_reroll, 0.7)
		await _go_round(12, 4)
		app.P["gold"] = 90.0
		app.render()
		for i in 2: await _click("full field, reroll %d" % i, pr.btn_reroll, 0.7)
		for i in 2: await _click("lock %d" % i, pr.btn_lock, 0.4)
		for i in 3: await _click("detail %d" % i, _cell("b_%d_0" % i), 0.4)
		await _click("detail shop card", _cell("s_1"), 0.4)
		await _drag("buy to the bench", _cell("s_2"), pr.bench_drop, 0.8)
	else:
		await _go_round(12, 4)
		for k in ["legend", "gloss", "log", "tribes", "runes", "shop", "diff", "replays"]:
			for z in 2:
				_on("window %s %d" % [k, z])
				app.popups.open(k)
				await _wait(0.3)
				app.popups.close()
				await _wait(0.2)
		for k in ["btn_hi", "btn_legend", "tribe_btn", "odds_btn", "btn_menu"]:
			if pr.get(k) != null and pr.get(k).is_visible_in_tree(): await _click("button " + k, pr.get(k), 0.4)
			app.popups.close()
			app.sysm.close_all()
	for j in jobs: WorkerThreadPool.wait_for_task_completion(j)
	print("DONE")
	quit()
