extends "D:/GitHub/automon-arena/claude/preview-set415/t/t_clip.gd"
# the owner's last fight (copy of his replays.json), 60 pictures per second at x1. args: <out> <replays.json> <from> <to>
func _initialize() -> void:
	await _boot(A[0])
	var o: Dictionary = load("res://scripts/save.gd").js_parse(FileAccess.get_file_as_string(A[1]))["v"]
	app.replays = o["list"]
	app.set_speed(1, false)
	app.watch_replay(app.replays.size() - 1)
	var a := int(A[2])
	var b := int(A[3])
	var over := 0
	var log := FileAccess.open("%s/move_%05d.txt" % [A[0], a], FileAccess.WRITE)
	print("INFO units ", view.units.values().map(func(v): return [v["uid"], v["id"], v["side"], v["row"], v["lane"]]))
	for i in b:
		await RenderingServer.frame_post_draw
		if i >= a:
			root.get_texture().get_image().save_jpg("%s/f_%05d.jpg" % [A[0], i], 0.93)
			for v in view.units.values():
				var g: Variant = view.stage.unit("battle", v["uid"])
				if g == null: continue
				var off: Vector3 = g["spr"].position - g["home"]
				if off.length() < 0.02 and v["down"] != true: continue
				var bx: Variant = app.battle._team._body407(int(v["uid"]))
				var br: Variant = app.battle._team._bar_rect(v)
				log.store_line("%d clock %d uid %d %s down %s off %.3f %.3f body_x %s bar_x %s shadow_vis %s oval_x %.3f cast_x %s marks %s chips %d" % [i, view.clock, v["uid"], v["id"], v["down"], off.x, off.z, "%.1f" % bx.position.x if bx != null else "-", "%.1f" % br.position.x if br != null else "-", g["shadow"].visible, g["shadow"].position.x, "%.3f" % g["cast"].position.x if g["cast"] != null else "-", app.battle._team._shown(v), app.battle._team._effects(v).size()])
		if view.is_ended: over += 1
		if over > 240: break
		await process_frame
	log.close()
	print("INFO ended %s clock %d winner %s" % [view.is_ended, view.clock, view.result.get("winner")])
	print("DONE")
	quit()
