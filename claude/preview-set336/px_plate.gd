@tool
extends Control
# set 336 (owner S335g–j): plate under one stat chip, drawn (no picture). Look = sample 3c + depth 6:
# fill = stat colour x0.85 with a top-to-bottom gradient (x1.3 → x0.7), 1-dot bevel (top/left light, bottom/right dark),
# 1-px dark outline, top-left + bottom-right corners cut by 2 dots, optional drop shadow 1 dot down-right (board only).
# The plate fills this node's box; outline + shadow draw just outside it. Put it as the first child of the chip (behind In).

const LINE := Color8(12, 16, 22)

## stat colour (the plate fill = this x `mult`)
@export var color := Color(0.33, 0.77, 0.38):
	set(v):
		color = v
		queue_redraw()
@export var mult := 0.85:
	set(v):
		mult = v
		queue_redraw()
## one plate dot in scene units (2 px on a 1920x1061 shot = 0.904)
@export var dot := 0.904:
	set(v):
		dot = v
		queue_redraw()
## outline width in scene units (1 px on a 1920x1061 shot = 0.452)
@export var line := 0.452:
	set(v):
		line = v
		queue_redraw()
## corner cut in dots (top-left + bottom-right)
@export var cut := 2.0:
	set(v):
		cut = v
		queue_redraw()
## drop shadow 1 dot down-right (board: on · shop: off)
@export var shadow := true:
	set(v):
		shadow = v
		queue_redraw()

func _shape(w: float, h: float, c: float, o: float) -> PackedVector2Array:
	# cut-corner box grown by o on every side (square grow: diagonals move by o along x+y)
	return PackedVector2Array([Vector2(-o, c), Vector2(c, -o), Vector2(w + o, -o), Vector2(w + o, h - c), Vector2(w - c, h + o), Vector2(-o, h + o)])

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return
	var d := dot
	var c := minf(cut * d, minf(w, h) * 0.5)
	var base := Color(color.r * mult, color.g * mult, color.b * mult, 1.0)
	if shadow:
		var sp := _shape(w, h, c, d)
		for i in sp.size():
			sp[i] += Vector2(d, d)
		draw_colored_polygon(sp, Color(0, 0, 0, 120.0 / 255.0))
	draw_colored_polygon(_shape(w, h, c, line), LINE)
	# gradient fill: colour is linear in y, so per-vertex colours give the exact ramp
	var pts := _shape(w, h, c, 0.0)
	var cols := PackedColorArray()
	for p in pts:
		var k := 1.3 - 0.6 * clampf(p.y / h, 0.0, 1.0)
		cols.append(Color(minf(base.r * k, 1.0), minf(base.g * k, 1.0), minf(base.b * k, 1.0), 245.0 / 255.0))
	draw_polygon(pts, cols)
	# bevel: light band along top + left (and the top-left cut), dark band along bottom + right (drawn last, wins the corners)
	var lt := Color(base.r * 0.5 + 0.498, base.g * 0.5 + 0.498, base.b * 0.5 + 0.498, 245.0 / 255.0)
	var dk := Color(base.r * 0.5, base.g * 0.5, base.b * 0.5, 245.0 / 255.0)
	draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(0, c), Vector2(c, 0), Vector2(w, 0),
		Vector2(w, d), Vector2(c, d), Vector2(d, c), Vector2(d, h)]), lt)
	draw_colored_polygon(PackedVector2Array([Vector2(w, 0), Vector2(w, h - c), Vector2(w - c, h), Vector2(0, h),
		Vector2(0, h - d), Vector2(w - c, h - d), Vector2(w - d, h - c), Vector2(w - d, 0)]), dk)
