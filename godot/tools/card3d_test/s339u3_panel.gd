# s339u-detail round 3 MOCK ONLY (9 Dec): card detail panel in the battle-screen look (battle_team.gd s299 console, P6 plate).
# Same K2 rect + slot order as r2 (s339u2_panel.gd). Game files NOT changed. Args: <out dir> <tag> mock
extends SceneTree
const NINE := preload("res://scripts/ui/nine_frame.gd")
const TH := preload("res://scripts/ui/theme.gd")
const UV := preload("res://scripts/ui/unit_view.gd")
const R := preload("res://scripts/rules.gd")
const T := preload("res://scripts/team.gd")
const SC := preload("res://scripts/ui/shop_card.gd")
var out := ""
var tag := ""
var app: Node
var ctl: Node
var info := {}
var panel: Control
var prect := Rect2()

func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, n])
	print("S339U3 shot ", n)

func _r(n: Control) -> Array:
	var g := n.get_global_rect()
	return [snappedf(g.position.x, 0.01), snappedf(g.position.y, 0.01), snappedf(g.end.x, 0.01), snappedf(g.end.y, 0.01)]

# drawn bounds of a NineFrame (rect + grow)
func _drawn(n: Control) -> Array:
	var g := n.get_global_rect()
	return [g.position.x - float(n.get("grow_left")), g.position.y - float(n.get("grow_top")), g.end.x + float(n.get("grow_right")), g.end.y + float(n.get("grow_bottom"))]

func _setup() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s339u3-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	app.P["gold"] = 99
	app.P["rn"]["free"] = 0
	app.prep.render()
	await create_timer(1.5).timeout

# fill the board (6) and the bench (5) from the shop, rerolling as needed
func _fill_all() -> void:
	var spots := []
	for r in 3:
		for l in 2:
			spots.append({"at": "board", "row": float(r), "lane": float(l)})
	var guard := 0
	while guard < 20:
		guard += 1
		for i in 5:
			if spots.is_empty():
				break
			if app.P["shop"][i].get("id") != null:
				app.P["gold"] = 99
				var res: Variant = app.do_buy(i, spots[0])
				if app.P["board"][int(spots[0]["row"])][int(spots[0]["lane"])] != null:
					spots.pop_front()
		if spots.is_empty():
			break
		app.P["gold"] = 99
		app.do_reroll()
	guard = 0
	while guard < 20:
		guard += 1
		var full := true
		for b in app.P["bench"]:
			if b == null: full = false
		if full: break
		for i in 5:
			if app.P["shop"][i].get("id") != null:
				app.P["gold"] = 99
				app.do_buy(i, null)
		app.P["gold"] = 99
		app.do_reroll()
	app.P["gold"] = 30
	app.prep.render()
	await create_timer(2.0).timeout

func _measure() -> void:
	var p: Control = app.prep
	var sp := p.find_child("ShopPlate", true, false) as Control
	info["shop_plate"] = _drawn(sp)
	info["dock"] = _r(p.dock)
	info["fight"] = _r(p.btn_fight)
	var hb := p.find_child("HudButtons", true, false) as Control
	info["hud"] = _r(hb)
	info["prep"] = [p.size.x, p.size.y]
	var cells := []
	for k in p.cells:
		var cell: Control = p.cells[k]
		if cell.is_visible_in_tree():
			cells.append([str(cell.ref.get("at")), cell.ref.get("row"), cell.ref.get("lane"), cell.ref.get("i"), _r(cell)])
	info["cells"] = cells
	# 3D units on the field: project each board unit's node to the screen when the stage exposes them
	var st: Variant = p.get("stage3d") if "stage3d" in p else null
	info["stage"] = str(st)
	print("S339U3 measure ", JSON.stringify(info))


static func _n(x: Variant) -> String:
	var f := float(x)
	return str(int(f)) if f == floorf(f) else str(snappedf(f, 0.01))

# K2 rect: left = field front edge + GAP · right = shop plate drawn right · top = plate bottom + GAP · bottom = bench top − GAP
func _panel_rect() -> Rect2:
	var p: Control = app.prep
	var sp := p.find_child("ShopPlate", true, false) as Control
	var d := _drawn(sp)
	var field_r := 0.0
	var bench_t := 1e9
	for k in p.cells:
		var cell: Control = p.cells[k]
		if not cell.is_visible_in_tree(): continue
		if cell.ref["at"] == "board": field_r = maxf(field_r, cell.get_global_rect().end.x)
		if cell.ref["at"] == "bench": bench_t = minf(bench_t, cell.get_global_rect().position.y)
	return Rect2(Vector2(field_r + GAP, d[3] + GAP), Vector2(d[2] - field_r - GAP, bench_t - GAP - d[3] - GAP))

# a painted frame copied from the shop (fill + border), sized so its DRAWN bounds = r (local to parent)
func _frame(parent: Control, src_name: String, r: Rect2) -> void:
	var src := app.prep.find_child(src_name, true, false) as Control
	var nf: Control = src.duplicate()
	nf.set_anchors_preset(Control.PRESET_TOP_LEFT)
	nf.position = r.position + Vector2(float(nf.get("grow_left")), float(nf.get("grow_top")))
	nf.size = r.size - Vector2(float(nf.get("grow_left")) + float(nf.get("grow_right")), float(nf.get("grow_top")) + float(nf.get("grow_bottom")))
	nf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(nf)


# ---------- s339u-detail r3: the battle-screen look (battle_team.gd s299 console) ----------
# owner 9 Dec: A3 show both (A1 = whole P6 plate · A2 = shop gold frame outside, P6 look inside) · B1 battle stat block
# (HP big green + "ตีทุก" left, 3×2 word + kind-hue number grid right, missing = faint "–") · C1 skill font shrinks 8→5
# like battle r35z7 · D1 Lv tabs / buy button = battle plates (picked = #24425a + light edge, buy = own blue, sell = foe red)
const INK := Color("#e8eef2")
const MUTE := Color("#c9d3da", 0.98)
const DIM := Color("#c9d3da", 0.62)
const OUTL := Color(0.04, 0.05, 0.07, 0.8)
const OWN_COL := Color(0.30, 0.56, 0.95)
const FOE_COL := Color(0.92, 0.30, 0.34)
const P6_FILL := Color("#16283a")
const P6_ON := Color("#24425a")
const P6_EDGE := Color("#e6dcc0")
const TAG_COL3 := {"atk": Color("#ff6b6b"), "multi": Color("#b99cff"), "burn": Color("#ffa04a"), "shock": Color("#ffe066"),
	"armhit": Color("#8cc4ef"), "heal": Color("#7ee08f")}
const L4_VAL := {"atk": "ตี", "multi": "ครั้ง", "burn": "ไฟ", "shock": "ฟ้า", "armhit": "เกราะ", "heal": "ฮีล"}
const GAP := 4.0 # r2: same small gap above (shop plate) and below (bench top)
var variant := "A1"
var skfs_used := 8

static func _cut(r: Rect2, k: float) -> PackedVector2Array:   # battle _cutpts299: cut top-left + bottom-right
	return PackedVector2Array([Vector2(r.position.x + k, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - k),
		Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y), Vector2(r.position.x, r.position.y + k)])

# battle _card299 with the P6 values (lit top, dark outer line, cream edge; on = #24425a + brighter edge; mark = own L top-left)
static func _p6(ci: CanvasItem, r: Rect2, on: bool, k: float, mark: bool, side: Color, a := 1.0) -> void:
	var p := _cut(r, k)
	var fill: Color = Color(P6_ON, 0.90 * a) if on else Color(P6_FILL, 0.84 * a)
	var cols := PackedColorArray()
	for q in p:
		var t := clampf((q.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)
		cols.append(Color(fill.lightened(0.16 * (1.0 - t)).darkened(0.18 * t), fill.a))
	ci.draw_polygon(p, cols)
	var po := _cut(r.grow(1.0), k + 1.0)
	ci.draw_polyline(po + PackedVector2Array([po[0]]), Color(0.05, 0.05, 0.06, 0.85 * a), 1.0)
	ci.draw_polyline(p + PackedVector2Array([p[0]]), Color(P6_EDGE, (0.83 if on else 0.45) * a), 1.0)
	if mark:
		var m := PackedVector2Array([Vector2(r.position.x + 1.0, r.end.y - 1.0), Vector2(r.position.x + 1.0, r.position.y + k + 0.5),
			Vector2(r.position.x + k + 0.5, r.position.y + 1.0), Vector2(r.end.x - 1.0, r.position.y + 1.0)])
		ci.draw_polyline(m, Color(side.lightened(0.1), 0.95 * a), 2.0)

func _plate(kind: String, on := false, tint := Color()) -> Control:   # a Control that draws one plate over its rect
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(_draw_plate.bind(c, kind, on, tint))
	return c

func _draw_plate(c: Control, kind: String, on: bool, tint: Color) -> void:
	var r := Rect2(Vector2(1, 1), c.size - Vector2(2, 2))
	match kind:
		"outer": _p6(c, r, false, 5.0, true, OWN_COL)
		"inner":   # thin dark plate inside the panel (battle console's darker inner area)
			var p := _cut(Rect2(Vector2.ZERO, c.size), 3.0)
			c.draw_colored_polygon(p, Color(0.03, 0.05, 0.08, 0.42))
			c.draw_polyline(p + PackedVector2Array([p[0]]), Color(P6_EDGE, 0.14), 1.0)
		"tab": _p6(c, r, on, 3.0, false, OWN_COL)
		"btn":
			var p2 := _cut(r, 4.0)
			var cols := PackedColorArray()
			for q in p2:
				var t := clampf((q.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)
				cols.append(Color(tint.lightened(0.18 * (1.0 - t)).darkened(0.2 * t), 0.94))
			c.draw_polygon(p2, cols)
			var po := _cut(r.grow(1.0), 5.0)
			c.draw_polyline(po + PackedVector2Array([po[0]]), Color(0.05, 0.05, 0.06, 0.85), 1.0)
			c.draw_polyline(p2 + PackedVector2Array([p2[0]]), Color(tint.lightened(0.45), 0.9), 1.0)

func _lb(t: String, fs: int, col: Color, bold := false) -> Label:   # battle _w5num: outlined text
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", TH.font("body_b" if bold else "body"))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(OUTL, OUTL.a * col.a))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _in_plate(inner: Control, kind: String, pad: Vector4, on := false, tint := Color()) -> Control:
	var wrap := PanelContainer.new()
	wrap.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var pl := _plate(kind, on, tint)
	wrap.add_child(pl)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", int(pad.x)); m.add_theme_constant_override("margin_top", int(pad.y))
	m.add_theme_constant_override("margin_right", int(pad.z)); m.add_theme_constant_override("margin_bottom", int(pad.w))
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(m)
	m.add_child(inner)
	return wrap

func _skill_bb(txt: String, on: bool) -> String:   # battle skill text = white; r2 key-word colours kept (trigger accent, numbers gold)
	var s := txt.replace("[", "(").replace("]", ")")
	if not on:
		return "[color=#%s]%s[/color]" % [Color(MUTE, 0.45).to_html(true), s]
	var acc := TH.c("accent").to_html(false)
	var gold := TH.c("gold").to_html(false)
	var parts := s.split("→", true, 1)
	var body := parts[parts.size() - 1]
	var re := RegEx.new()
	re.compile("(?<!Lv)(?<![\\d–\\-.])(\\d+(\\.\\d+)?%?)")
	body = re.sub(body, "[color=#%s][b]$1[/b][/color]" % gold, true)
	if parts.size() > 1:
		return "[color=#%s][b]%s→[/b][/color]%s" % [acc, parts[0], body]
	return body

func _build(ctx: Dictionary, vl: int) -> float:
	if panel != null:
		panel.get_parent().remove_child(panel)
		panel.queue_free()
	var cm: Dictionary = app.cm
	var c: Dictionary = ctx["c"]
	var level := int(ctx["level"])
	prect = _panel_rect()
	panel = Control.new()
	panel.name = "S339U3Panel"
	panel.position = prect.position
	panel.size = prect.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	app.prep.add_child(panel)
	if variant == "A2":
		_frame(panel, "ShopPlateFill", Rect2(Vector2.ZERO, prect.size))
		_frame(panel, "ShopPlate", Rect2(Vector2.ZERO, prect.size))
	else:
		var op := _plate("outer")
		op.set_anchors_preset(Control.PRESET_FULL_RECT)
		panel.add_child(op)
	var mc := MarginContainer.new()
	for s in ["left", "right"]: mc.add_theme_constant_override("margin_" + s, 9 if variant == "A2" else 8)
	mc.add_theme_constant_override("margin_top", 8 if variant == "A2" else 7); mc.add_theme_constant_override("margin_bottom", 7)
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(mc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	mc.add_child(v)
	# ① header: id + name (battle name 11 bold white) · rarity right (8, rarity colour)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	var nm := _lb("%s %s" % [c["id"], c["name"]], 11, INK, true)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	head.add_child(nm)
	var tok := UV.rarity_token(c)
	var rl := _lb(str(c["rarity"]), 8, TH.c(tok) if tok != "" else DIM, true)
	rl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rl)
	v.add_child(head)
	# ② picture + tribe + row (thin dark inner plate)
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 6)
	var mon := UV.make(c, vl, 34)
	mon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pr.add_child(mon)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tribes: Array = [c["tribe"]] + Array(c["extraTribes"])
	for tb in tribes:
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 3)
		var k: String = SC.TRIBE_FILE.get(str(tb), "")
		var gp := "res://data/ui_shop/glyph_%s.png" % k
		if k != "" and ResourceLoader.exists(gp):
			var ic := TextureRect.new()
			ic.texture = load(gp)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.custom_minimum_size = Vector2(10, 10)
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			th.add_child(ic)
		th.add_child(_lb(str(tb), 10, INK, true))
		tv.add_child(th)
	var rw := _lb("%s%s" % [TH.ui_text("row"), str(c.get("rowHint", "")).replace("+", " + ")], 8, DIM)
	rw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(rw)
	pr.add_child(tv)
	v.add_child(_in_plate(pr, "inner", Vector4(5, 2, 5, 2)))
	# D1: Lv tabs = battle plates (picked = #24425a + light edge, others = P6 fill)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 3)
	for L in range(1, int(R.RULES()["maxLevel"]) + 1):
		var on := L == vl
		var t := "Lv%d%s" % [L, TH.ui_text("lv_now") if (L == level and not bool(ctx["shop"])) else ""]
		var tl := _lb(t, 9, INK if on else DIM, on)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var tw := _in_plate(tl, "tab", Vector4(2, 1, 2, 1), on)
		tw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(tw)
	v.add_child(tabs)
	# ③ B1: battle stat block — left: HP big green + bar · "ตีทุก" + cooldown + line · right: 3×2 word + number grid
	var rules: Dictionary = R.RULES()
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, rules, cm)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 6)
	var la := VBoxContainer.new()
	la.add_theme_constant_override("separation", 1)
	la.custom_minimum_size.x = 62
	var hpr := HBoxContainer.new()
	hpr.add_theme_constant_override("separation", 3)
	var hpn := _lb(_n(base["maxHp"]), 14, Color("#b5e08f"), true)
	hpr.add_child(hpn)
	var hpl := _lb("HP", 8, DIM)
	hpl.size_flags_vertical = Control.SIZE_SHRINK_END
	hpr.add_child(hpl)
	la.add_child(hpr)
	var bar := ColorRect.new()
	bar.color = Color("#7cc455")
	bar.custom_minimum_size = Vector2(0, 2)
	la.add_child(bar)
	var cdr := HBoxContainer.new()
	cdr.add_theme_constant_override("separation", 3)
	cdr.add_child(_lb("ตีทุก", 8, DIM))
	cdr.add_child(_lb("%s วิ" % _n(float(base["cdMs"]) / 1000.0), 9, INK, true))
	la.add_child(cdr)
	var cl := ColorRect.new()
	cl.color = Color("#8fb8ff")
	cl.custom_minimum_size = Vector2(0, 1)
	la.add_child(cl)
	la.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	srow.add_child(la)
	var sep := ColorRect.new()
	sep.color = Color(1, 1, 1, 0.08)
	sep.custom_minimum_size = Vector2(1, 0)
	srow.add_child(sep)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 1)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var vals := {"atk": float(base["atk"]), "multi": float(base["multi"]), "burn": float(base["burnHit"]),
		"shock": float(base["shockHit"]), "armhit": float(base["armorHit"]), "heal": float(base["healHit"])}
	for kd in ["atk", "multi", "burn", "shock", "armhit", "heal"]:
		var cell := HBoxContainer.new()
		cell.add_theme_constant_override("separation", 3)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var x: float = vals[kd]
		var have := x > 1.0 if kd == "multi" else x != 0.0
		cell.add_child(_lb(str(L4_VAL[kd]), 8, DIM))
		if have:
			cell.add_child(_lb(("×" if kd == "multi" else "") + _n(x), 10, TAG_COL3[kd], true))
		else:
			cell.add_child(_lb("–", 9, Color(MUTE, 0.28)))
		grid.add_child(cell)
	srow.add_child(grid)
	v.add_child(_in_plate(srow, "inner", Vector4(5, 3, 5, 3)))
	# ④ skill box: C1 font 8 → 7 → 6 → 5 until the panel fits (battle r35z7); every Lv line kept, other Lv faded (r2)
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.add_theme_font_override("normal_font", TH.font("body"))
	rt.add_theme_font_override("bold_font", TH.font("body_b"))
	rt.add_theme_color_override("default_color", Color(1, 1, 1, 1))
	rt.add_theme_constant_override("outline_size", 2)
	rt.add_theme_color_override("font_outline_color", OUTL)
	rt.add_theme_constant_override("line_separation", -1)
	var groups: Variant = TH.labels().get("skills", {}).get(str(c["id"]))
	var bb := PackedStringArray()
	if groups is Array and groups.size() > 0:
		for g in groups:
			var on2: bool = g.get("lv") == null or (g["lv"] is Array and g["lv"].has(float(vl)))
			var txts: Array = g["text"]
			bb.append(_skill_bb(str(txts[clampi(vl - 1, 0, txts.size() - 1)] if on2 else txts[0]), on2))
	else:
		bb.append("[color=#%s]%s[/color]" % [Color(MUTE, 0.45).to_html(true), TH.ui_text("no_skill")])
	rt.text = "\n".join(bb)
	var sk := _in_plate(rt, "inner", Vector4(5, 3, 5, 3))
	sk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sk)
	# buy / sell: battle-style cut plate (own blue = buy · foe red = sell · grey = cannot pay)
	var bt := ""
	var tint := OWN_COL.darkened(0.35)
	if bool(ctx["shop"]):
		var price := float(c["price"])
		var cant := price > float(ctx["gold"])
		bt = TH.ui_text("buy_cant", {"p": _n(price), "g": _n(ctx["gold"])}) if cant else TH.ui_text("buy_bench", {"p": _n(price)})
		if cant: tint = Color("#3a4450")
	else:
		bt = TH.ui_text("sell", {"p": _n(ctx["paid"])})
		tint = FOE_COL.darkened(0.4)
	var bl := _lb(bt, 10, INK, true)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_in_plate(bl, "btn", Vector4(4, 2, 4, 2), false, tint))
	# ⑤ hint line (F1) + คำศัพท์ link
	var ft := HBoxContainer.new()
	var hint := _lb("แตะพื้นที่ว่างเพื่อปิด", 8, DIM)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ft.add_child(hint)
	ft.add_child(_lb(TH.ui_text("gl_t"), 8, TH.c("accent"), true))
	v.add_child(ft)
	var need := 0.0
	for fs in [8, 7, 6, 5]:
		for s2 in ["normal_font_size", "bold_font_size"]: rt.add_theme_font_size_override(s2, fs)
		skfs_used = fs
		for i in 3:
			await process_frame
		need = mc.get_combined_minimum_size().y
		if need <= prect.size.y + 0.5: break
	return need

func _hide_game_card() -> void:
	app.prep.card.visible = false
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false

func _ctx(id: String, shop: bool, lv: int) -> Dictionary:
	return {"c": app.cm[id], "level": lv, "perm": {}, "paid": 3, "shop": shop, "locked": false, "gold": 30, "buy_merge_ok": false}

func _mock() -> void:
	await _fill_all()
	_hide_game_card()
	var pr := _panel_rect()
	info["panel"] = [pr.position.x, pr.position.y, pr.end.x, pr.end.y]
	print("S339U3 panel ", info["panel"])
	var shots := [["PL-1", true, 1, "1_shop_PL1"], ["WY-2", false, 1, "2_owned_WY2"], ["PT-6", true, 1, "3_tallest_PT6"], ["WN-8", true, 2, "4_WN8_lv2"]]
	for va in ["A1", "A2"]:
		variant = va
		for s in shots:
			var need: float = await _build(_ctx(s[0], s[1], s[2]), s[2])
			_hide_game_card()
			print("S339U3 ", va, " ", s[3], " need=", need, " have=", pr.size.y, " skfs=", skfs_used)
			await _shot(va + "_" + s[3])
		await _pass(pr, va)
	if panel != null:
		panel.queue_free()

func _pass(pr: Rect2, nm: String) -> void:
	var over := {}
	var fsn := {"8": 0, "7": 0, "6": 0, "5": 0}
	var small := {}
	var n := 0
	for id in app.cm:
		for shop in [true, false]:
			for lv in [1, 2, 3]:
				var need2: float = await _build(_ctx(id, shop, lv), lv)
				n += 1
				fsn[str(skfs_used)] = int(fsn[str(skfs_used)]) + 1
				if skfs_used <= 6: small[id] = mini(int(small.get(id, 9)), skfs_used)
				if need2 > pr.size.y + 0.5:
					over[id] = maxf(float(over.get(id, 0.0)), need2)
	info["pass_" + nm] = {"n": n, "skill_font_count": fsn, "chars_font_le6": small, "chars_over_at5": over}
	print("S339U3 pass ", nm, " ", info["pass_" + nm])

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]; tag = a[1]
	var mode: String = a[2]
	DirAccess.make_dir_recursive_absolute(out)
	await _setup()
	await _mock()
	var f := FileAccess.open("%s/%s_%s.json" % [out, tag, mode], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339U3 DONE")
	quit()
