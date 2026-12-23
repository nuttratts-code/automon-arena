# s339u-detail r4m ② re-check: picked board unit = white line · real close (prep.gd tap-outside path: card hidden + sel null + render) = no line
extends "res://tools/card3d_test/s339u4m_check.gd"

func _m(k: String) -> String:
	var v: Variant = app.stage.unit("prep", k)
	return "none" if v == null else str((v["spr"] as Sprite3D).material_override)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.6).timeout
	print("OLC picked b_0_0 mat=", _m("b_0_0"), " b_0_1 mat=", _m("b_0_1"))
	await _shot("3_board")
	app.prep.card.visible = false; app.prep.sel = null; app.prep.render(); await create_timer(0.6).timeout
	print("OLC closed b_0_0 mat=", _m("b_0_0"))
	await _shot("4_closed")
