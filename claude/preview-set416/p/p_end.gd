extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416c: the stop at the result card. The fight of p_worst.gd (round, bot team), V-Sync on, x8 up to 5 s before the end, then x1; two matches one after the other.
# args: <out> <round> <i> [how] · measures only. how: "" = as it is
# Each picture is split: scr = scripts and tweens (process_frame to frame_pre_draw), draw = building + sending the picture, rest = after it (waiting included)
const PBK := preload("res://scripts/ui/plate_bake.gd")
var marks := []
func _t(n: String, c: Callable) -> void:
	var t := Time.get_ticks_usec()
	c.call()
	marks.append("%s %.1f" % [n, (Time.get_ticks_usec() - t) / 1000.0])
func _team_of(round: int, i: int) -> void:
	var t: Dictionary = load("res://scripts/botteams.gd").BOT_TEAMS()["rounds"][mini(round, 19) - 1][i]
	app.P["round"] = float(round)
	app.P["fp"] = float(int(t["pw"]))
	app.P["over"] = false
	app.P["hearts"] = 5.0
	app.P["rn"]["offer"] = null
	for r in app.P["board"]: for q in r.size(): r[q] = null
	var by := {}
	for j in t["team"].size():
		var u: Dictionary = t["team"][j]
		by["%d,%d" % [u["row"], u["lane"]]] = 900.0 + j
		app.P["board"][int(u["row"])][int(u["lane"])] = {"uid": 900.0 + j, "id": u["id"], "level": float(u["level"]), "perm": u.get("perm", {}).duplicate(), "paid": 3.0}
	var rn: Dictionary = app.P["rn"]
	for x in t["rn"]:
		rn["bag"][x["id"]] = float(x["n"])
		if x.has("s"): rn["at"][x["id"]] = by["%d,%d" % [x["s"][0], x["s"][1]]]
		if x.has("p"): rn["pt"][x["id"]] = by["%d,%d" % [x["p"][0], x["p"][1]]]
		if x.has("t"): rn["ft"][x["id"]] = x["t"].duplicate()
	app.confirm_runes = true
	app.render()
func _fin() -> void: # what battle.gd _finished does, timed
	marks.append("ended at clock %.0f" % view.clock)
	_t("on_battle_finished", func(): app.on_battle_finished())
	_t("  recap alone again", func(): app.battle._fill_recap(view.result))
func _one(n: String, msgs := 0) -> void:
	marks = []
	var had: Array = PBK._cache.keys()
	for i in 60: await process_frame
	app.set_speed(1, false)
	app._on_fight()
	if app.screen != "battle":
		print("FAIL no fight")
		return
	app.pending_end["r"]["msgs"] = ["ก", "ข", "ค", "ง", "จ", "ฉ"].slice(0, msgs)
	while not view.playing: await process_frame
	var op := []
	var was := Time.get_ticks_usec()
	while view.clock < 1500.0: # the opening at x1: the plates are painted beside it since fix6
		await process_frame
		op.append((Time.get_ticks_usec() - was) / 1000.0)
		was = Time.get_ticks_usec()
	var osum := 0.0
	for x in op: osum += x
	print("INFO opening: %.0f pictures a second, over 20: %d of %d, worst %.0f ms" % [op.size() * 1000.0 / osum, op.filter(func(x): return x > 20.0).size(), op.size(), op.max()])
	app.set_speed(8, false)
	var len: float = float(view.result["timeMs"])
	while view.clock < len - 5000.0 and not view.is_ended: await process_frame
	app.set_speed(1, false)
	for i in 10: await process_frame
	var rows := []
	var left := 60
	print("INFO plates before the last 5 s: %d" % PBK._cache.size())
	var tex0: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
	while left > 0:
		if view.is_ended: left -= 1
		var a := Time.get_ticks_usec()
		await RenderingServer.frame_pre_draw
		var b := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var c := Time.get_ticks_usec()
		await process_frame
		var d := Time.get_ticks_usec()
		rows.append([(d - a) / 1000.0, (b - a) / 1000.0, (c - b) / 1000.0, (d - c) / 1000.0, view.clock, 60 - left, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), PBK._cache.size()])
	print("INFO ==== %s: %.1f s, focus %s, picture memory +%.1f MB" % [n, len / 1000.0, DisplayServer.window_is_focused(), (rows[-1][7] - tex0) / 1048576.0])
	print("INFO   %s" % " | ".join(PackedStringArray(marks)))
	for k in PBK._cache.keys(): # plates worked out since the shop: how long does each one take, alone
		if had.has(k) or A.size() > 3: continue
		var q: PackedStringArray = str(k).split("|")
		var keep: Variant = PBK._cache[k]
		PBK._cache.erase(k)
		var t := Time.get_ticks_usec()
		PBK.tex(Array(q[0].split(",")), int(q[1]) / PBK.D, int(q[2]) / PBK.D, int(q[3]), float(q[4]))
		print("INFO   new plate %s: %.0f ms" % [k, (Time.get_ticks_usec() - t) / 1000.0])
		PBK._cache.erase(k)
		PBK._cache[k] = keep
	var bad := rows.duplicate()
	bad.sort_custom(func(x, y): return x[0] > y[0])
	for r in bad.slice(0, 5): print("INFO   %.0f ms: scr %.0f draw %.0f rest %.0f | clock %.0f, picture %d after the end, pipelines %d, plates so far %d" % [r[0], r[1], r[2], r[3], r[4], r[5], r[6], r[8]])
func _initialize() -> void:
	await _boot("")
	app.zoom_s = 0.6
	for c in view.ended.get_connections(): view.ended.disconnect(c["callable"])
	view.ended.connect(func(_w, _t2): _fin())
	for k in 2:
		_team_of(int(A[1]), int(A[2]))
		await _one("match %d, %d messages" % [k + 1, k * 6], k * 6)
		app._on_next()
		for i in 90: await process_frame
	print("DONE")
	quit()
