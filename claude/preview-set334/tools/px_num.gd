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
	"9": [".WWW.", "WW.WW", "WW.WW", "WW.WW", ".WWWW", "...WW", "...WW", ".WWW."],
	"K": ["WW.WW", "WW.WW", "WWWW.", "WWW..", "WWW..", "WWWW.", "WW.WW", "WW.WW"],
	"M": ["WW...WW", "WWW.WWW", "WWWWWWW", "WW.W.WW", "WW...WW", "WW...WW", "WW...WW", "WW...WW"],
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
	for y in range(-1, 10):
		for x in range(-1, w + 2):
			if _on(x - 1, y - 1) or _edge(x - 1, y - 1):
				draw_rect(Rect2(o + Vector2(x, y) * dot, d), SHADOW)
	for y in range(-1, 9):
		for x in range(-1, w + 1):
			if _on(x, y):
				draw_rect(Rect2(o + Vector2(x, y) * dot, d), color if y < 6 else Color(color.r * 0.78, color.g * 0.78, color.b * 0.78, color.a))
			elif _edge(x, y):
				draw_rect(Rect2(o + Vector2(x, y) * dot, d), LINE)
