@tool
class_name PicBox
extends Control
# Set 323 (plan-set323 step 4, owner C1): a creature picture (hub ★ form-1 picture, godot/data/units/<ID>.png) fitted into this
# box keeping its shape, feet on the box bottom, centred across, sharp pixels (nearest). flip_h = the hub's facing (⇋ flip →
# unit_shadows.json "mirror"). The box itself (position + size) lives in the scene; code only sets texture + flip_h.

@export var texture: Texture2D:
	set(v):
		texture = v
		queue_redraw()
@export var flip_h := false:
	set(v):
		flip_h = v
		queue_redraw()
@export var tint := Color.WHITE:
	set(v):
		tint = v
		queue_redraw()
## set 342 (owner A1 C1, hub tab "การ์ดร้านค้า"): owner placement relative to the auto fit — x, y = units the picture's bottom
## centre moves, z = size × the auto fit. (0, 0, 1) = auto fit. CHANGE BOTH: tools/asset-hub/cards.js cardPicRect.
@export var place := Vector3(0, 0, 1):
	set(v):
		place = v
		queue_redraw()

## set 339zzc: art px of extra edge around the picture (the dark shape's light edge = 1) — the fit uses the size without it, so the
## shape stands exactly where the real picture will
@export var pad := 0:
	set(v):
		pad = v
		queue_redraw()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func pic_rect() -> Rect2: ## where the picture lands (local units); empty when there is no picture
	if texture == null:
		return Rect2()
	var ts := texture.get_size() - Vector2.ONE * float(pad * 2)
	if ts.x <= 0.0 or ts.y <= 0.0:
		return Rect2()
	var k := minf(size.x / ts.x, size.y / ts.y)
	var dw := ts * k
	var ax := roundf((size.x - dw.x) * 0.5)
	if place == Vector3(0, 0, 1):
		return Rect2(Vector2(ax, size.y - dw.y), dw).grow(k * float(pad))
	var w := dw * place.z
	return Rect2(Vector2(ax + dw.x * 0.5 + place.x - w.x * 0.5, size.y + place.y - w.y), w).grow(k * place.z * float(pad))

func _draw() -> void:
	var r := pic_rect()
	if r.size.x <= 0.0:
		return
	if flip_h:
		draw_set_transform(Vector2(r.position.x * 2.0 + r.size.x, 0.0), 0.0, Vector2(-1, 1))
	draw_texture_rect(texture, r, false, tint)
	draw_set_transform(Vector2.ZERO)
