extends Control
# s342w (owner D1, 7 Dec): sold creature breaks into its own pixels, top rows first, which drift up and fade (~0.5 s).
# Sample only. Claude's own code. Canvas coords = the drag preview's (pic_rect from drag_card.gd).

const BLOCK_PX := 4.0 # screen size of one pixel bit
const LIFE := 0.36 # seconds one bit lives
const STAGGER := 0.16 # top row starts at 0, bottom row this much later
const RED := Color(0.55, 0.08, 0.05) # the sell glow the creature had, fading out of the bits

var _bits: Array = [] # [pos, vel, colour, delay]
var _t := 0.0
var _end := 0.0

static func spawn(parent: Node, tex: Texture2D, flip: bool, rect: Rect2) -> void:
	if tex == null or rect.size.x <= 0.0:
		return
	var layer := CanvasLayer.new()
	layer.layer = 120
	parent.add_child(layer)
	var fx: Control = load("res://scripts/ui/sell_fx.gd").new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fx)
	fx._build(tex, flip, rect)

func _build(tex: Texture2D, flip: bool, rect: Rect2) -> void:
	var img := tex.get_image()
	if img == null:
		_done()
		return
	if img.is_compressed():
		img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	# the picture is drawn keep-aspect, centred in rect
	var k := minf(rect.size.x / w, rect.size.y / h)
	var org := rect.position + (rect.size - Vector2(w, h) * k) * 0.5
	var step := maxi(1, roundi(BLOCK_PX / k))
	var rng := RandomNumberGenerator.new()
	rng.seed = 342
	for y in range(0, h, step):
		for x in range(0, w, step):
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var sx := (w - 1 - x - (step - 1)) if flip else x
			var p := org + Vector2(sx, y) * k
			var v := Vector2(rng.randf_range(-28.0, 28.0), rng.randf_range(-130.0, -50.0))
			_bits.append([p, v, c, STAGGER * float(y) / h + rng.randf_range(0.0, 0.03)])
	_end = STAGGER + 0.03 + LIFE
	queue_redraw()

func _process(dt: float) -> void:
	_t += dt
	if _t >= _end:
		_done()
		return
	queue_redraw()

func _draw() -> void:
	var s := Vector2(BLOCK_PX, BLOCK_PX)
	for b in _bits:
		var a: float = (_t - float(b[3])) / LIFE
		if a < 0.0: # not started: the bit still sits in the picture
			draw_rect(Rect2(b[0], s), (b[2] as Color) + RED)
			continue
		if a >= 1.0:
			continue
		var p: Vector2 = b[0] + (b[1] as Vector2) * a * LIFE + Vector2(0, -40.0) * a * a * LIFE
		var c: Color = (b[2] as Color) + RED * (1.0 - a)
		c.a = 1.0 - a * a
		draw_rect(Rect2(p, s * (1.0 - 0.4 * a)), c)

func _done() -> void:
	var layer := get_parent()
	if layer is CanvasLayer:
		layer.queue_free()
	else:
		queue_free()
