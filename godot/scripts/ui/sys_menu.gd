# Set 347 r4 SAMPLE (owner chat 4 F1 G1 H1 · chat 5 A1 B2 C1 D1 E1): the shop screen's system menus — pause menu (gear / Esc),
# settings, give-up confirm — one box at a time, centred in the free area under the shop frame over a dimmed scene (F1).
# Painted m338 pieces only (NineFrame, no code-drawn lines — ui-preview 5c ⑤); sizes = the r1 mocks in whole UI units
# (claude/preview-set347/notes.md r4). Also the shop hotkeys R reroll · F lock · Space fight (no badges, r2 A1) and the Esc
# order (C1: the topmost thing closes first). Shop screen only (D1): the fight keeps its own pause / speed buttons.
extends Control

const TH := preload("res://scripts/ui/theme.gd")
const UI := "res://data/ui_shop/"
const TOP := 116.0 # shop frame bottom (Top 12 + ShopPlate 99 + grow 5, UI units): boxes centre in the free area under it
const ROW_W := 202.0 # ≈ Reroll / Lock width (201.81)
const ROW_H := 29.0 # ≈ Lock height (29.1)
const GAP := 3.0 # ≈ Reroll → Lock gap (5 px @1600)
const PAD := 13.0 # box padding (24 px @1600)
const TITLE_H := 25.0 # title band (46 px)
const SEG_H := 25.0 # settings row height (46 px)
const SEG_GAP := 3.0 # between the choices of one row (6 px)
const ROW_GAP := 7.0 # between settings rows (14 px)
const NOTE_H := 13.0 # the small "applies after restart" line under the language row (A1)
const INK := Color(0.9608, 0.9569, 0.9294) # = the shop theme Label colour (LockText)
const RED := Color(0.922, 0.376, 0.392)
const DIM := Color(0.788, 0.827, 0.855, 0.667)
const GOLD := Color(0.941, 0.784, 0.376)
const SEG_ON := Color(1.7, 1.85, 2.1) # the chosen setting = its fill ×1.7–2.1 + gold text (r1)
const SPEEDS := [1, 2, 4, 8, 16]

signal pick(k: String) # legend | log | rename | credits | giveup | quit → app._on_menu

var app: Control
var dim: ColorRect
var boxes := {} # pause | settings | giveup → Control
var segs := {} # settings row → [[value, Button, NineFrame fill, Label], …]

func setup(a: Control) -> void:
	app = a
	name = "SysMenu"
	add_to_group("sys_menu") # s347 r5 D1: bench_hand skips its hover lift while the menu is open
	theme = load(UI + "shop_theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	dim = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(4.0 / 255.0, 8.0 / 255.0, 14.0 / 255.0, 0.55) # = the r1 mock dim
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			back())
	_build_pause()
	_build_settings()
	_build_giveup()
	resized.connect(func() -> void:
		for k in boxes:
			if boxes[k].visible:
				_place(boxes[k]))

# ---------- pieces ----------
static var _bakes := {}

# r4b (ui-preview 5c ⑩): a plate narrower than the Lock gets its own picture — the r1 mock's 9-slice (corners kept, edges
# resized along their length only, LANCZOS) at the drawn size × 4.5 (the m338 source density: 908 px = Lock 201.81 UI), drawn
# WHOLE. Squeezing the 908 px source into 46 UI made the mipmaps blur the thin gold edge (r4 zoom). Cached per size.
func _baked(base: String, part: String, w: float, h: float, cs: float) -> Texture2D:
	var tw := roundi(w * 4.5)
	var th := roundi(h * 4.5)
	var key := "%s|%s|%d|%d|%.4f" % [base, part, tw, th, cs]
	if _bakes.has(key):
		return _bakes[key]
	var src := (load(UI + base + "_" + part + ".png") as Texture2D).get_image()
	if src.is_compressed():
		src.decompress()
	src.clear_mipmaps()
	src.convert(Image.FORMAT_RGBA8)
	var m := 40
	var md := roundi(40.0 * cs / 0.222222)
	var sw := src.get_width()
	var sh := src.get_height()
	var out := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for X in [[0, m, 0, md], [m, sw - m, md, tw - 2 * md], [sw - m, sw, tw - md, md]]:
		for Y in [[0, m, 0, md], [m, sh - m, md, th - 2 * md], [sh - m, sh, th - md, md]]:
			if X[3] > 0 and Y[3] > 0:
				var piece := src.get_region(Rect2i(X[0], Y[0], X[1] - X[0], Y[1] - Y[0]))
				piece.resize(X[3], Y[3], Image.INTERPOLATE_LANCZOS)
				out.blit_rect(piece, Rect2i(0, 0, X[3], Y[3]), Vector2i(X[2], Y[2]))
	out.generate_mipmaps()
	var tex := ImageTexture.create_from_image(out)
	_bakes[key] = tex
	return tex

func _frame(p: Control, base: String, margin: float, cs: float, hover := 1.0, bake := Vector2.ZERO) -> NineFrame:
	var fill: NineFrame = null
	for part in ["fill", "border"]:
		var f := NineFrame.new()
		f.name = "FrameFill" if part == "fill" else "Frame"
		if bake != Vector2.ZERO:
			f.texture = _baked(base, part, bake.x, bake.y, cs)
			f.mode = NineFrame.Mode.WHOLE
		else:
			f.texture = load(UI + base + "_" + part + ".png")
		f.margin_px = margin
		f.corner_scale = cs
		f.hover_gain = hover
		p.add_child(f)
		f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if part == "fill":
			fill = f
	return fill

func _text(p: Control, t: String, r: Rect2, fs: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, regular := false) -> Label:
	var l := Label.new()
	if regular:
		l.add_theme_font_override("font", TH.font("body"))
	else:
		l.theme_type_variation = &"LockName" # = LockText: Plex SemiBold + the shop's soft text shadow
	l.text = t
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	# size AFTER the font: a Label never gets smaller than its text, so a size set first grew at the theme's 15 UI and
	# pushed centred text off (r4 first shot) · a text taller than its band stays centred on the band
	var ms := l.get_combined_minimum_size()
	l.size = Vector2(maxf(r.size.x, ms.x), maxf(r.size.y, ms.y))
	l.position = r.position + (r.size - l.size) / 2.0 if align == HORIZONTAL_ALIGNMENT_CENTER else Vector2(r.position.x, r.position.y + (r.size.y - l.size.y) / 2.0)
	return l

# one plate button = the Lock button's pieces (m338_lock fill + border, corner 40 × 0.2222, hover ×1.12, label inset 9.2 at 15 UI)
func _btn(p: Control, r: Rect2, t: String, col: Color, fn: Callable, centre := false, cs := 0.222222) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.add_child(b)
	b.position = r.position
	b.size = r.size
	_frame(b, "m338_lock", 40.0, cs, 1.12, r.size if r.size.x < ROW_W - 1.0 else Vector2.ZERO) # r4b: narrower than the Lock → own bake
	var inset := 0.0 if centre else 9.2
	_text(b, t, Rect2(inset, 0.0, r.size.x - inset, r.size.y), 15, col, HORIZONTAL_ALIGNMENT_CENTER if centre else HORIZONTAL_ALIGNMENT_LEFT)
	if fn.is_valid():
		b.pressed.connect(fn)
	return b

func _box(k: String, w: float, h: float, title: String) -> Control:
	var b := Control.new()
	b.name = k.capitalize() + "Box"
	b.mouse_filter = Control.MOUSE_FILTER_STOP # taps on the box never reach the dim
	add_child(b)
	b.size = Vector2(w, h)
	_frame(b, "m338_info", 46.0, 0.222222)
	_text(b, title, Rect2(0.0, PAD, w, TITLE_H), 20, INK, HORIZONTAL_ALIGNMENT_CENTER)
	b.visible = false
	boxes[k] = b
	return b

func _place(b: Control) -> void: # centred across the screen · centred in the free area under the shop frame (r1 rule)
	var vs := size if size.x > 0.0 else get_viewport_rect().size
	b.position = Vector2(roundf((vs.x - b.size.x) / 2.0), roundf(TOP + (vs.y - TOP - b.size.y) / 2.0))

# ---------- pause menu ----------
func _build_pause() -> void:
	var rows := [["s347_resume", close_all], ["s347_settings", func() -> void: _show("settings")],
		["lg_t", func() -> void: _pick("legend")], # set 414f P2: symbols, with the way on to the glossary · closing it comes back here
		["s347_howto", Callable()], # H1: hidden until the How to play page exists
		["s347_log", func() -> void: _pick("log")], ["s347_rename", func() -> void: _pick("rename")]]
	if ResourceLoader.exists("res://scripts/ui/credits.gd"):
		rows.append(["s347_credits", func() -> void: _pick("credits")])
	var shown := rows.filter(func(r: Array) -> bool: return r[0] != "s347_howto")
	var n := shown.size()
	var w := ROW_W + 2.0 * PAD
	var h := PAD + TITLE_H + 7.0 + n * ROW_H + (n - 1) * GAP + 12.0 + 2.0 * ROW_H + GAP + 7.0 + 14.0 + PAD
	var b := _box("pause", w, h, TH.ui_text("s347_pause"))
	var y := PAD + TITLE_H + 7.0
	for r in rows:
		var bt := _btn(b, Rect2(PAD, y, ROW_W, ROW_H), TH.ui_text(r[0]), INK, r[1])
		bt.name = "Symbols" if r[0] == "lg_t" else str(r[0]).trim_prefix("s347_").capitalize()
		if r[0] == "s347_howto":
			bt.visible = false
			continue
		y += ROW_H + GAP
	y += 12.0 - GAP # the danger rows after a break, red label (r1)
	_btn(b, Rect2(PAD, y, ROW_W, ROW_H), TH.ui_text("s347_giveup"), RED, func() -> void: _show("giveup")).name = "GiveUp"
	y += ROW_H + GAP
	_btn(b, Rect2(PAD, y, ROW_W, ROW_H), TH.ui_text("s347_quit"), RED, func() -> void: pick.emit("quit")).name = "Quit"
	y += ROW_H + 7.0
	_text(b, TH.ui_text("s347_saved"), Rect2(0.0, y, w, 14.0), 11, DIM, HORIZONTAL_ALIGNMENT_CENTER, true).name = "Saved"

# ---------- settings (r1 ③) ----------
func _build_settings() -> void:
	var w := 437.0
	var rows := [["full", "s347_set_screen", [[true, "s347_full"], [false, "s347_window"]]],
		["lang", "s347_set_lang", [["th", "s347_th"], ["en", "s347_en"]]],
		["speed", "s347_set_speed", SPEEDS.map(func(v: int) -> Array: return [v, "×%d" % v])],
		["calm", "s347_set_calm", [[false, "s347_off"], [true, "s347_on"]]]]
	var h := PAD + TITLE_H + 10.0 + rows.size() * SEG_H + (rows.size() - 1) * ROW_GAP + NOTE_H + 14.0 + ROW_H + PAD
	var b := _box("settings", w, h, TH.ui_text("s347_settings"))
	var f := get_theme_font("font", &"LockName")
	var y := PAD + TITLE_H + 10.0
	for r in rows:
		_text(b, TH.ui_text(r[1]), Rect2(PAD + 3.0, y, 220.0, SEG_H), 15, INK)
		var ws := []
		for o in r[2]:
			var t := str(o[1]) if str(o[1]).begins_with("×") else TH.ui_text(o[1])
			ws.append([t, maxf(46.0, ceilf(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x) + 18.0)])
		var total := 0.0
		for x in ws:
			total += x[1]
		var sx := w - PAD - (total + SEG_GAP * (ws.size() - 1))
		var list := []
		for i in ws.size():
			var key: String = r[0]
			var val: Variant = r[2][i][0]
			var bt := _btn(b, Rect2(sx, y, ws[i][1], SEG_H), ws[i][0], DIM, func() -> void: _apply(key, val), true, 0.177778)
			bt.name = "%s_%s" % [key, str(val)]
			list.append([val, bt, bt.get_node("FrameFill"), bt.get_child(bt.get_child_count() - 1)])
			sx += ws[i][1] + SEG_GAP
		segs[r[0]] = list
		y += SEG_H
		if r[0] == "lang": # A1: the language changes when the game opens again
			_text(b, TH.ui_text("s347_lang_note"), Rect2(PAD + 3.0, y, 300.0, NOTE_H), 11, DIM, HORIZONTAL_ALIGNMENT_LEFT, true).name = "LangNote"
			y += NOTE_H
		y += ROW_GAP
	y += 14.0 - ROW_GAP
	_text(b, TH.ui_text("s347_set_saved"), Rect2(PAD + 3.0, y, 200.0, ROW_H), 11, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	_btn(b, Rect2(w - PAD - 117.0, y, 117.0, ROW_H), TH.ui_text("s347_back"), INK, func() -> void: _show("pause")).name = "Back"

func _now(k: String) -> Variant:
	match k:
		"full":
			return DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN
		"lang":
			return app.pref_lang if app.pref_lang != "" else (TH.lang if TH.lang != "" else "th")
		"speed":
			return int(app.speed)
		"calm":
			return bool(app.pref_calm) # B2: kept and shown, no effect yet
	return null

func _apply(k: String, v: Variant) -> void:
	match k:
		"full":
			app.set_fullscreen(bool(v))
		"lang":
			app.pref_lang = str(v)
			app._save_prefs()
		"speed":
			app.set_speed(int(v))
		"calm":
			app.pref_calm = bool(v)
			app._save_prefs()
	_sync()

func _sync() -> void:
	for k in segs:
		var cur: Variant = _now(k)
		for s in segs[k]:
			var on: bool = typeof(s[0]) == typeof(cur) and s[0] == cur
			(s[2] as NineFrame).tint = SEG_ON if on else Color.WHITE
			(s[3] as Label).add_theme_color_override("font_color", GOLD if on else DIM)

# ---------- give up (C1: one confirm → the run end screen) ----------
func _build_giveup() -> void:
	var w := 300.0
	var h := PAD + TITLE_H + 5.0 + 36.0 + 12.0 + ROW_H + PAD
	var b := _box("giveup", w, h, TH.ui_text("s347_gu_title"))
	var y := PAD + TITLE_H + 5.0
	_text(b, TH.ui_text("s347_gu_l1"), Rect2(0.0, y, w, 18.0), 15, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	_text(b, TH.ui_text("s347_gu_l2"), Rect2(0.0, y + 18.0, w, 18.0), 15, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	y += 36.0 + 12.0
	var bw := (w - 2.0 * PAD - 6.0) / 2.0
	_btn(b, Rect2(PAD, y, bw, ROW_H), TH.ui_text("s347_gu_yes"), RED, func() -> void: _pick("giveup"), true).name = "Yes"
	_btn(b, Rect2(PAD + bw + 6.0, y, bw, ROW_H), TH.ui_text("s347_gu_no"), INK, func() -> void: _show("pause"), true).name = "No"

# ---------- open / close ----------
func _show(k: String) -> void:
	visible = true
	for n in boxes:
		boxes[n].visible = n == k
	if k == "settings":
		_sync()
	_place(boxes[k])
	if k == "giveup":
		app.end_ahead() # set 416e: "yes" opens the run end

func open_pause() -> void:
	if app.screen != "prep" or app.P == null:
		return
	app.popups.close()
	_show("pause")

func toggle() -> void: # the gear
	if visible:
		close_all()
	else:
		open_pause()

func close_all() -> void:
	visible = false

func back() -> void: # Esc / tap on the dim (C1): settings or give-up → the pause menu · the pause menu → closed (resume)
	if boxes["pause"].visible:
		close_all()
	else:
		_show("pause")

func _pick(k: String) -> void:
	close_all()
	pick.emit(k)

# ---------- keys (D1: shop screen only) ----------
func _shop_up() -> bool:
	return app.screen == "prep" and app.P != null and app.prep.visible

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if app.counting: # set 416e: no key while a fight is counted
		get_viewport().set_input_as_handled()
		return
	var k: int = (e as InputEventKey).physical_keycode # the key's place: works with the Thai keyboard layout too
	if get_viewport().gui_is_dragging(): # set 403b (B6, owner A1): something is held → Esc calls the drag off, no other key does anything
		get_viewport().set_input_as_handled()
		if k == KEY_ESCAPE:
			app.prep.cancel_drag()
		return
	if k == KEY_ESCAPE:
		if _esc():
			get_viewport().set_input_as_handled()
		return
	if not [KEY_R, KEY_F, KEY_SPACE].has(k) or visible or not _shop_up():
		return
	if app.popups.is_open() or app.offer.visible or app.name_scr.visible or app.get_node_or_null("Credits") != null or app.world.blocker.visible:
		return
	get_viewport().set_input_as_handled() # Space never reaches a focused card cell (slot_cell taps on Space)
	var b: Button = {KEY_R: app.prep.btn_reroll, KEY_F: app.prep.btn_lock, KEY_SPACE: app.prep.btn_fight}[k]
	if b == null or not b.is_visible_in_tree() or b.disabled:
		return
	if app.prep.card.visible: # like a tap on the button: the open card closes first (prep _input)
		app.prep.card.visible = false
		app.prep.sel = null
		app.prep.render()
	b.pressed.emit()

# C1: the topmost thing closes first — credits · popup (log, legend, runes …) · rename · settings / give-up → pause · pause → closed
# · the open card · the tribe list · else the pause menu opens
func _esc() -> bool:
	if visible:
		back()
		return true
	if not _shop_up():
		return false
	var cr := app.get_node_or_null("Credits")
	if cr != null and cr.has_method("close"):
		cr.close()
		return true
	if app.popups.is_open():
		app.popups.close()
		return true
	if app.name_scr.visible:
		if app.player_name == "":
			return false # the first name is required
		app.name_scr.visible = false
		app.name_then = null
		return true
	if app.prep.card.visible:
		app.prep.card.visible = false
		app.prep.sel = null
		app.prep.render()
		return true
	if app.prep.tribes_open:
		app.prep.tribes_open = false
		app.prep.render()
		return true
	open_pause()
	return true
