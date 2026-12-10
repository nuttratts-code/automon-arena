extends Control
# Set 323 (plan-set323 steps 4–5; the painted card = node "Card", inset 3 / 2 inside its shop cell like the sample, owner G1 + C1 + E1): one shop card = scenes/shop_card.tscn. Every frame, picture box, label
# and pill column sits in the scene (edit it in the Godot editor); this script only fills data: tribe body + rarity frame,
# hub picture + facing, tribe coins, name, price (red when you cannot pay), the stat pills, owned / star-up marks.
# Name / pill numbers get the largest font that fits (theme size down to *_min) — data-dependent, not layout.

const TH := preload("res://scripts/ui/theme.gd")
const PILL := preload("res://scenes/shop_pill.tscn")
const UNITS := "res://data/units/%s.png" # hub ★ form-1 pictures (tools/asset-hub/export_pics.py)
const SHADOWS := "res://data/unit_shadows.json" # hub export: per-creature "mirror" (⇋ facing)
# tribe name → file key of the painted pieces (card_body_<k>, badge_coin_<k>, glyph_<k>)
const TRIBE_FILE := {"เหล็กกล้า": "steel", "เพลิงเผา": "fire", "สายฟ้า": "bolt", "วายุ": "wind", "ภูติ": "spirit", "อสูร": "fiend"}
const RAR_FILE := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}
const PILL_ORDER := ["hp", "atk", "multi", "burn", "shock", "armor", "heal"] # owner order (sample r51)

@export var name_ref := "Bhameleon" ## every card uses the size that fits this name too (same size on all cards)
@export var name_min := 7
@export var pill_h_max := 13.0 ## pill height when they fit
@export var pill_gap := 3.0 ## gap between pills (pill_gap_many when more than 4)
@export var pill_gap_many := 2.0
@export var pill_num_min := 7
@export var dual_name_shift := 5.49 ## the name moves right this much when the 2nd tribe coin shows

static var _mirror := {}
static var _mirror_read := false
var _list := [] # [[pill kind, text], …] of the card shown
var _rk := "mute"

static func tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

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
	return bool(_mirror.get(id, _mirror.get("_default", false)))

static func unit_pic(id: String) -> Texture2D:
	var t := tex(UNITS % id)
	return t if t != null else TH.art("unit", id) # fresh checkout without imports → the embedded art

static func pill_list(vals: Dictionary) -> Array:
	var out := []
	for k in PILL_ORDER:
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
	var ts := [str(c.get("tribe", ""))]
	for t in c.get("extraTribes", []):
		ts.append(str(t))
	var k0: String = TRIBE_FILE.get(ts[0], "steel")
	_rk = RAR_FILE.get(str(c.get("rarity", "")), "mute")
	($Card/Body as NineFrame).texture = tex("res://data/ui_shop/card_body_%s.png" % k0)
	($Card/Frame as NineFrame).texture = tex("res://data/ui_shop/card_frame_%s.png" % _rk)
	var pic := $Card/Pic as PicBox
	pic.texture = unit_pic(str(c.get("id")))
	pic.flip_h = mirror_of(str(c.get("id")))
	($Card/Badge as TextureRect).texture = tex("res://data/ui_shop/badge_coin_%s.png" % k0)
	($Card/Badge/Glyph as TextureRect).texture = tex("res://data/ui_shop/glyph_%s.png" % k0)
	var dual := ts.size() > 1
	$Card/Badge2.visible = dual
	if dual:
		var k1: String = TRIBE_FILE.get(ts[1], "steel")
		($Card/Badge2 as TextureRect).texture = tex("res://data/ui_shop/badge_coin_%s.png" % k1)
		($Card/Badge2/Glyph as TextureRect).texture = tex("res://data/ui_shop/glyph_%s.png" % k1)
	var nm := $Card/Name as Label
	if not nm.has_meta("x0"):
		nm.set_meta("x0", nm.offset_left)
	nm.offset_left = float(nm.get_meta("x0")) + (dual_name_shift if dual else 0.0)
	nm.text = str(c.get("name", ""))
	var pr := $Card/Price as Label
	pr.text = _n(c.get("price", 0))
	pr.theme_type_variation = &"CardPriceCant" if cant else &"CardPrice"
	$Card/Owned.visible = owned
	$Card/UpStar.visible = upstar
	if upstar:
		($Card/UpStar as Label).text = TH.ui_text("g_upstar")
	_list = pill_list(vals)
	_refit()

# sizes that depend on the laid-out boxes (runs again whenever the card is resized)
func _refit() -> void:
	if size.x <= 0.0:
		return
	var nm := $Card/Name as Label
	_fit(nm, [name_ref, nm.text], name_min, nm.get_theme_font_size("font_size", &"CardName"), nm.size.x)
	var col := $Card/Pills as VBoxContainer
	for ch in col.get_children():
		col.remove_child(ch)
		ch.queue_free()
	var gap := pill_gap if _list.size() <= 4 else pill_gap_many
	col.add_theme_constant_override("separation", int(roundf(gap)))
	var h := floorf(minf(pill_h_max, (col.size.y - gap * float(_list.size() - 1)) / float(maxi(_list.size(), 1))))
	for it in _list:
		var p: Control = PILL.instantiate()
		p.custom_minimum_size.y = h
		col.add_child(p)
		(p.get_node("Frame") as NineFrame).texture = tex("res://data/ui_shop/pill_fr_%s_%s.png" % [it[0], _rk])
		var l := p.get_node("Num") as Label
		l.text = it[1]
		var hi := clampi(int(floor((h * 0.798 - 4.0) / 0.68)), pill_num_min, l.get_theme_font_size("font_size", &"PillNum"))
		_fit(l, [l.text], pill_num_min, hi, p.custom_minimum_size.x * 0.875 - 4.0)

# largest font size (hi down to lo) at which every text fits the width
static func _fit(l: Label, texts: Array, lo: int, hi: int, room: float) -> void:
	var f := l.get_theme_font("font")
	var fs := hi
	for t in texts:
		while fs > lo and f.get_string_size(str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			fs -= 1
	l.add_theme_font_size_override("font_size", fs)

static func _n(x: Variant) -> String:
	var f := float(x)
	return str(int(f)) if f == floorf(f) else str(snappedf(f, 0.1))
