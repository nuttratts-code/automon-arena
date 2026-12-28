extends SceneTree
# 339zzp mock: the same field with 4 ways to show the tags (nothing in the game is changed)
const SC := preload("res://scripts/ui/shop_card.gd")
const PLUS := {"+": [".....", ".....", "..W..", "..W..", "WWWWW", "..W..", "..W..", "....."], "(": [".W", "W.", "W.", "W.", "W.", "W.", "W.", ".W"], ")": ["W.", ".W", ".W", ".W", ".W", ".W", ".W", "W."]}
const GRN := Color("#7ddc6a")
const RED := Color8(255, 112, 112)
var app: Control
var pr: Control

func _u(id: String, lv: float, perm: Dictionary) -> Dictionary:
	app.P["uid"] = float(app.P["uid"]) + 1.0
	return {"uid": app.P["uid"], "id": id, "level": lv, "perm": perm, "paid": 3.0}

func _custom(text: String) -> PackedStringArray:
	var PXN: GDScript = load("res://scripts/ui/px_num.gd")
	var rows := PackedStringArray(["", "", "", "", "", "", "", ""])
	for i in text.length():
		var g: Array = PLUS[text[i]] if PLUS.has(text[i]) else PXN.G[text[i]]
		for r in 8: rows[r] += ("" if i == 0 else ".") + g[r]
	return rows

func _tint(n: Control, col: Color) -> void:
	n.light = col.lerp(Color.WHITE, 0.25)
	n.color = col
	n.dark = col.darkened(0.2)

func _row(r: int, l: int, way: String) -> void:
	var u: Dictionary = app.P["board"][r][l]
	var ref := {"at": "board", "row": float(r), "lane": float(l)}
	var st: Dictionary = pr.dpanel._stats({"c": app.cm[u["id"]], "level": int(u["level"]), "perm": u["perm"], "shop": false, "rb": app.rune_bonus_at(ref)}, int(u["level"]))
	var chips := []
	for k in SC.CHIP_ORDER:
		if st.get(k) == null: continue
		var q: Array = st[k]
		var b := float(String(q[0]).replace("×", ""))
		var d := float(String(q[1]).replace("−", "-").replace("+", "")) if q[1] != "" else 0.0
		var sum := b + d if way != "now" else b
		if way == "split": sum = b
		if k == "multi" and b + d <= 1.0: continue
		if way == "now" and (b == 0.0 or (k == "multi" and b <= 1.0)): continue
		var c: Control = SC.make_chip(k, ("×" if k == "multi" else "") + SC._n(sum))
		if d != 0.0 and way == "green": _tint(c.get_node("Num"), RED if q[2] else GRN)
		if d != 0.0 and way == "split":
			var n: Control = c.get_node("Num")
			var m: Control = SC.PX_NUM.new()
			m.dot = n.dot
			m.shade = 1
			_tint(m, RED if q[2] else GRN)
			c.add_child(m)
			var cr := _custom("(" + String(q[1]).replace("−", "+") + ")")
			m._rows = cr
			m.ready.connect(func() -> void: m._rows = cr; m.queue_redraw())
			var w: float = (m._rows[0].length() + 3) * n.dot
			m.position = Vector2(n.position.x + n.size.x - 1.0 * n.dot, n.position.y)
			m.size = Vector2(w, 11.0 * n.dot)
			c.size.x += w
			(c.get_node("Plate") as Control).size.x += w
			m.queue_redraw()
		chips.append([k, c])
	var old: Control = pr.unit_chips.get_node("Chips_b_%d_%d" % [r, l])
	pr.unit_chips.remove_child(old)
	old.queue_free()
	var row := Control.new()
	row.name = "Chips_b_%d_%d" % [r, l]
	row.set_meta("rl", Vector2i(r, l))
	var rows := SC.chip_rows(chips)
	var ws := rows.map(func(x: Array) -> float: return x.reduce(func(a: float, y: Array) -> float: return a + y[1].size.x + SC.CHIP_GAP, -SC.CHIP_GAP))
	var bw: float = ws.max()
	for ri in rows.size():
		var x: float = (bw - ws[ri]) / 2.0
		for y in rows[ri]:
			var h: Node2D = SC.px_holder(y[1], ri)
			h.position = Vector2(x, SC.ROW_STEP * float(rows.size() - 1 - ri))
			row.add_child(h)
			x += y[1].size.x + SC.CHIP_GAP
	var up: float = SC.ROW_STEP * float(rows.size() - 1)
	row.size = Vector2(bw, SC.CHIP_H + up)
	row.set_meta("up", up)
	pr.unit_chips.add_child(row)
	var sr: Node = pr.unit_chips.get_node_or_null("Stars_b_%d_%d" % [r, l])
	if sr != null: sr.set_meta("up", up)

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var out: String = OS.get_cmdline_user_args()[0]
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://zzpmock-%s.json" % k)
	root.add_child(app)
	await create_timer(0.5).timeout
	app.zoom_s = 0.0
	app.start_new_run(4244)
	pr = app.prep
	var ids := ["PL-7", "WN-2", "PL-1", "SF-8", "PT-2", "WY-1"]
	var perms := [{"atk": 5.0}, {"atk": 5.0}, {"burn": 3.0, "hp": 20.0}, {}, {"armorHit": 4.0, "multi": 1.0}, {"cdMs": 300.0}]
	for n in 6: app.P["board"][n / 2][n % 2] = _u(ids[n], [2.0, 1.0, 1.0, 2.0, 1.0, 1.0][n], perms[n])
	for n in 5: app.P["bench"][n] = null
	app.P["round"] = 6.0
	app.P["rn"]["bag"] = {"U5": 1.0, "C3": 1.0, "S8": 1.0}
	app.P["rn"]["at"] = {"U5": app.P["board"][0][0]["uid"], "C3": app.P["board"][2][0]["uid"], "S8": app.P["board"][1][0]["uid"]}
	app.screen = "prep"
	app.render()
	await create_timer(1.2).timeout
	for way in ["now", "total", "green", "split"]:
		for r in 3:
			for l in 2: _row(r, l, way)
		pr._chips_place()
		for i in 4: await process_frame
		root.get_texture().get_image().save_png("%s/mock_%s.png" % [out, way])
	print("DONE")
	quit()
