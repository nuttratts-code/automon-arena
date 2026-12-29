# set 411g: where the time goes. args: <all3|""> — real fight x1, 12 s. Every 4th busy frame _draw() is run once more under a clock (that frame is left out of the frame times).
extends SceneTree
func _med(a: Array, p: float) -> float:
	if a.is_empty(): return -1.0
	var b := a.duplicate()
	b.sort()
	return snappedf(b[mini(b.size() - 1, int(b.size() * p))], 0.01)
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	var d: Node = load("res://scenes/fx411.tscn").instantiate()
	if A.size() > 0 and A[0] == "all3":
		d.team = ["PL-2", "PL-3", "PL-4", "PL-5", "PL-7", "PL-8"]
		for id in d.team: d.forms[id] = 3.0
	root.add_child(d)
	var g := 0
	while d.fx == null and g < 3000:
		await process_frame
		g += 1
	var view: Node = d.app.battle.view
	d.app.set_speed(1, false)
	view.playing = true
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var fr := {}
	var dr := {}
	var gp := {}
	var n := 0
	var t0 := Time.get_ticks_msec()
	while view.playing and not view.is_ended and Time.get_ticks_msec() - t0 < 12000:
		var a := Time.get_ticks_usec()
		await process_frame
		var ms := (Time.get_ticks_usec() - a) / 1000.0
		var k := "none"
		var fx: Node = view.afx
		if fx != null and not fx.live.is_empty():
			var top := 0
			var three := 0
			for f in fx.live:
				var lv := int(f.get("lv", 0))
				top = maxi(top, lv)
				three += 1 if lv == 3 else 0
			k = "form3 x%d" % three if three > 0 else "form1-2"
		for q in [fr, dr, gp]:
			if not q.has(k): q[k] = []
		fr[k].append(ms)
		gp[k].append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
		n += 1
		if k != "none" and n % 4 == 0:
			var b := Time.get_ticks_usec()
			fx._draw()
			dr[k].append((Time.get_ticks_usec() - b) / 1000.0)
			await process_frame
	var ks := fr.keys()
	ks.sort()
	for k in ks: print("INFO ", k, " n ", fr[k].size(), " | frame ", _med(fr[k], 0.5), " p95 ", _med(fr[k], 0.95), " | _draw ", _med(dr[k], 0.5), " p95 ", _med(dr[k], 0.95), " | gpu ", _med(gp[k], 0.5), " p95 ", _med(gp[k], 0.95))
	print("DONE")
	quit()
