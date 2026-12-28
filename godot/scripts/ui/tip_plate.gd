@tool
extends Control
# set 339zs (owner picks 339zc E1 F1 J1): the one small read-only plate — silver line, dark body, icon left, text beside it.
# Used by the message over the Fight button (prep.gd) and the wins / lives hover box (round_box.gd).
# One line = the 56 px plate · title + lines = the 136 px plate (px at 1920; 1 UI unit = 2.211 px). The plates are baked
# pictures (claude/preview-set339/s339zs/s339zs_bake.py): the height is 1:1, only the plain middle follows the text width.
const NINE := preload("res://scripts/ui/nine_frame.gd")
const F_TITLE := preload("res://data/fonts/IBMPlexSansThai-SemiBold.ttf")
const F_BODY := preload("res://data/fonts/IBMPlexSansThai-Regular.ttf")
const T_MSG := preload("res://data/ui_shop/s339zs_msg.png")
const T_TIP := preload("res://data/ui_shop/s339zs_tip.png")
const PX := 1.0 / 2.211 # one 1920 px in UI units
const TEX := 1.0 / 4.5 # one texture px in UI units
const PAD := 20.0 * PX # side padding, left = right
const INK := Color("#f5f4ed")
const BODY := Color("#b7c3cc")

var _frame: Control
var _icon: TextureRect
var _labels: Array[Label] = []
var _key := ""

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

# icon + title, and any number of quieter lines under it; the plate takes the size of its text
func fill(icon: Texture2D, title: String, lines: Array = []) -> void:
	var key := "%s|%s|%s" % [icon.resource_path if icon != null else "", title, lines]
	if key == _key: # the hover box asks every frame
		return
	_key = key
	if _frame == null:
		_frame = NINE.new()
		_frame.set("corner_scale", TEX)
		_frame.set("open_seams", true)
		_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_frame)
		_icon = TextureRect.new()
		_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(_icon)
	var one := lines.is_empty()
	var pad_px := 57.0 if one else 81.0 # shadow room baked round the plate (printed by the bake script)
	_frame.set("texture", T_MSG if one else T_TIP)
	_frame.set("margin_px", 96.0 if one else 124.0)
	for g in ["grow_left", "grow_top", "grow_right", "grow_bottom"]:
		_frame.set(g, pad_px * TEX)
	var h := (56.0 if one else 32.0 + 38.0 + 33.0 * lines.size()) * PX
	var ih := (30.0 if one else 44.0) * PX
	var iw := ih * icon.get_width() / icon.get_height() if icon != null else 0.0
	var box := maxf(ih, iw) # wide and narrow icons keep the text on the same x
	var tx := PAD + box + (11.0 if one else 14.0) * PX if icon != null else PAD # 339zzg: no icon = the text starts at the padding
	_icon.visible = icon != null
	_icon.texture = icon
	_icon.size = Vector2(iw, ih)
	_icon.position = Vector2(PAD + (box - iw) / 2.0, (h - ih) / 2.0)
	while _labels.size() < 1 + lines.size():
		var l := Label.new()
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
		l.add_theme_constant_override("shadow_offset_x", 0)
		l.add_theme_constant_override("shadow_offset_y", 1)
		l.add_theme_constant_override("outline_size", 0)
		add_child(l)
		_labels.append(l)
	var tw := 0.0
	for i in _labels.size():
		var l := _labels[i]
		l.visible = i <= lines.size()
		if not l.visible:
			continue
		l.text = title if i == 0 else str(lines[i - 1])
		l.add_theme_font_override("font", F_TITLE if i == 0 else F_BODY)
		l.add_theme_font_size_override("font_size", (12 if one else 13) if i == 0 else 10)
		l.add_theme_color_override("font_color", INK if i == 0 else BODY)
		l.size = l.get_minimum_size()
		var cy := h / 2.0 if one else 34.0 * PX if i == 0 else (54.0 + 33.0 * (i - 0.5)) * PX
		l.position = Vector2(tx, cy - l.size.y / 2.0)
		tw = maxf(tw, l.size.x)
	size = Vector2(tx + tw + PAD, h)

# rows of equal weight: one = the one-line plate, more = even rows (the food names in the fight, several messages at once)
const FS := 11
const ROW_H := 36.0 * PX
func even(rows: Array) -> void:
	_key = ""
	fill(null, str(rows[0]), rows.slice(1))
	if rows.size() == 1:
		return
	var w := 0.0
	for i in rows.size():
		var l := _labels[i]
		l.add_theme_font_override("font", F_BODY)
		l.add_theme_font_size_override("font_size", FS)
		l.add_theme_color_override("font_color", INK)
		l.size = l.get_minimum_size()
		l.position = Vector2(PAD, PAD * 0.8 + ROW_H * (i + 0.5) - l.size.y / 2.0)
		w = maxf(w, l.size.x)
	size = Vector2(PAD * 2.0 + w, PAD * 1.6 + ROW_H * rows.size())

# whole screen pixels, else the thin line draws soft
func place(global_pos: Vector2) -> void:
	var k := maxf(get_viewport().get_final_transform().get_scale().x, 0.01)
	global_position = (global_pos * k).round() / k

# 339zzg: a message that says "this did not work" carries a red line
func warn(on: bool) -> void:
	_frame.modulate = Color(1.7, 0.55, 0.5) if on else Color.WHITE
