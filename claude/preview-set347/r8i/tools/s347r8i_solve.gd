# s347 r8i solve (owner A1, 11 Dec): ONE slot table for shop + battle. Far line leads 1/2 gap (r8e_lead 2), front near unit
# stays behind it (ndx row 0 = 0). Unknowns: K (r8d_k) + shift D (r8d_d) + near dx rows 1-2.
# shop: front far tap zone ends at the panel (pinned_left - GAP) · battle: back near ring 10 px (at 900 high) from the edge
# · near ring gaps balanced over both cameras: (shop near/far - 1) + (battle near/far - 1) = 0. Enemy = mirror of ours.
# Args: <out dir> <tag> check
extends "res://tools/s347/s347r8h_probe.gd"

func _zone(lane: int) -> float:
	app.stage.k = 0.0
	var z: Dictionary = app.prep._board_zones(app.stage)
	return (z[Vector2i(0, lane)] as Rect2).end.x

func _ratio(kv: float, row: int) -> float:
	app.stage.k = kv
	return _gap(0, 1, row) / maxf(0.001, _gap(0, 0, row)) - 1.0

func _rows() -> void:
	var n: Array = ST3D.r8i_ndx[0]
	n[0] = 0.0
	for row in [1, 2]:
		var lo := -1.0; var hi := 3.0
		for i in 32:
			var m := (lo + hi) / 2.0
			n[row] = (n[row - 1] as float) + m
			if _ratio(0.0, row) + _ratio(1.0, row) < 0.0: lo = m
			else: hi = m
		n[row] = (n[row - 1] as float) + hi
	ST3D.r8i_ndx[1] = n.duplicate()

func _fit_d(tgt: float) -> void: # front far zone end = tgt (end falls as D grows)
	var lo := -3.0; var hi := 3.0
	for i in 32:
		var m := (lo + hi) / 2.0
		ST3D.r8d_d = m
		if _zone(0) > tgt: lo = m
		else: hi = m
	ST3D.r8d_d = hi

func _edge_at(kk: float, tgt: float) -> float:
	ST3D.r8d_k = kk
	_fit_d(tgt)
	_rows()
	app.stage.k = 1.0
	return _edge(0)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	ST3D.r8e_lead = 2.0
	var d: Control = app.prep.dpanel
	var tgt: float = d.pinned_left() - d.GAP
	var etg := 10.0 * float(root.size.y) / 900.0
	var lo := 0.3; var hi := 1.3 # edge falls as K grows
	for i in 30:
		var m := (lo + hi) / 2.0
		if _edge_at(m, tgt) > etg: lo = m
		else: hi = m
	print("R8I_SOLVE vp=%s K=%.4f D=%.4f ndx=%s edge=%.1f/%.1f zone_far=%.1f zone_near=%.1f tgt=%.1f" % [root.size, lo, ST3D.r8d_d, ST3D.r8i_ndx[0], _edge_at(lo, tgt), (func(): app.stage.k = 1.0; return _edge(1)).call(), _zone(0), _zone(1), tgt])
	app.stage.k = 0.0
