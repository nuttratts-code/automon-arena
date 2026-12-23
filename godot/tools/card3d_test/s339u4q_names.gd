# s339u-detail r4q SAMPLE test (owner picks A2 + D3, 9 Dec): card names r4o | faux bold (FontVariation embolden) | real
# IBM Plex Sans Thai Bold (data/fonts/IBMPlexSansThai-Bold.ttf, OFL 1.1, google/fonts). Test only — no game file changes.
# Font override on the REAL Name labels (same way as r4p test v2), each card re-fits its size (_refit: name_ref + own text,
# 7 down to name_min 6), every Card3D woken before the shot. Then the longest names (EN hub names + TH game.json names):
# width at the card's size vs the room, and shop cards renamed to the widest ones for a shot per font.
#   n0 = r4o · n1 = faux bold (embolden EMB) · n2 = Bold file
# Args: <out dir> <tag> check   (run with --fixed-fps 60)
extends "res://tools/card3d_test/s339u4o_check.gd"

const EMB := 0.5
const BOLD := "res://data/fonts/IBMPlexSansThai-Bold.ttf"
var _labels: Array = []
var _orig := {}
var _bold: FontFile

func _bold_file(base: FontFile) -> FontFile:
	if _bold == null:
		_bold = FontFile.new()
		_bold.data = FileAccess.get_file_as_bytes(BOLD)
		for p in ["antialiasing", "hinting", "subpixel_positioning", "force_autohinter", "oversampling", "fallbacks",
				"allow_system_fallback", "keep_rounding_remainders", "disable_embedded_bitmaps", "generate_mipmaps",
				"multichannel_signed_distance_field"]:
			_bold.set(p, base.get(p))
	return _bold

func _font(f: Font, mode: String) -> Font:
	if mode == "n0":
		return f
	var fv := f as FontVariation
	var n: FontVariation = fv.duplicate() if fv else FontVariation.new()
	var base: FontFile = (fv.base_font if fv else f) as FontFile
	if mode == "n1":
		n.base_font = base
		n.variation_embolden = EMB
	else:
		n.base_font = _bold_file(base)
	return n

func _collect() -> void:
	_labels.clear()
	for l: Label in root.find_children("Name", "Label", true, false):
		if l.get_parent() == null or l.get_parent().name != "Card" or not l.is_inside_tree():
			continue
		_labels.append(l)
		if not _orig.has(l):
			_orig[l] = [l.get_theme_font("font"), l.text]

func _wake() -> void:
	for c3 in app.prep.find_children("Card3D", "", true, false):
		c3.set_meta("wake", 3)
		c3.set_meta("live", true)
		c3.set_live(true)
	for i in 6:
		await process_frame

func _apply(mode: String, texts := {}) -> void:
	for l: Label in _labels:
		var o: Array = _orig[l]
		l.add_theme_font_override("font", _font(o[0], mode))
		l.text = texts.get(l, o[1])
		var card := l.get_parent().get_parent()
		if card.has_method("_refit"):
			card._refit()
	await _wake()

func _log_names(mode: String) -> void:
	for l: Label in _labels:
		var m: Transform2D = SC.px_xform(l)
		print("S339U4Q_NAME %s %s text=%s fs=%d room=%.2f w=%.2f px_origin=%s px_scale=%s" % [mode, l.get_path(), l.text,
			l.get_theme_font_size("font_size"), l.size.x,
			l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x,
			m.origin, m.get_scale()])

func _all_names() -> Array:
	var r: Array = []
	var hub: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/unit_shadows.json"))["names"]
	for k in hub:
		r.append(["EN", k, str(hub[k])])
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/game.json"))
	for c in g["derived"]["characters"]:
		r.append(["TH", str(c["id"]), str(c["name"])])
	return r

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var mb := app.prep.find_child("MsgBar", true, false) as Control
	if mb: mb.visible = false
	var u2: Dictionary = app.P["board"][1][0]
	u2["id"] = "HL-5"
	app.prep.render(); await create_timer(0.6).timeout
	await _tap({"at": "board", "row": 1, "lane": 0}); await create_timer(0.6).timeout
	_collect()
	var names := _all_names()
	var shop: Array = []
	for l: Label in _labels:
		if not "DetailPanel" in str(l.get_path()) and not "Bench" in str(l.get_path()):
			shop.append(l)
	shop.sort_custom(func(a: Label, b: Label) -> bool: return SC.px_xform(a).origin.x < SC.px_xform(b).origin.x)
	for st in [["n0", "r4o"], ["n1", "emb"], ["n2", "bold"]]:
		await _apply(st[0])
		await create_timer(0.4).timeout
		await _shot("%s_%s" % st)
		_log_names(st[0])
		# longest names at fs 7 (fs0) and at name_min 6 with this font vs the shop card room
		if shop.size() > 0:
			var l0: Label = shop[0]
			var f := l0.get_theme_font("font")
			var room := l0.size.x
			var ws: Array = []
			for n in names:
				ws.append([f.get_string_size(n[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x, n])
			ws.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
			for i in 6:
				var n: Array = ws[i][1]
				print("S339U4Q_LONG %s %s %s %s w7=%.2f w6=%.2f room=%.2f fits7=%s" % [st[0], n[0], n[1], n[2], ws[i][0],
					f.get_string_size(n[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x, room, ws[i][0] <= room])
			var en: Array = ws.filter(func(w: Array) -> bool: return w[1][0] == "EN")
			var th: Array = ws.filter(func(w: Array) -> bool: return w[1][0] == "TH")
			var pick := [en[0][1][2], th[0][1][2], en[1][1][2], th[1][1][2], "Hedguard"]
			var tx := {}
			for i in shop.size():
				tx[shop[i]] = pick[i % pick.size()]
			await _apply(st[0], tx)
			await create_timer(0.4).timeout
			await _shot("%s_%s_long" % st)
			_log_names(st[0] + "L")
