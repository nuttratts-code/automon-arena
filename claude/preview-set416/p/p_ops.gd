extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416g: the shop's buttons alone, one run seed = the same cards in old and new game, V-Sync on. args: <out>. About 20 s.
# per press: ms of the press itself (real ms, no function clock) and the longest of the 5 pictures from it on. Last line: ms of single pieces.
var out := {}
func _op(n: String, f: Callable) -> void:
	await _wait(0.45)
	_on(n)
	await process_frame
	var t := Time.get_ticks_usec()
	f.call()
	var a := (Time.get_ticks_usec() - t) / 1000.0
	var k := recs.size()
	for i in 6: await process_frame
	var w := 0.0
	for r in recs.slice(k): w = maxf(w, r[1])
	if not out.has(n): out[n] = []
	out[n].append("%.0f/%.0f" % [a, w])
func _piece(n: String, f: Callable, times := 5) -> void:
	var v := []
	for i in times:
		var t := Time.get_ticks_usec()
		f.call()
		v.append((Time.get_ticks_usec() - t) / 1000.0)
	v.sort()
	print("INFO piece %s: %.2f ms" % [n, v[times / 2]])
func _initialize() -> void:
	part = "ops"
	await _launch()
	var g := recs.filter(func(r): return r[0] == "name: go").map(func(r): return r[1])
	g.sort()
	out["name, first shop"] = ["%.0f, then %.0f" % [g[-1], g[-2]]]
	app.start_new_run(416)
	await _wait(0.5)
	_go_round(12, 4)
	app.P["gold"] = 90.0
	app.render()
	for i in 4: await _op("lock / unlock", func(): pr.btn_lock.pressed.emit())
	for i in 5: await _op("reroll", func(): pr.btn_reroll.pressed.emit())
	for i in 3: await _op("tap b_%d_0, open" % i, func(): pr.tapped({"at": "board", "row": float(i), "lane": 0.0}, _cell("b_%d_0" % i)))
	for i in 3: await _op("draw again, nothing changed", func(): app.render())
	var s: Object = load("res://scripts/save.gd") if ResourceLoader.exists("res://scripts/save.gd") else null
	if s != null: _piece("js_json(P)", func(): s.js_json(app.P))
	_piece("P.duplicate", func(): app.P.duplicate(true))
	_piece("save_run", func(): app.save_run())
	_piece("prep.render", func(): app.prep.render())
	for n in out: print("INFO %s: %s" % [n, "  ".join(out[n])])
	print("DONE")
	quit()
