extends Control
# Set 323 → set 339e (plan-set339 step 4, owner D1 = the gui327 shop look of sets 326–339, part scene s333_parts/p1_shop
# Dock/Shop/s_N/ShopCard/Card): one shop card = scenes/shop_card.tscn. Look: soft shadow · tribe body + hub picture clipped by
# the cut-corner mask (TL + BR) · s332 rarity frame with its bottom bar · outlined tribe glyph(s) top-left · name bottom-left ·
# coin + price bottom-right · stat chips above the bar (px_plate + px12s icon + px_num digits). The old stat pills are gone
# (hidden in the sample). Every box sits in the scene; this script only fills data and lays out the chip row.

const TH := preload("res://scripts/ui/theme.gd")
const PX_NUM := preload("res://scripts/ui/px_num.gd")
const PX_PLATE := preload("res://scripts/ui/px_plate.gd")
const UNITS := "res://data/units/%s.png" # hub ★ form-1 pictures (tools/asset-hub/export_pics.py)
const SHADOWS := "res://data/unit_shadows.json" # hub export: per-creature "mirror" (⇋ facing) + "card" picture placement (set 342)
# tribe name → file key of the painted pieces (card_body_<k>, glyphol_<k>, badge_coin_<k>, glyph_<k>)
const TRIBE_FILE := {"เหล็กกล้า": "steel", "เพลิงเผา": "fire", "สายฟ้า": "bolt", "วายุ": "wind", "ภูติ": "spirit", "อสูร": "fiend"}
const RAR_FILE := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}
const CHIP_ORDER := ["hp", "atk", "multi", "burn", "shock", "armor", "heal"] # owner order (sample r51)
# chip plate colour per stat (set 334j owner A2 = the icon's main colour; claude/preview-set334/tools/s334h_mock.py MAIN)
const CHIP_COL := {"hp": Color8(84, 196, 98), "atk": Color8(232, 74, 80), "armor": Color8(110, 168, 226), "heal": Color8(70, 190, 150),
	"burn": Color8(240, 120, 40), "shock": Color8(240, 200, 50), "multi": Color8(185, 155, 255)}
# chip geometry in card units, measured on p1_shop (set 336): plate dot 0.904 · outline 0.452 · digit dot 0.735
const CHIP_H := 9.555
const CHIP_GAP := 0.904 # one plate dot between chips
const CHIP_ICON_X := 1.808
const CHIP_ICON := 9.555
const CHIP_NUM_X := 11.888
const CHIP_NUM_Y := 1.269
const CHIP_PAD := 2.797 # plate width = num right edge + this, rounded up to half a plate dot
const ROW_MAX := 96.0 # a row wider than this wraps the rest into a row above
const ROW_STEP := 10.46

@export var name_ref := "Bhameleon" ## every card uses the size that fits this name too (same size on all cards)
@export var name_min := 6

static var _mirror := {}
static var _card := {} # set 342: ID → Vector3(x, y, k) from the hub card tab (form 1; card_f3 waits for form-3 shop cards)
static var _mirror_read := false
var _list := [] # [[stat, text], …] of the card shown
var last_fill := [] # set 339v: the fill() args, so the 3D hover card (shop_card3d.gd) shows the same card
var fill_n := 0 # +1 per fill()

static func tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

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

static func mirror_of(id: String) -> bool:
	if not _mirror_read:
		_mirror_read = true
		var d: Variant = TH._json(SHADOWS)
		if d is Dictionary:
			var def: Variant = d.get("default")
			_mirror["_default"] = bool(def["mirror"]) if def is Dictionary and def.get("mirror") is bool else false
			if d.get("units") is Dictionary:
				for k in d["units"]:
					var u: Variant = d["units"][k]
					if k is String and u is Dictionary and u.get("mirror") is bool:
						_mirror[k] = u["mirror"]
			if d.get("card") is Dictionary: # HARD RULE 7: numbers only, clamped like the hub (x, y ±60 card units, k 0.2..4)
				for k in d["card"]:
					var c: Variant = d["card"][k]
					if k is String and c is Dictionary and _num(c.get("x")) and _num(c.get("y")) and _num(c.get("k")):
						_card[k] = Vector3(clampf(float(c["x"]), -60.0, 60.0), clampf(float(c["y"]), -60.0, 60.0), clampf(float(c["k"]), 0.2, 4.0))
	return bool(_mirror.get(id, _mirror.get("_default", false)))

static func _num(v: Variant) -> bool:
	return (v is float or v is int) and is_finite(float(v))

static func card_of(id: String) -> Vector3: ## set 342: where the picture sits in this creature's own card ((0, 0, 1) = auto fit)
	mirror_of(id) # reads the file once
	return _card.get(id, Vector3(0, 0, 1))

static func unit_pic(id: String) -> Texture2D:
	var t := tex(UNITS % id)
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
	resized.connect(_refit)

# c = character row (app.cm) · vals = {hp, atk, multi, burn, shock, armor, heal} at the shown level · cant = price > gold
func fill(c: Dictionary, vals: Dictionary, cant: bool, owned: bool, upstar: bool) -> void:
	last_fill = [c, vals, cant, owned, upstar]
	fill_n += 1
	var ts := [str(c.get("tribe", ""))]
	for t in c.get("extraTribes", []):
		ts.append(str(t))
	var k0: String = TRIBE_FILE.get(ts[0], "steel")
	var rk: String = RAR_FILE.get(str(c.get("rarity", "")), "mute")
	($Card/ClipMask/Body as NineFrame).texture = tex("res://data/ui_shop/card_body_%s.png" % k0)
	($Card/Frame as TextureRect).texture = tex("res://data/ui_shop/card_frame_%s.png" % rk)
	var pic := $Card/ClipMask/Pic as PicBox
	pic.texture = unit_pic(str(c.get("id")))
	pic.flip_h = mirror_of(str(c.get("id")))
	pic.place = card_of(str(c.get("id"))) # set 342: hub card tab (the 3D hover card builds the same scene, so it follows)
	($Card/Glyph as TextureRect).texture = tex("res://data/ui_shop/glyphol_%s.png" % k0)
	var dual := ts.size() > 1
	$Card/Glyph2.visible = dual
	if dual:
		($Card/Glyph2 as TextureRect).texture = tex("res://data/ui_shop/glyphol_%s.png" % TRIBE_FILE.get(ts[1], "steel"))
	($Card/Name as Label).text = str(c.get("name", ""))
	var pr := $Card/Price as Label
	pr.text = _n(c.get("price", 0))
	pr.theme_type_variation = &"CardPriceCant" if cant else &"CardPrice"
	$Card/Owned.visible = owned
	$Card/UpStar.visible = upstar
	if upstar:
		($Card/UpStar as Label).text = TH.ui_text("g_upstar")
	_list = chip_list(vals)
	_chips()
	_refit()

# the stat chips: one row centred on the Chips node (bottom of the card, above the bar); a row wider than ROW_MAX wraps upward
func _chips() -> void:
	var box := $Card/Chips as Control
	for ch in box.get_children():
		box.remove_child(ch)
		ch.queue_free()
	var rows := [[]]
	var w := 0.0
	for it in _list:
		var chip := make_chip(it[0], it[1])
		var cw: float = chip.size.x
		if not rows[-1].is_empty() and w + CHIP_GAP + cw > ROW_MAX:
			rows.append([])
			w = 0.0
		w += (CHIP_GAP if not rows[-1].is_empty() else 0.0) + cw
		rows[-1].append(chip)
	for ri in rows.size():
		var row: Array = rows[ri]
		var tw := 0.0
		for ch in row:
			tw += (ch as Control).size.x
		tw += CHIP_GAP * float(maxi(row.size() - 1, 0))
		var x := -tw / 2.0
		for ch in row:
			var cc := ch as Control
			cc.position = Vector2(x, -ROW_STEP * float(rows.size() - 1 - ri))
			box.add_child(cc)
			x += cc.size.x + CHIP_GAP

# set 339h: static so prep.gd builds the same chips under the board units (owner D1, sample p3 UnitChips set 335)
static func make_chip(k: String, text: String) -> Control:
	var chip := Control.new()
	chip.name = "Chip_" + k
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var num := PX_NUM.new()
	num.name = "Num"
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.dot = 0.735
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
	icon.texture = tex("res://data/ui_icons/px12s_%s.png" % k)
	icon.position = Vector2(CHIP_ICON_X, 0.0)
	icon.size = Vector2(CHIP_ICON, CHIP_ICON)
	chip.add_child(icon)
	num.position = Vector2(CHIP_NUM_X, CHIP_NUM_Y)
	num.size = Vector2(nw, 8.085)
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
