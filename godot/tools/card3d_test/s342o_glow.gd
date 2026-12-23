# s342o check: duplicate card glow edge — 4 shots 0.5 s apart. Measuring only.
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
		app.set(k, "user://s342o-%s.json" % k)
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
				for f in 4:
					var m := (c3.get("view") as Control).material as ShaderMaterial
					print("f%d kind=%s glow_amt=%.2f rot_y=%.2f" % [f, c3.get("_glow_kind"), float(c3.get("_glow")), rad_to_deg(float(m.get_shader_parameter("rot_y")))])
					print("rect ", (c as Control).get_global_rect())
					root.get_texture().get_image().save_png("C:/Users/nuttr/AppData/Local/Temp/claude/s/109223096917/scratchpad/s342o_glow_%d.png" % [f])
					if f == 3:
						var cl: Control = c3.get("card_lo")
						var gg := cl.get_node_or_null("Card/PicGlow") as Control
						print("glow node ", gg != null, " ", (gg.get_global_rect() if gg else Rect2()), " vis ", (gg.is_visible_in_tree() if gg else false), " pic ", (cl.get_node("Card/ClipMask/Pic") as Control).get_global_rect())
						(c3.get("vp_lo") as SubViewport).get_texture().get_image().save_png("C:/Users/nuttr/AppData/Local/Temp/claude/s/109223096917/scratchpad/vp_lo_dump.png")
					for i in 30: await process_frame
				quit()
				return
	print("no duplicate found")
	quit()
