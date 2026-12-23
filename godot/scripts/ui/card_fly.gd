extends TextureRect
# set 339zzl (owner C1): a creature let go where it is not taken flies back to its place; a unit swapped off the board flies onto
# its bench card. Only position + size move (canvas px, on prep.gd's fly layer). Claude's own code.

var _from := Rect2()
var _to := Callable() # → Rect2 of the place, asked every frame (the bench may still move)
var _secs := 0.15
var _t := 0.0
var _done := Callable()

static func fit(tex: Texture2D, box: Rect2) -> Rect2: # the picture inside a box: whole, centred (as the drag preview draws it)
	var ts := tex.get_size()
	if ts.x <= 0.0 or ts.y <= 0.0:
		return box
	var s := ts * minf(box.size.x / ts.x, box.size.y / ts.y)
	return Rect2(box.get_center() - s * 0.5, s)

static func play(layer: Node, tex: Texture2D, flip: bool, from: Rect2, to: Callable, secs: float, done: Callable) -> Control:
	var f: TextureRect = load("res://scripts/ui/card_fly.gd").new()
	f.texture = tex
	f.flip_h = flip
	f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f.stretch_mode = TextureRect.STRETCH_SCALE
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f._from = from
	f._to = to
	f._secs = secs
	f._done = done
	f.position = from.position
	f.size = from.size
	layer.add_child(f)
	return f

func end() -> void:
	_done = Callable()
	set_process(false)
	queue_free()

func _process(dt: float) -> void:
	_t += minf(dt, 1.0 / 30.0)
	var x := clampf(_t / _secs, 0.0, 1.0)
	var r: Rect2 = _to.call()
	if x >= 1.0 or r.size.x <= 0.0:
		var d := _done
		end()
		if d.is_valid():
			d.call()
		return
	var e := 1.0 - pow(1.0 - x, 3.0)
	position = _from.position.lerp(r.position, e)
	size = _from.size.lerp(r.size, e)
