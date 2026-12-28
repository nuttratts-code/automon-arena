extends Control
# s342r ② (owner A1, 6 Dec): drag preview of a shop / bench card = the WHOLE card (the 3D card, held up = same lift as a
# hover) under the pointer at the spot it was grabbed. It leans toward the way it moves (the leading edge goes away) and
# eases flat when the pointer stops. The origin slot stays faint (prep.drag_started). Sample only. Claude's own code.

const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
const SHOP3D := preload("res://scripts/ui/shop_card3d.gd")
const FULL_SPEED := 900.0 # canvas px / s that give the full lean
const MAX_LEAN := 0.75 # share of card3d max_tilt_deg (15°) at full speed
const EASE := 9.0 # how fast the measured speed follows the pointer (1/s)

# s342u (owner A1 B1, 7 Dec): ONE drag preview for every drag (shop card · bench card · board unit). The form follows the
# pointer: over the bench / shop dock = the 3D card as above · over the board = the creature lifted off the ground (oval
# shadow under the pointer, leans toward the way it moves). The switch, ~0.12 s = the creature shrinks/grows + fades, the
# card fades only (its size cannot animate without blank frames). Start form = where
# the drag starts (no switch animation on pick-up).
const SC := preload("res://scripts/ui/shop_card.gd")
const MON_PX := 96.0 # creature picture side in canvas px (sample value)
const LIFT := 16.0 # px between the shadow and the creature's feet
const MON_LEAN_DEG := 12.0 # creature lean at full speed
const SWITCH_S := 0.2 # s342za (owner B1, 7 Dec): was 0.12
const SFX := preload("res://scripts/ui/switch_fx.gd") # s342za SAMPLE switch light
static var FX_COL := [SC.STAR_LV1, SC.STAR_SILVER, SC.STAR_GOLD] # switch light per level — s342zk (owner C1): the star colours of shop_card (one source, no 2nd copy); static only so shot scripts can try options
const SMALL := 0.55 # scale of the form that is going away / coming in

var c3: Control
var _young := 3 # 339zzl: frames the new 3D card stays off (it draws without its creature first); its place still shows the card then
var _cell: Control
var _cn: Control # ShopCard node the 3D card copies (a bench cell's for a board unit)
var _src_scale := Vector2.ONE
var _grab := Vector2.ZERO
var _last := Vector2(INF, INF)
var _v := Vector2.ZERO
var _prep: Node
var _zones: Array = [] # Controls: pointer inside one = card form
var _mon: Control # creature form root (origin = pointer = shadow centre)
var _pic: TextureRect
var _shadow: TextureRect
var _t := 0.0 # 0 = card form · 1 = creature form
var _want := 0.0
var _fx: ColorRect # s342za switch light
var _fx_t := 1.0 # 0..1 over the switch, 1 = none
var _fx_dir := 1
var _lvl := 1
var force_want := -1.0 # s342za shots: fixed form instead of the pointer zone
var hold := false # s342za shots: _t / _fx_t set from outside
var _dock: Control
var _sell_zone: Control # s342x A1 (owner, 7 Dec): the whole shop plate (reroll + lock + cards) is the sell zone
var _can_sell := false
var _sell := 0.0 # 0..1 red glow
# s342w (owner, 7 Dec): no drop under the pointer any more (it jumped at the dock edge) — the creature floats where it is
# dragged, on top of everything. More than half of the picture inside the shop dock column (the dock + everything above
# it) = it will be sold → additive red glow (style 2 kept, style 1 removed); prep reads sell_now / pic_rect.
# s342z B3 (owner, 7 Dec): the additive SELL_ADD (s342w b) added texel × red → dark / low-red creatures barely changed
# (measured: PT-2 +23 red vs SF-1 +141). Now the picture is dyed red, its light/shade kept: rgb → mix(rgb, red ×
# (0.35 + 0.9 × luminance), SELL_MIX) — every creature turns about the same red (claude/preview-set342/s342z-red-cause.png).
const SELL_RED := Color(1.0, 0.15, 0.10)
const SELL_MIX := 0.6 # dye share at full sell (sample value)
const SELL_SHADER := """shader_type canvas_item;
uniform float sell = 0.0;
uniform vec3 red = vec3(1.0, 0.15, 0.10);
void fragment() {
	float l = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(COLOR.rgb, red * (0.35 + 0.9 * l), sell);
}"""
var sell_now := false
var _tint: ShaderMaterial
var _fill: Array = [] # fill_card args when there is no source card (board unit)

# prep = the prep screen · ref = the drag ref · cell = source cell · at = grab point inside the cell
func setup2(prep: Node, ref: Dictionary, cell: Control, at: Vector2) -> void:
	_prep = prep
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# s342v (owner B2, 7 Dec): an own unit over the shop dock (= sell) stays a creature, tinted faint red; a shop card keeps
	# the dock as card zone (it starts there). Bench drop area = card form for both.
	_dock = prep.get("dock")
	_sell_zone = prep.shop_zone() if prep.has_method("shop_zone") else _dock
	for z in ([prep.get("bench_drop")] if ref["at"] != "shop" else [_dock, prep.get("bench_drop")]): # bench_hand itself is full-screen
		if z != null:
			_zones.append(z)
	_can_sell = ref["at"] != "shop"
	var u: Variant = prep.unit_at(ref)
	var id: String = str(u["id"] if u != null else prep.shop_id(ref))
	var lvl := int(u["level"]) if u != null else 1
	_lvl = lvl
	var c: Dictionary = prep.app.cm[id]
	_cell = cell
	_cn = SHOP3D._card(cell) if cell != null else null
	if _cn != null:
		_src_scale = cell.get_global_transform_with_canvas().get_scale()
		_grab = at
	else: # board unit: the card form = its bench card (size / scale of bench slot 0, grabbed near the middle)
		var bc: Control = prep.cells.get("n_0")
		_cn = bc.get_node_or_null("ShopCard") if bc != null else null
		_cell = bc
		_src_scale = bc.get_global_transform_with_canvas().get_scale() if bc != null else Vector2.ONE
		_grab = (bc.size if bc != null else Vector2(160, 150)) * Vector2(0.5, 0.55)
		_fill = [c, prep.vals_now(c, lvl, u["perm"] if u != null else null), false, false, lvl > 1, lvl, true] # 339zzp: = the bench card it becomes
	_build_mon(id)
	_want = 0.0 if _in_zone() else 1.0
	_t = _want

func setup(cell: Control, cn: Control, at: Vector2) -> void: # s342r entry (card only), kept for old test scripts
	_cell = cell
	_cn = cn
	_src_scale = cell.get_global_transform_with_canvas().get_scale()
	_grab = at
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _build_mon(id: String) -> void:
	_mon = Control.new()
	_mon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mon)
	_shadow = TextureRect.new() # soft oval on the ground under the pointer (radial gradient, falls to 0)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.42))
	g.set_color(1, Color(0, 0, 0, 0.0))
	g.add_point(0.55, Color(0, 0, 0, 0.22))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	_shadow.texture = gt
	_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shadow.stretch_mode = TextureRect.STRETCH_SCALE
	_shadow.size = Vector2(MON_PX * 0.7, MON_PX * 0.22)
	_shadow.position = -_shadow.size * 0.5
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mon.add_child(_shadow)
	_pic = TextureRect.new() # hub ★ picture + hub facing (⇋), same as the shop card
	var fm: int = SC.form_of(id, _lvl) # set 339zzc (owner C1): a ★★★ in the hand = form 3
	_pic.texture = SC.unit_pic(id, fm)
	_pic.flip_h = SC.mirror_of(id, fm)
	_pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.size = Vector2(MON_PX, MON_PX)
	_pic.pivot_offset = Vector2(MON_PX * 0.5, MON_PX) # lean around the feet
	_pic.position = Vector2(-MON_PX * 0.5, -MON_PX - LIFT)
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mon.add_child(_pic)
	_tint = ShaderMaterial.new() # sell dye (s342z); always on
	_tint.shader = Shader.new()
	_tint.shader.code = SELL_SHADER
	_tint.set_shader_parameter("red", Vector3(SELL_RED.r, SELL_RED.g, SELL_RED.b))
	_pic.material = _tint
	_fx = SFX.make()
	add_child(_fx)

const ML := preload("res://scripts/ui/merge_line.gd")
const ML_PX := 4.0 # room round the picture box for the line
var _ln: ColorRect
func merge_line(k: float, lv: int) -> void: # 339zzm: the held one is lit too, as a card and as a creature
	if c3 != null:
		c3.merge_line(k, lv)
	if _pic == null or _pic.texture == null:
		return
	if _ln == null:
		_ln = ColorRect.new()
		_ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ln.position = -Vector2(ML_PX, ML_PX)
		_ln.size = _pic.size + Vector2(ML_PX, ML_PX) * 2.0
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/ui/merge_line_2d.gdshader")
		m.set_shader_parameter("tex", _pic.texture)
		m.set_shader_parameter("box", _pic.size)
		m.set_shader_parameter("mg", ML_PX)
		m.set_shader_parameter("flip", _pic.flip_h)
		var im := _pic.texture.get_image()
		if im != null:
			if im.is_compressed():
				im.decompress()
			var r := im.get_used_rect()
			var s := Vector2(im.get_size())
			m.set_shader_parameter("body", Vector4(r.position.x / s.x, r.position.y / s.y, r.size.x / s.x, r.size.y / s.y))
		_ln.material = m
		_pic.add_child(_ln)
	ML.dress(_ln.material, k, lv)

func _in_zone() -> bool:
	for z in _zones:
		var zc := z as Control
		if zc != null and zc.is_visible_in_tree() and zc.get_global_rect().has_point(zc.get_global_mouse_position()):
			return true
	return false

func _ready() -> void:
	# s342w b (owner, 7 Dec): Godot draws the drag preview at z 0 of the root canvas → the 3D shop cards (z 1–2) and the
	# sell veil (z 5) covered it. Top z = the dragged thing draws over everything on the screen.
	z_as_relative = false
	z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	c3 = CARD3D.new()
	c3.size = _cell.size
	add_child(c3)
	if _fill.is_empty():
		SHOP3D.fill_from(c3, _cell, _cn)
	else:
		c3.fill_card(_fill[0], _fill[1], _fill[2], _fill[3], _fill[4], _fill[5], _fill[6])
		if _cn != null:
			c3.match_card(_cn)
	c3.drive = true
	c3.set_live(true)
	if _fx != null: # s342za: the switch light draws over the 3D card (c3 is added after it, z 1 from fill_from)
		_fx.z_index = c3.z_index
		move_child(_fx, -1)
	_place()

func _place() -> void:
	var k := get_global_transform_with_canvas().get_scale()
	if k.x <= 0.0 or k.y <= 0.0:
		return
	var e := _ease(_t)
	c3.scale = _src_scale / k # fade only: card3d re-sizes its viewports on any screen-scale change (card3d.gd ~382) → a blank picture frame each step
	c3.position = -_grab * c3.scale
	c3.modulate.a = 1.0 - e if _young <= 0 else 0.0
	# c3 stays visible (alpha only): a hidden 3D card stops drawing → it would come back blank for a few frames
	if _mon != null:
		_mon.scale = Vector2.ONE / k * lerpf(SMALL, 1.0, e)
		_mon.modulate.a = e
		_mon.visible = e > 0.001
		_fx_place(k, e)

# s342za: switch light rect (screen px under scale 1/k) round the card + creature, burst centre on the arriving form
func _fx_place(k: Vector2, e: float) -> void:
	if _fx == null:
		return
	var col: Color = FX_COL[clampi(_lvl, 1, 3) - 1]
	_fx.visible = _fx_t < 1.0
	if not _fx.visible:
		return
	var cr := Rect2(-_grab * _src_scale, c3.size * _src_scale) # card, screen px from the pointer
	var mr := Rect2(Vector2(-MON_PX * 0.5, -MON_PX - LIFT), Vector2(MON_PX, MON_PX)) # creature at full size
	var u := cr.merge(mr).grow(MON_PX * 1.0)
	_fx.scale = Vector2.ONE / k
	_fx.position = u.position / k
	_fx.size = u.size
	var m := _fx.material as ShaderMaterial
	var cen := (mr.get_center() if _fx_dir == 1 else cr.get_center()) - u.position
	m.set_shader_parameter("col", col)
	m.set_shader_parameter("sz", u.size)
	m.set_shader_parameter("cen", cen)
	m.set_shader_parameter("card", Vector4(cr.position.x - u.position.x, cr.position.y - u.position.y, cr.size.x, cr.size.y))
	m.set_shader_parameter("card_a", 1.0 - e)
	m.set_shader_parameter("mon", Vector4(mr.position.x - u.position.x, mr.position.y - u.position.y, mr.size.x, mr.size.y))
	m.set_shader_parameter("mon_a", e)
	m.set_shader_parameter("s", MON_PX)
	m.set_shader_parameter("t", _fx_t)

func _ease(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)

func _process(dt: float) -> void:
	if c3 == null or dt <= 0.0:
		return
	_young -= 1
	if _mon != null:
		var w := force_want if force_want >= 0.0 else (0.0 if _in_zone() else 1.0)
		if w != _want: # s342za: a switch starts → its light starts
			_fx_t = 0.0
			_fx_dir = int(w)
		_want = w
		if not hold:
			_t = move_toward(_t, _want, dt / SWITCH_S)
			_fx_t = minf(_fx_t + dt / SWITCH_S, 1.0)
	if _can_sell and _pic != null:
		var now := _mon.visible and _over_dock() > 0.5
		if now != sell_now:
			sell_now = now
			if _prep != null and _prep.has_method("sell_over"):
				_prep.sell_over(now)
		_sell = move_toward(_sell, 1.0 if sell_now else 0.0, dt / SWITCH_S)
		# s342x: Godot frees this preview BEFORE the drag-end notice → prep keeps the last picture for the break-up
		_prep.set("_sell_snap", [pic_tex(), pic_flip(), pic_rect()])
		if _tint == null:
			_tint = ShaderMaterial.new()
			_tint.shader = Shader.new()
			_tint.shader.code = SELL_SHADER
			_tint.set_shader_parameter("red", Vector3(SELL_RED.r, SELL_RED.g, SELL_RED.b))
			_pic.material = _tint
		_tint.set_shader_parameter("sell", SELL_MIX * _ease(_sell))
	_place()
	if _prep != null: # 339zzl: [card form?, card top-left, creature rect, its picture, flip] in canvas px
		_prep.set("_held_snap", [_t < 0.5, c3.get_global_transform_with_canvas() * Vector2.ZERO, pic_rect(), pic_tex(), pic_flip()])
	var p := get_global_transform_with_canvas().origin
	if _last.x != INF:
		_v = _v.lerp((p - _last) / dt, 1.0 - exp(-dt * EASE))
	_last = p
	var lean := _v / FULL_SPEED
	if lean.length() > 1.0:
		lean = lean.normalized()
	c3.drive_tilt = lean * MAX_LEAN
	if _pic != null:
		_pic.rotation = deg_to_rad(lean.x * MON_LEAN_DEG)

# picture rect in canvas coords (same space for the dock and the sell effect)
func pic_rect() -> Rect2:
	if _pic == null:
		return Rect2()
	var t := _pic.get_global_transform_with_canvas()
	var a := t * Vector2.ZERO
	var b := t * _pic.size
	return Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (b - a).abs())

func pic_tex() -> Texture2D:
	return _pic.texture if _pic != null else null

func pic_flip() -> bool:
	return _pic.flip_h if _pic != null else false

# share of the picture inside the dock column (dock x-range, from the screen top down to the dock bottom)
func _over_dock() -> float:
	if _sell_zone == null or not _sell_zone.is_visible_in_tree():
		return 0.0
	var r := pic_rect()
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return 0.0
	var dt := _sell_zone.get_global_transform_with_canvas()
	var d0 := dt * Vector2.ZERO
	var d1 := dt * _sell_zone.size
	var col := Rect2(Vector2(d0.x, -100000.0), Vector2(d1.x - d0.x, d1.y + 100000.0))
	var i := col.intersection(r)
	return i.get_area() / r.get_area()
