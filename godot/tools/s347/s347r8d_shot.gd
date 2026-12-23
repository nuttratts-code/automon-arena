# s347 r8d SAMPLE tool (owner A1a + B1–B4, 11 Dec): shop screen with the detail panel open on the near front unit, per
# placement variant. Args: <out dir> <tag> check <var>   var = search | none | B1 | B2:<d> | B3:<k> | B4:<d>:<k>
# search = solve D (B2), K (B3), K for D/2 (B4) so the front tap zones end at the pinned panel's left edge - GAP; no shots.
extends "res://tools/card3d_test/s339u4o_check.gd"
const ST3D := preload("res://scripts/ui/stage3d.gd")
var vname := "none"

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	vname = a[3] if a.size() >= 4 else "none"
	var p := vname.split(":")
	ST3D.r8d_b1 = p[0] == "B1"
	if p[0] == "B2": ST3D.r8d_d = float(p[1])
	if p[0] == "B3": ST3D.r8d_k = float(p[1])
	if p[0] == "B4":
		ST3D.r8d_d = float(p[1]); ST3D.r8d_k = float(p[2])
	super()

func _front_end() -> float:
	var z: Dictionary = app.prep._board_zones(app.stage)
	return maxf((z[Vector2i(0, 0)] as Rect2).end.x, (z[Vector2i(0, 1)] as Rect2).end.x)

func _solve(lo: float, hi: float, set_fn: Callable, tgt: float) -> float: # end falls as the value goes lo → hi
	for i in 40:
		var m := (lo + hi) / 2.0
		set_fn.call(m)
		if _front_end() > tgt: lo = m
		else: hi = m
	set_fn.call(hi)
	return hi

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	var d: Control = app.prep.dpanel
	var tgt: float = d.pinned_left() - d.GAP
	if vname == "search":
		print("R8D_SEARCH now_end=%.2f target=%.2f vp=%s" % [_front_end(), tgt, app.stage.vp])
		var db := _solve(0.0, 4.0, func(v): ST3D.r8d_d = v, tgt)
		ST3D.r8d_d = 0.0
		var kb := _solve(1.0, 0.2, func(v): ST3D.r8d_k = v, tgt)
		ST3D.r8d_k = 1.0
		ST3D.r8d_d = db / 2.0
		var k4 := _solve(1.0, 0.2, func(v): ST3D.r8d_k = v, tgt)
		print("R8D_SOLVE B2_d=%.4f B3_k=%.4f B4_d=%.4f B4_k=%.4f" % [db, kb, db / 2.0, k4])
		return
	await _tap({"at": "board", "row": 0, "lane": 1}); await create_timer(0.6).timeout
	var px := float(root.size.y) / 480.0
	print("R8D_PANEL %s px_s=%.4f ui=%s px=%s" % [vname, px, d.prect, Rect2(d.prect.position * px, d.prect.size * px)])
	for row in 3:
		for lane in 2:
			var r: Rect2 = (app.prep.cells["b_%d_%d" % [row, lane]] as Control).get_global_rect()
			var f: Vector2 = app.stage.on_screen(ST3D.slot_pos(0, row, lane))
			var sr: Rect2 = app.stage.slot_rect(0, row, lane)
			print("R8D_ZONE %s %d %d px=%s feet_px=%s body_end_px=%.1f" % [vname, row, lane, Rect2(r.position * px, r.size * px), f * px, sr.end.x * px])
	await _shot("r8d_" + vname.split(":")[0])
