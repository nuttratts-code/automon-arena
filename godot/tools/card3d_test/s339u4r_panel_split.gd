# s339u-detail r4r PROBE (read-only, owner C1): where the rest of the tap goes after fix ① — the detail panel build split
# per helper (s339u4r_dp_timed.gd swapped in for prep.dpanel) + the frames after the tap (process time, root render CPU).
# Args: <out dir> <tag> psplit   (real time, no --fixed-fps)
extends "res://tools/card3d_test/s339u4k_check.gd"

const TIMED := preload("res://tools/card3d_test/s339u4r_dp_timed.gd")

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var p: Control = app.prep
	var old: Control = p.dpanel
	var dp: Control = TIMED.new()
	dp.setup(p)
	old.get_parent().add_child(dp)
	old.get_parent().move_child(dp, old.get_index())
	old.get_parent().remove_child(old)
	old.queue_free()
	p.dpanel = dp
	p.card.visible = false
	p.sel = null
	p.render()
	await create_timer(1.0).timeout
	var rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	# frame D4 picture is decoded from the PNG file on every open (inline in _build) — time it alone
	for r in ["mute", "mute", "mute"]:
		var t0 := Time.get_ticks_usec()
		var tx := ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://data/ui_shop/s339u4/frame_noband_%s.png" % r)))
		print("S339U4R_PS frame_png %s %.1f ms (%s)" % [r, (Time.get_ticks_usec() - t0) / 1000.0, str(tx.get_size())])
	for rep in 3:
		for ref in [{"at": "shop", "i": 1}, {"at": "bench", "i": 0}, {"at": "board", "row": 0, "lane": 0}]:
			dp.tm = {}
			var u: Variant = p.unit_at(ref)
			p.sel = {"uid": u["uid"]} if u != null else {"at": "shop", "i": ref["i"], "id": p.shop_id(ref)}
			p.hide_msg()
			p.card.vl = int(u["level"]) if u != null else 1
			var t1 := Time.get_ticks_usec()
			p._refresh_card()
			var t2 := Time.get_ticks_usec()
			p.render()
			var t3 := Time.get_ticks_usec()
			var fl := ""
			for i in 8:
				var a := Time.get_ticks_usec()
				await process_frame
				fl += " f%d(%.0f proc %.0f rcpu %.1f)" % [i, (Time.get_ticks_usec() - a) / 1000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, RenderingServer.viewport_get_measured_render_time_cpu(rid)]
			var ks: Array = dp.tm.keys()
			ks.sort_custom(func(x, y): return dp.tm[x][1] > dp.tm[y][1])
			var parts := ""
			for k in ks:
				parts += " %s=%.1f/%d" % [k, dp.tm[k][1] / 1000.0, dp.tm[k][0]]
			print("S339U4R_PS rep%d %s refresh=%.1f (build sync to _fit=%.1f) render=%.1f |%s" % [rep, str(ref), (t2 - t1) / 1000.0, dp.sync_us / 1000.0, (t3 - t2) / 1000.0, fl])
			print("S339U4R_PS   parts(ms/calls, inclusive):", parts)
			await create_timer(0.5).timeout
