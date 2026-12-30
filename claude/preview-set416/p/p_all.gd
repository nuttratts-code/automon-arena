extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_end.gd"
# set 416d: a whole game played with mouse events (hover, click, drag), V-Sync on, x1: EVERY picture is noted with what was being done. Measures only.
# args: <out> <part: start|mid|late|pages> ; one new game per part, so everything that is slow only the first time is in it. Read with p_all.py
# scr = scripts and tweens (process_frame to frame_pre_draw) · draw = building and sending the picture · rest = after it (waiting for the screen, mouse events)
const BD := preload("res://scripts/botteams.gd")
var recs := []
var tag := "load"
var tag_t := 0
var _a := 0
var _b := 0
var _c := 0
var _at := Vector2(427, 240)
var notes := []
var pr: Control
var bt: Control
var part := ""

func _rec_frame() -> void:
	var now := Time.get_ticks_usec()
	if _a > 0:
		var fight: bool = view != null and app.screen == "battle"
		recs.append([tag, (now - _a) / 1000.0, (_b - _a) / 1000.0, (_c - _b) / 1000.0, (now - _c) / 1000.0, (_a - tag_t) / 1000.0, view.clock if fight else -1.0, view.idx if fight else -1,
			PBK._cache.size(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1024,
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT), 1 if DisplayServer.window_is_focused() else 0])
	_a = now
	_b = now
	_c = now
func _on(n: String) -> void:
	tag = n
	tag_t = Time.get_ticks_usec()
	if OS.has_environment("PROF"): print("INFO ==== " + n) # p_profall.sh: the function clock starts a new part here
func _wait(s: float) -> void:
	var t := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t < s * 1.0e6: await process_frame

func _rect2(c: Control) -> Rect2:
	var t := c.get_global_transform_with_canvas()
	return Rect2(t * Vector2.ZERO, t.get_scale() * c.size)
func _ev(e: InputEventMouse, p: Vector2) -> void:
	e.position = root.get_final_transform() * p
	e.global_position = e.position
	if e is InputEventMouseMotion: e.relative = root.get_final_transform().basis_xform(p - _at)
	_at = p
	Input.parse_input_event(e)
func _go(to: Vector2, secs := 0.3, held := false) -> void: # as a hand moves
	var from := _at
	var t := Time.get_ticks_usec()
	while true:
		var k := minf((Time.get_ticks_usec() - t) / (secs * 1.0e6), 1.0)
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
		_ev(e, from.lerp(to, smoothstep(0.0, 1.0, k)))
		await process_frame
		if k >= 1.0: break
func _btn(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	_ev(e, _at)
	await process_frame
func _click(n: String, c: Control, after := 0.8) -> void:
	if c == null or not c.is_visible_in_tree():
		notes.append("NOT THERE: " + n)
		return
	_on("move to: " + n)
	await _go(_rect2(c).get_center())
	_on(n)
	await _btn(true)
	await process_frame
	await process_frame
	await _btn(false)
	await _wait(after)
func _drag(n: String, from: Control, to: Control, after := 1.2) -> void:
	if from == null or to == null or not from.is_visible_in_tree():
		notes.append("NOT THERE: " + n)
		return
	var was := _state()
	_on("move to: " + n)
	await _go(_rect2(from).get_center())
	_on("pick up: " + n)
	await _btn(true)
	await _go(_at + Vector2(12, 8), 0.1, true)
	_on("carry: " + n)
	await _go(_rect2(to).get_center(), 0.6, true)
	_on("drop: " + n)
	await _btn(false)
	await _wait(after)
	if _state() == was: notes.append("NOTHING HAPPENED: " + n)
func _state() -> String: return "%s %s %s %s" % [app.P["gold"], app.P["board"], app.P["bench"], app.P["shop"]] if app.P != null else ""
func _key2(code: int, uni := 0) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.unicode = uni if down else 0
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame

func _launch() -> void: # as F5: the game's own start, only its files are others
	var t := Time.get_ticks_usec()
	print("INFO before the scene: %d ms" % (t / 1000))
	app = load("res://scenes/main.tscn").instantiate()
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://all-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	while not app.built: await process_frame
	print("INFO the scene: %d ms" % ((Time.get_ticks_usec() - t) / 1000))
	process_frame.connect(_rec_frame)
	RenderingServer.frame_pre_draw.connect(func(): _b = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func(): _c = Time.get_ticks_usec())
	if OS.has_environment("FREE"): DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED) # FREE=1: the work of each picture alone (also right while the screen is locked or off; the pace is not)
	view = app.battle.view
	pr = app.prep
	bt = app.battle
	_on("first pictures")
	await _wait(1.5)
	if app.player_name == "":
		var ns: Control = app.name_scr
		await _click("name field", ns.input, 0.3)
		_on("typing the name")
		for ch in "Test": await _key2(ch.to_upper().unicode_at(0), ch.unicode_at(0))
		await _click("name: go", ns.go, 2.5)

func _cell(k: String) -> Control: return pr.cells.get(k)
func _hover_all(n: String) -> void:
	_on("hover over all: " + n)
	for k in pr.cells:
		var c: Control = pr.cells[k]
		if c.is_visible_in_tree() and pr.has_thing(c.ref): await _go(_rect2(c).get_center(), 0.18)
func _empty(at: String) -> String: # a free place
	if at == "bench":
		for i in app.P["bench"].size(): if app.P["bench"][i] == null and _cell("n_%d" % i) != null: return "n_%d" % i
		return ""
	for r in 3: for l in 2: if app.P["board"][r][l] == null: return "b_%d_%d" % [r, l]
	return ""
func _buy_all(rd: String) -> void:
	for i in app.P["shop"].size():
		var c := _cell("s_%d" % i)
		if c == null or not pr.has_thing(c.ref): continue
		var to := _empty("board")
		if to != "": await _drag(rd + "buy to the field", c, _cell(to))
		elif _empty("bench") != "": await _drag(rd + "buy to the bench", c, pr.bench_drop)

func _fight(rd: String, touch := false) -> void:
	for tr in 3: # empty / unworn food / message: press again
		if app.screen == "battle": break
		await _click(rd + "press on fight", pr.btn_fight, 0.0)
		for i in 6: await process_frame
		while app.get("counting") == true: await process_frame # set 416f: the fight is counted beside the game
		for i in 3: await process_frame
	if app.screen != "battle":
		notes.append("NO FIGHT " + rd)
		return
	_on(rd + "camera move")
	while not view.playing: await process_frame
	_on(rd + "opening 1.5 s")
	while view.clock < 1500.0 and not view.is_ended: await process_frame
	_on(rd + "fight")
	var len := float(view.result["timeMs"])
	var did := 0
	while not view.is_ended:
		await process_frame
		if touch and did == 0 and view.clock > 3000.0:
			did = 1
			for i in [0, 7]: # own side, foe side
				var us: Array = view.units.values().filter(func(u): return not u["down"])
				if us.is_empty(): break
				_on(rd + "tap a creature in the fight")
				view.unit_tapped.emit(int(us[mini(i, us.size() - 1)]["uid"]))
				await _wait(1.5)
			view.unit_tapped.emit(-1)
			_on(rd + "fight")
		if view.clock > len - 1200.0 and tag == rd + "fight": _on(rd + "last blow")
	_on(rd + "result card")
	await _wait(2.0)

func _next(rd: String) -> void:
	await _click(rd + "next", bt.btn_next, 2.2)
	for i in 6:
		if app.screen != "prep" or not (app.P["rn"].get("offer") is Dictionary): break
		var bs: Array = app.offer.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and b.name not in ["OfferReroll", "OfferSkip"])
		if bs.is_empty(): break
		if i == 0: await _click(rd + "food offer: reroll", app.offer.find_child("OfferReroll", true, false), 0.8)
		bs = app.offer.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and b.name not in ["OfferReroll", "OfferSkip"])
		await _click(rd + "food offer: take", bs[0], 1.5)

func _speeds(rd: String) -> void: # the same match again at each speed
	for k in 3:
		if k > 0 or bt.btn_again.is_visible_in_tree(): await _click(rd + "watch again", bt.btn_again, 0.0)
		for i in 3: await process_frame
		await _click(rd + "speed button", bt.speed_btns[0], 0.0)
		_on(rd + "fight x%d" % int(view.speed))
		while not view.is_ended: await process_frame
		_on(rd + "result card again")
		await _wait(1.5)

func _go_round(n: int, i: int) -> void:
	_on("round set by the test")
	_team_of(n, i)
	await _wait(1.5)

func _initialize() -> void:
	part = A[1]
	await _launch()
	match part:
		"start":
			for r in int(A[2]) if A.size() > 2 else 2:
				var rd := "R%d " % int(app.P["round"])
				if r == 0: await _hover_all("shop")
				if r > 0: app.P["gold"] = 30.0
				await _buy_all(rd)
				await _click(rd + "reroll", pr.btn_reroll)
				await _click(rd + "reroll", pr.btn_reroll)
				await _buy_all(rd)
				if app.P["board"][0][0] != null:
					await _click(rd + "tap a creature on the field", _cell("b_0_0"), 1.0)
					await _drag(rd + "move on the field", _cell("b_0_0"), _cell("b_2_1"))
				var bench := range(app.P["bench"].size()).filter(func(q): return app.P["bench"][q] != null)
				if not bench.is_empty():
					await _click(rd + "tap a bench card", _cell("n_%d" % bench[0]), 1.0)
					var sc := _cell("s_0")
					await _drag(rd + "sell", _cell("n_%d" % bench[0]), sc)
				await _click(rd + "lock the shop", pr.btn_lock, 0.6)
				await _click(rd + "lock the shop", pr.btn_lock, 0.6)
				await _fight(rd, r == 1)
				await _next(rd)
				if app.screen != "prep": break
		"mid":
			for q in ([[7, 3], [13, 7]] if A.size() < 3 else [[[7, 3], [13, 7]][int(A[2])]]): # 0 or 1 = only that match
				await _go_round(q[0], q[1])
				var rd := "R%d " % q[0]
				await _hover_all("shop")
				await _click(rd + "reroll", pr.btn_reroll)
				await _click(rd + "tap a creature on the field", _cell("b_0_0"), 1.0)
				await _fight(rd, true)
				await _next(rd)
		"late":
			for q in ([[18, 5], [19, 14]] if A.size() < 3 else [[[18, 5], [19, 14]][int(A[2])]]):
				await _go_round(q[0], q[1])
				var rd := "R%d " % q[0]
				await _click(rd + "reroll", pr.btn_reroll)
				await _fight(rd)
				if q[0] == 19: await _speeds(rd)
				app.set_speed(1, false)
				await _next(rd)
			await _go_round(19, 14)
			await _fight_skip("skip: ")
		"end": # merge by hand, then the last win of a run
			await _go_round(19, 14)
			for i in 2: app.P["bench"][i] = {"uid": 950.0 + i, "id": "PL-1", "level": 1.0, "perm": {}, "paid": 3.0}
			app.P["round"] = 4.0
			app.P["wins"] = float(load("res://scripts/rules.gd").RULES()["shop"]["winsToFinish"]) - 1.0
			app.render()
			await _wait(1.0)
			await _drag("merge two alike", _cell("n_1"), _cell("n_0"), 2.0)
			await _fight("last match: ")
			await _click("last match: to the run end", bt.btn_next, 2.5)
			notes.append("screen at the end: " + str(app.screen))
			await _click("run end: details", app.run_end.btn_more, 1.2)
			await _click("run end: new run", app.run_end.btn_new, 2.0)
		"pages":
			await _go_round(12, 4)
			for k in ["btn_runes", "btn_hi", "btn_diff", "btn_replay", "btn_legend", "tribe_btn", "odds_btn"]:
				var b: Control = pr.get(k)
				if b == null or not b.is_visible_in_tree():
					notes.append("NOT THERE: " + k)
					continue
				for z in 2:
					await _click("page %s, time %d" % [k, z + 1], b, 1.0)
					_on("page closed: " + k)
					app.popups.close()
					if pr.get("tribes_open"): await _click("page closed: " + k, b, 0.3)
					await _wait(0.6)
			for z in 2:
				await _click("pause menu, time %d" % (z + 1), pr.btn_menu, 0.8)
				_on("pause menu closed")
				app.sysm.close_all()
				await _wait(0.5)
			for k in ["legend", "gloss", "log", "tribes", "runes", "shop", "diff", "replays"]:
				_on("window %s" % k)
				app.popups.open(k)
				await _wait(0.8)
				_on("window closed")
				app.popups.close()
				await _wait(0.4)
			for i in 3: # tribe strip, detail of 3 creatures
				await _click("detail of a creature, number %d" % (i + 1), _cell("b_%d_0" % i), 1.0)
			app.P["hearts"] = 1.0
			for r in app.P["board"]: for q in r.size(): r[q] = null
			app.P["board"][0][0] = {"uid": 990.0, "id": "PL-1", "level": 1.0, "perm": {}, "paid": 3.0} # alone at level 1 = lost, the run ends
			app.render()
			await _wait(1.0)
			await _fight("last match: ")
			await _click("last match: next, run end", bt.btn_next, 2.5)
			notes.append("screen at the end: " + str(app.screen))
	var fo := FileAccess.open("%s/%s.csv" % [A[0], part], FileAccess.WRITE)
	for r in recs: fo.store_line(";".join(PackedStringArray(r.map(func(x): return str(x)))))
	fo.close()
	for n in notes: print("INFO note: " + n)
	print("INFO pictures %d, in front %d" % [recs.size(), recs.filter(func(r): return r[12] == 1).size()])
	print("DONE")
	quit()

func _fight_skip(rd: String) -> void:
	await _click(rd + "press on fight", pr.btn_fight, 0.0)
	while app.get("counting") == true: await process_frame # set 416f
	_on(rd + "camera move")
	while app.screen == "battle" and not view.playing: await process_frame
	await _wait(1.0)
	_on(rd + "skip to the end")
	bt.skip_now()
	await _wait(2.0)
