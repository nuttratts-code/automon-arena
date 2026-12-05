extends Control
# Set 339t (owner A1 B1 C1, 5 Dec): one shop card that looks 3D under the pointer — TEST ONLY (godot/tools/, never exported).
#  · tilt toward the pointer: the side under the pointer goes away (card_tilt.gdshader, perspective)
#  · creature parallax: Card/ClipMask/Pic slides against the tilt, so it seems to stand above the card body; drawn with
#    pixel_smooth.gdshader so it slides without shaking (round 6, owner B1)
#  · window depth (round 6, owner A1 "the background stays put while the card tilts"): Card/ClipMask/Body (+ its fire rig)
#    slides WITH the tilt, opposite to the creature, the side that slid inwards drawn bigger so no edge shows
#  · live background: fire tribe = the painted flames + embers cut into pieces and rigged (fire_rig.gd, round 4): still at
#    rest, flames sway/stretch + throw bits, embers rise while hovered (r1 drawn flames ✗ "another scene", r2 flow ✗ "too light")
#  · lift: the card grows a little while hovered
# PC = hover. Phone (touch) = only while the finger is down (press-hold / drag); `touch_test` fakes that with the mouse.
# The real scenes/shop_card.tscn is drawn into a SubViewport (sharp at any size: oversample follows the screen scale);
# this Control stays the card's flat size, so layout + hit area are the same as today. Values: owner "กลาง" start (339t).

const SHOP_CARD := preload("res://scenes/shop_card.tscn")
const SHOP_THEME := "res://data/ui_shop/shop_theme.tres"
const TILT := preload("res://tools/card3d_test/card_tilt.gdshader")
const SMOOTH := preload("res://tools/card3d_test/pixel_smooth.gdshader") # round 6: creature slides without shaking
const RIG := preload("res://tools/card3d_test/fire_rig.gd") # round 4: rigged fire pieces
const PAD := 10.0 # room around ShopCard inside the viewport (its soft shadow reaches past the card)
const MARGIN := 0.2 # the shown rect grows this share each side, so tilted corners are not cut

@export var max_tilt_deg := 10.0
@export var parallax_px := 4.0
@export var bg_px := 4.0 ## background slides this far with the tilt (window depth)
@export var live_strength := 1.0
@export var lift := 0.04
@export var touch_test := false ## PC check of the phone rule: effect only while the left button is held

var force_point := Vector2(-1, -1) # shots only (card3d_shot.gd): a fixed pointer spot instead of the mouse
var card: Control # the ShopCard instance (call card.fill(...) through fill_card)
var vp: SubViewport
var view: ColorRect
var rig: Control # fire_rig.gd under Body (fire cards only)
var hover := 0.0
var tilt := Vector2.ZERO # normalised -1…1 (x = right side away, y = bottom away)
var _os := 0.0
var _pic_base := []
var _body_base := [] # Body offsets + grow at layout
var _touch := false
var _down := false
var _fire := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp = SubViewport.new()
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	card = SHOP_CARD.instantiate()
	if ResourceLoader.exists(SHOP_THEME):
		card.theme = load(SHOP_THEME)
	card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	vp.add_child(card)
	var pic := card.get_node("Card/ClipMask/Pic") as CanvasItem
	var sm := ShaderMaterial.new()
	sm.shader = SMOOTH
	pic.material = sm
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view = ColorRect.new()
	view.name = "View"
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vm := ShaderMaterial.new()
	vm.shader = TILT
	view.material = vm
	add_child(view)
	resized.connect(_layout)
	_layout()

func fill_card(c: Dictionary, vals: Dictionary, cant: bool, owned := false, upstar := false) -> void:
	card.fill(c, vals, cant, owned, upstar)
	_fire = str(c.get("tribe", "")) == "เพลิงเผา" # 339t: fire first (owner A1); other tribes stay still for now
	var body := card.get_node("Card/ClipMask/Body") as NineFrame
	if _fire:
		if rig == null:
			rig = RIG.new()
			rig.name = "FireRig"
			rig.body = body
			body.add_child(rig)
		if rig.base_tex != null:
			body.texture = rig.base_tex # painted card without flames/embers; the rig draws them back on top
		rig.visible = true
	elif rig != null:
		rig.visible = false

func _layout() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	card.position = Vector2(PAD, PAD)
	card.size = size
	var plane := size + Vector2(PAD, PAD) * 2.0
	var shown := plane * (1.0 + MARGIN * 2.0)
	view.size = shown
	view.position = (size - shown) * 0.5
	view.pivot_offset = shown * 0.5
	var pic := card.get_node("Card/ClipMask/Pic") as Control
	_pic_base = [pic.offset_left, pic.offset_top, pic.offset_right, pic.offset_bottom]
	var body := card.get_node("Card/ClipMask/Body") as NineFrame
	if _body_base.is_empty():
		_body_base = [body.offset_left, body.offset_top, body.offset_right, body.offset_bottom,
			body.grow_left, body.grow_top, body.grow_right, body.grow_bottom]
	var m := view.material as ShaderMaterial
	m.set_shader_parameter("rect_size", shown)
	m.set_shader_parameter("card_size", plane)
	m.set_shader_parameter("card_tex", vp.get_texture())
	_os = 0.0 # re-pick the oversample next frame

func _oversample() -> void:
	var k := get_global_transform_with_canvas().get_scale().x * get_viewport().get_final_transform().get_scale().x
	var o := clampf(ceilf(k * (1.0 + maxf(lift, 0.0)) * 1.25), 1.0, 8.0)
	if o == _os:
		return
	_os = o
	var plane := size + Vector2(PAD, PAD) * 2.0
	vp.size = Vector2i(ceili(plane.x * o), ceili(plane.y * o))
	vp.canvas_transform = Transform2D(0.0, Vector2(o, o), 0.0, Vector2.ZERO)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		_touch = true
		_down = (e as InputEventScreenTouch).pressed
	elif e is InputEventScreenDrag:
		_touch = true
		_down = true
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION:
		if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_down = (e as InputEventMouseButton).pressed
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		_touch = false

func _process(dt: float) -> void:
	if size.x <= 0.0:
		return
	_oversample()
	var mp := get_local_mouse_position() if force_point.x < 0.0 else force_point
	var on := Rect2(Vector2.ZERO, size).has_point(mp) and (_down if (_touch or touch_test) else true)
	hover = move_toward(hover, 1.0 if on else 0.0, dt / (0.3 if on else 0.45))
	var want := Vector2.ZERO
	if on:
		want = ((mp / size) - Vector2(0.5, 0.5)) * 2.0
		want = want.clamp(Vector2(-1, -1), Vector2(1, 1))
	tilt = tilt.lerp(want, 1.0 - exp(-dt * 12.0))
	var rad := deg_to_rad(max_tilt_deg)
	var m := view.material as ShaderMaterial
	m.set_shader_parameter("rot_y", tilt.x * rad)
	m.set_shader_parameter("rot_x", tilt.y * rad)
	view.scale = Vector2.ONE * (1.0 + lift * hover)
	if _pic_base.size() == 4:
		var pic := card.get_node("Card/ClipMask/Pic") as Control
		var d := -tilt * parallax_px
		pic.offset_left = _pic_base[0] + d.x
		pic.offset_right = _pic_base[2] + d.x
		pic.offset_top = _pic_base[1] + d.y
		pic.offset_bottom = _pic_base[3] + d.y
	if _body_base.size() == 8:
		var body := card.get_node("Card/ClipMask/Body") as NineFrame
		var b := tilt * bg_px
		body.offset_left = _body_base[0] + b.x
		body.offset_right = _body_base[2] + b.x
		body.offset_top = _body_base[1] + b.y
		body.offset_bottom = _body_base[3] + b.y
		# grow only the side that slid inwards, so at rest the body is exactly the painted card
		body.grow_left = _body_base[4] + maxf(b.x, 0.0)
		body.grow_right = _body_base[6] + maxf(-b.x, 0.0)
		body.grow_top = _body_base[5] + maxf(b.y, 0.0)
		body.grow_bottom = _body_base[7] + maxf(-b.y, 0.0)
	if _fire and rig != null:
		rig.amount = hover * live_strength
