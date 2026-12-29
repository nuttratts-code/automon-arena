extends "D:/GitHub/automon-arena/claude/preview-set415/k/p_live.gd"
# set 416: where does the time of every picture go, from the press on the fight button on? Measures only, changes nothing in the game.
# args: <out> <early|mid|late|boss> <seconds> <vsync|free> ; run ALONE, WITHOUT --fixed-fps (p_run.sh)
# Every node with a _process of its own is called from here, one after the other, so that each one's time is known.
const SHOPR := preload("res://scripts/shop.gd")
var A := OS.get_cmdline_user_args()
var man := []          # nodes called from here
var pt := {}           # name -> us, this picture
var sums := {}         # name -> us, all pictures of a phase
var rows := []
var caller: Node
func _process(_d: float) -> bool: return false

class Caller extends Node:
	var own: Object
	func _process(d: float) -> void: own._call_all(d)

func _collect() -> void:
	for n in root.find_children("*", "", true, false):
		if n == caller or n.get_script() == null or not n.is_processing(): continue
		if not n.has_method("_process"): continue
		n.set_process(false)
		if not man.has(n): man.append(n)

func _name(n: Node) -> String:
	return (n.get_script() as Script).resource_path.get_file() if (n.get_script() as Script).resource_path != "" else "inner:" + str(n.get_parent().name)

func _call_all(d: float) -> void:
	pt = {}
	man = man.filter(func(n): return is_instance_valid(n) and n.is_inside_tree())
	for n in man:
		if not n.can_process(): continue
		var t := Time.get_ticks_usec()
		n._process(d)
		var k := _name(n)
		pt[k] = int(pt.get(k, 0)) + Time.get_ticks_usec() - t

func _watch(n: String, secs: float, stop: Callable = Callable()) -> void: # every picture from now on
	var rid := root.get_viewport_rid()
	var t0 := Time.get_ticks_usec()
	var was := t0
	rows = []
	sums = {}
	var i0: int = view.idx
	while was - t0 < secs * 1.0e6:
		if stop.is_valid() and stop.call(): break
		if rows.size() % 15 == 0: _collect()
		var c0 := Time.get_ticks_usec()
		await RenderingServer.frame_pre_draw
		var mid := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var end := Time.get_ticks_usec()
		await process_frame
		var now := Time.get_ticks_usec()
		var nodes := 0
		for k in pt:
			nodes += int(pt[k])
			sums[k] = int(sums.get(k, 0)) + int(pt[k])
		var ev := {}
		for e in view.events.slice(i0, view.idx): ev[e["k"]] = int(ev.get(e["k"], 0)) + 1
		i0 = view.idx
		var fx: Node = view.afx
		rows.append({"ms": (now - was) / 1000.0, "at": (was - t0) / 1000.0, "scr": nodes / 1000.0, "flush": (mid - c0 - nodes) / 1000.0, "draw": (end - mid) / 1000.0, "rest": (now - end) / 1000.0,
			"gpu": RenderingServer.viewport_get_measured_render_time_gpu(rid), "cpu": RenderingServer.viewport_get_measured_render_time_cpu(rid), "pt": pt.duplicate(), "ev": ev, "clock": view.clock,
			"fx": "%d strikes %d hits %d buffs" % [fx.live.size(), fx.hits.size(), fx.bufs.size()] if fx != null else ""})
		was = now
	_tell(n)

func _tell(n: String) -> void:
	if rows.is_empty(): return
	var col := func(k: String) -> Array:
		var l := rows.map(func(r): return float(r[k]))
		l.sort()
		return l
	var m: Array = col.call("ms")
	print("INFO [%s] %s: %d pictures, middle %.1f ms, 95%% %.1f, 99%% %.1f, worst %.1f | over 16.7: %d, over 33: %d, over 50: %d" % [A[1], n, m.size(), m[m.size() / 2], m[int(m.size() * 0.95)], m[int(m.size() * 0.99)], m[-1],
		m.filter(func(x): return x > 16.7).size(), m.filter(func(x): return x > 33.4).size(), m.filter(func(x): return x > 50.0).size()])
	var parts := []
	for k in ["scr", "flush", "draw", "rest", "gpu", "cpu"]:
		var l: Array = col.call(k)
		parts.append("%s %.1f/%.1f" % [k, l[l.size() / 2], l[int(l.size() * 0.95)]])
	print("INFO    middle/95%%: %s" % ", ".join(PackedStringArray(parts)))
	var ks := sums.keys()
	ks.sort_custom(func(a, b): return sums[a] > sums[b])
	print("INFO    scripts, mean per picture: %s" % ", ".join(PackedStringArray(ks.slice(0, 9).map(func(k): return "%s %.2f" % [k, sums[k] / 1000.0 / rows.size()]))))
	var bad := rows.duplicate()
	bad.sort_custom(func(a, b): return a["ms"] > b["ms"])
	for r in bad.slice(0, int(OS.get_environment("TOP")) if OS.has_environment("TOP") else 4):
		var p: Dictionary = r["pt"]
		var q := p.keys()
		q.sort_custom(func(a, b): return p[a] > p[b])
		print("INFO    %.0f ms @%.0f (clock %.0f) scr %.0f flush %.0f draw %.0f rest %.0f gpu %.0f | %s | %s | %s" % [r["ms"], r["at"], r["clock"], r["scr"], r["flush"], r["draw"], r["rest"], r["gpu"],
			", ".join(PackedStringArray(q.slice(0, 3).map(func(k): return "%s %.0f" % [k, p[k] / 1000.0]))), r["ev"], r["fx"]])

func _board(ids: Array, lv: float) -> void:
	for i in ids.size():
		app.P["board"][SLOTS[i][0]][SLOTS[i][1]] = {"uid": 900.0 + i, "id": ids[i], "level": lv, "perm": {}, "paid": 3.0}

func _ms(c: Callable) -> float:
	var t := Time.get_ticks_usec()
	c.call()
	return (Time.get_ticks_usec() - t) / 1000.0

func _initialize() -> void:
	await _boot(A[0])
	if A[3] == "vsync": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	if OS.has_environment("GPU"): RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print("INFO debugger attached: %s, vsync mode %d, window %s" % [EngineDebugger.is_active(), DisplayServer.window_get_vsync_mode(), DisplayServer.window_get_size()])
	print("INFO fx_prepare %.0f ms" % _ms(func(): view.fx_prepare()))
	app.zoom_s = 0.6 # as in the game
	app.set_speed(1, false)
	caller = Caller.new()
	caller.own = self
	caller.process_priority = 100000
	root.add_child(caller)
	var way: Dictionary = {"early": [2.0, ["PL-1", "SF-1", "WN-1"], 1.0], "mid": [7.0, ["PL-2", "SF-2", "WN-2", "HL-1", "PT-1", "WY-1"], 2.0],
		"late": [12.0, ["PL-7", "SF-7", "WN-7", "HL-7", "PT-4", "WY-7"], 3.0], "fire": [12.0, ["PL-1", "PL-2", "PL-3", "PL-4", "PL-5", "PL-6"], 3.0], "bolt": [12.0, ["SF-1", "SF-2", "SF-3", "SF-4", "SF-5", "SF-6"], 3.0]}
	for w in A[1].split(","):
		if w == "early": pass
		app.start_new_run(4244)
		app.P["rn"]["offer"] = null
		app.P["round"] = way[w][0]
		app.P["op"] = true
		_board(way[w][1], way[w][2])
		app.render()
		print("INFO ======== %s" % w)
		await _watch("%s shop standing still" % w, 2.0)
		# the parts of the press, each one alone
		var foe: Variant = app.next_foe()
		var ps: Dictionary = app.player_side(SHOPR.team_entries(app.P), [], 0.0)
		var fo: Dictionary = app.foe_units(foe["team"], foe["pct"], app.P["round"], foe["rn"] if foe.get("rn") is Array else [], foe.get("s", 0.0)) if foe != null else {"units": [], "opts": {}}
		var r1 := [null]
		var t1 := _ms(func(): r1[0] = app._sim(ps, fo, {}))
		var t2 := _ms(func(): r1[0] = app._sim(ps, fo, {"detail": true, "live": true, "cdlog": true}))
		print("INFO parts: fight counted once %.0f ms, counted again with details %.0f ms (%d events, %.1f s), save_run %.0f, _save_replays %.0f" % [t1, t2, r1[0]["events"].size(), float(r1[0]["timeMs"]) / 1000.0, _ms(func(): app.save_run()), _ms(func(): app._save_replays())])
		app.confirm_runes = true
		var press := _ms(func(): app._on_fight())
		print("INFO press on fight: %.0f ms in one picture (screen %s, foe %s)" % [press, app.screen, "bot" if foe != null else "none"])
		if app.screen != "battle":
			print("FAIL no fight")
			continue
		await _watch("%s camera move" % w, 6.0, func() -> bool: return view.playing)
		await _watch("%s opening beats" % w, 12.0, func() -> bool: return view.clock > 1.0)
		await _watch("%s fight" % w, float(A[2]), func() -> bool: return view.is_ended)
		await _watch("%s end of the fight, result card" % w, 3.0)
	print("DONE")
	quit()
