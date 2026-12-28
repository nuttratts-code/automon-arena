extends "res://tests/click.gd"
# set 415k: the food button with mouse events (Input.parse_input_event): shop, fight (both sides), replay. args: --case few|many|none --shots <dir>
const OWN := ["PL-7", "SF-7", "PT-2", "HL-3", "PL-1", "WY-1"]
const SH := preload("res://scripts/shop.gd")
const FEW := {"T6": [], "S5": [], "S8": [[0, 1]], "D4": [[1, 0]], "C1": [], "X6": [[0, 0], [2, 0]], "X10": [], "T1": [], "U7": [[0, 1]]}
const MANY := {"T6": [], "S5": [], "S8": [[0, 1]], "S1": [], "S2": [], "S3": [], "S4": [], "S6": [], "S7": [], "S9": [], "T5": [], "T10": [], "T12": []}
const TEN := {"T6": [], "S5": [], "S8": [[0, 1]], "S1": [], "U3": [[0, 1]], "U5": [[0, 1]], "U6": [[0, 1]], "X1": [[0, 1]], "U2": [[0, 1]], "X4": [[0, 1]], "U4": [[0, 1]], "C3": [[0, 1]], "C4": [[0, 1]]}
const FOE_F := [{"id": "T6", "n": 1.0}, {"id": "S5", "n": 1.0}, {"id": "X10", "n": 1.0}, {"id": "U5", "n": 1.0, "s": [1.0, 0.0]}]

func _at_c(c: Control) -> String: return str(c.name)

func _ids(p: Node) -> Array: return p._foods.map(func(f): return f[1])

func _food_btn(p: Node, tag: String, want: Array) -> void:
	var h: Control = p._hits["food"]
	check(h.is_visible_in_tree() == not want.is_empty(), tag + ": the button shows only with foods")
	await _shot(tag + "-btn")
	if want.is_empty(): return
	await _click(h)
	check(p._mode() == "food", tag + ": a click on the button opens the list")
	await _shot(tag + "-list")
	if p._stops.size() > 1:
		var e := InputEventMouseButton.new()
		for i in p._stops.size():
			for down in [true, false]:
				e = InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_WHEEL_DOWN
				e.pressed = down
				await _send(e, _rect(p._list).get_center())
		await _fr(6)
		check(is_equal_approx(p._scroll, p._stops[-1]), tag + ": the wheel reaches the last food")
		await _shot(tag + "-end")
	await _click(h)
	check(p._mode() != "food", tag + ": a second click closes the list")

func _pick(b: Node, side: int, row: int, lane: int) -> bool:
	for u in b.view.units.values():
		if int(u["side"]) == side and int(u["row"]) == row and int(u["lane"]) == lane:
			await _tap(_rect(u["cell"]).get_center())
			await create_timer(0.35).timeout
			if b._panel().visible and b._panel().uid() == int(u["uid"]): return true
			print("INFO tap missed ", side, row, lane, " panel uid ", b._panel().uid(), " want ", u["uid"])
			b.view.unit_tapped.emit(u["uid"])
			await create_timer(0.35).timeout
			return b._panel().uid() == int(u["uid"])
	return false

func _pages() -> void:
	var a := OS.get_cmdline_user_args()
	var kind: String = a[a.find("--case") + 1]
	app.player_name = "ทดสอบ"
	var pic := a.has("--names") # pictures for the owner: the hub names, only the creatures shown
	if pic:
		app.chars = app.CH.with_names(app.chars, app.CH.hub_names())
		app.cm = app.T.make_char_map(app.chars)
	app.zoom_s = 0.0
	app.start_new_run(4242)
	app.P["rn"]["offer"] = null
	app.P["round"] = 11.0
	for i in 6: app.P["board"][i >> 1][i & 1] = {"uid": 500.0 + i, "id": OWN[i], "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["bench"][0] = {"uid": 506.0, "id": "WN-2", "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.screen = "prep"
	var bag: Dictionary = {"few": FEW, "ten": TEN, "many": MANY, "none": {"X10": [], "T1": []}}[kind]
	for id in bag:
		app.P["rn"]["bag"][id] = 2.0 if id == "S8" else 1.0
		if RR.rn_rec(id) == null: print("INFO not active ", id)
		for i in bag[id].size(): RR.rn_place(app.P, id, [float(bag[id][i][0]), float(bag[id][i][1])], load("res://scripts/rules.gd").RULES(), i == 1)
	app.render()
	await _fr(20)
	var shop := {}
	var dp: Node = app.prep.dpanel
	if kind == "ten": app.P["rn"]["at"]["U4"] = 506.0 # worn by the one on the bench
	for i in ([1] if kind == "ten" or pic else range(6)):
		var k := "b_%d_%d" % [i >> 1, i & 1]
		await _tap(_rect(app.prep.cells[k]).get_center())
		await create_timer(0.35).timeout
		var u: Dictionary = app.P["board"][i >> 1][i & 1]
		check(dp.visible and dp._ctx.get("u") != null and is_same(dp._ctx["u"], u), "shop %s: the click opens its panel" % k)
		shop[i] = _ids(dp)
		print("INFO shop %s %s %d %s" % [k, u["id"], shop[i].size(), shop[i]])
		if i == 1 or i == 2: await _food_btn(dp, "%s-shop%d" % [kind, i], shop[i])
	await _tap(_rect(app.prep.cells["n_0"] if app.prep.cells.has("n_0") else app.prep.cells.values()[-1]).get_center())
	await create_timer(0.35).timeout
	print("INFO bench ", dp._ctx.get("u", {}).get("id"), " ", _ids(dp))
	# a fight against a team with foods of its own (or none)
	var foe := []
	var fi := ["WN-2", "HL-3", "PT-2", "HL-4", "PL-5", "WY-5"]
	for i in 6: foe.append({"id": fi[i], "level": 1.0, "row": float(i >> 1), "lane": float(i & 1)})
	var ff: Array = [] if kind == "none" else FOE_F
	if kind == "ten":
		ff = []
		for id in TEN: ff.append({"id": id, "n": 1.0, "s": [1.0, 0.0]} if not TEN[id].is_empty() else {"id": id, "n": 1.0})
	var team: Array = SH.team_entries(app.P)
	var rn: Array = RR.rn_compact(app.P)
	var ps: Dictionary = app.player_side(team, rn, 0.0)
	var fo: Dictionary = app.foe_units(foe, 100.0, 11.0, ff, 0.0)
	var res: Dictionary = app._sim(ps, fo, {})
	app.replays.append(load("res://scripts/save.gd").replay_entry(11.0, team, foe, res, rn, 0.0, 100.0, ff, 0.0))
	app._show_battle(app.show_result_of(team, foe, res, rn, 0.0, 100.0, 11.0, ff, 0.0), app.view_map(foe), "415k", [app._rn_battle(rn, team), app._rn_battle(ff, foe)], false, {"team": team, "boss": null})
	await _fight_part(kind, "fight", shop)
	if kind == "few" and not pic:
		app.battle.skip_now()
		await create_timer(0.8).timeout
		app.watch_replay(app.replays.size() - 1)
		await _fight_part(kind, "replay", shop)
	print("INFO bad ", fails)

func _fight_part(kind: String, tag: String, shop: Dictionary) -> void:
	var b: Node = app.battle
	var k := 0
	while (not b.visible or not b.view.playing) and k < 600:
		await process_frame
		k += 1
	while b.view.clock < 1500.0: await process_frame
	b.view.pause()
	var pic := OS.get_cmdline_user_args().has("--names")
	for i in ([1] if kind == "ten" or pic else range(6)):
		check(await _pick(b, 0, i >> 1, i & 1), "%s own %d: panel" % [tag, i])
		var p: Node = b._panel()
		check(_ids(p) == shop[i], "%s own %d: %s, in the shop %s" % [tag, i, _ids(p), shop[i]])
		if i == 1 and tag == "fight": await _food_btn(p, "%s-%s-own" % [kind, tag], _ids(p))
	var foe_n := []
	for i in ([2] if kind == "ten" or pic else range(6)):
		check(await _pick(b, 1, i >> 1, i & 1), "%s foe %d: panel" % [tag, i])
		foe_n.append(_ids(b._panel()))
		if i == 2: await _food_btn(b._panel(), "%s-%s-foe" % [kind, tag], foe_n[-1])
	print("INFO ", tag, " foe ", foe_n)
	if kind == "ten":
		check(foe_n[0].size() >= 10, "ten: the foe has 10 or more")
		return
	if pic: return
	var want: Array = [[], [], [], [], [], []] if kind == "none" else [2, 2, 2, 1, 1, 1]
	check(foe_n.map(func(x): return x.size()) == want.map(func(x): return x.size() if x is Array else x), "%s foe counts %s" % [tag, foe_n.map(func(x): return x.size())])
