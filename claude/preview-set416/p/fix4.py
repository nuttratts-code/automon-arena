# set 416b item 4: the dots of every digit are worked out once, a number is sent as one list: applied once to the sample
exec(open(__file__.replace("fix4.py", "edit.py"), encoding="utf8").read())
P = open(D + "px_num.gd", encoding="utf8", newline="").read().replace("\r\n", "\n")
i = P.index("func _draw() -> void:"); j = P.index("func _fill(x: int, y: int) -> Color:")
edit("px_num.gd", [
(P[i:j], '''# set 416b (speed, same look): the dots of a digit are worked out once and kept; a number = the dots of its digits, sent as one list instead of a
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


'''),
])
edit("dmg_num.gd", [('''func pop(group: String''', '''static func prepare() -> void: # set 416b: while the game loads: the symbols' width is read from their pictures once
	for w in SYMS: PXN._span(load("res://data/ui_icons/px12s_%s.png" % SYMS[w]))

func pop(group: String''')])
edit("battle_view.gd", [('''	_fx_make()
	afx.prepare()
''', '''	_fx_make()
	afx.prepare()
	NUM.prepare()
''')])
print("ok")
