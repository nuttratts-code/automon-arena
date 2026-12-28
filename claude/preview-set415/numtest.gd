extends SceneTree
# set 415e: every kind of number on the creatures, from 1 to the biggest, in one stopped fight of a COPY of the main sample (nfmt patched in, see notes).
# args: <out>
const DMG := ["hit", "shock", "burn", "reflect"]
const GOOD := ["+heal", "+armor", "+revive", "+hpUp", "+atkUp", "+multiUp", "+burnHitUp", "+shockHitUp", "+armorHitUp", "+healHitUp", "+cdPct"]
const TAGS := [1.0, 88.0, 999.0, 9940.0, 999000.0, 90368550.0]
var out := ""
var view: Node
var app: Control

func _shot(f: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/" + f)

# what leaves the window, what runs into the number of another creature
func _check(tag: String) -> void:
	var win := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var rs := []
	for f in view.nums.live:
		var n: Control = f["n"]
		var r: Rect2 = n.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, n.size)
		if not win.encloses(r): print("INFO ", tag, " OUTSIDE ", f["id"], " ", f["why"], " ", n.text, " ", r)
		for o in rs:
			if o[0] != f["id"] and (o[1] as Rect2).grow(-1.0).intersects(r): print("INFO ", tag, " TOUCH ", o[0], " ", o[2], " x ", f["id"], " ", n.text)
		rs.append([f["id"], r, n.text])
	print("INFO ", tag, " numbers ", rs.size(), " texts ", rs.map(func(o): return o[2]))

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://numtest-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var ids := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": ids[n], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][n], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await create_timer(0.35).timeout
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 900:
		await process_frame
		k += 1
	view = app.battle.view
	while view.playing and view.clock < 2500.0: await process_frame
	view.playing = false
	await create_timer(1.5).timeout
	var us := []
	for id in view.units:
		if not view.units[id]["down"]: us.append(id)
	print("INFO units ", us.size(), " window ", root.size)
	if view.nums == null: view._num(us[0], 1.0, "hit")
	view.nums.hold = true
	var sets := {"n1": [1.0], "n2": [12.0, 88.0], "n3": [999.0, 134.0], "n4": [9999.0], "n5": [10000.0, 15261.0, 999999.0, 1234567.0, 9999999.0, 90368550.0]}
	for s in sets:
		view.nums.clear()
		for i in us.size():
			view._num(us[i], sets[s][i % sets[s].size()], DMG[i % 4])
			view._num(us[i], sets[s][i % sets[s].size()], GOOD[i % 11])
		view.nums.seek(0.2)
		_check(s)
		await _shot(s + ".png")
	# worst case: four hurts + four gains on every creature at once
	view.nums.clear()
	for i in us.size():
		for w in DMG: view._num(us[i], 9999.0, w)
		for w in ["+heal", "+armor", "+atkUp", "+shockHitUp"]: view._num(us[i], 9999.0, w)
	view.nums.seek(0.2)
	view.nums.seek(0.1)
	_check("pile")
	await _shot("pile.png")
	view.nums.clear()
	# what no number is made for: the sorts of damage apply() leaves out
	for w in ["execute", "link", "skill", "storm", "counter", "armorBreak", "downSkill"]:
		view.apply({"t": view.clock, "k": "dmg", "to": us[0], "from": us[-1], "amount": 5.0, "absorbed": 0.0, "why": w})
		print("INFO why ", w, " numbers ", view.nums.live.size())
		view.nums.clear()
	for j in TAGS.size():
		for id in us:
			var v: Dictionary = view.units[id]
			var x: float = TAGS[j]
			for key in ["armor", "burn", "shock"]: v[key] = x
			var st: Dictionary = v["stat"] if v.get("stat") is Dictionary else {}
			for key in ["atk", "burnHit", "shockHit", "armorHit", "healHit"]: st[key] = x
			st["multi"] = minf(x, 9.0)
			v["stat"] = st
			view._paint(v)
		await create_timer(0.7).timeout
		await _shot("tag%d.png" % j)
	print("DONE")
	quit()
