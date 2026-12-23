@tool
class_name NineFrame
extends Control
# Set 323 (plan-set323 step 3, owner G1): one painted frame of the shop screen (main plate, Lv tag, buttons, bench tray /
# sockets, round box, Fight, card body / frame, pills). Drawn like the set-321 sample (r43 _nine / _three): the four corners
# keep margin_px × corner_scale UI units, the middle stretches — NinePatchRect / StyleBoxTexture cannot scale corners.
# Every value lives in the scene: pick the node in the Godot editor and change it in the Inspector; the editor shows it live.
# Code never moves or resizes a NineFrame (it may only swap `texture` / `tint` for data: tribe, rarity, locked).
# Controls snap to whole UI units, so fractional fits (the sample's 9.81 / 0.21 …) go in the grow_* values.

enum Mode { NINE, THREE, WHOLE } # NINE = 9-slice · THREE = ends + stretched middle (ends = end_frac × texture height) · WHOLE = whole picture stretched

@export var texture: Texture2D:
	set(v):
		texture = v
		queue_redraw()
@export var mode: Mode = Mode.NINE:
	set(v):
		mode = v
		queue_redraw()
@export var margin_px := 30.0: ## NINE: corner size in the source picture (px)
	set(v):
		margin_px = v
		queue_redraw()
@export var corner_scale := 0.14: ## NINE: corner on screen = margin_px × corner_scale (UI units)
	set(v):
		corner_scale = v
		queue_redraw()
@export_range(0.0, 0.5, 0.01) var end_frac := 0.27: ## THREE: each end = this share of the picture height
	set(v):
		end_frac = v
		queue_redraw()
@export var open_seams := false: ## NINE: no UV clamp per piece. The clamp drops the mipmap for the pixels at a seam = dark dots on the outer edge (339zr)
	set(v):
		open_seams = v
		queue_redraw()
@export_group("Grow (UI units, fractions OK)")
@export var grow_left := 0.0:
	set(v):
		grow_left = v
		queue_redraw()
@export var grow_top := 0.0:
	set(v):
		grow_top = v
		queue_redraw()
@export var grow_right := 0.0:
	set(v):
		grow_right = v
		queue_redraw()
@export var grow_bottom := 0.0:
	set(v):
		grow_bottom = v
		queue_redraw()
@export_group("Colour")
@export var tint := Color.WHITE:
	set(v):
		tint = v
		queue_redraw()
@export var hover_gain := 1.0: ## > 1 brightens while the parent button is hovered (sample 1.12)
	set(v):
		hover_gain = v
		queue_redraw()
@export var pressed_gain := 1.0: ## < 1 darkens while the parent button is held down (popup buttons 0.9)
	set(v):
		pressed_gain = v
		queue_redraw()
@export var toggle_off := 1.0: ## < 1 darkens a toggle button that is not picked (popup tabs 0.55)
	set(v):
		toggle_off = v
		queue_redraw()
@export var disabled_tint := Color(0.62, 0.62, 0.62):
	set(v):
		disabled_tint = v
		queue_redraw()
@export_group("Shadow (copy drawn under the frame)")
@export var shadow_color := Color(0, 0, 0, 0):
	set(v):
		shadow_color = v
		queue_redraw()
@export var shadow_offset := Vector2.ZERO:
	set(v):
		shadow_offset = v
		queue_redraw()
@export var shadow_grow := 0.0:
	set(v):
		shadow_grow = v
		queue_redraw()

var _btn: BaseButton = null

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _enter_tree() -> void:
	var b := get_parent() as BaseButton
	if b == _btn:
		return
	_unhook()
	_btn = b
	if _btn != null and not Engine.is_editor_hint():
		_btn.mouse_entered.connect(queue_redraw)
		_btn.mouse_exited.connect(queue_redraw)
		_btn.button_down.connect(queue_redraw)
		_btn.button_up.connect(queue_redraw)
		_btn.draw.connect(queue_redraw) # s339r A1 (owner yes): the button redraws when `disabled` changes → the frame follows (off look ×0.62)

func _exit_tree() -> void:
	_unhook()

func _unhook() -> void:
	if _btn != null and is_instance_valid(_btn) and _btn.mouse_entered.is_connected(queue_redraw):
		_btn.mouse_entered.disconnect(queue_redraw)
		_btn.mouse_exited.disconnect(queue_redraw)
		_btn.button_down.disconnect(queue_redraw)
		_btn.button_up.disconnect(queue_redraw)
		if _btn.draw.is_connected(queue_redraw):
			_btn.draw.disconnect(queue_redraw)
	_btn = null

func frame_rect() -> Rect2: ## the drawn rect in local units (size + grow) — tests and the measure tools read it
	return Rect2(Vector2.ZERO, size).grow_individual(grow_left, grow_top, grow_right, grow_bottom)

func colour_now() -> Color:
	var c := tint
	if _btn != null and not Engine.is_editor_hint():
		if _btn.disabled:
			c *= disabled_tint
		else:
			var g := 1.0
			if _btn.toggle_mode and not _btn.button_pressed:
				g *= toggle_off
			if _btn.is_pressed() and not _btn.toggle_mode:
				g *= pressed_gain
			elif _btn.is_hovered():
				g *= hover_gain
			if g != 1.0:
				c = Color(c.r * g, c.g * g, c.b * g, c.a)
	return c

func _draw() -> void:
	if texture == null:
		return
	var r := frame_rect()
	if shadow_color.a > 0.0:
		_paint(Rect2(r.position + shadow_offset, r.size).grow(shadow_grow), shadow_color)
	_paint(r, colour_now())

func _paint(r: Rect2, mod: Color) -> void:
	match mode:
		Mode.WHOLE:
			draw_texture_rect(texture, r, false, mod)
		Mode.THREE:
			paint_three(self, texture, r, end_frac, mod)
		_:
			paint_nine(self, texture, r, margin_px, corner_scale, mod, not open_seams)

static func paint_nine(ci: CanvasItem, t: Texture2D, r: Rect2, m: float, sc: float, mod: Color, clip := true) -> void:
	var tw := float(t.get_width())
	var th := float(t.get_height())
	var d := minf(m * sc, minf(r.size.x, r.size.y) * 0.5)
	var sx := [0.0, m, tw - m, tw]
	var sy := [0.0, m, th - m, th]
	var dx := [r.position.x, r.position.x + d, r.end.x - d, r.end.x]
	var dy := [r.position.y, r.position.y + d, r.end.y - d, r.end.y]
	for i in 3:
		for j in 3:
			ci.draw_texture_rect_region(t, Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j]),
				Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j]), mod, false, clip)

static func paint_three(ci: CanvasItem, t: Texture2D, r: Rect2, f: float, mod: Color) -> void:
	var tw := float(t.get_width())
	var th := float(t.get_height())
	var m := th * f
	var md := minf(m * r.size.y / th, r.size.x * 0.5)
	ci.draw_texture_rect_region(t, Rect2(r.position, Vector2(md, r.size.y)), Rect2(0, 0, m, th), mod)
	ci.draw_texture_rect_region(t, Rect2(r.position + Vector2(md, 0), Vector2(r.size.x - 2.0 * md, r.size.y)), Rect2(m, 0, tw - 2.0 * m, th), mod)
	ci.draw_texture_rect_region(t, Rect2(Vector2(r.end.x - md, r.position.y), Vector2(md, r.size.y)), Rect2(tw - m, 0, m, th), mod)
