# s342zk SHEET (sample only; option colours are applied at shot time — no game script is changed): star colour options
# after the owner's Lv1 <-> Lv2 swap, on the real screens. Run windowed (prints with the console exe):
# <godot> --path . --resolution 1600x900 -s res://tools/card3d_test/s342zk_sheet.gd -- <out> [prep|battle]
#  prep:   A_* shop card UPGRADE word (Lv2 colour) · FX_* level-up stars (style 2) · B_* board star row + bench card ★★ ·
#  sw1|sw2|sw3: SW<lvl>_* switch light peak (t 0.5) both ways, the dragged unit at that level
#  battle: C_* (empty in this sample: FLOOR_MARKS off since set 325 B1 → no foot stars) battle foot stars (★ = Lv1 colour, ★★ = Lv2 colour, owner A1 "colour by level")
extends SceneTree
const SH := preload("res://scripts/shop.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
const DC := preload("res://scripts/ui/drag_card.gd")
var out := ""
var app: Node
var dc: Control
var LV2 := {}
var LV1 := {}

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _shot(n: String) -> void:
	await _wait(3)
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _all(n: Node, acc: Array) -> Array:
	acc.append(n)
	for c in n.get_children():
		_all(c, acc)
	return acc

func _is_gold(c: Color) -> bool:
	return absf(c.g - SC.STAR_GOLD.g) < 0.04 and absf(c.b - SC.STAR_GOLD.b) < 0.06

# every non-gold star glyph / UPGRADE word in the 2D UI → col (gold = Lv3, unchanged)
func _recolour(col: Color) -> int:
	var k := 0
	for n in _all(root, []):
		if not (n is Label):
			continue
		var lb := n as Label
		if not (lb.text.contains("★") or lb.text == SC.UP_WORD) or not lb.has_theme_color_override("font_color"):
			continue
		if _is_gold(lb.get_theme_color("font_color")):
			continue
		lb.add_theme_color_override("font_color", col)
		k += 1
	return k

func _rects(tag: String) -> void:
	for n in _all(root, []):
		if n is Label and ((n as Label).text.contains("★") or (n as Label).text == SC.UP_WORD) and (n as Label).is_visible_in_tree():
			var lb := n as Label
			print("ZK %s label '%s' name=%s rect=%s own_vp=%s" % [tag, lb.text, lb.name, lb.get_global_rect(), lb.get_viewport() == root])

func _boot(tag: String) -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	await _wait(10)
	app.name_scr.visible = false
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342zk-%s-%s.json" % [tag, k])
	app.start_new_run(4242)
	await _wait(30)
	app.prep._cheat_two_rows() # F6: PL-7 Lv1 board r0 l0 + bench + shop card 1
	await _wait(90)

func _merge() -> void:
	var units := SH.all_units(app.P).filter(func(x): return x["u"]["id"] == "PL-7")
	var tgt: Dictionary = units.filter(func(x): return x["ref"]["at"] == "board")[0]["ref"]
	print("ZK merge -> %s : %s" % [str(tgt), str(app.do_buy_merge(0, tgt))])
	await create_timer(3.0).timeout

func _fx_shot(n: String, col: Color) -> void:
	var seen: Array = app.prep.star_layer.get_children()
	Engine.time_scale = 0.25
	app.prep._star_test(false) # F4 replay on the first Lv2+ board unit
	var fx: Node = null
	var g := 0
	while fx == null and g < 2000:
		await process_frame
		g += 1
		for c in app.prep.star_layer.get_children():
			if not seen.has(c) and is_instance_valid(c) and not c.is_queued_for_deletion() and c.get("stars") != null:
				fx = c
	if fx == null:
		print("ZK fx not found ", n)
		Engine.time_scale = 1.0
		return
	fx.set("col", col)
	for l in fx.get("stars"):
		(l as Label).add_theme_color_override("font_color", col)
	for mark in [0.75, 1.3]:
		while is_instance_valid(fx) and float(fx.get("t")) < mark:
			await process_frame
		if is_instance_valid(fx):
			root.get_texture().get_image().save_png("%s/FX_%s_t%03d.png" % [out, n, int(mark * 100.0)])
	Engine.time_scale = 1.0
	while is_instance_valid(fx):
		await process_frame
	await _wait(20)

# drag preview (s342zb_shot.gd recipe): hold the switch light at a fixed point of its 0.2 s
func _at(p: Vector2, frames: int) -> void:
	for i in frames:
		dc.position = p
		Input.warp_mouse(root.get_final_transform() * p)
		await process_frame

func _pose(dir: int, tt: float) -> void:
	dc.force_want = float(dir)
	dc._want = float(dir)
	dc._fx_dir = dir
	dc._fx_t = tt
	dc._t = tt if dir == 1 else 1.0 - tt

func _prep() -> void:
	var fx0: Array = DC.FX_COL.duplicate()
	_rects("A")
	await _shot("A_now")
	for n in LV2:
		print("ZK A %s recoloured %d" % [n, _recolour(LV2[n])])
		await _shot("A_" + n)
	await _merge()
	for n in ["now"] + LV2.keys():
		await _fx_shot(n, LV2[n] if LV2.has(n) else SC.STAR_SILVER)
	# a Lv2 copy on the bench so a bench card shows ★★
	var bu: Dictionary = SH.all_units(app.P).filter(func(x): return x["ref"]["at"] == "board" and x["u"]["id"] == "PL-7")[0]["u"]
	var u2: Dictionary = bu.duplicate(true)
	u2["uid"] = 990001.0
	var bench: Array = app.P["bench"]
	var bi := bench.find(null)
	print("ZK bench slot ", bi)
	if bi >= 0:
		bench[bi] = u2
	app.prep.render()
	await create_timer(2.0).timeout
	_rects("B")
	await _shot("B_now")
	for n in LV2:
		print("ZK B %s recoloured %d" % [n, _recolour(LV2[n])])
		await _shot("B_" + n)
	# ★★★ reference (gold, unchanged): the same two units at Lv3
	bu["level"] = 3
	u2["level"] = 3
	app.prep.render()
	await create_timer(2.0).timeout
	await _shot("B_gold")
	await _fx_shot("gold", SC.STAR_GOLD)


# switch light at one level (a fresh run per level, so the dragged card shows that level's stars)
func _switch(lvl: int) -> void:
	var fx0: Array = DC.FX_COL.duplicate()
	if lvl >= 2:
		await _merge()
	var bu: Dictionary = SH.all_units(app.P).filter(func(x): return x["ref"]["at"] == "board" and x["u"]["id"] == "PL-7")[0]["u"]
	bu["level"] = lvl
	app.prep.render()
	await create_timer(2.0).timeout
	var ref := {"at": "board", "row": 0.0, "lane": 0.0}
	dc = app.prep.drag_preview(ref, null, Vector2.ZERO)
	root.add_child(dc)
	app.prep.drag_started(ref)
	await _at(Vector2(470, 330), 20)
	dc.hold = true
	var cr := Rect2(-dc._grab * dc._src_scale, dc.c3.size * dc._src_scale)
	var u := cr.merge(Rect2(Vector2(-48, -112), Vector2(96, 96))).grow(70.0)
	var ft := root.get_final_transform()
	var o: Vector2 = dc.get_global_transform_with_canvas().origin
	print("ZK switch crop ", [ft * (o + u.position), ft * (o + u.end)])
	var opts: Dictionary = {"now": fx0[lvl - 1]}
	if lvl == 2:
		opts.merge(LV2)
	elif lvl == 1:
		opts.merge(LV1)
	dc._lvl = lvl
	for n in opts:
		DC.FX_COL[lvl - 1] = opts[n]
		if lvl == 2: # the board row + card stars follow the option too
			_recolour(opts[n])
		for dir in [1, 0]:
			_pose(dir, 0.5)
			await _shot("SW%d_%s_d%d" % [lvl, n, dir])
	DC.FX_COL[lvl - 1] = fx0[lvl - 1]

func _battle() -> void:
	await _merge()
	print("ZK FootStars in prep: ", _foot().size())
	app._on_fight()
	var fs := []
	var g := 0
	while fs.is_empty() and g < 900: # the round-1 fight is over in < 5 s → catch the first frames with foot stars
		await process_frame
		g += 1
		fs = _foot().filter(func(x): return (x as Label3D).is_visible_in_tree())
	print("ZK foot found after %d frames" % g)
	await _wait(20)
	fs = _foot()
	var cam := root.get_camera_3d()
	for x in fs:
		var l3 := x as Label3D
		print("ZK foot '%s' at %s visible=%s" % [l3.text, cam.unproject_position(l3.global_position) if cam != null else Vector2(-1, -1), l3.is_visible_in_tree()])
	Engine.time_scale = 0.0
	await _shot("C_now")
	for n in LV2:
		for x in fs:
			if (x as Label3D).text == "★★":
				(x as Label3D).modulate = LV2[n]
		await _shot("C2_" + n)
	for n in LV1:
		for x in fs:
			if (x as Label3D).text == "★":
				(x as Label3D).modulate = LV1[n]
		await _shot("C1_" + n)
	Engine.time_scale = 1.0

func _foot() -> Array:
	return _all(root, []).filter(func(x): return x is Label3D and str(x.name).begins_with("FootStars"))

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	var mode: String = a[1] if a.size() > 1 else "prep"
	DirAccess.make_dir_recursive_absolute(out)
	# ★★ (Lv2) silver options — s1 = the old Lv1 light silver (the swap value)
	LV2 = {"s1": Color("#9EB8E6"), "s2": Color("#B4C8EE"), "s3": Color("#C8D4E8"), "s4": Color("#8AA6E0"), "s5": Color("#D6DCE4")}
	# Lv1 warm options (switch light + battle ★) — w1 = the old Lv2 warm white (the swap value)
	LV1 = {"w1": Color("#FFF0D1"), "w2": Color("#FFFFFF"), "w3": Color("#FFE4B0"), "w4": Color("#F4EEE6"), "w5": Color("#F0C090")}
	await _boot(mode)
	if mode == "battle":
		await _battle()
	elif mode.begins_with("sw"):
		await _switch(int(mode.substr(2)))
	else:
		await _prep()
	print("ZK done ", mode)
	quit()
