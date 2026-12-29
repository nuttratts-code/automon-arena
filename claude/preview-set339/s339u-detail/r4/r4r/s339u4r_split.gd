# s339u-detail r4q cont. PROBE (read-only): which part of a tap costs the frame. Same steps as prep.tapped(), timed one by one,
# then the frame after (process + render) from frame deltas. Each target tapped 3× to see first-time vs every-time cost.
# Args: <out dir> <tag> split   (real time, no --fixed-fps)
extends "res://tools/card3d_test/s339u4k_check.gd"

func _timed(ref: Dictionary) -> String:
	var p: Control = app.prep
	var t0 := Time.get_ticks_usec()
	var u: Variant = p.unit_at(ref)
	p.sel = {"uid": u["uid"]} if u != null else {"at": "shop", "i": ref["i"], "id": p.shop_id(ref)}
	p.hide_msg()
	p.card.vl = int(u["level"]) if u != null else 1
	var t1 := Time.get_ticks_usec()
	p._refresh_card()
	var t2 := Time.get_ticks_usec()
	p.render()
	var t3 := Time.get_ticks_usec()
	var f0 := Time.get_ticks_usec()
	await process_frame
	var f1 := Time.get_ticks_usec()
	await process_frame
	var f2 := Time.get_ticks_usec()
	return "refresh_card(panel open)=%.1f render=%.1f next_frame=%.1f frame2=%.1f" % [(t2 - t1) / 1000.0, (t3 - t2) / 1000.0, (f1 - f0) / 1000.0, (f2 - f1) / 1000.0]

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.card.visible = false
	app.prep.sel = null
	app.prep.render()
	await create_timer(1.0).timeout
	# baseline: render() alone with nothing picked
	for i in 3:
		var t0 := Time.get_ticks_usec()
		app.prep.render()
		var t1 := Time.get_ticks_usec()
		await process_frame
		var t2 := Time.get_ticks_usec()
		print("S339U4R_BASE render_only=%.1f next_frame=%.1f" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0])
		await create_timer(0.3).timeout
	for rep in 3:
		for ref in [{"at": "shop", "i": 1}, {"at": "bench", "i": 0}, {"at": "board", "row": 0, "lane": 0}, {"at": "board", "row": 1, "lane": 1}]:
			var s := await _timed(ref)
			print("S339U4R_SPLIT rep%d %s %s" % [rep, str(ref), s])
			await create_timer(0.4).timeout
	# idle frame for scale
	var a := Time.get_ticks_usec()
	await process_frame
	print("S339U4R_IDLE frame=%.1f" % ((Time.get_ticks_usec() - a) / 1000.0))
