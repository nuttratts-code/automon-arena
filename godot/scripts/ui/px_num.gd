@tool
extends Control
# set 334: hand-drawn pixel number (owner OK, dot = same as the 12x12 pixel icons).
# Glyphs 0-9 K M . copied from claude/preview-set334/tools/pxdigits.py (5x8, M 7x8, 1 empty column between glyphs).
# Look: white fill, grey bottom 2 rows, 1-dot dark outline, soft shadow 1 dot down-right. Type the value in `text`.

const G := {
	"0": [".WWW.", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
	"1": ["..WW.", ".WWW.", "WWWW.", "..WW.", "..WW.", "..WW.", "..WW.", "WWWWW"],
	"2": [".WWW.", "WW.WW", "...WW", "..WW.", ".WW..", "WW...", "WW...", "WWWWW"],
	"3": ["WWWW.", "...WW", "...WW", ".WWW.", "...WW", "...WW", "...WW", "WWWW."],
	"4": ["...WW", "..WWW", ".WWWW", "WW.WW", "WWWWW", "...WW", "...WW", "...WW"],
	"5": ["WWWWW", "WW...", "WW...", "WWWW.", "...WW", "...WW", "WW.WW", ".WWW."],
	"6": [".WWW.", "WW...", "WW...", "WWWW.", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
	"7": ["WWWWW", "...WW", "...WW", "..WW.", "..WW.", ".WW..", ".WW..", ".WW.."],
	"8": [".WWW.", "WW.WW", "WW.WW", ".WWW.", "WW.WW", "WW.WW", "WW.WW", ".WWW."],
	"+": ["......", "..WW..", "..WW..", "WWWWWW", "WWWWWW", "..WW..", "..WW..", "......"],
	"9": [".WWW.", "WW.WW", "WW.WW", "WW.WW", ".WWWW", "...WW", "...WW", ".WWW."],
	"K": ["WW.WW", "WW.WW", "WWWW.", "WWW..", "WWW..", "WWWW.", "WW.WW", "WW.WW"],
	"M": ["WW...WW", "WWW.WWW", "WWWWWWW", "WW.W.WW", "WW...WW", "WW...WW", "WW...WW", "WW...WW"],
	"×": [".....", ".....", "WW.WW", ".WWW.", "..W..", ".WWW.", "WW.WW", "....."], # set 335: multi-hit sign
	".": ["..", "..", "..", "..", "..", "..", "WW", "WW"],
}
const LINE := Color8(12, 16, 22)
const SHADOW := Color(0, 0, 0, 110.0 / 255.0)

@export var text := "0":
	set(v):
		text = v
		_rebuild()
## digit colour (set 334j owner A2: the icon's colour); the bottom 2 rows are drawn x0.78 darker
@export var color := Color(1, 1, 1):
	set(v):
		color = v
		queue_redraw()
## size of one pixel dot in scene units (0.5 = same dot as the px12 icons in the shop chips)
@export var dot := 0.5:
	set(v):
		dot = v
		_rebuild()

## set 334m: inner shading. 0 = flat (bottom 2 rows x0.78) · 1 = H1 three bands (top 2 rows `light`, bottom 2 rows `dark`) · 2 = H2 bevel (stroke top/left edge `light`, bottom/right edge `dark`)
@export_range(0, 2) var shade := 0:
	set(v):
		shade = v
		queue_redraw()
## soft drop shadow 1 dot down-right
@export var shadow := true:
	set(v):
		shadow = v
		queue_redraw()
@export var light := Color(1, 1, 1, 0):
	set(v):
		light = v
		queue_redraw()
@export var dark := Color(0, 0, 0, 0):
	set(v):
		dark = v
		queue_redraw()

var _rows: PackedStringArray = []

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	var rows := PackedStringArray(["", "", "", "", "", "", "", ""])
	var first := true
	for ch in text.to_upper():
		if not G.has(ch):
			continue
		for r in 8:
			rows[r] += ("" if first else ".") + G[ch][r]
		first = false
	_rows = rows
	var w := rows[0].length()
	# outline 1 dot each side + shadow 1 dot right/below
	custom_minimum_size = Vector2((w + 3) * dot, 11 * dot)
	update_minimum_size()
	queue_redraw()

func _on(x: int, y: int) -> bool:
	return y >= 0 and y < 8 and x >= 0 and x < _rows[0].length() and _rows[y][x] != "."

func _edge(x: int, y: int) -> bool:
	return _on(x - 1, y) or _on(x + 1, y) or _on(x, y - 1) or _on(x, y + 1)

func _draw() -> void:
	if _rows.is_empty() or _rows[0].is_empty():
		return
	var w := _rows[0].length()
	# origin: one dot in from the top-left (outline room); centred vertically in the box
	var oy := (size.y - 11 * dot) * 0.5
	var o := Vector2(dot, oy + dot)
	var d := Vector2(dot, dot)
	if shadow:
		for y in range(-1, 10):
			for x in range(-1, w + 2):
				if _on(x - 1, y - 1) or _edge(x - 1, y - 1):
					draw_rect(Rect2(o + Vector2(x, y) * dot, d), SHADOW)
	for y in range(-1, 9):
		for x in range(-1, w + 1):
			if _on(x, y):
				draw_rect(Rect2(o + Vector2(x, y) * dot, d), _fill(x, y))
			elif _edge(x, y):
				draw_rect(Rect2(o + Vector2(x, y) * dot, d), LINE)


func _fill(x: int, y: int) -> Color:
	var lt := light if light.a > 0.0 else color.lerp(Color(1, 1, 1), 0.45)
	var dk := dark if dark.a > 0.0 else Color(color.r * 0.55, color.g * 0.55, color.b * 0.55, color.a)
	match shade:
		1:
			return lt if y < 2 else (dk if y >= 6 else color)
		2:
			if not _on(x, y + 1) or not _on(x + 1, y):
				return dk
			if not _on(x, y - 1) or not _on(x - 1, y):
				return lt
			return color
	return color if y < 6 else Color(color.r * 0.78, color.g * 0.78, color.b * 0.78, color.a)
