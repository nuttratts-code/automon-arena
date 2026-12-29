# s339u-detail round 4 MOCK ONLY (9 Dec): owner "ลองเอาไอเดียจากการ์ดของเรา ไปออกแบบเพิ่ม" — D1 card picture box (tribe body + glyph),
# D2 card stat chips, D3 card name band + coin, D4 card metal frame round the panel (band-less copy, rarity colour), on the A1 P6 fill.
# F1: HUD buttons under the panel hidden while it is open · no-skill box shows "ไม่มีสกิล" centred.
# V1 = our real card (shop size) top-left + info column right · V2 = our real card bigger, centred, info line under it.
# Same K2 rect + r3 rules (skill font 8 → 5). Game files NOT changed. Args: <out dir> <tag> mock
extends "res://tools/card3d_test/s339u3_panel.gd"
const CARD := preload("res://scenes/shop_card.tscn")
const PREP := preload("res://scripts/ui/prep.gd")
var card_sz := Vector2(94, 82)
var hud_hidden := []

func _draw_plate(c: Control, kind: String, on: bool, tint: Color) -> void:
	if kind == "fill":   # A1 P6 fill (lit top → dark bottom), no drawn edge: D4 painted frame goes on top
		var r := Rect2(Vector2(1, 1), c.size - Vector2(2, 2))
		var p := _cut(r, 5.0)
		var cols := PackedColorArray()
		for q in p:
			var t := clampf((q.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)
			var f := Color(P6_FILL, 0.84)
			cols.append(Color(f.lightened(0.16 * (1.0 - t)).darkened(0.18 * t), f.a))
		c.draw_polygon(p, cols)
		return
	super._draw_plate(c, kind, on, tint)

func _card_size() -> void:
	for n in app.prep.find_children("*", "Control", true, false):
		if n.get_script() == SC and n.is_visible_in_tree() and n.size.x > 20.0:
			card_sz = n.size
			break
	print("S339U4 card size ", card_sz)

func _card(c: Dictionary, vl: int, ctx: Dictionary, k: float) -> Control:
	var hold := Control.new()
	hold.custom_minimum_size = card_sz * k
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cd: Control = CARD.instantiate()
	cd.set_anchors_preset(Control.PRESET_TOP_LEFT)
	cd.size = card_sz
	cd.scale = Vector2(k, k)
	cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(cd)
	var cant := bool(ctx["shop"]) and float(c["price"]) > float(ctx["gold"])
	cd.fill(c, PREP.card_vals(c, vl), cant, not bool(ctx["shop"]), false)
	return hold

func _info(c: Dictionary, base: Dictionary, row_line: bool) -> Control:
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 1)
	var tok := UV.rarity_token(c)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	top.add_child(_lb(str(c["id"]), 8, DIM, true))
	top.add_child(_lb(str(c["rarity"]), 8, TH.c(tok) if tok != "" else DIM, true))
	tv.add_child(top)
	var tribes: Array = [c["tribe"]] + Array(c["extraTribes"])
	var trow := HBoxContainer.new() if row_line else null
	if trow: trow.add_theme_constant_override("separation", 6)
	for tb in tribes:
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 3)
		var kf: String = SC.TRIBE_FILE.get(str(tb), "")
		var gp := "res://data/ui_shop/glyph_%s.png" % kf
		if kf != "" and ResourceLoader.exists(gp):
			var ic := TextureRect.new()
			ic.texture = load(gp)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.custom_minimum_size = Vector2(10, 10)
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			th.add_child(ic)
		th.add_child(_lb(str(tb), 10, INK, true))
		(trow if trow else tv).add_child(th)
	if trow: tv.add_child(trow)
	var rw := _lb("%s%s" % [TH.ui_text("row"), str(c.get("rowHint", "")).replace("+", " + ")], 8, DIM)
	rw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(rw)
	var cdr := HBoxContainer.new()
	cdr.add_theme_constant_override("separation", 3)
	cdr.add_child(_lb("ตีทุก", 8, DIM))
	cdr.add_child(_lb("%s วิ" % _n(float(base["cdMs"]) / 1000.0), 9, INK, true))
	tv.add_child(cdr)
	return tv

func _build(ctx: Dictionary, vl: int) -> float:
	if panel != null:
		panel.get_parent().remove_child(panel)
		panel.queue_free()
	var c: Dictionary = ctx["c"]
	var level := int(ctx["level"])
	prect = _panel_rect()
	panel = Control.new()
	panel.name = "S339U4Panel"
	panel.position = prect.position
	panel.size = prect.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	app.prep.add_child(panel)
	var op := _plate("fill")
	op.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(op)
	var mc := MarginContainer.new()
	for s in ["left", "right"]: mc.add_theme_constant_override("margin_" + s, 8)
	mc.add_theme_constant_override("margin_top", 7); mc.add_theme_constant_override("margin_bottom", 7)
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(mc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	mc.add_child(v)
	var rules: Dictionary = R.RULES()
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, rules, app.cm)
	# ① our card (D1 body + glyph + picture · D2 chips at the shown Lv · D3 name band + coin) + info
	if variant == "V1":
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		top.add_child(_card(c, vl, ctx, 1.0))
		var inf := _info(c, base, false)
		inf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(inf)
		v.add_child(top)
	else:
		var cc := CenterContainer.new()
		cc.add_child(_card(c, vl, ctx, 1.25))
		v.add_child(cc)
		v.add_child(_in_plate(_info(c, base, true), "inner", Vector4(5, 2, 5, 2)))
	# Lv tabs (r3 D1)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 3)
	for L in range(1, int(rules["maxLevel"]) + 1):
		var on := L == vl
		var t := "Lv%d%s" % [L, TH.ui_text("lv_now") if (L == level and not bool(ctx["shop"])) else ""]
		var tl := _lb(t, 9, INK if on else DIM, on)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var tw := _in_plate(tl, "tab", Vector4(2, 1, 2, 1), on)
		tw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(tw)
	v.add_child(tabs)
	# skill box (r3 C1 font 8 → 5) · F1: no skill = "ไม่มีสกิล" centred
	var groups: Variant = TH.labels().get("skills", {}).get(str(c["id"]))
	var rt: RichTextLabel = null
	var sk: Control
	if groups is Array and groups.size() > 0:
		rt = RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.add_theme_font_override("normal_font", TH.font("body"))
		rt.add_theme_font_override("bold_font", TH.font("body_b"))
		rt.add_theme_color_override("default_color", Color(1, 1, 1, 1))
		rt.add_theme_constant_override("outline_size", 2)
		rt.add_theme_color_override("font_outline_color", OUTL)
		rt.add_theme_constant_override("line_separation", -1)
		var bb := PackedStringArray()
		for g in groups:
			var on2: bool = g.get("lv") == null or (g["lv"] is Array and g["lv"].has(float(vl)))
			var txts: Array = g["text"]
			bb.append(_skill_bb(str(txts[clampi(vl - 1, 0, txts.size() - 1)] if on2 else txts[0]), on2))
		rt.text = "\n".join(bb)
		sk = _in_plate(rt, "inner", Vector4(5, 3, 5, 3))
	else:
		var nl := _lb(TH.ui_text("no_skill"), 9, Color(MUTE, 0.45))
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sk = _in_plate(nl, "inner", Vector4(5, 3, 5, 3))
	sk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sk)
	# buy / sell (r3 battle plates)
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
	var ft := HBoxContainer.new()
	var hint := _lb("แตะพื้นที่ว่างเพื่อปิด", 8, DIM)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ft.add_child(hint)
	ft.add_child(_lb(TH.ui_text("gl_t"), 8, TH.c("accent"), true))
	v.add_child(ft)
	# D4: our card's metal frame (rarity colour, name band taken out), nine-sliced at the card's own line size
	var fr := NINE.new()
	fr.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://data/ui_shop/s339u4/frame_noband_%s.png" % SC.RAR_FILE.get(str(c["rarity"]), "mute"))))   # sample file, no import
	fr.mode = 0
	fr.margin_px = 60.0
	fr.corner_scale = (card_sz.x - 9.0) / 460.0   # = the shop card frame scale (Card ±3, Frame +1/−2)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fr.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(fr)
	var need := 0.0
	for fs in [8, 7, 6, 5]:
		if rt:
			for s2 in ["normal_font_size", "bold_font_size"]: rt.add_theme_font_size_override(s2, fs)
		skfs_used = fs
		for i in 3:
			await process_frame
		need = mc.get_combined_minimum_size().y
		if need <= prect.size.y + 0.5 or rt == null: break
	return need

func _hud_off(pr: Rect2) -> void:   # F1: HUD buttons under the open panel are hidden (they showed through the 84 % plate)
	var hb := app.prep.find_child("HudButtons", true, false) as Control
	for b in hb.get_children():
		if b is Control and (b as Control).get_global_rect().intersects(pr):
			(b as Control).modulate.a = 0.0
			hud_hidden.append(str(b.name))
	print("S339U4 hud hidden ", hud_hidden)

func _mock() -> void:
	await _fill_all()
	_hide_game_card()
	_card_size()
	var pr := _panel_rect()
	info["panel"] = [pr.position.x, pr.position.y, pr.end.x, pr.end.y]
	info["card"] = [card_sz.x, card_sz.y]
	_hud_off(pr)
	var nos := ""
	for id in app.cm:
		var gq: Variant = TH.labels().get("skills", {}).get(str(id))
		if not (gq is Array and gq.size() > 0):
			nos = str(id)
			break
	info["no_skill_id"] = nos
	var shots := [["PL-1", true, 1, "1_shop_PL1"], ["WY-2", false, 1, "2_owned_WY2"], ["PT-6", true, 1, "3_tallest_PT6"], ["WN-8", true, 2, "4_WN8_lv2"], [nos, true, 1, "5_noskill"]]
	for va in ["V1", "V2"]:
		variant = va
		for s in shots:
			if s[0] == "": continue
			var need: float = await _build(_ctx(s[0], s[1], s[2]), s[2])
			_hide_game_card()
			print("S339U4 ", va, " ", s[3], " need=", need, " have=", pr.size.y, " skfs=", skfs_used)
			await _shot(va + "_" + s[3])
		await _pass(pr, va)
	if panel != null:
		panel.queue_free()
