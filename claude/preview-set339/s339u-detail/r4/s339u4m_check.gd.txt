# s339u-detail r4m SAMPLE check: picked shop / bench card pop (A3) · white line on the picked board unit (B1) · header dividers (C1)
extends "res://tools/card3d_test/s339u4l_check.gd"

func _rects(n: String, ref: Dictionary) -> void:
	var ks := float(root.size.y) / 480.0
	var c := _cell(ref)
	var d: Control = app.prep.dpanel
	var v: Variant = app.stage.unit("prep", app.prep._key(ref))
	print("S339U4M_OL key=%s unit=%s mat=%s picked=%s" % [app.prep._key(ref), v != null, (v["spr"] as Sprite3D).material_override if v else null, c.get("picked") if c else null])
	print("S339U4M %s ks=%s cell=%s panel=%s" % [n, ks, c.get_global_rect() if c else null, d.get_global_rect()])

func _pop(n: String, ref: Dictionary) -> void:
	app.prep.tapped(ref, _cell(ref))
	for f in 10:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s_pop%02d.png" % [out, tag, n, f])
		await process_frame
	await create_timer(0.5).timeout
	_rects(n, ref)
	await _shot(n)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.render(); await create_timer(0.6).timeout
	await _pop("1_shop", {"at": "shop", "i": 1})
	app.prep.card.visible = false; await create_timer(0.5).timeout
	await _pop("2_bench", {"at": "bench", "i": 1})
	app.prep.card.visible = false; await create_timer(0.5).timeout
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.6).timeout
	_rects("3_board", {"at": "board", "row": 0, "lane": 0}); await _shot("3_board")
	app.prep.card.visible = false; await create_timer(0.6).timeout
	await _shot("4_closed")
