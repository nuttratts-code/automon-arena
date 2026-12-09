# s339u-detail r4q cont. SAMPLE SHOT (owner picks A1 · B1 · C1): the tribe label leaves the stat area and becomes the first line
# inside the skill box (icon + name, left on the skill text's x; 2 tribes side by side) · the stat block moves up to the card's
# vertical middle · the skill text moves down one tribe line. Done by moving the REAL panel nodes after the panel is built —
# no game script is changed. EN = made-up tribe names (C1). Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4q_check.gd"

const EN := {"เหล็กกล้า": "Steel", "เพลิงเผา": "Blaze", "สายฟ้า": "Thunder", "วายุ": "Wind", "ภูติ": "Spirit", "อสูร": "Demon"}
const GAP_ITEMS := 8.0   # UI between two tribe items on the line

func _move(n: String, en: bool) -> void:
	var d: Control = app.prep.dpanel
	var g: Dictionary = d._g
	var c: Dictionary = g["c"]
	var tbs: Array = [c["tribe"]] + Array(c["extraTribes"])
	var lh8: float = d._lh(8)
	var hy: float = float(g["y"]) - (lh8 + 2.0)       # old header row top (UI)
	var sk_top: float = float(g["sk_top"])
	# header nodes = direct children in the header band, right of the card
	var icons: Array = []
	var labels: Array = []
	for ch in d.get_children():
		if not (ch is Control): continue
		var cc := ch as Control
		if cc.position.y < hy - 6.0 or cc.position.y > hy + lh8 + 1.0 or cc.position.x < float(g["x"]) - 1.0: continue
		if cc.name.begins_with("TribeIcon"): icons.append(cc)
		elif cc is Label and tbs.has(str((cc as Label).text)): labels.append(cc)
		elif cc.name.begins_with("Divider"): cc.visible = false
	icons.sort_custom(func(a, b): return a.position.x < b.position.x)
	labels.sort_custom(func(a, b): return a.position.x < b.position.x)
	# B1: stat block to the card's vertical middle (the header row's share leaves)
	var box: Control = g["box"]
	var dy_ui: float = roundf((lh8 + 2.0) / 2.0 * d.px_s) / d.px_s
	box.position.y -= dy_ui
	# skill text one tribe line down
	var sk: Control = g["skill"]
	var row_h: float = lh8 + 2.0
	sk.position.y += row_h
	# A1: tribe items on the skill text's first line, left on the skill text's x
	var x: float = sk.position.x
	var ty: float = sk_top + 3.0
	for i in labels.size():
		var lb: Label = labels[i]
		if en: lb.text = EN.get(lb.text, lb.text)
		var ic: Control = icons[i] if i < icons.size() else null
		var ink_w: float = 0.0
		var ix_old: float = lb.position.x
		if ic != null:
			ink_w = lb.position.x - 2.0 - (ic.position.x + d._ink((ic as TextureRect).texture).position.x)
			ix_old = lb.position.x - 2.0 - ink_w
		var nx: float = d._snap(x, ty).x
		var dxx: float = nx - ix_old
		var dyy: float = d._snap(0, ty).y - hy
		lb.position += Vector2(dxx, dyy)
		d.move_child(lb, -1)   # over the skill box fill (it was built after the header)
		if ic != null:
			ic.position += Vector2(dxx, dyy)
			d.move_child(ic, -1)
		x = nx + ink_w + 2.0 + d._tw(lb.text, 8) + GAP_ITEMS
	print("S339U4R_TRIBE %s en=%s tribes=%s icons=%d labels=%d stat_dy_ui=%.3f skill_dy_ui=%.1f px_s=%.4f" % [n, en, tbs, icons.size(), labels.size(), dy_ui, row_h, d.px_s])

func _state(n: String, ref: Dictionary) -> void:
	for en in [false, true]:
		await _tap(ref); await create_timer(0.8).timeout
		await _shot(n + "_0now")
		_move(n, en)
		await create_timer(0.2).timeout
		await _shot(n + ("_A1_EN" if en else "_A1_TH"))
		app.prep.dpanel.close()   # next tap builds it fresh
		app.prep.sel = null
		app.prep.card.visible = false
		await create_timer(0.3).timeout

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"   # 2 tribes, longest TH name
	app.prep.render(); await create_timer(0.6).timeout
	await _state("1_board1", {"at": "board", "row": 0, "lane": 0})
	await _state("2_hl5", {"at": "board", "row": 1, "lane": 0})
	await _state("3_shop", {"at": "shop", "i": 1})
