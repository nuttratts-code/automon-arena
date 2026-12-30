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

# set 416b (speed, same look): the dots of a digit are worked out once and kept; a number = the dots of its digits, sent as one list instead of a
# rectangle each. (A picture 1 px per dot was tried: single rows of px on an edge came out different.)
static var _glyphs := {}  # [digit, shade, colours] → [dots, their colours, edge rows left of it, edge rows right of it]
static var _numbers := {} # [text, shade, colours, shadow] → [dots, colours x 4]
static var _order := {}   # how many dots → index list

static func _glyph(ch: String, sh: int, col: Array) -> Array:
	var key := [ch, sh, col]
	if not _glyphs.has(key):
		if _glyphs.size() > 600: _glyphs.clear()
		var one: Control = (load("res://scripts/ui/px_num.gd") as GDScript).new()
		one._rows = PackedStringArray(G[ch])
		one.color = col[0]
		one.light = col[1]
		one.dark = col[2]
		one.shade = sh
		var w: int = one._rows[0].length()
		var at := PackedVector2Array()
		var co := PackedColorArray()
		var side := [[], []]
		for y in range(-1, 9):
			for x in range(-1, w + 1):
				var on: bool = one._on(x, y)
				if not on and not one._edge(x, y): continue
				if x == -1: side[0].append(y)
				else:
					if x == w: side[1].append(y)
					at.append(Vector2(x, y))
					co.append(one._fill(x, y) if on else LINE)
		one.free()
		_glyphs[key] = [at, co, side[0], side[1]]
	return _glyphs[key]

func _dots() -> Array:
	var chars := []
	for ch in text.to_upper():
		if G.has(ch): chars.append(ch)
	var col := [color, light, dark]
	var key := ["".join(PackedStringArray(chars)), shade, col, shadow]
	if not _numbers.has(key):
		if _numbers.size() > 600: _numbers.clear()
		var at := PackedVector2Array()
		var co := PackedColorArray()
		var x := 0
		var right := [] # the empty column between two digits holds the edge of both: each dot once
		for ch in chars:
			var g := _glyph(ch, shade, col)
			for y in g[2]:
				if right.has(y): continue
				at.append(Vector2(x - 1, y))
				co.append(LINE)
			at.append_array(Transform2D(0.0, Vector2(x, 0)) * (g[0] as PackedVector2Array))
			co.append_array(g[1])
			right = g[3]
			x += (G[ch][0] as String).length() + 1
		if shadow: # first all of the shadow = the same dots, one further right and down
			var sc := PackedColorArray()
			sc.resize(at.size())
			sc.fill(SHADOW)
			sc.append_array(co)
			co = sc
			var sa := Transform2D(0.0, Vector2.ONE) * at
			sa.append_array(at)
			at = sa
		var four := co.duplicate()
		for i in 3: four.append_array(co)
		_numbers[key] = [at, four]
	return _numbers[key]

static func _index(n: int) -> PackedInt32Array:
	if not _order.has(n):
		if _order.size() > 400: _order.clear()
		var ix := PackedInt32Array()
		ix.resize(n * 6)
		var q := 0
		for i in n:
			ix[q] = i; ix[q + 1] = i + n; ix[q + 2] = i + 2 * n; ix[q + 3] = i; ix[q + 4] = i + 2 * n; ix[q + 5] = i + 3 * n
			q += 6
		_order[n] = ix
	return _order[n]

func _draw() -> void:
	if _rows.is_empty() or _rows[0].is_empty():
		return
	# origin: one dot in from the top-left (outline room); centred vertically in the box
	var oy := (size.y - 11 * dot) * 0.5
	var it := _dots()
	var a: PackedVector2Array = Transform2D(Vector2(dot, 0), Vector2(0, dot), Vector2(dot, oy + dot)) * (it[0] as PackedVector2Array) # top left corners
	var pts := a.duplicate()
	for c in [Vector2(dot, 0), Vector2(dot, dot), Vector2(0, dot)]: pts.append_array(Transform2D(0.0, c) * a)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _index(a.size()), pts, it[1])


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
