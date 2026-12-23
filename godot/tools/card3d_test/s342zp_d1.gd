# s342zp D1a probe (SAMPLE only, measuring — owner D1a, 8 Dec): why the resting 3D card differs from the still card at
# (1) the window's right inner edge column and (2) the name / price text. Nothing in the game code changes; the probe only
# swaps shader inputs at runtime on the s_0 card: E1 win_tex = white (no body-alpha cut), E2 mask_tex = white, E3 both,
# and logs where the Name / Price labels land in screen px for the still card vs the 3D card (vp_lo + texel 0).
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s342zp_d1.gd -- <out dir> <tag>
extends SceneTree
const SC := preload("res://scripts/ui/shop_card.gd")
var out := ""
var tag := ""
var app: Node
var s3: Node

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	tag = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zp-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var sh: Array = app.P["shop"]
	for i in sh.size():
		if sh[i] is Dictionary:
			if i == 0:
				sh[i]["id"] = "PL-7"
			elif String(sh[i]["id"]) == "PL-7":
				sh[i]["id"] = "PT-2"
	app.P["gold"] = 99
	app.prep.render()
	s3 = app.prep.shop3d
	s3.force_at = Vector2(4, 4)
	await create_timer(4.0).timeout
	var on: Dictionary = s3.get("_on")
	var cell: Control = null
	for c in on.keys():
		if String((c as Node).name) == "s_0":
			cell = c
	var c3 := on[cell] as Control
	var mat := (c3.get("view") as Control).material as ShaderMaterial
	var white := ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGBA8, PackedByteArray([255, 255, 255, 255])))
	var win0: Texture2D = mat.get_shader_parameter("win_tex")
	var mask0: Texture2D = mat.get_shader_parameter("mask_tex")
	# label spots (screen px): 3D = vp_lo px + texel 0 on screen
	var lo := c3.get("card_lo") as Control
	var t0: Vector2 = _t0(c3)
	for nm in ["Name", "Price"]:
		var l3 := lo.get_node("Card/" + nm) as Control
		var m3: Transform2D = SC.px_xform(l3)
		print("S342ZP-D1 3D %s px %.3f %.3f scale %.5f %.5f fs %d" % [nm, m3.origin.x + t0.x, m3.origin.y + t0.y, m3.x.x, m3.y.y, (l3 as Label).get_theme_font_size("font_size")])
	print("S342ZP-D1 vp_lo oversampling_override %.5f  root oversampling_override %.5f  root final scale %s" % [(c3.get("vp_lo") as SubViewport).oversampling_override, root.oversampling_override, str(root.get_final_transform().get_scale())])
	for mname in ["get_oversampling", "is_using_oversampling"]:
		if root.has_method(mname):
			print("S342ZP-D1 root.%s() = %s" % [mname, str(root.call(mname))])
	await _shot("d1_3d")
	mat.set_shader_parameter("win_tex", white)
	await _wake(c3)
	await _shot("d1_E1_nowin")
	mat.set_shader_parameter("win_tex", win0)
	mat.set_shader_parameter("mask_tex", white)
	await _wake(c3)
	await _shot("d1_E2_nomask")
	mat.set_shader_parameter("win_tex", white)
	await _wake(c3)
	await _shot("d1_E3_none")
	mat.set_shader_parameter("win_tex", win0)
	mat.set_shader_parameter("mask_tex", mask0)
	await _wake(c3)
	await _shot("d1_3d_back")
	# E4: vp_lo fonts rasterised at the window's own oversampling (root.get_oversampling(), 1.875 at 1600x900)
	var vl := c3.get("vp_lo") as SubViewport
	var os0 := vl.oversampling_override
	vl.oversampling_override = float(root.call("get_oversampling"))
	await _wake(c3)
	await _shot("d1_E4_os")
	vl.oversampling_override = os0
	# E5: frame hidden (3D: card_lo Frame) → where the window body's right edge lands
	(lo.get_node("Card/Frame") as CanvasItem).visible = false
	await _wake(c3)
	await _shot("d1_E5_noframe_3d")
	(lo.get_node("Card/Frame") as CanvasItem).visible = true
	await _wake(c3)
	# still card
	s3.set_process(false)
	for c in on.keys():
		(on[c] as Control).visible = false
		var cn := (c as Control).get_node_or_null("ShopCard") as Control
		if cn != null:
			cn.modulate.a = 1.0
	for i in 3:
		await process_frame
	var cn0 := cell.get_node("ShopCard") as Control
	for nm in ["Name", "Price"]:
		var l2 := cn0.get_node("Card/" + nm) as Control
		var m2: Transform2D = SC.px_xform(l2)
		print("S342ZP-D1 still %s px %.3f %.3f scale %.5f %.5f fs %d" % [nm, m2.origin.x, m2.origin.y, m2.x.x, m2.y.y, (l2 as Label).get_theme_font_size("font_size")])
	await _shot("d1_still")
	(cn0.get_node("Card/Frame") as CanvasItem).visible = false
	for i in 3:
		await process_frame
	await _shot("d1_E5_noframe_still")
	(cn0.get_node("Card/Frame") as CanvasItem).visible = true
	var cm := cn0.get_node("Card/ClipMask") as Control
	var mm: Transform2D = SC.px_xform(cm)
	print("S342ZP-D1 still ClipMask px %.3f %.3f size %.3f %.3f · t0 %.3f %.3f" % [mm.origin.x, mm.origin.y, cm.size.x * mm.x.x, cm.size.y * mm.y.y, t0.x, t0.y])
	print("S342ZP-D1 done")
	quit()

func _wake(c3: Node) -> void:
	c3.set_meta("wake", 6)
	for i in 10:
		await process_frame

func _shot(nm: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, nm])

func _t0(c3: Node) -> Vector2: # where vp_lo texel 0 lands on the screen (= s342zo_probe._shot)
	var c3c := c3 as Control
	var cm: Dictionary = (c3.get_script() as Script).get_script_constant_map()
	var plane: Vector2 = c3c.size + Vector2(cm["PAD"], cm["PAD"]) * 2.0
	var shown: Vector2 = plane * (1.0 + float(cm["MARGIN"]) * 2.0)
	var vw := c3.get("view") as Control
	var vx: Transform2D = SC.px_xform(vw)
	var ss: Variant = (vw.material as ShaderMaterial).get_shader_parameter("snap_shift")
	return vx * ((shown - plane) * 0.5 - (ss if ss is Vector2 else Vector2.ZERO))
