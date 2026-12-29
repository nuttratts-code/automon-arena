extends "D:/GitHub/automon-arena/claude/preview-set415/k/p_live.gd"
# set 415t: what moves with a creature that shakes? args: <out> <speed> <hurts to look at> <falls to look at>
# A real fight stands still in the middle of a shake (time_scale 0). The shaking creatures are taken out of the camera's layers (everything else still
# sees them where they are), one picture with the shake, one without: every pixel that differs is something else that shook too. 3rd picture = the noise.
var A := OS.get_cmdline_user_args()

func _pic() -> Image:
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _diff(a: Image, b: Image) -> Array: # [pixels, box]
	var n := 0
	var r := Rect2i()
	var w := a.get_width()
	var x := a.get_data()
	var y := b.get_data()
	var bpp := x.size() / (w * a.get_height())
	if x == y: return [0, r]
	for i in w * a.get_height():
		if absi(x[i * bpp] - y[i * bpp]) + absi(x[i * bpp + 1] - y[i * bpp + 1]) + absi(x[i * bpp + 2] - y[i * bpp + 2]) > 12:
			var p := Rect2i(i % w, i / w, 1, 1)
			r = p if n == 0 else r.merge(p)
			n += 1
	return [n, r]

func _initialize() -> void:
	await _boot(A[0])
	var left := {"hurt": int(A[2]), "fall": int(A[3])}
	var res := _sim(_team(["PL-7", "SF-7", "PL-1", "SF-8", "PT-2", "WY-1"], [3, 3, 1, 2, 2, 1]), _team(["WY-7", "PT-4", "SF-1", "PL-3", "HL-3", "WN-1"], [2, 2, 2, 2, 2, 2]), {"seed": 77.0})
	app.set_speed(int(A[1]), false)
	app._show_battle(res, app.cm, "x", [], true)
	var k := 0
	while not view.playing and k < 600:
		await process_frame
		k += 1
	var wait := 0
	var bad := 0
	var looked := 0
	while not view.is_ended and (left["hurt"] > 0 or left["fall"] > 0):
		await process_frame
		wait -= 1
		var fx: Node = view.afx
		if wait > 0 or fx == null or not is_instance_valid(fx): continue
		var sort := "fall" if left["fall"] > 0 and not fx.falls.is_empty() else "hurt" if left["hurt"] > 0 and not fx.jerks.is_empty() else ""
		if sort == "": continue
		var sp := []
		for f in fx.jerks + fx.falls:
			var s: Sprite3D = fx.stage.unit(f["g"], f["to"])["spr"]
			if s.offset != fx._rest(s): sp.append([s, s.offset, int(f["to"]), s.layers])
		if sp.is_empty(): continue
		left[sort] -= 1
		looked += 1
		wait = 25
		var was: bool = view.playing
		Engine.time_scale = 0.0
		view.playing = false
		fx.hold = true
		view.nums.hold = true
		var whole: Image = await _pic()
		var casts := []
		for f in fx.falls:
			if f.get("shade") != null:
				casts.append([f["shade"], f["shade"].layers])
				f["shade"].layers = 0
		for q in sp:
			q[0].layers = 0
			var c: Variant = fx.stage.unit("battle", q[2]).get("cast")
			if c != null: casts.append([c, c.layers])
			if c != null: c.layers = 0 # 415u: the shadow may go with it
		var one: Image = await _pic()
		var again: Image = await _pic()
		for q in sp: q[0].offset = fx._rest(q[0])
		var two: Image = await _pic()
		var d := _diff(one, two)
		var noise := _diff(one, again)
		var who := sp.map(func(q): return "%s %+d px of the picture" % [view.units[q[2]]["id"], int(q[1].x - fx._rest(q[0]).x)])
		var marks := sp.map(func(q): return "burn %s shock %s armor %s" % [view.units[q[2]]["burn"], view.units[q[2]]["shock"], view.units[q[2]]["armor"]])
		print("INFO %s at %d ms %s | %s | %d numbers up | moved with it: %d px %s | noise %d" % [sort, view.clock, who, marks, view.nums.live.size(), d[0], d[1], noise[0]])
		if d[0] > noise[0]:
			bad += 1
			if bad <= 3:
				whole.save_png("%s/bad%d.png" % [A[0], bad])
				one.save_png("%s/bad%d_a.png" % [A[0], bad])
				two.save_png("%s/bad%d_b.png" % [A[0], bad])
		for q in sp:
			q[0].offset = q[1]
			q[0].layers = q[3]
		for c in casts: c[0].layers = c[1]
		fx.hold = false
		view.nums.hold = false
		view.playing = was
		Engine.time_scale = 1.0
	print("INFO looked at %d moments (left %s): %d with something else that shook" % [looked, left, bad])
	print("DONE")
	quit()
