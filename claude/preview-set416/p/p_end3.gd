extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_end.gd"
# set 416c: what inside plate_bake.gd tex() takes the time (same steps as there, each one timed; 5 times, middle), and whether the px work gives the same picture beside the game (WorkerThreadPool)
# args: <out> <round> <i>
func _us(c: Callable) -> float:
	var l := []
	for i in 5:
		var t := Time.get_ticks_usec()
		c.call()
		l.append((Time.get_ticks_usec() - t) / 1000.0)
	l.sort()
	return l[2]
func _srcs(parts: Array) -> Array:
	return parts.map(func(p):
		var s: Image = (load("res://data/ui_shop/%s.png" % p) as Texture2D).get_image()
		if s.is_compressed(): s.decompress()
		s.clear_mipmaps()
		s.convert(Image.FORMAT_RGBA8)
		return s)
func _px(srcs: Array, tw: int, th: int, m: int, cs: float, r: Array) -> void: # = tex() without load and without the texture
	var md := mini(roundi(float(m) * cs * PBK.D), mini(tw / 2 - 1, th / 2 - 1))
	var out := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for src in srcs:
		var sw: int = src.get_width()
		var sh: int = src.get_height()
		var lay := Image.create(tw, th, false, Image.FORMAT_RGBA8)
		for X in [[0, m, 0, md], [m, sw - m, md, tw - 2 * md], [sw - m, sw, tw - md, md]]:
			for Y in [[0, m, 0, md], [m, sh - m, md, th - 2 * md], [sh - m, sh, th - md, md]]:
				if X[3] > 0 and Y[3] > 0:
					var piece: Image = src.get_region(Rect2i(X[0], Y[0], X[1] - X[0], Y[1] - Y[0]))
					piece.resize(X[3], Y[3], Image.INTERPOLATE_LANCZOS)
					lay.blit_rect(piece, Rect2i(0, 0, X[3], Y[3]), Vector2i(X[2], Y[2]))
		out.blend_rect(lay, Rect2i(0, 0, tw, th), Vector2i.ZERO)
	out.generate_mipmaps()
	r.append(out)
func _initialize() -> void:
	await _boot("")
	app.zoom_s = 0.6
	for x in [["card", ["m338_info_fill", "m338_info_border"], 2736, 1080, 46, 0.222222], ["card, 6 messages", ["m338_info_fill", "m338_info_border"], 2736, 1553, 46, 0.222222], ["chip", ["m338_lock_fill", "s339zzg_lock_silver"], 447, 140, 40, 0.222222], ["button", ["m338_lock_fill", "m338_lock_border"], 558, 198, 40, 0.222222], ["next", ["fight_btn"], 675, 221, 104, 13.9 / 70.0]]:
		var s := _srcs(x[1])
		var r := []
		var t1 := _us(func(): _srcs(x[1]))
		var t2 := _us(func(): _px(s, x[2], x[3], x[4], x[5], r))
		var t3 := _us(func(): ImageTexture.create_from_image(r[0]))
		var r2 := []
		var id := WorkerThreadPool.add_task(func(): _px(s, x[2], x[3], x[4], x[5], r2))
		WorkerThreadPool.wait_for_task_completion(id)
		var real: Image = PBK.tex(x[1], x[2] / PBK.D, x[3] / PBK.D, x[4], x[5]).get_image()
		print("INFO %s: read the source pictures %.1f ms (%s) · px work %.1f ms · to the card %.1f ms · beside the game the same px: %s" % [x[0], t1, " ".join(PackedStringArray(s.map(func(i): return "%dx%d" % [i.get_width(), i.get_height()]))), t2, t3, r2[0].get_data() == real.get_data()])
	PBK._cache.clear()
	_team_of(int(A[1]), int(A[2]))
	for c in view.ended.get_connections(): view.ended.disconnect(c["callable"])
	view.ended.connect(func(_w, _t2): _fin())
	await _one("first match")
	print("DONE")
	quit()
