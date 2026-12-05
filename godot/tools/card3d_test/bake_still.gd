# Set 339v (owner C1 D1): bake each tribe's card body still = rig base + every piece at rest (amount 0), so places without a
# rig (bench, info, the other shop cards) look exactly like the 3D card at rest, bottom dash strip off (rows >= 344 cleared
# afterwards by claude/preview-set339/s339v/bake_fix.py). Arg: out dir. Run windowed (needs the renderer). TEST TOOL ONLY.
extends SceneTree
const RIGS := {"fire": "fire_rig", "steel": "ore_rig", "bolt": "bolt_rig", "wind": "wind_rig", "spirit": "spirit_rig", "fiend": "fiend_rig"}
func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var sc: Control = load("res://scenes/shop_card.tscn").instantiate()
	var src := sc.get_node("Card/ClipMask/Body") as NineFrame
	var vps := {}
	for k in RIGS:
		var v := SubViewport.new()
		v.transparent_bg = true
		v.disable_3d = true
		v.size = Vector2i(460, 364)
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(v)
		var nf := NineFrame.new()
		nf.margin_px = src.margin_px
		nf.corner_scale = 1.0 # 1:1 with the texture
		nf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		nf.position = Vector2.ZERO
		nf.size = Vector2(460, 364)
		v.add_child(nf)
		var rig: Control = load("res://scripts/ui/card3d/%s.gd" % RIGS[k]).new()
		rig.body = nf
		nf.add_child(rig)
		vps[k] = [v, nf, rig]
	for i in 6:
		await process_frame
	for k in vps:
		var nf: NineFrame = vps[k][1]
		var rig: Control = vps[k][2]
		nf.texture = rig.base_tex
		rig.amount = 0.0
	for i in 12:
		await process_frame
	for k in vps:
		(vps[k][0] as SubViewport).get_texture().get_image().save_png("%s/still_%s.png" % [out, k])
	sc.free()
	print("BAKE OK")
	quit()
