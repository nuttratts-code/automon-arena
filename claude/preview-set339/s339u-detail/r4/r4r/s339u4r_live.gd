# s339u-detail r4q cont. PROBE (read-only): after render() / a tap, how many shop-row + bench 3D cards wake (viewports re-render)
# Args: <out dir> <tag> live
extends "res://tools/card3d_test/s339u4k_check.gd"

func _count() -> String:
	var live := 0
	var refill := 0
	for cell in ctl._on.keys():
		var c3: Control = ctl._on[cell]
		if not is_instance_valid(c3): continue
		if bool(c3.get_meta("live", false)): live += 1
	return "cards=%d live=%d" % [ctl._on.size(), live]

func _watch(n: String) -> void:
	var line := ""
	for i in 6:
		var a := Time.get_ticks_usec()
		await process_frame
		line += " f%d(%.0fms %s)" % [i, (Time.get_ticks_usec() - a) / 1000.0, _count()]
	print("S339U4R_LIVE ", n, line)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.card.visible = false
	app.prep.sel = null
	app.prep.render()
	await create_timer(1.0).timeout
	await _watch("idle")
	var ns := []
	for cell in ctl._on.keys(): ns.append(int(ctl._on[cell].get_meta("n", -1)))
	app.prep.render()
	var ns2 := []
	for cell in ctl._on.keys(): ns2.append(int(ctl._on[cell]._card(cell).get("fill_n")) if false else int(ctl._card(cell).get("fill_n")))
	print("S339U4R_FILLN before=", ns, " after_render=", ns2)
	await _watch("render_only")
	await create_timer(0.5).timeout
	app.prep.tapped({"at": "board", "row": 0, "lane": 0}, _cell({"at": "board", "row": 0, "lane": 0}))
	await _watch("tap_board")
	await create_timer(0.5).timeout
	app.prep.tapped({"at": "shop", "i": 1}, _cell({"at": "shop", "i": 1}))
	await _watch("tap_shop")
