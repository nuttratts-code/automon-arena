# s347 r8h probe: rim-ring screen extents + ring gaps per line, shop (k 0) and battle (k 1, both sides).
# Args: <out dir> <tag> check [solve]   — solve: near ring gap = far ring gap per row pair (shop: r8g_near_dx · battle: r8h_bdx per side)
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

func _gap(side: int, lane: int, row: int) -> float: # ring gap between row-1 and row, window px
	var px := float(root.size.y) / 480.0
	var a := _ring_x(side, row - 1, lane); var b := _ring_x(side, row, lane)
	return ((a.x - b.y) if side == 0 else (b.x - a.y)) * px

func _solve(side: int, arr: Array, front := 0.0) -> void: # arr = the near dx array to fill (rows 1, 2), front row = front
	arr[0] = front
	for row in [1, 2]:
		var tgt := _gap(side, 0, row)
		var lo := -1.0; var hi := 3.0
		for i in 40:
			var m := (lo + hi) / 2.0
			arr[row] = (arr[row - 1] as float) + m
			if _gap(side, 1, row) < tgt: lo = m
			else: hi = m
		arr[row] = (arr[row - 1] as float) + hi

func _edge(side: int) -> float: # back near ring to the screen edge, window px
	var px := float(root.size.y) / 480.0
	var e := _ring_x(side, 2, 1) * px
	return e.x if side == 0 else float(root.size.x) - e.y

func _solve_b(side: int) -> void: # battle (owner B1c): gaps = far gaps, back near ring 10 px (at 900 high) from the edge
	var arr: Array = ST3D.r8h_bdx[side]
	var tgt := 10.0 * float(root.size.y) / 900.0
	var lo := -2.0; var hi := 1.0
	for i in 40:
		var m := (lo + hi) / 2.0
		_solve(side, arr, m)
		if _edge(side) < tgt: hi = m
		else: lo = m
	_solve(side, arr, lo)
	print("R8H_EDGE side=%d edge=%.1f" % [side, _edge(side)])

func _rings(tag: String, sides: Array) -> void:
	var px := float(root.size.y) / 480.0
	for side in sides:
		for lane in 2:
			for row in 3:
				var e := _ring_x(side, row, lane) * px
				var sr: Rect2 = app.stage.slot_rect(side, row, lane)
				var g := (" gap=%.1f" % _gap(side, lane, row)) if row > 0 else ""
				print("R8H %s side=%d lane=%d row=%d ring=%.1f..%.1f body=%.1f..%.1f%s" % [tag, side, lane, row, e.x, e.y, sr.position.x * px, sr.end.x * px, g])

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	var a := OS.get_cmdline_user_args()
	var solve := a.size() >= 4 and a[3] == "solve"
	print("R8H vp=%s" % root.size)
	if solve:
		_solve(0, ST3D.r8g_near_dx)
		print("R8H_SOLVE shop dx=%s" % [ST3D.r8g_near_dx])
		app.prep.render(); await create_timer(0.6).timeout
	_rings("shop", [0])
	await _shot("r8h_shop")
	app.stage.set_k(1.0); await create_timer(0.3).timeout
	if solve:
		for side in 2:
			_solve_b(side)
		print("R8H_SOLVE battle dx=%s" % [ST3D.r8h_bdx])
	_rings("battle", [0, 1])
	app.stage.set_k(0.0); await create_timer(0.3).timeout
