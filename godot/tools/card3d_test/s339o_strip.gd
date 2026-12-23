# s339o: gold float choppy? — frame-by-frame record of one float (buy).
# mode "shots": run with --fixed-fps 60 → every frame: shot + twin shot with the float hidden (tween paused while twin), log
#   tween y (Top units), y in window px (exact float), modulate.a.
# mode "real": no shots, real time → per frame: delta ms + y px (frame pacing / hitches during the float).
# usage: godot --path . --resolution WxH [--fixed-fps 60] -s res://tools/card3d_test/s339o_strip.gd -- <out dir> <tag> <mode>
extends SceneTree
var out := ""
var tag := ""
var mode := ""
var app: Node
var rows := []

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	tag = a[1]
	mode = a[2]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339o-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	app.P["gold"] = 30
	app.prep.render()
	app.prep.shop3d.force_at = Vector2(4, 4)
	await create_timer(4.0).timeout
	for act in ["buy", "reroll"]:
		if act == "buy":
			app.do_buy(0, {"at": "bench", "i": 0.0})
		else:
			app.do_reroll()
		var t0 := Time.get_ticks_usec()
		var tprev := t0
		for f in 50:
			await process_frame
			var gf: Label = app.prep._gf
			var now := Time.get_ticks_usec()
			var m: Transform2D = gf.get_viewport().get_final_transform() * gf.get_global_transform()
			var row := {"act": act, "f": f, "ms": (now - t0) / 1000.0, "dt": (now - tprev) / 1000.0, "y_u": gf.position.y,
				"y_px": (m * Vector2.ZERO).y, "x_px": (m * Vector2.ZERO).x, "a": gf.modulate.a, "vis": gf.visible,
				"val": app.prep.chip_gold.text}
			tprev = now
			if mode == "shots":
				var tw: Tween = app.prep._gf_tw
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s_%s_%02d.png" % [out, tag, act, f])
				if tw != null and tw.is_valid():
					tw.pause()
				var gt: Tween = app.prep._gold_tw
				if gt != null and gt.is_valid():
					gt.pause()
				gf.visible = false
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s_%s_%02d_off.png" % [out, tag, act, f])
				gf.visible = row["vis"]
				if tw != null and tw.is_valid():
					tw.play()
				if gt != null and gt.is_valid():
					gt.play()
				tprev = Time.get_ticks_usec()
			rows.append(row)
		await create_timer(1.0).timeout
	var fo := FileAccess.open("%s/%s_%s.json" % [out, tag, mode], FileAccess.WRITE)
	fo.store_string(JSON.stringify(rows))
	fo.close()
	print("S339O done")
	quit()
