# s347 r8g probe (read-only): shop rim-ring screen extents per slot + left strip edge. Args: <out dir> <tag> check
extends "res://tools/card3d_test/s339u4o_check.gd"
const ST3D := preload("res://scripts/ui/stage3d.gd")

func _ring_x(side: int, row: int, lane: int) -> Vector2:
	var c: Vector3 = ST3D.slot_pos(side, row, lane)
	var r: float = ST3D.RING_R + 0.05
	var lo := 1e9; var hi := -1e9
	for i in 72:
		var a := TAU * i / 72.0
		var p: Vector2 = app.stage.on_screen(c + Vector3(cos(a) * r, 0.05, sin(a) * r))
		lo = minf(lo, p.x); hi = maxf(hi, p.x)
	return Vector2(lo, hi)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	var px := float(root.size.y) / 480.0
	var a := OS.get_cmdline_user_args()
	if a.size() >= 4 and a[3] == "solve": # gap(front, mid) then gap(mid, back) = 16 px at 900 high
		var tgt := 16.0 * float(root.size.y) / 900.0
		ST3D.r8g_near_dx = [0.0, 0.0, 0.0]
		for row in [1, 2]:
			var lo := 0.0; var hi := 3.0
			for i in 40:
				var m := (lo + hi) / 2.0
				ST3D.r8g_near_dx[row] = (ST3D.r8g_near_dx[row - 1] as float) + m
				var g := (_ring_x(0, row - 1, 1).x - _ring_x(0, row, 1).y) * px
				if g < tgt: lo = m
				else: hi = m
			ST3D.r8g_near_dx[row] = (ST3D.r8g_near_dx[row - 1] as float) + hi
		print("R8G_SOLVE vp=%s dx=%s" % [root.size, ST3D.r8g_near_dx])
		app.prep.render(); await create_timer(0.6).timeout
	for lane in 2:
		var xs := []
		for row in 3:
			var e := _ring_x(0, row, lane) * px
			var f: Vector2 = app.stage.on_screen(ST3D.slot_pos(0, row, lane)) * px
			var sr: Rect2 = app.stage.slot_rect(0, row, lane)
			if row > 0: print("R8G_GAP lane=%d %d-%d gap=%.1f" % [lane, row - 1, row, (_ring_x(0, row - 1, lane).x - _ring_x(0, row, lane).y) * px])
			print("R8G_RING lane=%d row=%d ring_x=%.1f..%.1f w=%.1f feet=%s body_x=%.1f..%.1f" % [lane, row, e.x, e.y, e.y - e.x, f, sr.position.x * px, sr.end.x * px])
	for n in app.prep.find_children("*", "Control", true, false):
		var c := n as Control
		if c.visible and c.is_visible_in_tree():
			var g := c.get_global_rect()
			if g.position.x * px < 10 and g.size.x * px < 90 and g.size.y * px > 150:
				print("R8G_LEFT %s px=%s" % [c.get_path(), Rect2(g.position * px, g.size * px)])
	await _shot("r8g_probe")
