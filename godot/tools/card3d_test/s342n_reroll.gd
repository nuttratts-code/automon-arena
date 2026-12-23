# s342n find-cause (owner, 6 Dec): frame times around a shop REROLL, deal jump on vs off. Measuring only, no game change.
# args: <rerolls per mode>
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 6
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342n-%s.json" % k)
	app.start_new_run(4242)
	for i in 120:
		await process_frame
	var prep: Node = app.prep
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var ctl: Node = prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	for mode in ["jump", "nojump", "jump", "nojump"]:
		for r in n:
			app.P["gold"] = 999.0
			for i in 30:
				await process_frame
			var keep: Node = prep.shop3d
			if mode == "nojump":
				prep.shop3d = null
			var t0 := Time.get_ticks_usec()
			app.do_reroll()
			var t_call := Time.get_ticks_usec() - t0
			prep.shop3d = keep
			# frame wall times right after the click
			var fr: Array = []
			var last := Time.get_ticks_usec()
			for f in 30:
				await process_frame
				var now := Time.get_ticks_usec()
				fr.append((now - last) / 1000.0)
				if f < 2:
					print("   f%d process=%.1fms physics=%.1fms render_cpu=%.1fms gpu=%.1fms" % [f, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu(), RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())])
				last = now
			var tribes := []
			for c in prep.shop_row.get_children():
				var c3 := (c as Node).get_node_or_null("Card3D")
				tribes.append(str(c3.get("_rig_kind")) if c3 != null else "-")
			var top := fr.duplicate()
			top.sort()
			print("%s r%d call=%.1fms  f0..f5=%s  max=%.1f  rigs=%s" % [mode, r, t_call / 1000.0, str(fr.slice(0, 6).map(func(x): return snappedf(x, 0.1))), top[-1], ",".join(tribes)])
	# part C: what does one card fill cost, split: shop-card fill vs new tribe rig
	var c3a: Node = prep.shop_row.get_child(0).get_node_or_null("Card3D")
	if c3a != null:
		for path in ["res://scripts/ui/card3d/fire_rig.gd", "res://scripts/ui/card3d/ore_rig.gd", "res://scripts/ui/card3d/bolt_rig.gd", "res://scripts/ui/card3d/wind_rig.gd", "res://scripts/ui/card3d/spirit_rig.gd", "res://scripts/ui/card3d/fiend_rig.gd"]:
			var t1 := Time.get_ticks_usec()
			var rg: Node = load(path).new()
			rg.set("body", c3a.get("bg_body"))
			root.add_child(rg)
			var t2 := Time.get_ticks_usec()
			print("rig new+ready %s = %.1fms" % [path.get_file(), (t2 - t1) / 1000.0])
			rg.queue_free()
		var cn: Node = prep.shop_row.get_child(0).get_node("ShopCard")
		var fa: Array = cn.get("last_fill")
		for k in 3:
			c3a.set("_rig_kind", "") # force the rig to be rebuilt like a tribe change
			var t3 := Time.get_ticks_usec()
			c3a.fill_card(fa[0], fa[1], fa[2], fa[3], fa[4])
			print("fill_card (rig rebuilt) = %.1fms" % ((Time.get_ticks_usec() - t3) / 1000.0))
			var t4 := Time.get_ticks_usec()
			c3a.fill_card(fa[0], fa[1], fa[2], fa[3], fa[4])
			print("fill_card (same rig) = %.1fms" % ((Time.get_ticks_usec() - t4) / 1000.0))
	quit()
