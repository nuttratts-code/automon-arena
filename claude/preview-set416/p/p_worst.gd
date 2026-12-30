extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416c: one real fight (bot team <i> of round <round> as the player, the foe the game picks itself, seed 4244 = p_find.gd), started with the fight button.
# args: <out> <round> <i> [play] · V-Sync on, window in front. play = stops in the shop, the owner presses fight himself, the window stays open
# up to 75 s = the whole fight at x1; longer = x8 up to 4 s before the busiest 5 s, then 12 s at x1
func _line(n: String, l: Array) -> void: # l = [clock, ms]
	var m := l.map(func(x): return x[1])
	m.sort()
	var sum := 0.0
	for x in m: sum += x
	print("INFO   %s: %.0f pictures a second, middle %.1f, 95%% %.0f, worst %.0f ms, over 20: %d %%, over 33: %d, over 50: %d, of %d" % [n, m.size() * 1000.0 / sum, m[m.size() / 2], m[int(m.size() * 0.95)], m[-1],
		100 * m.filter(func(x): return x > 20.0).size() / m.size(), m.filter(func(x): return x > 33.4).size(), m.filter(func(x): return x > 50.0).size(), m.size()])
func _initialize() -> void:
	await _boot("")
	var round := int(A[1])
	var t: Dictionary = load("res://scripts/botteams.gd").BOT_TEAMS()["rounds"][mini(round, 19) - 1][int(A[2])]
	app.P["round"] = float(round)
	app.P["fp"] = float(int(t["pw"]))
	for r in app.P["board"]: for q in r.size(): r[q] = null
	var by := {}
	for i in t["team"].size():
		var u: Dictionary = t["team"][i]
		by["%d,%d" % [u["row"], u["lane"]]] = 900.0 + i
		app.P["board"][int(u["row"])][int(u["lane"])] = {"uid": 900.0 + i, "id": u["id"], "level": float(u["level"]), "perm": u.get("perm", {}).duplicate(), "paid": 3.0}
	var rn: Dictionary = app.P["rn"]
	for x in t["rn"]:
		rn["bag"][x["id"]] = float(x["n"])
		if x.has("s"): rn["at"][x["id"]] = by["%d,%d" % [x["s"][0], x["s"][1]]]
		if x.has("p"): rn["pt"][x["id"]] = by["%d,%d" % [x["p"][0], x["p"][1]]]
		if x.has("t"): rn["ft"][x["id"]] = x["t"].duplicate()
	app.zoom_s = 0.6
	app.set_speed(1, false)
	app.render()
	if A.size() > 3 and A[3] == "play":
		DisplayServer.window_move_to_foreground()
		print("DONE play")
		return
	for i in 60: await process_frame
	var a := Time.get_ticks_usec()
	app._on_fight()
	await process_frame
	await process_frame
	var press := (Time.get_ticks_usec() - a) / 1000
	if app.screen != "battle":
		print("FAIL no fight")
		quit(1)
		return
	var ts := []
	for e in view.events:
		if not e["k"] in ["start", "end", "stat", "cdl", "set", "burnLeft", "proc", "attack"]: ts.append(float(e["t"]))
	var j := 0
	var best := 0
	var at := 0.0
	for i in ts.size():
		while ts[i] - ts[j] >= 5000.0: j += 1
		if i - j + 1 > best:
			best = i - j + 1
			at = ts[j]
	var len: float = float(view.result["timeMs"])
	print("INFO round %d team %d: %.1f s, %d things shown, busiest 5 s = %d from %.1f s, press %d ms" % [round, int(A[2]), len / 1000.0, ts.size(), best, at / 1000.0, press])
	while not view.playing: await process_frame
	var till := INF
	if len > 75000.0:
		app.set_speed(8, false)
		while view.clock < at - 4000.0 and not view.is_ended: await process_frame
		app.set_speed(1, false)
		for i in 10: await process_frame
		till = view.clock + 12000.0
	var l := []
	var was := Time.get_ticks_usec()
	while not view.is_ended and view.clock < till:
		var c: float = view.clock
		await process_frame
		var now := Time.get_ticks_usec()
		l.append([c, (now - was) / 1000.0])
		was = now
	_line("whole fight" if till == INF else "12 s of it", l)
	# the worst 5 s in a row
	var low := INF
	var part := []
	var k := 0
	var s := 0.0
	for i in l.size():
		s += l[i][1]
		while s - l[k][1] >= 5000.0:
			s -= l[k][1]
			k += 1
		if s >= 4900.0 and (i - k + 1) / s < low:
			low = (i - k + 1) / s
			part = l.slice(k, i + 1)
	if not part.is_empty(): _line("worst 5 s, from %.1f s" % (part[0][0] / 1000.0), part)
	var bad := l.duplicate()
	bad.sort_custom(func(x, y): return x[1] > y[1])
	print("INFO   worst pictures: %s (focus %s)" % [", ".join(PackedStringArray(bad.slice(0, 5).map(func(x): return "%.0f ms at %.1f s" % [x[1], x[0] / 1000.0]))), DisplayServer.window_is_focused()])
	print("DONE")
	quit()
