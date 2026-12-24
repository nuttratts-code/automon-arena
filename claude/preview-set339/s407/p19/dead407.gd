# set 407m probe: live fights at speed 1x, every fallen unit: is it dark, does its picture keep moving
extends SceneTree
var app: Control
func _initialize() -> void:
	DisplayServer.window_set_position(Vector2i(6000, 200))
	var ar := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ar[0])
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var team := [["HL-1", 1.0], ["PL-5", 1.0], ["SF-3", 1.0], ["HL-8", 1.0], ["WN-8", 1.0], ["PL-4", 1.0]]
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": team[n][0], "level": team[n][1], "perm": {}, "paid": 3.0}
	app.P["uid"] = 506.0
	app.P["round"] = float(ar[1])
	app.P["wins"] = minf(float(ar[1]) - 1.0, 7.0)
	app.screen = "prep"
	app.render()
	await create_timer(0.8).timeout
	app.set_speed(int(ar[2]), false)
	app.confirm_runes = true
	app._on_fight()
	var n := 0
	while (not app.battle.visible or not app.battle.view.playing) and n < 600:
		await process_frame
		n += 1
	var view: Node = app.battle.view
	var st: Node = view.stage
	var seen := {}
	var done := false
	var t_end := 0.0
	while t_end < 1.5:
		await process_frame
		if view.is_ended: t_end += root.get_process_delta_time()
		for v in view.units.values():
			var u := int(v["uid"])
			var g: Variant = st.unit("battle", u)
			if g == null: continue
			var s: Sprite3D = g["spr"]
			if v["down"] == true:
				if not seen.has(u): seen[u] = {"id": v["id"], "side": v["side"], "t": view.clock, "at_fall": s.modulate, "frames": {}, "end": s.modulate}
				seen[u]["frames"][s.frame] = 1
				seen[u]["end"] = s.modulate
	var lit := 0
	var mov := 0
	for u in seen:
		var q: Dictionary = seen[u]
		var l: bool = (q["end"] as Color).r > 0.5
		lit += int(l)
		mov += int(q["frames"].size() > 1)
		print("INFO ", "LIT  " if l else "dark ", q["id"], " side ", q["side"], " fell at ", roundi(q["t"]), " colour when it fell ", snappedf((q["at_fall"] as Color).r, 0.01), " later ", snappedf((q["end"] as Color).r, 0.01), " · idle frames shown ", q["frames"].size())
	print("INFO fallen ", seen.size(), " · still lit ", lit, " · still moving ", mov)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/dead_r%s.png" % [ar[0], ar[1]])
	print("DONE")
	quit()
