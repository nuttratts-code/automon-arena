# s339u-detail r4m find-cause probe (② outline): is the board sprite that outline() styled the same one on screen?
extends "res://tools/card3d_test/s339u4m_check.gd"

func _id(k: String) -> String:
	var v: Variant = app.stage.unit("prep", k)
	if v == null: return "none"
	var s: Sprite3D = v["spr"]
	return "spr=%s valid=%s mat=%s" % [s.get_instance_id(), is_instance_valid(s), s.material_override]

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	app.prep.render(); await create_timer(0.6).timeout
	print("OLP before_tap ", _id("b_0_0"))
	var v0: Variant = app.stage.unit("prep", "b_0_0")
	var s0: Sprite3D = v0["spr"] if v0 else null
	await _tap({"at": "board", "row": 0, "lane": 0}); await create_timer(0.6).timeout
	print("OLP after_tap  ", _id("b_0_0"), " old_spr_valid=", is_instance_valid(s0) if s0 else null, " old_mat=", s0.material_override if s0 and is_instance_valid(s0) else "freed")
	print("OLP cell_picked=", _cell({"at": "board", "row": 0, "lane": 0}).get("picked"))
	app.stage.outline("prep", "b_0_0", true); await create_timer(0.3).timeout
	print("OLP manual_outline ", _id("b_0_0"))
	await _shot("olp_manual")
