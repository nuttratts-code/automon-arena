# s342n check: buy a shop card, reroll until a duplicate shows, print its sway tilt over 2 s + one shot. Measuring only.
extends SceneTree
func _initialize() -> void:
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10: await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342n-%s.json" % k)
	app.start_new_run(4242)
	for i in 60: await process_frame
	var prep: Node = app.prep
	prep.get_node("ShopCard3D").force_at = Vector2(5, 5)
	app.P["gold"] = 999.0
	print("buy: ", str(app.do_buy(0, null)).left(60) if app.has_method("do_buy") else "no do_buy")
	for r in 40:
		app.P["gold"] = 999.0
		app.do_reroll()
		for i in 20: await process_frame
		for c in prep.shop_row.get_children():
			var c3: Node = (c as Node).get_node_or_null("Card3D")
			if c3 != null and bool(c3.get("_sway_on")):
				for f in 8:
					var m := (c3.get("view") as Control).material as ShaderMaterial
					print("t=%.2f rot_y=%.2f° settled=%s" % [f * 0.25, rad_to_deg(float(m.get_shader_parameter("rot_y"))), c3.settled()])
					for i in 15: await process_frame
				root.get_texture().get_image().save_png("C:/Users/nuttr/AppData/Local/Temp/claude/s/781198832272/scratchpad/s342n_sway.png")
				quit()
				return
	print("no duplicate found")
	quit()
