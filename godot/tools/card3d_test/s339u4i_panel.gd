# s339u-detail r4i SAMPLE ONLY (9 Dec): the r4h PIL mock panel built in Godot (owner "เอาแผง r4h เข้ามาดูในเกม", picks A1 sample s342h ·
# B1 the 5 usual units · C1 mock | game compare sheet). Layout = s339u4f/g/h_mock.py: K1 rect (K2 left edge, grows right to the
# measured need) · our card top-left with the K3 pink CD chip (hp · atk · cd · rest) · column = id · rarity · glyph + tribe, then
# 4 rows × 2 cells (px12s icon at a whole ×2 + "base (+bonus)" font 9) · ★ / ★★ / ★★★ tabs · skill box (viewed Lv lines only,
# font 8 → 5) · rune box at the bottom. Bonus + runes = the mock's FAKE runes (HP +20 · ตี +2 · เกราะ +3) on every unit.
# Game files NOT changed. Args: <out dir> <tag> mock
extends "res://tools/card3d_test/s339u4_panel.gd"
const ORDER8 := ["hp", "atk", "cd", "multi", "burn", "shock", "armor", "heal"]
const GFS := 9
const CGAP := 4.0
const ICON_PX := 2.0
const BONUS := Color("#7ddc6a")
const K3 := Color8(236, 120, 186)
const GOLD8 := Color8(240, 200, 96)
const OFF8 := Color8(120, 132, 148)
const HI8 := Color8(255, 236, 160)
const LINE8 := Color8(12, 16, 22)
const STAR := ["...Y...", "..YYY..", "YYYYYYY", ".YYYYY.", "..YYY..", ".YY.YY.", "YY...YY"]
const RUNES := [["รูนเลือด", "#c9d3da", "HP", "+20"], ["รูนคม", "#7fb2f0", "ตี", "+2"], ["รูนโล่", "#f0c860", "เกราะ", "+3"]]
const FAKE_BONUS := {"hp": "+20", "atk": "+2", "armor": "+3"}
const LONG := {"hp": ["999", "+999"], "atk": ["999", "+999"], "cd": ["12.5", "−2.5"], "multi": ["×10", "+2"],
	"burn": ["99", "+99"], "shock": ["99", "+99"], "armor": ["99", "+99"], "heal": ["99", "+99"]}
const LONG_CARD := {"hp": 999.0, "atk": 999.0, "multi": 10.0, "burn": 99.0, "shock": 99.0, "armor": 99.0, "heal": 99.0}
var px_s := 1.0          # screen px per UI unit
var hg_tex: Texture2D
var rep := {}

func _hg() -> Texture2D:
	if hg_tex == null:
		hg_tex = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://data/ui_shop/s339u4/px12s_cd_k3.png")))   # sample file, no import
	return hg_tex

func _tw(t: String, fs: int, bold := true) -> float:
	return TH.font("body_b" if bold else "body").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

func _lh(fs: int) -> float:   # Godot line height of IBM Plex Sans Thai (= the mock's p.lh)
	return ceilf(fs * 1.116 - 1e-6) + ceilf(fs * 0.534 - 1e-6)

func _isz() -> float:
	return 12.0 * ICON_PX / px_s

func _val_w(v: Array, fs: int) -> float:
	return _tw(v[0], fs) + (_tw(" (" + v[1] + ")", fs) if v[1] != "" else 0.0)

func _cell_w() -> float:   # fixed cell width = widest long-case cell (r4f)
	var m := 0.0
	for k in ORDER8:
		m = maxf(m, _isz() + 2.0 + _val_w(LONG[k], GFS))
	return m + 1.0

func _panel_rect() -> Rect2:   # K1: K2 left edge kept, width = measured need (2 cells per row)
	var k2: Rect2 = super._panel_rect()
	var need := 8.0 + card_sz.x + 6.0 + 2.0 * _cell_w() + CGAP + 8.0
	return Rect2(k2.position, Vector2(need, k2.size.y))

# --- pieces placed by hand (UI units, panel-local) -------------------------------------------------------------------
func _at(par: Control, n: Control, x: float, y: float) -> Control:
	n.position = Vector2(x, y)
	par.add_child(n)
	return n

func _snap(x: float, y: float) -> Vector2:   # panel-local UI → the nearest whole screen px (icons / stars stay crisp)
	var o := panel.get_global_position() * px_s
	return (Vector2(roundf(o.x + x * px_s), roundf(o.y + y * px_s)) - o) / px_s

func _tex(par: Control, t: Texture2D, x: float, y: float, w_ui: float, fade := 1.0, snap := true, filt := CanvasItem.TEXTURE_FILTER_NEAREST) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.texture_filter = filt
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = Vector2(w_ui, w_ui * float(t.get_height()) / float(t.get_width()))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate.a = fade
	par.add_child(r)
	r.position = _snap(x, y) if snap else Vector2(x, y)
	return r

func _val(par: Control, v: Array, x: float, y: float, fs: int) -> void:   # "base (+bonus)": base white, bonus (brackets too) green
	_at(par, _lb(v[0], fs, INK, true), x, y)
	if v[1] != "":
		_at(par, _lb(" (" + v[1] + ")", fs, BONUS, true), x + _tw(v[0], fs), y)

func _star_tex(on: bool) -> Texture2D:
	var im := Image.create(9, 9, false, Image.FORMAT_RGBA8)
	for y in 7:
		for x in 7:
			if STAR[y][x] == "Y":
				for dx in [-1, 0, 1]:
					for dy in [-1, 0, 1]:
						if im.get_pixel(x + 1 + dx, y + 1 + dy).a == 0.0:
							im.set_pixel(x + 1 + dx, y + 1 + dy, LINE8)
	for y in 7:
		for x in 7:
			if STAR[y][x] == "Y":
				var c := GOLD8 if on else OFF8
				if on and y <= 2 and x in [2, 3, 4]: c = HI8
				im.set_pixel(x + 1, y + 1, c)
	im.resize(18, 18, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(im)

func _diamond(par: Control, x: float, y: float, m: float, col: Color) -> void:
	var d := Control.new()
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.size = Vector2(m, m)
	d.draw.connect(func() -> void: d.draw_colored_polygon(PackedVector2Array([Vector2(m / 2, 0), Vector2(m, m / 2), Vector2(m / 2, m), Vector2(0, m / 2)]), col))
	_at(par, d, x, y)

# --- card with the K3 CD chip (owner H1: CD chip on the detail-panel card only) ----------------------------------------
func _card_i(c: Dictionary, vals: Dictionary, cd_txt: String, ctx: Dictionary) -> Control:
	var hold := Control.new()
	hold.custom_minimum_size = card_sz
	hold.size = card_sz
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cd: Control = CARD.instantiate()
	cd.set_anchors_preset(Control.PRESET_TOP_LEFT)
	cd.size = card_sz
	cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(cd)
	var cant := bool(ctx["shop"]) and float(c["price"]) > float(ctx["gold"])
	cd.fill(c, vals, cant, not bool(ctx["shop"]), false)
	var lst: Array = SC.chip_list(vals)
	var at := 0
	for it in lst:
		if it[0] in ["hp", "atk"]: at += 1
	lst.insert(at, ["cd", cd_txt])
	cd.set("_list", lst)
	cd.call("_chips")
	for ch in cd.find_children("Chip_cd", "", true, false):
		((ch as Node).get_node("Icon") as TextureRect).texture = _hg()
		var pl := (ch as Node).get_node("Plate")
		pl.set("color", K3)
		(pl as CanvasItem).queue_redraw()
	return hold

func _stats(c: Dictionary, vl: int, long: bool) -> Dictionary:
	if long: return LONG
	var v: Dictionary = PREP.card_vals(c, vl)
	var rules: Dictionary = R.RULES()
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, rules, app.cm)
	var out2 := {}
	for k in ORDER8:
		var b := ""
		if k == "cd": b = _n(float(base["cdMs"]) / 1000.0)
		elif k == "multi": b = ("×" + _n(v["multi"])) if float(v["multi"]) > 1.0 else ""
		elif float(v.get(k, 0.0)) != 0.0 or FAKE_BONUS.has(k): b = _n(v.get(k, 0.0))
		out2[k] = [b, FAKE_BONUS.get(k, "")] if b != "" else null
	return out2

func _build_i(ctx: Dictionary, vl: int, long: bool) -> float:
	if panel != null:
		panel.get_parent().remove_child(panel)
		panel.queue_free()
	var c: Dictionary = ctx["c"]
	prect = _panel_rect()
	panel = Control.new()
	panel.name = "S339U4iPanel"
	panel.position = prect.position
	panel.size = prect.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	app.prep.add_child(panel)
	var W := prect.size.x
	var H := prect.size.y
	var op := _plate("fill")
	op.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(op)
	var st := _stats(c, vl, long)
	var rules: Dictionary = R.RULES()
	var base := T.unit_of(c, {"id": c["id"], "level": float(vl), "row": 0.0, "lane": 0.0, "perm": {}}, rules, app.cm)
	var cvals: Dictionary = LONG_CARD if long else PREP.card_vals(c, vl)
	_at(panel, _card_i(c, cvals, "12.5" if long else _n(float(base["cdMs"]) / 1000.0), ctx), 8, 7)
	# column: id · rarity · glyph + tribe, then 4 rows × 2 cells, centred on the card height
	var CH := card_sz.y
	var cw := _cell_w()
	var rh := _lh(GFS)
	var NR := ceili(ORDER8.size() / 2.0)
	var h := _lh(8) + 2.0 + NR * rh + (NR - 1)
	var y := 7.0 + (CH - h) / 2.0
	var x := 8.0 + card_sz.x + 6.0
	rep["col_top"] = snappedf(y, 0.1)
	_at(panel, _lb(str(c["id"]), 8, DIM, true), x, y)
	var xx := x + _tw(str(c["id"]), 8) + 4.0
	var tok := UV.rarity_token(c)
	_at(panel, _lb(str(c["rarity"]), 8, TH.c(tok) if tok != "" else DIM, true), xx, y)
	xx += _tw(str(c["rarity"]), 8) + 5.0
	for tb in [c["tribe"]] + Array(c["extraTribes"]):
		var kf: String = SC.TRIBE_FILE.get(str(tb), "")
		var gp := "res://data/ui_shop/glyph_%s.png" % kf
		if kf != "" and ResourceLoader.exists(gp):
			_tex(panel, load(gp), xx, y + (_lh(8) - 9.0) / 2.0, 9.0, 1.0, false, CanvasItem.TEXTURE_FILTER_LINEAR)
		_at(panel, _lb(str(tb), 8, INK, true), xx + 11.0, y)
		xx += 11.0 + _tw(str(tb), 8) + 5.0
	rep["line1_right"] = snappedf(xx - 5.0, 0.1)
	y += _lh(8) + 2.0
	for i in ORDER8.size():
		var k: String = ORDER8[i]
		var cx := x + (i % 2) * (cw + CGAP)
		var cy := y + (i / 2) * (rh + 1.0)
		var v: Variant = st[k]
		var t: Texture2D = _hg() if k == "cd" else SC.tex("res://data/ui_icons/px12s_%s.png" % k)
		_tex(panel, t, cx, cy + (rh - _isz()) / 2.0 - 0.5, 13.0 * ICON_PX / px_s, 1.0 if v != null else 0.35)
		if v != null: _val(panel, v, cx + _isz() + 2.0, cy, GFS)
		else: _at(panel, _lb("–", 9, Color(MUTE, 0.28)), cx + _isz() + 3.0, cy)
	rep["col_bottom"] = snappedf(y + NR * rh + (NR - 1), 0.1)
	rep["col_right"] = snappedf(x + 2.0 * cw + CGAP, 0.1)
	rep["cell_w"] = snappedf(cw, 0.1)
	# ★ tabs
	var IW := W - 16.0
	var ty := 7.0 + CH + 4.0
	var th := _lh(9) + 2.0
	var tw_ := (IW - 6.0) / 3.0
	for L: int in [1, 2, 3]:
		var on: bool = L == vl
		var tx: float = 8.0 + (L - 1) * (tw_ + 3.0)
		var tp := _plate("tab", on)
		tp.size = Vector2(tw_, th)
		_at(panel, tp, tx, ty)
		var sw := 18.0 / px_s
		var tot: float = L * sw + (L - 1) * 1.0
		for j in L:
			_tex(panel, _star_tex(on), tx + (tw_ - tot) / 2.0 + j * (sw + 1.0), ty + (th - sw) / 2.0, sw)
	# rune box at the bottom (fake runes)
	var lh8 := _lh(8)
	var rbh := 3.0 + lh8 * (1 + RUNES.size()) + 2.0
	var rtop := H - 7.0 - rbh
	var ib := _plate("inner")
	ib.size = Vector2(IW, rbh)
	_at(panel, ib, 8, rtop)
	var yy := rtop + 2.0
	_at(panel, _lb("รูนที่ใส่อยู่", 8, DIM, true), 13, yy)
	_at(panel, _lb(str(RUNES.size()), 8, INK, true), 13.0 + _tw("รูนที่ใส่อยู่ ", 8), yy)
	yy += lh8
	for r in RUNES:
		_diamond(panel, 15.0, yy + (lh8 - 5.0) / 2.0 - 0.5, 5.0, Color(r[1]))
		_at(panel, _lb(r[0], 8, INK, true), 24, yy)
		var bw := _tw(r[3], 8)
		var sw2 := _tw(r[2] + " ", 8, false)
		_at(panel, _lb(r[2], 8, DIM), 8.0 + IW - 6.0 - bw - sw2, yy)
		_at(panel, _lb(r[3], 8, BONUS, true), 8.0 + IW - 6.0 - bw, yy)
		yy += lh8
	# skill box between the tabs and the rune box: only the viewed Lv lines (E1), font 8 → 5
	var sk_top := ty + th + 4.0
	var sk_bot := rtop - 4.0
	var sb := _plate("inner")
	sb.size = Vector2(IW, sk_bot - sk_top)
	_at(panel, sb, 8, sk_top)
	var groups: Variant = TH.labels().get("skills", {}).get(str(c["id"]))
	var need := 0.0
	skfs_used = 8
	if groups is Array and groups.size() > 0:
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rt.add_theme_font_override("normal_font", TH.font("body"))
		rt.add_theme_font_override("bold_font", TH.font("body_b"))
		rt.add_theme_color_override("default_color", Color(1, 1, 1, 1))
		rt.add_theme_constant_override("outline_size", 2)
		rt.add_theme_color_override("font_outline_color", OUTL)
		rt.add_theme_constant_override("line_separation", -1)
		var bb := PackedStringArray()
		for g in groups:
			if g.get("lv") == null or (g["lv"] is Array and g["lv"].has(float(vl))):
				var txts: Array = g["text"]
				bb.append(_skill_bb(str(txts[clampi(vl - 1, 0, txts.size() - 1)]), true))
		rt.text = "\n".join(bb)
		rt.size = Vector2(IW - 10.0, 0)
		_at(panel, rt, 13, sk_top + 3.0)
		for fs in [8, 7, 6, 5]:
			for s2 in ["normal_font_size", "bold_font_size"]: rt.add_theme_font_size_override(s2, fs)
			skfs_used = fs
			for i in 3:
				await process_frame
			need = rt.get_content_height() + 6.0
			if need <= sk_bot - sk_top + 0.5: break
	else:
		var nl := _lb(TH.ui_text("no_skill"), 9, Color(MUTE, 0.45))
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.size = Vector2(IW, sk_bot - sk_top)
		_at(panel, nl, 8, sk_top)
	rep["skill_fs"] = skfs_used
	rep["skill_need"] = snappedf(need, 0.1)
	rep["skill_room"] = snappedf(sk_bot - sk_top, 0.1)
	# D4 frame (same as r4)
	var fr := NINE.new()
	fr.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://data/ui_shop/s339u4/frame_noband_%s.png" % SC.RAR_FILE.get(str(c["rarity"]), "mute"))))
	fr.mode = 0
	fr.margin_px = 60.0
	fr.corner_scale = (card_sz.x - 9.0) / 460.0
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fr.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(fr)
	for i in 3:
		await process_frame
	return need

func _mock() -> void:
	await _fill_all()
	_hide_game_card()
	_card_size()
	px_s = float(root.size.y) / 480.0
	var pr := _panel_rect()
	var o: Vector2 = pr.position * px_s
	var e: Vector2 = pr.end * px_s
	info["px_s"] = px_s
	info["panel_ui"] = [pr.position.x, pr.position.y, pr.end.x, pr.end.y]
	info["panel_w"] = snappedf(pr.size.x, 0.1)
	info["panel_px"] = [roundf(o.x), roundf(o.y), roundf(e.x), roundf(e.y)]
	info["right_gap_px"] = root.size.x - roundf(e.x)
	info["card"] = [card_sz.x, card_sz.y]
	print("S339U4I panel ", info)
	_hud_off(pr)
	var nos := ""
	for id in app.cm:
		var gq: Variant = TH.labels().get("skills", {}).get(str(id))
		if not (gq is Array and gq.size() > 0):
			nos = str(id)
			break
	info["no_skill_id"] = nos
	var shots := [["PL-1", true, 1, "1_shop_PL1", false], ["WY-2", false, 1, "2_owned_WY2", false], ["PT-6", true, 1, "3_tallest_PT6", false],
		["WN-8", true, 2, "4_WN8_lv2", false], [nos, true, 1, "5_noskill", false], ["PT-6", true, 1, "6_PT6_long", true]]
	for s in shots:
		if s[0] == "": continue
		rep = {}
		var need: float = await _build_i(_ctx(s[0], s[1], s[2]), s[2], s[4])
		_hide_game_card()
		info["shot_" + s[3]] = rep
		print("S339U4I ", s[3], " ", rep)
		await _shot(s[3])
	if panel != null:
		panel.queue_free()

# --- s339u-detail r4j LIVE (9 Dec, owner "เอาเข้าไปเลย s342h"): mode "live" = the real s342h game window stays open (no shots,
# no quit, own user:// save files). Tap a shop / bench / board card → the r4i panel opens for that unit (the game card is moved
# off-screen while the panel shows); tap elsewhere → closes, like the game card. Bonus + runes stay the mock's FAKE set.
var live_key := "-"

func _hud_back() -> void:
	var hb := app.prep.find_child("HudButtons", true, false) as Control
	for b in hb.get_children():
		if b is Control and hud_hidden.has(str(b.name)):
			(b as Control).modulate.a = 1.0
	hud_hidden.clear()

func _live() -> void:
	ctl.force_at = Vector2(-1, -1)   # 3D shop card follows the real pointer again
	app.P["gold"] = 99
	app.prep.render()
	_card_size()
	var gcard: Control = app.prep.card
	while true:
		await process_frame
		px_s = float(root.size.y) / 480.0
		var ref: Variant = app.prep.sel_ref() if gcard.visible else null
		var u: Variant = null
		var key := ""
		if ref != null:
			u = app.prep.unit_at(ref)
			key = str(ref) + ("" if u == null else "|%s|%d" % [u["id"], int(u["level"])])
		if key == live_key:
			if ref != null:
				gcard.position = Vector2(-9999, -9999)
			continue
		live_key = key
		_hud_back()
		if ref == null:
			if panel != null:
				panel.get_parent().remove_child(panel)
				panel.queue_free()
				panel = null
			continue
		var ctx: Dictionary = _ctx(str(app.prep.shop_id(ref)), true, 1) if u == null else _ctx(str(u["id"]), false, int(u["level"]))
		rep = {}
		await _build_i(ctx, int(ctx["level"]), false)
		_hud_off(prect)
		gcard.position = Vector2(-9999, -9999)

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() >= 3 and a[2] == "live":
		out = a[0]; tag = a[1]
		await _setup()
		await _live()
		return
	super()
