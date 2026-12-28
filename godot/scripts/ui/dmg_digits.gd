extends "res://scripts/ui/px_num.gd"
# Set 411zzk SAMPLE (owner, r63c-shadow.jpg): a fight number = the game's own pixel digits (edge 1 dot, soft shadow 1 dot right + down),
# before them the 12x12 picture of the stat tag with the same edge + shadow (it carries both in its file, 13x13).
const GAP := 3 # empty dots between the last dot of the symbol and the first dot of the digits
var icon: Texture2D = null:
	set(v):
		icon = v
		_solid = _span(v)
		_rebuild()
var _solid := Vector2i.ZERO # first column of the symbol without its shadow, how many there are

static var _spans := {}
static func _span(t: Texture2D) -> Vector2i:
	if t == null: return Vector2i.ZERO
	if not _spans.has(t):
		var im := t.get_image()
		var a := im.get_width()
		var b := -1
		for y in im.get_height():
			for x in im.get_width():
				if im.get_pixel(x, y).a > 0.5:
					a = mini(a, x)
					b = maxi(b, x)
		_spans[t] = Vector2i(a, b - a + 1)
	return _spans[t]

func _rebuild() -> void:
	super()
	if icon == null: return
	custom_minimum_size.x = (_solid.y + GAP + _rows[0].length()) * dot # without the shadow, so that symbol + digits stand on the middle
	update_minimum_size()

func _draw() -> void:
	if icon != null:
		var top := (size.y - 11 * dot) * 0.5 - dot # 12 dots high beside 8: two more above, two more below
		draw_texture_rect(icon, Rect2(Vector2(-_solid.x * dot, top), Vector2(icon.get_size()) * dot), false)
		draw_set_transform(Vector2((_solid.y + GAP - 1) * dot, 0))
	super()
