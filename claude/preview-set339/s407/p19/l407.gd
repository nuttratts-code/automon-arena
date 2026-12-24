# set 407l step 3: a live fight played with real mouse taps, invariants checked every frame. args: <out> <scenario>
extends SceneTree
const TH := preload("res://scripts/ui/theme.gd")
const RB := preload("res://scripts/runboss.gd")
var out := ""
var app: Control
var view: Node
var tm: Control
var fp: Control
var bad := 0
var watch := false
var off := {}       # name -> frames an invariant has been broken in a row
var slow := 0.0
var frames := 0
var _still := {}
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var ar := OS.get_cmdline_user_args()
	out = ar[0]
	DirAccess.make_dir_recursive_absolute(out)
	rng.seed = 7
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await create_timer(0.5).timeout
	process_frame.connect(_mon)
	await call("_s_" + ar[1])
	print("INFO bad ", bad, " · frames ", frames, " · worst frame ms ", snappedf(slow, 0.1))
	print("INFO bad list done")
	print("DONE")
	quit()

func _new(round: float, team: Array, foods: Array, zoom := 0.0) -> void:
	app.zoom_s = zoom
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0, "atk": 5.0}, "paid": 3.0}
	app.P["uid"] = 500.0 + team.size()
	app.P["round"] = round
	app.P["wins"] = minf(round - 1.0, 7.0)
	app.P["rn"]["bag"] = {}
	for f in foods:
		app.P["rn"]["bag"][f] = 1.0
		app.P["rn"]["at"][f] = [0.0, 0.0]
	app.screen = "prep"
	app.render()
	await create_timer(0.8).timeout

func _fight(speed := 1) -> void:
	app.set_speed(speed, false)
	app.confirm_runes = true
	app._on_fight()
	var n := 0
	while (not app.battle.visible or not app.battle.view.playing) and n < 400:
		await process_frame
		n += 1
	view = app.battle.view
	tm = app.battle._team
	fp = app.battle._panel()
	watch = true
	print("INFO fight: units ", view.units.size(), " started after ", n, " frames")

func _bad(t: String) -> void:
	bad += 1
	if bad < 30: print("INFO BAD ", t)

func _inv(k: String, ok: bool, allow: int) -> void:
	off[k] = 0 if ok else int(off.get(k, 0)) + 1
	if off[k] == allow + 1: _bad("%s · t %.0f picked %s panel %s vis %s" % [k, view.clock, tm.picked, fp.uid(), fp.visible])

func _mon() -> void:
	if not watch or fp == null: return
	frames += 1
	slow = maxf(slow, root.get_process_delta_time() * 1000.0)
	var on: bool = tm.picked >= 0
	for v in view.units.values():   # set 407m: a fallen one is dark and stays in one picture
		var g: Variant = view.stage.unit("battle", int(v["uid"]))
		if g == null or v["down"] != true:
			_still.erase(int(v["uid"]))
			continue
		var sp: Sprite3D = g["spr"]
		if not _still.has(int(v["uid"])): _still[int(v["uid"])] = sp.frame
		_inv("fallen %s is bright" % v["id"], sp.modulate.r < 0.5, 2)
		_inv("fallen %s moves" % v["id"], sp.frame == _still[int(v["uid"])], 0)
	if app.battle._cols.size() == 2 and app.battle.visible:
		var ps := -1
		if fp.visible and view.units.has(tm.picked): ps = int(view.units[tm.picked]["side"])
		for ci in 2:
			var cc: Button = app.battle._cols[ci]
			_inv("tribe column %d under the panel" % ci, not (cc.visible and ps == 1 - ci), 2)
			_inv("tribe column %d missing" % ci, cc.visible or ps == 1 - ci or cc._list.get_child_count() == 0, 2)
			if app.battle._away == 0.0: _inv("tribe column %d not at the edge" % ci, absf((cc.get_global_rect().end.x - root.get_visible_rect().size.x) if ci == 1 else cc.global_position.x) < 0.6, 2)
	_inv("panel open without a pick / pick without a panel", on == fp.visible, 3)
	_inv("panel shows another unit than the picked one", not on or fp.uid() == tm.picked, 3)
	_inv("panel stays invisible", not fp.visible or fp.modulate.a > 0.5, 90)
	_inv("ring on another unit than the panel", (view.picked == null and not on) or (view.picked != null and int(view.picked) == tm.picked), 3)
	if fp.visible and fp._built and not fp._busy and fp.uid() == tm.picked:
		var v: Dictionary = view.units[tm.picked]
		_inv("panel holds an old copy of the unit", is_same(v, fp._ctx["v"]), 3)
		_inv("fallen look", fp._was_down == fp._fallen(), 20)
		_inv("wrong side", (fp.get_global_rect().get_center().x > app.size.x / 2.0) == (int(v["side"]) == 0), 3)
		if fp._mode() == "states": _inv("state rows", fp._rowsd.size() == fp._nums().size() + fp._effs().size(), 25)
		_inv("values old", str(fp._stats(fp._ctx, fp._vl)) == fp._vkey, 25)

func _tap(at: Vector2) -> void:
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = d
		e.position = at
		e.global_position = at
		root.push_input(e, true)

func _tapu(id: int) -> void:
	var r: Variant = tm._body407(id)
	if r is Rect2: _tap((r as Rect2).get_center())

func _btn(k: String) -> void:
	if fp.visible and fp._built and fp._hits.has(k) and fp._hits[k].visible: _tap(fp._hits[k].get_global_rect().get_center())

func _shot(k: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, k])

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _slot(row: int, lane: int) -> int:
	for k in view.units:
		var v: Dictionary = view.units[k]
		if int(v["side"]) == 0 and int(v["row"]) == row and int(v["lane"]) == lane: return int(k)
	return -1

const TEAM := [["HL-1", 3.0], ["PL-5", 1.0], ["SF-3", 1.0], ["HL-8", 3.0], ["WN-8", 3.0], ["PL-4", 2.0]]

# quick taps on everything while the fight runs, then until a picked unit falls, then until the end with the panel open
func _s_taps() -> void:
	await _new(12.0, TEAM, ["X4", "D1", "X6"])
	await _fight(1)
	await _wait(0.6)
	for i in 160:
		var ids: Array = view.units.keys()
		match rng.randi() % 7:
			0, 1, 2, 3: _tapu(int(ids[rng.randi() % ids.size()]))
			4: _btn("page")
			5: _btn("food")
			6: _tap(Vector2(app.size.x * 0.5, app.size.y * 0.3))
		for k in rng.randi() % 4: await process_frame
	await _wait(0.8)
	await _shot("taps")
	print("INFO after the taps: picked ", tm.picked, " panel ", fp.visible, " mode ", fp._mode() if fp.visible else "-")
	app.set_speed(2, false)
	var seen := 0
	while not view.is_ended and seen < 3:
		var al: Array = view.units.keys().filter(func(k): return view.units[k].get("down") != true)
		if al.is_empty(): break
		al.sort_custom(func(a, b): return float(view.units[a]["hp"]) / float(view.units[a]["maxHp"]) < float(view.units[b]["hp"]) / float(view.units[b]["maxHp"]))
		var id := int(al[0])
		app.battle.unpick()
		await _wait(0.1)
		app.battle._on_unit_tapped(id)
		var t0 := Time.get_ticks_msec()
		while view.units.has(id) and view.units[id].get("down") != true and not view.is_ended and Time.get_ticks_msec() - t0 < 12000:
			await process_frame
		if not view.is_ended and view.units.has(id) and view.units[id].get("down") == true:
			await _wait(0.4)
			if not fp._was_down: _bad("the unit fell, the panel did not turn dark")
			await _shot("fell%d" % seen)
			seen += 1
	print("INFO units that fell with the panel open: ", seen)
	if not view.is_ended and not tm.picked >= 0: app.battle._on_unit_tapped(int(view.units.keys()[0]))
	app.battle.skip_now()
	await _wait(1.5)
	print("INFO end: result ", app.battle.result_box.visible, " panel ", fp.visible, " picked ", tm.picked)
	if not app.battle.result_box.visible: _bad("no result card")
	if fp.visible: _bad("the panel is still open on the result card")
	for id in view.units.keys():
		_tapu(int(id))
		await process_frame
		if app.battle.result_box.visible and fp.visible: _bad("a tap under the result card opened the panel")
	await _shot("end")

# fight -> shop -> fight -> replay, panel used in each
func _s_loop() -> void:
	await _new(12.0, TEAM, ["X4", "D1", "X6"], 1.0)
	for turn in 2:
		await _fight(4)
		app.battle._on_unit_tapped(_slot(0, 0))
		await _wait(0.8)
		if not fp.visible or not fp._built: _bad("fight %d: no panel" % turn)
		await _shot("fight%d" % turn)
		# pause, look, change page, go on
		app.battle._on_stop()
		await _wait(0.2)
		_btn("page"); await _wait(0.2); _btn("page"); await _wait(0.3); _btn("food"); await _wait(0.3)
		if fp._mode() != "food": _bad("food list did not open in the pause: " + fp._mode())
		await _shot("pause%d" % turn)
		app.battle._on_stop()
		app.battle.skip_now()
		await _wait(1.2)
		if turn == 0:
			app.battle.replay_pressed.emit()
			await _wait(1.0)
			view = app.battle.view
			app.battle._on_unit_tapped(_slot(0, 0))
			await _wait(0.6)
			if not fp.visible: _bad("replay: no panel")
			print("INFO replay foods ", fp._foods.size(), " foods of slot 0 in the replay ", app.battle.slot_foods.get("0:0:0", []).size())
			await _shot("replay")
			app.battle.skip_now()
			await _wait(1.0)
		watch = false
		app._on_next()
		await _wait(2.2)
		print("INFO back: screen ", app.screen, " over ", app.P.get("over"))
		if app.screen != "prep": break
		if app.P["rn"].get("offer") is Dictionary: app.P["rn"]["offer"] = null
		var rf := {"at": "board", "row": 0.0, "lane": 0.0}
		for k in app.prep.cells:
			if app.prep.cells[k].ref == rf: app.prep.tapped(rf, app.prep.cells[k])
		await _wait(1.0)
		if not app.prep.dpanel.visible: _bad("shop after the fight: no panel")
		_tap(app.prep.dpanel._hits["food"].get_global_rect().get_center())
		await _wait(0.4)
		print("INFO shop panel ", app.prep.dpanel.visible, " ", app.prep.dpanel.prect, " foods ", app.prep.dpanel._foods.size())
		await _shot("shop%d" % turn)
		app.prep.sel = null
		app.render()

# summoned units, states that end, boss with 1,000,000,000 HP
func _s_boss() -> void:
	for rd in [20.0, 5.0, 10.0]:
		watch = false
		await _new(rd, TEAM, ["X4"])
		var rb: Variant = RB.run_boss_at(app.P)
		print("INFO round ", rd, " boss ", rb["boss"].get("name") if rb != null else "none")
		if rb == null: continue
		await _fight(1)
		await _wait(0.5)
		var b := -1
		for k in view.units:
			if int(view.units[k]["side"]) == 1 and str(view.units[k]["id"]) == str(rb["boss"]["id"]): b = int(k)
		if b < 0:
			_bad("no boss unit in round %d" % rd)
			continue
		_tapu(b)
		await _wait(1.0)
		print("INFO boss maxHp ", view.units[b]["maxHp"], " panel ", fp.visible, " ", fp.uid() == b, " ", fp.prect)
		await _shot("boss%d_1" % rd)
		if fp._long != null:
			for i in 30:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_WHEEL_DOWN
				e.pressed = true
				e.position = fp._list.get_global_rect().get_center()
				e.global_position = e.position
				root.push_input(e, true)
				var e2: InputEventMouseButton = e.duplicate()
				e2.pressed = false
				root.push_input(e2, true)
			await _wait(0.2)
			print("INFO long text scrolled ", fp._scroll, " of ", fp._stops[-1], " window ", fp._list.size.y, " text ", fp._total)
			await _shot("boss%d_e" % rd)
		_btn("page")
		await _wait(0.4)
		await _shot("boss%d_2" % rd)
		view.units[b]["burn"] = 32.0
		view.units[b]["shock"] = 13419.0
		for bk in tm.BUFF_KEYS + tm.DEBUFF_KEYS: view.units[b]["stat"][bk[0]] = 25.0
		view.playing = false
		await _wait(0.4)
		print("INFO b3 mode ", fp._mode(), " built ", fp._built, " busy ", fp._busy, " page ", fp._page, " nums ", fp._nums(), " effs ", fp._effs().size(), " list ", fp._list.visible, " fallen ", fp._fallen(), " same ", is_same(fp._ctx["v"], view.units[b]))
		await _shot("boss%d_3" % rd)
		view.playing = true
		app.battle.skip_now()
		await _wait(1.0)
		app._on_next()
		await _wait(1.0)

func _s_summon() -> void:
	var sm := []
	for id in app.cm:
		if JSON.stringify(app.cm[id]).contains("summon"): sm.append(id)
	print("INFO summoners ", sm)
	var team := []
	for i in 6: team.append([sm[i % sm.size()] if not sm.is_empty() else "HL-1", 1.0])
	await _new(12.0, team, ["X4", "D1", "X6"])
	await _fight(2)
	var start: Array = view.units.keys()
	app.battle._on_unit_tapped(int(start[0]))
	var t0 := Time.get_ticks_msec()
	var got := 0
	while not view.is_ended and Time.get_ticks_msec() - t0 < 25000 and got < 2:
		await process_frame
		for k in view.units:
			if not start.has(k):
				got += 1
				start.append(k)
				await _wait(0.3)
				app.battle._on_unit_tapped(int(k))
				await _wait(0.7)
				print("INFO summoned ", view.units[k]["id"] if view.units.has(k) else "gone", " foods ", fp._foods.size(), " panel ", fp.visible)
				if fp.visible and fp.uid() == int(k) and fp._foods.size() > 0: _bad("a summoned unit shows food")
				await _shot("summon%d" % got)
				break
	print("INFO summoned units seen ", got)
