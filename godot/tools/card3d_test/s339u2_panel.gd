# s339u-detail round 2 MOCK ONLY (owner 8 Dec: under the shop, small gap · may cover Fight · width = not covering the field units ·
# C1 Lv tabs under the picture · D2 gold shop-frame look · E1 sections · F1 hint · G1 right = shop frame right, bottom = Fight bottom ·
# H1 the 📖💀 row may be covered while open). Game files are NOT changed: this probe hides the game's floating card and builds a new
# right-docked panel from the shop's own painted frames at run time, then takes shots.
# Args: <out dir> <tag> <mode: measure|mock> [width]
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
	print("S339U2 shot ", n)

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
		app.set(k, "user://s339u2-%s.json" % k)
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
	print("S339U2 measure ", JSON.stringify(info))

var opt_active := false # O2: only the skill lines that apply at the viewed Lv
var opt_small := false # O3: small picture in the header, no picture box
const GAP := 4.0 # owner: "ช่องว่างจากร้าน นิดเดียวพอ" — same small gap above (shop plate) and below (bench top)
const INFO_F := "res://data/ui_shop/m338_info_fill.png"
const INFO_B := "res://data/ui_shop/m338_info_border.png"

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

# an inner section box: the bench info-box pieces (fill + gold border), smaller corners
func _box() -> Control:
	var b := Control.new()
	b.clip_contents = false
	for tex in [INFO_F, INFO_B]:
		var nf: Control = NINE.new()
		nf.set("texture", load(tex))
		nf.set("margin_px", 46.0)
		nf.set("corner_scale", 0.11)
		nf.set_anchors_preset(Control.PRESET_FULL_RECT)
		nf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(nf)
	return b

func _boxed(inner: Control, pad: Vector4 = Vector4(6, 4, 6, 4)) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", int(pad.x)); m.add_theme_constant_override("margin_top", int(pad.y))
	m.add_theme_constant_override("margin_right", int(pad.z)); m.add_theme_constant_override("margin_bottom", int(pad.w))
	var holder := Control.new()
	var bx := _box()
	bx.set_anchors_preset(Control.PRESET_FULL_RECT)
	var wrap := PanelContainer.new()
	wrap.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	wrap.add_child(bx)
	wrap.add_child(m)
	m.add_child(inner)
	return wrap

func _skill_bb(txt: String, on: bool) -> String:
	var s := txt.replace("[", "(").replace("]", ")")
	if not on:
		return "[color=#%s]%s[/color]" % [TH.c("mute").to_html(false), s]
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
	panel.name = "S339U2Panel"
	panel.position = prect.position
	panel.size = prect.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	app.prep.add_child(panel)
	_frame(panel, "ShopPlateFill", Rect2(Vector2.ZERO, prect.size))
	_frame(panel, "ShopPlate", Rect2(Vector2.ZERO, prect.size))
	var mc := MarginContainer.new()
	for s in ["left", "right"]: mc.add_theme_constant_override("margin_" + s, 9)
	mc.add_theme_constant_override("margin_top", 8); mc.add_theme_constant_override("margin_bottom", 7)
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(mc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	mc.add_child(v)
	# ① header: id + name left · rarity right
	var head := HBoxContainer.new()
	var nm := TH.label("%s %s" % [c["id"], c["name"]], 14, "ink", "display_b")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	head.add_child(nm)
	var tok := UV.rarity_token(c)
	head.add_child(TH.label(str(c["rarity"]), 12, tok if tok != "" else "mute", "body_b"))
	v.add_child(head)
	# ② picture box: creature + tribe tag(s) + row
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 8)
	var mon := UV.make(c, vl, 26 if opt_small else 38)
	mon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pr.add_child(mon)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 1)
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if opt_small:
		tv.add_theme_constant_override("separation", 0)
	var tribes: Array = [c["tribe"]] + Array(c["extraTribes"])
	for tb in tribes:
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 4)
		var k: String = SC.TRIBE_FILE.get(str(tb), "")
		var gp := "res://data/ui_shop/glyph_%s.png" % k
		if k != "" and ResourceLoader.exists(gp):
			var ic := TextureRect.new()
			ic.texture = load(gp)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.custom_minimum_size = Vector2(14, 14)
			th.add_child(ic)
		th.add_child(TH.label(str(tb), 13, "ink", "body_b"))
		tv.add_child(th)
	var rw := TH.label("%s%s" % [TH.ui_text("row"), str(c.get("rowHint", "")).replace("+", " + ")], 12, "mute")
	rw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(rw)
	pr.add_child(tv)
	if opt_small:
		v.add_child(pr)
	else:
		v.add_child(_boxed(pr, Vector4(6, 1, 6, 1)))
	# C1: Lv tabs under the picture (change stats + skill below)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	for L in range(1, int(R.RULES()["maxLevel"]) + 1):
		var b := Button.new()
		b.text = "Lv%d%s" % [L, TH.ui_text("lv_now") if (L == level and not bool(ctx["shop"])) else ""]
		b.toggle_mode = true
		b.button_pressed = L == vl
		b.custom_minimum_size.y = 19
		_slim(b)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 12)
		tabs.add_child(b)
	v.add_child(tabs)
	# ③ cooldown box left · coloured stat lines right (chip colours of the card)
	var rules: Dictionary = R.RULES()
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, rules, cm)
	var pt: Dictionary = TH.labels()["tables"]["PERM_TH"]
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 4)
	var cdv := VBoxContainer.new()
	cdv.add_theme_constant_override("separation", -2)
	cdv.alignment = BoxContainer.ALIGNMENT_CENTER
	var cdl := TH.label(TH.ui_text("cd"), 10, "mute")
	cdl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cdv.add_child(cdl)
	var cdn := TH.label("%s %s" % [_n(float(base["cdMs"]) / 1000.0), TH.ui_text("sec")], 15, "ink", "display_b")
	cdn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cdv.add_child(cdn)
	cdv.custom_minimum_size.x = 46
	var cdb := _boxed(cdv, Vector4(2, 1, 2, 1))
	srow.add_child(cdb)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 0)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var rows := [["hp", "maxHp", "hp"], ["atk", "atk", "atk"], ["multi", "multi", "multi"], ["burn", "burnHit", "burn"], ["shock", "shockHit", "shock"], ["armorHit", "armorHit", "armor"], ["healHit", "healHit", "heal"]]
	for r in rows:
		var b0 := float(base[r[1]])
		if r[0] in ["burn", "shock", "armorHit", "healHit"] and b0 == 0.0:
			continue
		var cell := HBoxContainer.new()
		cell.add_theme_constant_override("separation", 2)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ip := "res://data/ui_icons/px12s_%s.png" % r[2]
		if ResourceLoader.exists(ip):
			var ic := TextureRect.new()
			ic.texture = load(ip)
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.custom_minimum_size = Vector2(10, 10)
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			cell.add_child(ic)
		var nl := TH.label(str(pt.get(r[0], r[0])), 10, "mute")
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		cell.add_child(nl)
		var vlb := TH.label(_n(b0), 12, "ink", "body_b")
		vlb.add_theme_color_override("font_color", SC.CHIP_COL.get(r[2], TH.c("ink")).lightened(0.15))
		cell.add_child(vlb)
		grid.add_child(cell)
	srow.add_child(grid)
	v.add_child(srow)
	# ④ skill box (key words coloured), grows to fill the free height
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.add_theme_font_override("normal_font", TH.font("body"))
	rt.add_theme_font_override("bold_font", TH.font("body_b"))
	for fs in ["normal_font_size", "bold_font_size"]: rt.add_theme_font_size_override(fs, 12)
	rt.add_theme_color_override("default_color", TH.c("ink"))
	rt.add_theme_constant_override("line_separation", -1)
	var groups: Variant = TH.labels().get("skills", {}).get(str(c["id"]))
	var bb := PackedStringArray()
	if groups is Array and groups.size() > 0:
		for g in groups:
			var on: bool = g.get("lv") == null or (g["lv"] is Array and g["lv"].has(float(vl)))
			var txts: Array = g["text"]
			if opt_active and not on: continue
			bb.append(_skill_bb(str(txts[clampi(vl - 1, 0, txts.size() - 1)] if on else txts[0]), on))
	else:
		bb.append("[color=#%s]%s[/color]" % [TH.c("mute").to_html(false), TH.ui_text("no_skill")])
	rt.text = "\n".join(bb)
	var sk := _boxed(rt, Vector4(6, 4, 6, 4))
	sk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sk)
	# buy / sell: full-width button
	var btn := Button.new()
	btn.custom_minimum_size.y = 21
	btn.add_theme_font_size_override("font_size", 13)
	if bool(ctx["shop"]):
		var price := float(c["price"])
		var cant := price > float(ctx["gold"])
		btn.text = TH.ui_text("buy_cant", {"p": _n(price), "g": _n(ctx["gold"])}) if cant else TH.ui_text("buy_bench", {"p": _n(price)})
		btn.disabled = cant
		TH.primary(btn)
	else:
		btn.text = TH.ui_text("sell", {"p": _n(ctx["paid"])})
		btn.add_theme_color_override("font_color", TH.c("bad"))
	_slim(btn)
	v.add_child(btn)
	# ⑤ hint line (F1) + คำศัพท์ link
	var ft := HBoxContainer.new()
	var hint := TH.label("แตะพื้นที่ว่างเพื่อปิด", 11, "mute")
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ft.add_child(hint)
	var gl := TH.label(TH.ui_text("gl_t"), 12, "accent", "body_b")
	ft.add_child(gl)
	v.add_child(ft)
	for i in 3:
		await process_frame
	var need := mc.get_combined_minimum_size().y
	return need

# Lv tabs / action button: the theme's boxes with 1 px top/bottom padding (mock only, keeps their look)
func _slim(b: Button) -> void:
	for st in ["normal", "pressed", "hover", "disabled", "focus", "hover_pressed"]:
		var sb: StyleBox = b.get_theme_stylebox(st)
		if sb == null: continue
		var d := sb.duplicate() as StyleBox
		d.content_margin_top = 1; d.content_margin_bottom = 1
		b.add_theme_stylebox_override(st, d)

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
	print("S339U2 panel ", info["panel"])
	await _shot("0_closed")
	var shots := [["PL-1", true, 1, "1_shop_PL1"], ["WY-2", false, 1, "2_owned_WY2"], ["PT-6", true, 1, "3_tallest_PT6"], ["WN-8", true, 2, "4_WN8_lv2"]]
	for s in shots:
		var need: float = await _build(_ctx(s[0], s[1], s[2]), s[2])
		_hide_game_card()
		print("S339U2 ", s[3], " need=", need, " have=", pr.size.y)
		await _shot(s[3])
	for vv in [[false, false, "base"], [true, false, "O2"]]:
		opt_active = vv[0]; opt_small = vv[1]
		if vv[2] != "base":
			await _build(_ctx("PT-6", true, 1), 1)
			_hide_game_card()
			await _shot("5_PT6_" + vv[2])
			await _build(_ctx("WY-2", false, 1), 1)
			_hide_game_card()
			await _shot("6_WY2_" + vv[2])
		await _pass(pr, vv[2])
	if panel != null:
		panel.queue_free()

func _pass(pr: Rect2, nm: String) -> void:
	var over := {}
	var hs := []
	for id in app.cm:
		for shop in [true, false]:
			for lv in [1, 2, 3]:
				var need2: float = await _build(_ctx(id, shop, lv), lv)
				hs.append(need2)
				if need2 > pr.size.y + 0.5:
					over[id] = maxf(float(over.get(id, 0.0)), need2)
	hs.sort()
	var nover := 0
	for x in hs:
		if x > pr.size.y + 0.5: nover += 1
	info["heights_" + nm] = {"min": hs[0], "median": hs[hs.size() / 2], "max": hs[hs.size() - 1], "have": pr.size.y, "n": hs.size(), "n_over": nover, "chars_over": over.size()}
	info["over_" + nm] = over
	print("S339U2 heights ", nm, " ", info["heights_" + nm], " over ", over)

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]; tag = a[1]
	var mode: String = a[2]
	DirAccess.make_dir_recursive_absolute(out)
	await _setup()
	if mode == "measure":
		await _fill_all()
		await _measure()
		await _shot("measure_full")
	else:
		await _mock()
	var f := FileAccess.open("%s/%s_%s.json" % [out, tag, mode], FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	print("S339U2 DONE")
	quit()
