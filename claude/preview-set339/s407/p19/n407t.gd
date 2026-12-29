# set 407n check: tribe counts shop = table = fight (foods in), shield / tags / bars of every creature in the upper row, boss. args: <out> <part: tribe|row|boss>
extends SceneTree
const T := preload("res://scripts/team.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
var out := ""
var app: Control
var bad := 0
func _wait(s: float) -> void: await create_timer(s).timeout
func _shot(k: String) -> void:
	await _wait(0.35)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, k])
func _say(k: String, ok: bool, t: String = "") -> void:
	if not ok: bad += 1
	print("INFO ", "ok   " if ok else "BAD  ", k, " ", t)
func _pos(d: Dictionary) -> Dictionary:
	var o := {}
	for k in d: if float(d[k]) > 0.0: o[k] = float(d[k])
	return o
func _new(round: float, team: Array, foods: Dictionary) -> void:   # foods: id -> {"n","at","ft"}
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	for n in team.size(): app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": team[n], "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = round
	app.P["wins"] = minf(round - 1.0, 7.0)
	app.P["rn"]["bag"] = {}
	for f in foods:
		app.P["rn"]["bag"][f] = foods[f]["n"]
		if foods[f].has("at"): app.P["rn"]["at"][f] = foods[f]["at"]
		if foods[f].has("ft"):
			if not (app.P["rn"].get("ft") is Dictionary): app.P["rn"]["ft"] = {}
			app.P["rn"]["ft"][f] = foods[f]["ft"]
	app.screen = "prep"
	app.render()
	await _wait(0.8)
func _fight() -> void:
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var n := 0
	while (not app.battle.visible or not app.battle.view.playing) and n < 400:
		await process_frame
		n += 1
	app.battle.view.advance(300.0)
	app.battle.view.playing = false
	await _wait(0.6)
	app.battle.unpick()

func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	await call("_p_" + OS.get_cmdline_user_args()[1])
	print("INFO bad ", bad)
	print("DONE")
	quit()

func _p_tribe() -> void:
	var st := "เหล็กกล้า"
	var five := ["HL-1", "HL-2", "HL-3", "HL-4", "HL-5"]
	var cases := [["none", five + ["PL-1"], {}], ["flag", five + ["PL-1"], {"T8": {"n": 1.0, "ft": [st]}}], ["blood", five + ["PL-1"], {"D1": {"n": 1.0, "at": [2.0, 1.0]}}],
		["blood_same", five + ["PL-1"], {"D1": {"n": 1.0, "at": [0.0, 0.0]}}], ["flag_absent", five + ["PL-1"], {"T8": {"n": 1.0, "ft": ["วายุ"]}}],
		["flag2_blood", ["HL-1", "HL-2", "HL-3", "PL-1"], {"T8": {"n": 2.0, "ft": [st, "เพลิงเผา"]}, "D1": {"n": 1.0, "at": [1.0, 1.0]}}], ["same_id", ["HL-1", "HL-1", "HL-2", "PL-1"], {}], ["empty", [], {}]]
	for c in cases:
		await _new(6.0, c[1], c[2])
		var t0 := Time.get_ticks_usec()
		var shop: Dictionary = app.board_tribes(app.P)
		var us := Time.get_ticks_usec() - t0
		var table: Array = app.popups._tribe_now(app.P)
		_say(c[0] + ": shop = table", _pos(shop) == _pos(table[0]), "%s · %d us" % [_pos(shop), us])
		if c[0] == "flag" or c[0] == "none": await _shot("shop_" + c[0])
		if c[1].is_empty(): continue
		await _fight()
		var col: Button = app.battle._cols[0]
		var on := {}
		for e in app.battle.view.events:
			if e["k"] == "start":
				on = e["tribes"][0]
				break
		_say(c[0] + ": fight = shop", _pos(col.counts) == _pos(shop), str(_pos(col.counts)))
		var ts: Array = load("res://scripts/rules.gd").RULES()["tribeSteps"]
		var want := {}
		for t in shop:
			for i in ts.size(): if float(shop[t]) >= float(ts[i]): want[t] = int(ts[i])
		_say(c[0] + ": step of the real fight = step of the number", str(on).replace(".0", "") == str(want), "%s / %s" % [on, want])
		if c[0] == "flag": await _shot("fight_flag")

func _p_row() -> void:
	var ids: Array = app.cm.keys()
	ids.sort()
	var worst := 99.0
	var n_u := 0
	for i in range(0, ids.size(), 6):
		var six := ids.slice(i, i + 6)
		await _new(12.0, six, {})
		await _fight()
		var tm: Control = app.battle._team
		var j := 0
		for v in app.battle.view.units.values():
			v["armor"] = [7.0, 70.0, 125.0, 1250.0, 12500.0, 999999.0][j % 6]
			v["burn"] = 36.0
			v["shock"] = 9.0
			j += 1
		tm.queue_redraw()
		await _wait(0.25)
		var k: float = tm._scale407()
		var names := {}
		for v in app.battle.view.units.values():
			var br: Variant = tm._bar_rect(v)
			if br == null: continue
			n_u += 1
			var drawn: Rect2 = tm._bar287[int(v["uid"])]
			if drawn != br: _say("%s bar rect = drawn bar" % v["id"], false, "%s %s" % [drawn, br])
			for c in tm._chip_rows[int(v["uid"])][1]: names[c] = (c as Control).get_rect()
			var x: Variant = tm._body407(int(v["uid"]))
			if int(v["lane"]) == 0 and x != null: worst = minf(worst, (float(tm._tagtop[int(v["uid"])]) - (x as Rect2).end.y) * k)
		for a in tm._arm299:   # shield ink = 19 px in a 27 px cell (4 empty px round it), 1 px edge
			var ink := Rect2((a[0] as Rect2).position * k + Vector2(3, 3), Vector2(21, 21))
			for c in names:
				var cr := Rect2((names[c] as Rect2).position * k, (names[c] as Rect2).size * k)
				if ink.intersects(cr): _say("shield on a tag", false, "%s %s %s" % [a[1], ink, cr])
		await _shot("row_%d" % (i / 6))
	print("INFO units ", n_u, " · upper row: feet under the tag's upper edge, worst px ", snappedf(-worst, 0.1))

func _p_boss() -> void:
	for r in [5.0, 10.0, 15.0, 20.0]:
		await _new(r, ["HL-8", "PL-5", "SF-3", "HL-1", "WN-8", "PT-1"], {})
		await _fight()
		for v in app.battle.view.units.values():
			if int(v["side"]) == 1:
				var tm: Control = app.battle._team
				v["armor"] = 1250.0; v["burn"] = 120.0; v["shock"] = 48.0
				print("INFO round ", r, " ", v["id"], " lane ", v["lane"], " cells ", v.get("cells"), " boss ", v.get("boss"), " bar ", tm._bar_rect(v), " foe col ", _pos(app.battle._cols[1].counts))
		await _shot("boss_%d" % int(r))
