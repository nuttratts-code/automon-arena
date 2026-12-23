# s339u-detail r4m PROBE (measure only): what the panel does frame by frame when a ★ tab is tapped.
extends "res://tools/card3d_test/s339u4l_check.gd"

func _fr(d: Control) -> String:
	var ids := []
	for g in d.get_children(): ids.append(g.get_instance_id() % 100000)
	return "n=%d first_ids=%s" % [ids.size(), str(ids.slice(0, 3))]

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.8).timeout
	var d: Control = app.prep.dpanel
	print("S339U4M before a=%s %s" % [d.modulate.a, _fr(d)])
	var gr := d.get_global_rect(); var ks := float(root.size.y) / 480.0; var r := Rect2i(Vector2i(gr.position * ks), Vector2i(gr.size * ks))
	var fi := 0
	for L in [2, 3, 1]:
		app.prep.card.vl = L; app.prep._refresh_card()
		for f in 8:
			await RenderingServer.frame_post_draw
			print("S339U4M L%d frame %d a=%s vis=%s %s" % [L, f, d.modulate.a, d.visible, _fr(d)])
			var im := root.get_texture().get_image()
			im.get_region(r).save_png("%s/%s_f%02d.png" % [out, tag, fi])
			fi += 1
			await process_frame
		await create_timer(0.3).timeout
