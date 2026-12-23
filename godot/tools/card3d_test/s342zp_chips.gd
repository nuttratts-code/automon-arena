# s342zp probe (SAMPLE only, owner B3b + C1, 8 Dec): shrink the 4-chip row so it clears the frame — chip variants drawn by
# the real px_plate / px_num / px12s icons inside the resting 3D card (vp_lo, 1:1 screen px). Game code is NOT changed:
# the probe rebuilds the chips of each card_lo with its own geometry (V0 = today's make_chip numbers) and snaps them like
# shop_card.px_snap (row bottom kept on the same px, rows centred on the Chips anchor).
# usage: godot --path . --resolution WxH -s res://tools/card3d_test/s342zp_chips.gd -- <out dir> <tag>
extends SceneTree
const SC := preload("res://scripts/ui/shop_card.gd")
const PREP := preload("res://scripts/ui/prep.gd")
const PX_NUM := preload("res://scripts/ui/px_num.gd")
const PX_PLATE := preload("res://scripts/ui/px_plate.gd")
# lp = plate left → icon · ig = icon → digits · rp = digits → plate right · dot = digit + icon art px (icon = 13 dots)
const VARS := [
	{"n": "V0", "lp": 1.808, "ig": 0.525, "rp": 0.989, "dot": 0.735},
	{"n": "V1", "lp": 0.904, "ig": 0.0, "rp": 0.537, "dot": 0.735},
	{"n": "V2", "lp": 1.356, "ig": 0.262, "rp": 0.763, "dot": 0.69},
	{"n": "V3", "lp": 1.6, "ig": 0.464, "rp": 0.874, "dot": 0.65},
]
var out := ""
var tag := ""
var app: Node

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
	app.prep.shop3d.force_at = Vector2(4, 4) # pointer off every card
	await create_timer(4.0).timeout
	await _variants("shop4")
	PREP.chip_test = true
	app.prep.render()
	await create_timer(2.5).timeout
	await _variants("shop7")
	PREP.chip_test = false
	app.do_buy(0, {"at": "bench", "i": 0.0})
	app.prep.render()
	await create_timer(3.0).timeout
	await _variants("bench4")
	print("S342ZP done")
	quit()

func _cards() -> Array: # the card_lo of every live 3D card that shows chips
	var r := []
	for c3 in root.get_tree().get_nodes_in_group(&"card3d"):
		if c3 is Control and (c3 as Control).is_visible_in_tree() and c3.get("card_lo") != null:
			var lo := c3.get("card_lo") as Control
			if lo.get_node_or_null("Card/Chips") != null and not (lo.get("_list") as Array).is_empty():
				r.append(c3)
	return r

func _variants(shot: String) -> void:
	var groups := []
	for v in VARS:
		var k3 := 0
		for c3 in _cards(): # both card copies + the lit plate copies in chip_vp (card3d._copy_chips), same frame
			_apply(c3.get("card") as Control, v)
			_apply(c3.get("card_lo") as Control, v)
			c3.call("_copy_chips")
			c3.set_meta("wake", 8) # a settled card is not live (viewports frozen, shop_card3d) → redraw for 8 frames
		for i in 14:
			await process_frame
		var scr := "%s_%s_%s_screen.png" % [tag, shot, v["n"]]
		root.get_texture().get_image().save_png("%s/%s" % [out, scr])
		for c3 in _cards():
			var lo := c3.get("card_lo") as Control
			var fn := "%s_%s_%s_c%d.png" % [tag, shot, v["n"], k3]
			(c3.get("vp_lo") as SubViewport).get_texture().get_image().save_png("%s/%s" % [out, fn])
			groups.append({"v": v["n"], "cell": str(c3.get_path()).split("/")[-2], "img": fn, "screen": scr, "tex0": _t0(c3), "rows": _rows(lo.get_node("Card/Chips"))})
			k3 += 1
	var f := FileAccess.open("%s/%s_%s.json" % [out, tag, shot], FileAccess.WRITE)
	f.store_string(JSON.stringify({"vars": VARS, "groups": groups}))
	f.close()
	print("S342ZP %s groups=%d" % [shot, groups.size()])

func _chip(k: String, text: String, v: Dictionary) -> Control:
	var d: float = v["dot"]
	var ic := 13.0 * d
	var h := ic
	var chip := Control.new()
	chip.name = "Chip_" + k
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var num := PX_NUM.new()
	num.name = "Num"
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.dot = d
	num.shade = 1
	num.light = Color(1, 1, 1)
	num.dark = Color(0.7, 0.74, 0.8)
	num.text = text
	var nw: float = num.custom_minimum_size.x
	var half := 0.452
	var pw := ceilf((float(v["lp"]) + ic + float(v["ig"]) + nw + float(v["rp"])) / half - 0.01) * half
	chip.size = Vector2(pw, h)
	chip.set_meta("h", h)
	var plate := PX_PLATE.new()
	plate.name = "Plate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.color = SC.CHIP_COL.get(k, Color(0.5, 0.5, 0.5))
	plate.shadow = false
	plate.size = chip.size
	chip.add_child(plate)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = SC.tex("res://data/ui_icons/px12s_%s.png" % k)
	icon.position = Vector2(float(v["lp"]), 0.0)
	icon.size = Vector2(ic, ic)
	chip.add_child(icon)
	num.position = Vector2(float(v["lp"]) + ic + float(v["ig"]), SC.CHIP_NUM_Y * d / 0.735)
	num.size = Vector2(nw, 11.0 * d)
	chip.add_child(num)
	return chip

func _apply(lo: Control, v: Dictionary) -> void:
	lo.set_process(false) # stop shop_card._process re-snapping with the game numbers
	var box := lo.get_node("Card/Chips") as Control
	for ch in box.get_children():
		box.remove_child(ch)
		ch.free()
	var rows := SC.chip_rows(lo.get("_list") as Array)
	for ri in rows.size():
		for it in rows[ri]:
			var h := SC.px_holder(_chip(it[0], it[1], v), ri)
			box.add_child(h)
	_snap(box, SC.px_xform(box).origin, float(v["dot"]) * 13.0)

func _snap(box: Control, anchor_px: Vector2, h0: float) -> void: # = shop_card.px_snap with the chip height h0 (bottom kept)
	var m := SC.px_xform(box)
	var sx := m.x.x
	var sy := m.y.y
	var gx := maxi(2 * roundi(0.452 * sx), 1)
	var gy := maxi(2 * roundi(0.452 * sy), 1)
	var hp := maxi(roundi(h0 * sy), 1)
	var bottom := roundf(anchor_px.y) + float(maxi(roundi(SC.CHIP_H * sy), 1))
	var rows := {}
	for h in box.get_children():
		var ri := int(h.get_meta("ri"))
		if not rows.has(ri):
			rows[ri] = []
		rows[ri].append(h)
	for ri in rows:
		var hs: Array = rows[ri]
		var ws := []
		var rw := gx * (hs.size() - 1)
		for h in hs:
			var wp := maxi(roundi(float(h.get_meta("w0")) * sx), 1)
			ws.append(wp)
			rw += wp
		var xp := roundf(anchor_px.x - float(rw) / 2.0)
		var yp := bottom - float(hp) - float(int(ri) * (hp + gy))
		for i in hs.size():
			var h := hs[i] as Node2D
			h.position = Vector2((xp - m.origin.x) / sx, (yp - m.origin.y) / sy)
			var chip := h.get_child(0) as Control
			chip.size = Vector2(float(ws[i]) / sx, float(hp) / sy)
			(chip.get_node("Plate") as Control).size = chip.size
			xp += float(ws[i] + gx)

func _rows(box: Node) -> Dictionary:
	var rows := {}
	for h in box.get_children():
		if h is Node2D and h.has_meta("ri") and (h as Node2D).get_child_count() > 0:
			var ri := str(int(h.get_meta("ri")))
			if not rows.has(ri):
				rows[ri] = []
			var chip := h.get_child(0) as Control
			var mm: Transform2D = SC.px_xform(chip)
			rows[ri].append([mm.origin.x, mm.origin.y, chip.size.x * mm.x.x, chip.size.y * mm.y.y])
	return rows

func _t0(c3: Node) -> Array: # where vp_lo texel 0 lands on the screen (= s342zo_probe._shot)
	var c3c := c3 as Control
	var cm: Dictionary = (c3.get_script() as Script).get_script_constant_map()
	var plane: Vector2 = c3c.size + Vector2(cm["PAD"], cm["PAD"]) * 2.0
	var shown: Vector2 = plane * (1.0 + float(cm["MARGIN"]) * 2.0)
	var vw := c3.get("view") as Control
	var vx: Transform2D = SC.px_xform(vw)
	var ss: Variant = (vw.material as ShaderMaterial).get_shader_parameter("snap_shift")
	var t0: Vector2 = vx * ((shown - plane) * 0.5 - (ss if ss is Vector2 else Vector2.ZERO))
	return [t0.x, t0.y]
