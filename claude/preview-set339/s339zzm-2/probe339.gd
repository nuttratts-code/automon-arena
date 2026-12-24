# set 339 round after zzm: read-only probe (changes nothing in the sample). Films a 3-star merge frame by frame + the line over the stars.
extends "res://tests/click339zzm.gd"

func _pages() -> void:
	app.player_name = "ทดสอบ"
	await _stars()
	await _film("board", ["SF-6", "PL-5"], {"0_0": "WN-2*2", "1_1": "WN-2*2", "2_0": "WN-2*2"}, "b_2_0", "b_0_0")
	await _film("bench-to-board", ["WN-2*2", "SF-6", "WN-2*2"], {"1_1": "WN-2*2"}, "n_0", "b_1_1")
	await _film("bench-to-bench", ["WN-2*2", "SF-6", "WN-2*2", "WN-2*2"], {"1_1": "HL-1"}, "n_0", "n_2")
	await _film("two-star", ["SF-6"], {"0_0": "WN-2", "1_1": "WN-2", "2_0": "WN-2"}, "b_2_0", "b_0_0")

func _stars() -> void:
	await _place(["SF-6", "WN-2*2", "PL-5", "WN-2*2", "WN-2*2"], {"0_0": "HL-1"})
	await _hold(_mid("n_4"), _mid("n_3") + Vector2(0, -10))
	await _shot("stars-bench-3")
	await _press(_bare(), false)
	await create_timer(1.0).timeout

# every unit of the stage at this moment: name, picture, seen or not
func _state() -> String:
	var out := []
	for r in 3:
		for l in 2:
			var v: Variant = app.stage.unit("prep", "b_%d_%d" % [r, l])
			if v is Dictionary and is_instance_valid(v.get("spr")):
				var s: Sprite3D = v["spr"]
				out.append("b_%d_%d %s %s" % [r, l, s.texture.resource_path.get_file().get_basename(), "SEEN" if s.visible else "hidden"])
	return " | ".join(out)

func _film(tag: String, bench: Array, board: Dictionary, from: String, to: String) -> void:
	await _place(bench, board)
	var at := _mid(to)
	await _hold(_mid(from), at)
	print("INFO %s before: %s" % [tag, _state()])
	await _press(at, false)
	var t0 := Time.get_ticks_msec()
	var last := ""
	var pics := []
	for i in 150:
		var ms := Time.get_ticks_msec() - t0
		var s := _state()
		if s != last:
			print("INFO %s %d ms: %s" % [tag, ms, s])
			last = s
		if ms > 1700:
			break
		await RenderingServer.frame_post_draw
		if pics.is_empty() or ms - int(pics[-1][0]) >= 90:
			pics.append([ms, root.get_texture().get_image()])
		await process_frame
	if shots != "":
		for p in pics:
			(p[1] as Image).save_png("%s/film-%s-%04d.png" % [shots, tag, p[0]])
