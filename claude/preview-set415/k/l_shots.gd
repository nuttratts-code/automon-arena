extends "res://tests/click.gd"
# set 415l: every boss in the shop (skull button), on the field, in the fight details, fallen. args: --shots <dir> then boss ids "B1,B2" (dummy = the last round)
const RB9 := preload("res://scripts/runboss.gd")
const OWN := ["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"]
var dir := ""
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var A := OS.get_cmdline_user_args()
	dir = A[0]
	DirAccess.make_dir_recursive_absolute(dir)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in FILES: app.set(k, "user://lshot-%s-%s.json" % [OS.get_process_id(), k])
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.player_name = "ทดสอบ"
	for id in A[1].split(","): await _boss(id)
	print("DONE checks ", total, " fails ", fails)
	quit()

func _snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])

func _boss(id: String) -> void:
	app.battle.visible = false
	app.start_new_run(4242)
	app.P["rn"]["offer"] = null
	for i in 6: app.P["board"][i >> 1][i & 1] = {"uid": 500.0 + i, "id": OWN[i], "level": [3.0, 3.0, 1.0, 2.0, 2.0, 1.0][i], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	var found := false
	var last := int(RB9.RUN_STAGE()["settings"]["lastStage"])
	for r in range(1, last + 1):
		for sd in range(1, 60):
			if id == "dummy" and r < last: break
			var rb: Variant = RB9.run_boss_at({"round": float(r), "seed": float(sd)})
			if rb == null: break
			if id == "dummy" or str(rb["boss"]["id"]) == id:
				app.P["round"] = float(r)
				app.P["seed"] = float(sd)
				found = true
				break
		if found: break
	check(found, "%s comes in a run" % id)
	app.screen = "prep"
	app.render()
	await _fr(20)
	await _click(app.prep.side_boss)
	await create_timer(0.5).timeout
	await _snap("shop-" + id)
	await _click(app.prep.side_boss)
	app.set_speed(1, false)
	await _click(app.prep.btn_fight)
	var b: Node = app.battle
	var k := 0
	while (not b.visible or not b.view.playing) and k < 900:
		await process_frame
		k += 1
	while b.view.clock < 700.0: await process_frame
	b.view.pause()
	await _snap("field-" + id)
	for u in b.view.units.values():
		if int(u["side"]) != 1: continue
		var v: Dictionary = b.view.stage.unit("battle", u["uid"])
		var s: Sprite3D = v["spr"]
		var hub := ResourceLoader.exists("res://data/units_stage/%s.png" % u["id"]) and s.texture == load("res://data/units_stage/%s.png" % u["id"])
		print("INFO ", id, " name ", b.view.cm[u["id"]]["name"], " round ", app.P["round"], " unit ", u["id"], " hub picture ", hub, " tex ", s.texture.get_size(), " frames ", s.hframes, " dot ", snappedf(s.pixel_size / b.view.stage.wpp(), 0.01), " flip ", s.flip_h, " level ", u["level"], " cells ", u["cells"])
		if id != "dummy": check(hub, "%s hub picture on the field" % id)
		if s.hframes > 1: # the idle runs?
			var seen := {}
			b.view.pause()
			for i in 90:
				await process_frame
				seen[s.frame] = true
			b.view.pause()
			print("INFO ", id, " idle frames seen ", seen.keys())
		b.view.unit_tapped.emit(u["uid"])
		await create_timer(1.2).timeout
		await _snap("detail-" + id)
		b.view.stage.set_down("battle", u["uid"], true)
		await create_timer(0.8).timeout
		await _snap("fallen-" + id)
