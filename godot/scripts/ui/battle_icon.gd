# SAMPLE set 268 round 9 (owner A1): pause / fast-forward as PIXEL icons in the same hand as the creature sprites —
# a pixel grid, 1-px dark outline, light from the top-left (lit top/left edge, shaded bottom/right edge), like the arena sun.
extends Control

var kind := "pause"
var paused := false
var speed := 1
var white := false   # s297 r35u5: white icon + dark outline (top bar k)
const OUT := Color("#16202a", 0.85)   # round 11: toned down
const BASE := Color("#9fadb6")
const LIT := Color("#bcc8cf")
const SHADE := Color("#75848f")
const GRID := 13

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 1.0   # round 12: alpha per state in _draw
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_d: float) -> void:
	queue_redraw()

func _fill() -> Dictionary:
	var f := {}
	if kind == "pause":   # round 12 (B1): || in both states
		for y in range(1, 12):
			for x in [2, 3, 4, 8, 9, 10]:
				f[Vector2i(x, y)] = true
	elif kind == "pause":   # ▶ while paused
		for y in range(1, 12):
			var w := 6 - absi(y - 6)
			for x in range(3, 3 + w * 2 - 1):
				f[Vector2i(x, y)] = true
	else:                    # ▶▶ round 12: 1x/2x = one triangle, 4x two, 8x three, 16x four (test only)
		var n := {1: 1, 2: 1, 4: 2, 8: 3, 16: 4}.get(speed, 1) as int
		var x0s := []
		for i in n:
			x0s.append(i * 6 - (n - 1) * 3 + 4)
		for y in range(2, 11):
			var w := 4 - absi(y - 6)
			for x0 in x0s:
				for x in range(x0, x0 + w + 1):
					f[Vector2i(x, y)] = true
	return f

const TEAM := preload("res://scripts/ui/battle_team.gd")

func _draw() -> void:   # r35d: crisp own-shape icons (pause || both states · ff = 1 or 2 triangles, 4x+ = more)
	if TEAM.icon_tex("pause") != null:
		_draw_crisp()
		return
	_draw_px()

func _draw_crisp() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var on := (kind == "pause" and paused) or (kind == "ff" and speed > 1)
	var a := 0.95 if on else 0.55
	var fillc := LIT
	if white:
		a = 1.0
		fillc = Color("#eef3f6")
	var s := roundf(minf(size.x, size.y) * 0.62)
	var keys: Array = ["pause"]
	if kind == "ff":
		var n := {1: 1, 2: 1, 4: 2, 8: 3, 16: 4}.get(speed, 1) as int
		keys = ["play"] if n == 1 else (["ff"] if n == 2 else [])
		if keys.is_empty():
			for i in n: keys.append("play")
	var step := s if keys.size() == 1 else s * 0.55
	var tw := s + step * float(keys.size() - 1)
	var x0 := roundf((size.x - tw) * 0.5)
	var y0 := roundf((size.y - s) * 0.5)
	if kind == "pause":   # s299 r35z22: cut-corner pause bars
		var bh := roundf(s * 0.64)
		var bw := roundf(s * 0.20)
		var gap := roundf(s * 0.12)
		var bx := roundf((size.x - (bw * 2.0 + gap)) * 0.5)
		var k := roundf(bw * 0.45)
		for j in 2:
			var br := Rect2(bx + float(j) * (bw + gap), roundf((size.y - bh) * 0.5), bw, bh)
			var ro := TEAM._cutpts299(br.grow(1.5), k + 1.0)
			draw_colored_polygon(ro, Color(OUT, OUT.a * a))
			draw_colored_polygon(TEAM._cutpts299(br, k), Color(fillc, a))
		_word(on, a)
		return
	var ff299 := ""
	if kind == "ff" and ff299 in ["1", "2", "3"]:   # s299 r35z23: cut-corner speed triangles
		var v := int(ff299)
		var n := {1: 1, 2: 1, 4: 2, 8: 3, 16: 4}.get(speed, 1) as int
		var th := roundf(s * 0.64)
		var fw := roundf(s * 0.52)
		var pitch := roundf(fw * 0.62)
		var all := fw + pitch * float(n - 1)
		var tx := roundf((size.x - all) * 0.5)
		var ty := roundf((size.y - th) * 0.5)
		var k := roundf(s * 0.20 * 0.45) + 0.5
		var polys: Array = []
		for j in n:
			var A := Vector2(tx + pitch * float(j), ty)
			var B := Vector2(A.x + fw, ty + th * 0.5)
			var C := Vector2(A.x, ty + th)
			var p := PackedVector2Array()
			p.append(A + Vector2(0, k))
			p.append(A + (B - A).normalized() * k * 1.4)
			if v == 2:
				p.append(B + (A - B).normalized() * k)
				p.append(B + (C - B).normalized() * k)
			else:
				p.append(B)
			if v == 3:
				p.append(C + (B - C).normalized() * k * 1.4)
				p.append(C - Vector2(0, k))
			else:
				p.append(C)
			polys.append(p)
		for p in polys:
			for ro in Geometry2D.offset_polygon(p, 1.5, Geometry2D.JOIN_MITER):
				draw_colored_polygon(ro, Color(OUT, OUT.a * a))
		for p in polys:
			draw_colored_polygon(p, Color(fillc, a))
		_word(on, a)
		return
	for i in keys.size():
		var r := Rect2(x0 + step * float(i), y0, s, s)
		var o := TEAM.icon_tex(String(keys[i]) + "_o")
		if o != null: draw_texture_rect(o, r, false, Color(OUT, OUT.a * a))
	for i in keys.size():
		var r := Rect2(x0 + step * float(i), y0, s, s)
		draw_texture_rect(TEAM.icon_tex(String(keys[i])), r, false, Color(fillc, a))
	_word(on, a)

func _word(on: bool, a: float) -> void:
	if on:
		var fnt := ThemeDB.fallback_font
		var word := "STOP" if kind == "pause" else "FAST"
		var fs := 12
		var tw := fnt.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := Vector2(roundf((size.x - tw) * 0.5), size.y + 1.0)
		draw_string_outline(fnt, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(OUT, OUT.a * a))
		draw_string(fnt, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(BASE, a))

func _draw_px() -> void:
	var px := floorf(minf(size.x, size.y) * 0.62 / GRID * 2.0) / 2.0   # half-pixel steps of the UI unit = crisp at 2x screens
	px = maxf(px, 1.5)
	var on := (kind == "pause" and paused) or (kind == "ff" and speed > 1)
	var a := 0.95 if on else 0.55   # round 12: faint at rest, more solid when on
	var o := (size - Vector2(GRID, GRID) * px) * 0.5
	o = Vector2(roundf(o.x), roundf(o.y))
	var f := _fill()
	var outl := {}
	for p in f:
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var q: Vector2i = p + Vector2i(dx, dy)
				if not f.has(q):
					outl[q] = true
	for q in outl:
		draw_rect(Rect2(o + Vector2(q) * px, Vector2(px, px)), Color(OUT, OUT.a * a))
	for p in f:
		var c := BASE
		if not f.has(p + Vector2i(0, -1)) or not f.has(p + Vector2i(-1, 0)):
			c = LIT
		elif not f.has(p + Vector2i(0, 1)) or not f.has(p + Vector2i(1, 0)):
			c = SHADE
		draw_rect(Rect2(o + Vector2(p) * px, Vector2(px, px)), Color(c, a))
	if on:   # round 12: small word under the button (C1: FAST without a number)
		var fnt := ThemeDB.fallback_font
		var word := "STOP" if kind == "pause" else "FAST"
		var fs := 12
		var tw := fnt.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := Vector2(roundf((size.x - tw) * 0.5), size.y + 1.0)
		draw_string_outline(fnt, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(OUT, OUT.a * a))
		draw_string(fnt, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(BASE, a))   # round 12c: same grey-blue as the icon
