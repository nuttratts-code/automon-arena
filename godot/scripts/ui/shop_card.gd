extends Control
# Set 323 → set 339e (plan-set339 step 4, owner D1 = the gui327 shop look of sets 326–339, part scene s333_parts/p1_shop
# Dock/Shop/s_N/ShopCard/Card): one shop card = scenes/shop_card.tscn. Look: soft shadow · tribe body + hub picture clipped by
# the cut-corner mask (TL + BR) · s332 rarity frame with its bottom bar · outlined tribe glyph(s) top-left · name bottom-left ·
# coin + price bottom-right · stat chips above the bar (px_plate + px12s icon + px_num digits). The old stat pills are gone
# (hidden in the sample). Every box sits in the scene; this script only fills data and lays out the chip row.

const TH := preload("res://scripts/ui/theme.gd")
const PX_NUM := preload("res://scripts/ui/px_num.gd")
const PX_PLATE := preload("res://scripts/ui/px_plate.gd")
const STAR_GREY := Color(0.93, 0.95, 1.0) # s342p g A3: brighter (unused since s342t)
const STAR_SILVER := Color(0.62, 0.72, 0.90) # Lv2 ★★ — s342zk (owner A + B1 "s1", 8 Dec): Lv1 ↔ Lv2 swapped → silver-blue #9EB8E6 (reverses s342zb G1 / s342zc C1 warm white #FFF0D1; .bak-s342zk)
const UP_WORD := "UPGRADE" # s342t (owner A2): same word in TH and EN builds
const UP_WORD_FS := 9 # small, top frame line right
const STAR_FS := 13
const STAR_GOLD := Color(1.0, 0.86, 0.12) # s342p g A3: more saturated
const STAR_LV1 := Color(0.941, 0.753, 0.565) # Lv1 (no stars on cards / board) — s342zk (owner B1 "w5"): light copper #F0C090 = switch light + battle/popup ★
static func star_col(level: int) -> Color: # s342zk (owner C1 + A1): ONE colour per level for every star spot (cards, board row, level-up fx, switch light, battle/popup)
	return STAR_GOLD if level >= 3 else (STAR_SILVER if level == 2 else STAR_LV1)
const UNITS := "res://data/units/%s.png" # hub ★ form-1 pictures (tools/asset-hub/export_pics.py)
const SHADOWS := "res://data/unit_shadows.json" # hub export: per-creature "mirror" (⇋ facing) + "card" picture placement (set 342)
# tribe name → file key of the painted pieces (card_body_<k>, glyphol_<k>, badge_coin_<k>, glyph_<k>)
const TRIBE_FILE := {"เหล็กกล้า": "steel", "เพลิงเผา": "fire", "สายฟ้า": "bolt", "วายุ": "wind", "ภูติ": "spirit", "อสูร": "fiend"}
const RAR_FILE := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}
const CHIP_ORDER := ["hp", "atk", "cd", "multi", "burn", "shock", "armor", "heal"] # owner order (sample r51)
# chip plate colour per stat (set 334j owner A2 = the icon's main colour; claude/preview-set334/tools/s334h_mock.py MAIN)
const CHIP_COL := {"hp": Color8(84, 196, 98), "atk": Color8(232, 74, 80), "armor": Color8(110, 168, 226), "heal": Color8(70, 190, 150),
	"burn": Color8(240, 120, 40), "shock": Color8(240, 200, 50), "multi": Color8(185, 155, 255),
	"cd": Color8(236, 120, 186)} # s347 r8l (owner A B1 C1): cooldown chip = detail card K3 plate + hourglass, on every chip row
const CD_ICON := "res://data/ui_shop/s339u4/px12s_cd_k3.png" # s347 r8l: the K3 hourglass (= detail_panel _hg)
# chip geometry in card units, measured on p1_shop (set 336): plate dot 0.904 · outline 0.452 · digit dot 0.735
const CHIP_H := 8.45 # s339l owner D2: V3 (s342zp B3b) dot 0.65 → icon/plate 13 × 0.65
const CHIP_H0 := 9.555 # V0 plate height: the row bottom stays where the V0 row ended (= s342zp probe)
const CHIP_GAP := 0.904 # one plate dot between chips
const CHIP_ICON_X := 1.6
const CHIP_ICON := 8.45
const CHIP_NUM_X := 10.514 # 1.6 + 8.45 + 0.464
const CHIP_NUM_Y := 1.1223 # 1.269 × 0.65 / 0.735
const CHIP_DOT := 0.65
const CHIP_PAD := 2.474 # V3: lp 1.6 + rp 0.874 · # plate width = num right edge + this, rounded up to half a plate dot
const ROW_N := 4 # s342zl (owner A1 = set 326 G1): chips per row — 1–4 bottom row, 5+ on the row above (was ROW_MAX 96 width wrap, top row first)
const ROW_STEP := 10.46

@export var name_ref := "Bhameleon" ## every card uses the size that fits this name too (same size on all cards)
@export var name_min := 6

const F3 := "_f3" # set 339zzc (owner C1): form 3 = ★★★ — its picture UNITS % (ID + F3), its keys in _mirror + _card
const F3_SIL := "_f3_sil" # the dark shape of a form 3 this player never had (owner B2), 1 art px bigger on every side
static var _mirror := {}
static var _card := {} # set 342: ID → Vector3(x, y, k) from the hub card tab (ID + F3 = card_f3)
static var _mirror_read := false
var _list := [] # [[stat, text], …] of the card shown
const LOCK_DIM := Color(0.6, 0.6, 0.6) # s339r M3: measured on the owner's pick (s339q mock)
const LOCK_OPEN := preload("res://data/ui_shop/icon_lock_open_s336t.png") # s339s D1
const PICK_ALPHA := 0.55 # s339s D1: open padlock on unlocked cards in pick mode (Claude's pick, owner can change)
var last_fill := [] # set 339v: the fill() args, so the 3D hover card (shop_card3d.gd) shows the same card
var fill_n := 0 # +1 per fill() that draws
var _fill_key := [] # s339u-detail r4r fix ①: deep copy of the last drawn fill() args + the UI language

# set 416g (speed, same look): a card picture once read stays (all of them about 16 MB). Before, a picture no card showed any more was dropped and
# read from the disk again: 111 reads per reroll, three quarters of its time.
static var _kept := {} # path → Texture2D
static func tex(path: String) -> Texture2D:
	if _kept.has(path):
		return _kept[path]
	var t := load(path) as Texture2D if ResourceLoader.exists(path) else null
	if t != null:
		_kept[path] = t
	return t

static func keep_all(ids: Array) -> void: # while the game loads (app.gd boot)
	for k in TRIBE_FILE.values():
		tex("res://data/ui_shop/card_body_%s.png" % k)
		tex("res://data/ui_shop/glyphol_%s.png" % k)
	for k in RAR_FILE.values():
		tex("res://data/ui_shop/card_frame_%s.png" % k)
	for k in CHIP_ORDER:
		tex(CD_ICON if k == "cd" else "res://data/ui_icons/px12s_%s.png" % k)
	for t in TRIBE_FILE: # where the ink of a tribe icon is: read back from the graphics card, 3 to 4 ms each
		tribe_icon(t, 8.0).free()
	for id in ids:
		for f in ["", F3, F3_SIL]:
			tex(UNITS % (str(id) + f))

# set 339zo (owner C1): the tribe icon of the cards, for every other place that names a tribe. h units high, cut to its ink;
# tight = as wide as the ink (rows that start at the text edge), else a square slot
static var _glyph := {}
static func tribe_icon(tribe: String, h: float, tight: bool = false) -> TextureRect:
	var k: String = TRIBE_FILE.get(tribe, "steel")
	if not _glyph.has(k):
		var src := tex("res://data/ui_shop/glyphol_%s.png" % k)
		var im := src.get_image() if src != null else null
		if im != null and im.is_compressed():
			im.decompress()
		var at := AtlasTexture.new()
		at.atlas = src
		if im != null and im.get_used_rect().has_area():
			at.region = Rect2(im.get_used_rect())
		_glyph[k] = at
	var t: AtlasTexture = _glyph[k]
	var g := TextureRect.new()
	g.name = "TribeIcon"
	g.texture = t
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.custom_minimum_size = Vector2(roundf(h * t.region.size.x / t.region.size.y) if tight and t.region.has_area() else h, h)
	return g

# set 339zzc: the form a unit of this level shows (★ and ★★ = 1, ★★★ = 3); no form-3 picture (boss, a new creature) = form 1
static func form_of(id: String, lv: int) -> int:
	return 3 if lv >= 3 and ResourceLoader.exists(UNITS % (id + F3)) else 1

static func mirror_of(id: String, form := 1) -> bool:
	if not _mirror_read:
		_mirror_read = true
		var d: Variant = TH._json(SHADOWS)
		if d is Dictionary:
			var def: Variant = d.get("default")
			_mirror["_default"] = bool(def["mirror"]) if def is Dictionary and def.get("mirror") is bool else false
			for part in [["units", "card", ""], ["units_f3", "card_f3", F3]]:
				if d.get(part[0]) is Dictionary:
					for k in d[part[0]]:
						var u: Variant = d[part[0]][k]
						if k is String and u is Dictionary and u.get("mirror") is bool:
							_mirror[k + part[2]] = u["mirror"]
				if d.get(part[1]) is Dictionary: # HARD RULE 7: numbers only, clamped like the hub (x, y ±60 card units, k 0.2..4)
					for k in d[part[1]]:
						var c: Variant = d[part[1]][k]
						if k is String and c is Dictionary and _num(c.get("x")) and _num(c.get("y")) and _num(c.get("k")):
							_card[k + part[2]] = Vector3(clampf(float(c["x"]), -60.0, 60.0), clampf(float(c["y"]), -60.0, 60.0), clampf(float(c["k"]), 0.2, 4.0))
	return bool(_mirror.get(id + (F3 if form == 3 else ""), _mirror.get("_default", false)))

static func _num(v: Variant) -> bool:
	return (v is float or v is int) and is_finite(float(v))

static func card_of(id: String, form := 1) -> Vector3: ## set 342: where the picture sits in this creature's own card ((0, 0, 1) = auto fit)
	mirror_of(id) # reads the file once
	return _card.get(id + (F3 if form == 3 else ""), Vector3(0, 0, 1))

static func unit_pic(id: String, form := 1, sil := false) -> Texture2D:
	var t := tex(UNITS % (id + ((F3_SIL if sil else F3) if form == 3 else "")))
	return t if t != null else TH.art("unit", id) # fresh checkout without imports → the embedded art

# [[stat, text], …] in owner order; 0 = not shown, hits only when > 1 (×N)
static func chip_list(vals: Dictionary) -> Array:
	var out := []
	for k in CHIP_ORDER:
		var x := float(vals.get(k, 0.0))
		if k == "multi":
			if x > 1.0:
				out.append([k, "×" + _n(x)])
		elif x != 0.0:
			out.append([k, _n(x)])
	return out

func _ready() -> void:
	var sm := ShaderMaterial.new() # s342q (owner A2 B1 C1): stars' own left → right shine (glow behind removed)
	sm.shader = preload("res://scripts/ui/star_shine.gdshader")
	($Card/UpStar as Label).material = sm
	resized.connect(_refit)

# c = character row (app.cm) · vals = {hp, atk, multi, burn, shock, armor, heal} at the shown level · cant = price > gold
func fill(c: Dictionary, vals: Dictionary, cant: bool, owned: bool, upstar: bool, up_lv := 2, stars := false, locked := false, pick := false, sil := false) -> void:
	# s339u-detail r4r fix ① (owner yes, 9 Dec): prep.render() re-fills every shop + bench card on each tap although
	# nothing changed → fill_n +1 → every 3D card refilled + woken (~0.2 s freeze). Same args + same language = the card
	# already shows this → nothing to draw. The language is in the key so a future in-game TH/EN switch still redraws.
	var key := [c, vals, cant, owned, upstar, up_lv, stars, locked, pick, sil, str(TH.lang)]
	if not _fill_key.is_empty() and key == _fill_key:
		return
	_fill_key = key.duplicate(true) # deep: a changed character row (same Dictionary object) still counts as changed
	last_fill = [c, vals, cant, owned, upstar, up_lv, stars, locked, pick, sil]
	fill_n += 1
	var ts := [str(c.get("tribe", ""))]
	for t in c.get("extraTribes", []):
		ts.append(str(t))
	var k0: String = TRIBE_FILE.get(ts[0], "steel")
	var rk: String = RAR_FILE.get(str(c.get("rarity", "")), "mute")
	($Card/ClipMask/Body as NineFrame).texture = tex("res://data/ui_shop/card_body_%s.png" % k0)
	($Card/Frame as TextureRect).texture = tex("res://data/ui_shop/card_frame_%s.png" % rk)
	var pic := $Card/ClipMask/Pic as PicBox
	# set 339zzc (owner C1): ★★★ = form 3. Only with stars = the unit's own level: a shop card with the gold word UPGRADE has
	# up_lv 3 too and sells a ★. sil (owner B2) = the dark shape, only the detail panel asks for it
	var cid := str(c.get("id"))
	var fm := form_of(cid, up_lv if stars else 1)
	pic.pad = 1 if sil and fm == 3 else 0
	pic.texture = unit_pic(cid, fm, sil)
	pic.flip_h = mirror_of(cid, fm)
	pic.place = card_of(cid, fm) # set 342: hub card tab (the 3D hover card builds the same scene, so it follows)
	($Card/Glyph as TextureRect).texture = tex("res://data/ui_shop/glyphol_%s.png" % k0)
	var dual := ts.size() > 1
	$Card/Glyph2.visible = dual
	if dual:
		($Card/Glyph2 as TextureRect).texture = tex("res://data/ui_shop/glyphol_%s.png" % TRIBE_FILE.get(ts[1], "steel"))
	($Card/Name as Label).text = str(c.get("name", ""))
	var pr := $Card/Price as Label
	pr.text = _n(c.get("price", 0))
	pr.theme_type_variation = &"CardPriceCant" if cant else &"CardPrice"
	$Card/Owned.visible = false # s342p C1: gold dot removed (creature glow marks owned)
	$Card/UpStar.visible = upstar # s342p b: top frame line, right side
	if upstar:
		var up := $Card/UpStar as Label
		# s342t: stars = bench card level (★★ silver, s342zk · ★★★ gold) · shop card = word UPGRADE (silver = buy makes Lv2 · gold = buy completes a 3rd Lv2)
		up.text = "★".repeat(up_lv) if stars else UP_WORD
		up.add_theme_font_size_override("font_size", STAR_FS if stars else UP_WORD_FS)
		up.add_theme_constant_override("outline_size", 6 if stars else 4)
		up.add_theme_color_override("font_color", STAR_GOLD if up_lv >= 3 else STAR_SILVER)
	_list = chip_list(vals)
	_chips()
	_refit()
	# s339r SAMPLE (owner M3, s339q): a locked shop card = the whole card darker + the game padlock big in the middle (LockBig)
	($Card as Control).modulate = LOCK_DIM if locked else Color.WHITE
	# s339s SAMPLE (owner D1): lock pick mode = every unlocked card shows the open padlock faint (tap = lock)
	var lb := $LockBig as TextureRect
	if not lb.has_meta("tex_closed"):
		lb.set_meta("tex_closed", lb.texture)
	lb.visible = locked or pick
	lb.texture = lb.get_meta("tex_closed") if locked else LOCK_OPEN
	lb.modulate = Color(1, 1, 1, 1.0 if locked else PICK_ALPHA)

# s342zl SAMPLE (owner A1 B1 = set 326 G1): chips 1–4 fill the bottom row first, 5+ go to the row above; every row centred.
# One rule for the shop card, the bench card and the chips under the board units (prep._unit_chips).
# [[stat, text], …] → rows, BOTTOM row first: [[1..4], [5..8], …]
static func chip_rows(list: Array) -> Array:
	var rows := []
	for i in list.size():
		if i % ROW_N == 0:
			rows.append([])
		rows[-1].append(list[i])
	return rows

# the stat chips: bottom row centred on the Chips node (bottom of the card, above the bar); chips 5+ on the row above (s342zl)
func _chips() -> void:
	var box := $Card/Chips as Control
	for ch in box.get_children():
		box.remove_child(ch)
		ch.queue_free()
	var rows := chip_rows(_list)
	for ri in rows.size(): # ri 0 = bottom row (y 0), 1 = the row above
		var row := []
		var tw := 0.0
		for it in rows[ri]:
			var chip := make_chip(it[0], it[1])
			row.append(chip)
			tw += chip.size.x
		tw += CHIP_GAP * float(maxi(row.size() - 1, 0))
		var x := -tw / 2.0
		for ch in row:
			var cc := ch as Control
			var h := px_holder(cc, ri) # s342zm: in a Node2D holder (whole screen px, px_snap)
			h.position = Vector2(x, -ROW_STEP * float(ri))
			box.add_child(h)
			x += cc.size.x + CHIP_GAP
	box.remove_meta("pxk")
	if box.is_inside_tree():
		px_snap(box, px_xform(box).origin)

# s342zm: card moved / resized / its card3d viewport re-scaled → snap the chips to that viewport's pixels again
# (px_snap does nothing when the box's pixel transform is unchanged)
func _process(_dt: float) -> void:
	var box := get_node_or_null("Card/Chips") as Control
	if box != null and box.get_child_count() > 0 and box.is_visible_in_tree():
		px_snap(box, px_xform(box).origin)

# s342zm SAMPLE (owner D1 · Y1): stat chips on whole screen pixels, every gap the same.
# Cause (s342zl): Godot rounds every Control's origin to a whole unit of its parent (gui_snap_controls_to_pixels), and at
# 1600×900 one 854×480 unit = 1.87 screen px → chip x positions moved by up to ±0.5 unit and the 0.904 gap drew as
# 1 dark px, 2 dark px or dark + ground + dark. Now each chip sits in a Node2D holder (Node2D origins are not rounded)
# and px_snap places the holders in the pixels of the viewport the chips are drawn in (the main window for the board,
# the card3d SubViewport for a card): left / top edges on whole px, plate width + height rounded to whole px,
# gap = two outlines of round(0.452 × scale) px each (2 px at 1600×900 and 1920×1080 → the outlines touch, no ground),
# rows centred on anchor_px (px), bottom row top = round(anchor y), each row above = plate height + gap higher.
static func px_holder(chip: Control, ri: int) -> Node2D:
	var h := Node2D.new()
	h.name = "Px_" + chip.name
	h.set_meta("ri", ri)
	h.set_meta("w0", chip.size.x) # width in card units before rounding to px
	h.add_child(chip)
	return h

# the transform n is really drawn with, in pixels of its viewport: each Control origin rounded (floor(x + 0.5)) up the
# chain when the viewport snaps controls (= card3d._drawn_xform), then the canvas / canvas layer + the window stretch
static func px_xform(n: CanvasItem) -> Transform2D:
	var snap := n.get_viewport().gui_snap_controls_to_pixels
	var t := Transform2D.IDENTITY
	var x: Node = n
	while x is CanvasItem:
		var l := (x as CanvasItem).get_transform()
		if snap and x is Control:
			l.origin = (l.origin + Vector2(0.5, 0.5)).floor()
		t = l * t
		if (x as CanvasItem).top_level:
			break
		x = x.get_parent()
	return n.get_viewport_transform() * t

static func px_snap(box: Control, anchor_px: Vector2) -> void:
	if box == null or not box.is_inside_tree():
		return
	var m := px_xform(box)
	var sx := m.x.x
	var sy := m.y.y
	if sx <= 0.0 or sy <= 0.0:
		return
	var key := [m, anchor_px]
	if box.get_meta("pxk", []) == key:
		return
	box.set_meta("pxk", key)
	var gx := maxi(2 * roundi(0.452 * sx), 1)
	var gy := maxi(2 * roundi(0.452 * sy), 1)
	var hp := maxi(roundi(CHIP_H * sy), 1)
	var rows := {}
	for h in box.get_children():
		if h is Node2D and h.has_meta("ri"):
			var ri := int(h.get_meta("ri"))
			if not rows.has(ri):
				rows[ri] = []
			rows[ri].append(h)
	var top0 := roundf(anchor_px.y) + float(maxi(roundi(CHIP_H0 * sy), 1) - hp) # s339l: keep the V0 row bottom
	for ri in rows:
		var hs: Array = rows[ri]
		var ws := []
		var rw := gx * (hs.size() - 1)
		for h in hs:
			var wp := maxi(roundi(float(h.get_meta("w0")) * sx), 1)
			ws.append(wp)
			rw += wp
		var xp := roundf(anchor_px.x - float(rw) / 2.0)
		var yp := top0 - float(int(ri) * (hp + gy))
		for i in hs.size():
			var h := hs[i] as Node2D
			h.position = Vector2((xp - m.origin.x) / sx, (yp - m.origin.y) / sy)
			var chip := h.get_child(0) as Control
			chip.size = Vector2(float(ws[i]) / sx, float(hp) / sy)
			var pl := chip.get_node_or_null("Plate") as Control
			if pl != null:
				pl.size = chip.size
			xp += float(ws[i] + gx)

# set 339h: static so prep.gd builds the same chips under the board units (owner D1, sample p3 UnitChips set 335)
static func make_chip(k: String, text: String) -> Control:
	var chip := Control.new()
	chip.name = "Chip_" + k
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var num := PX_NUM.new()
	num.name = "Num"
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.dot = CHIP_DOT
	num.shade = 1
	num.light = Color(1, 1, 1)
	num.dark = Color(0.7, 0.74, 0.8)
	num.text = text
	var nw: float = num.custom_minimum_size.x
	var half := 0.452
	var pw := ceilf((CHIP_NUM_X - CHIP_ICON_X + nw + CHIP_PAD) / half - 0.01) * half
	chip.size = Vector2(pw, CHIP_H)
	var plate := PX_PLATE.new()
	plate.name = "Plate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.color = CHIP_COL.get(k, Color(0.5, 0.5, 0.5))
	plate.shadow = false
	plate.size = chip.size
	chip.add_child(plate)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = tex(CD_ICON if k == "cd" else "res://data/ui_icons/px12s_%s.png" % k)
	icon.position = Vector2(CHIP_ICON_X, 0.0)
	icon.size = Vector2(CHIP_ICON, CHIP_ICON)
	chip.add_child(icon)
	num.position = Vector2(CHIP_NUM_X, CHIP_NUM_Y)
	num.size = Vector2(nw, 11.0 * CHIP_DOT)
	chip.add_child(num)
	return chip

# sizes that depend on the laid-out boxes (runs again whenever the card is resized)
func _refit() -> void:
	if size.x <= 0.0:
		return
	var nm := $Card/Name as Label
	var hi: int = nm.get_theme_font_size("font_size")
	if not nm.has_meta("fs0"):
		nm.set_meta("fs0", hi)
	_fit(nm, [name_ref, nm.text], name_min, int(nm.get_meta("fs0")), nm.size.x)

# largest font size (hi down to lo) at which every text fits the width
static func _fit(l: Label, texts: Array, lo: int, hi: int, room: float) -> void:
	var f := l.get_theme_font("font")
	var fs := hi
	for t in texts:
		while fs > lo and f.get_string_size(str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			fs -= 1
	l.add_theme_font_size_override("font_size", fs)

# set 336 (owner S335h A1 + B1): >= 1000 shows as 1.2K, cut down (1250 → 1.2K, 1000 → 1K, 12500 → 12K); same for M
static func _n(x: Variant) -> String:
	var f := float(x)
	var a := absf(f)
	if a >= 1000.0:
		var sg := "-" if f < 0.0 else ""
		var u := "K"
		var v := a / 1000.0
		if a >= 1000000.0:
			u = "M"
			v = a / 1000000.0
		if v >= 10.0:
			return sg + str(int(floorf(v))) + u
		var t := int(floorf(v * 10.0 + 0.0001))
		return sg + (str(t / 10) if t % 10 == 0 else "%d.%d" % [t / 10, t % 10]) + u
	return str(int(f)) if f == floorf(f) else str(snappedf(f, 0.1))

