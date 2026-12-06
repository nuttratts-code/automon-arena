extends Control
# Set 339t (owner A1 B1 C1, 5 Dec): one shop card that looks 3D under the pointer — Set 339v: moved from tools/card3d_test into the game (shop hover card).
#  · tilt toward the pointer: the side under the pointer goes away (card_tilt.gdshader, perspective)
#  · creature parallax: Card/ClipMask/Pic slides against the tilt, so it seems to stand in front of the card glass
#  · window (round 7, owner A1 "like looking through glass at a big fire behind"): the card body (+ the fire rig) is NOT
#    drawn on the tilted card; it is drawn flat in its own viewport (bg_vp) behind it, nearly still on screen, and the
#    tilted card shows it only through the ClipMask window shape (mask_vp). It is always drawn bg_zoom bigger than the
#    window (round 8, owner A1: no zoom on hover), so the window can move over it without showing an edge.
#  · smooth motion (round 7): Controls snapped to whole units made the creature jump one unit at a time — set 342b: the
#    card viewports snap again (same rounding as the still card, so chips/name land on the same pixels), and the creature
#    slides inside pixel_smooth.gdshader (`shift`) instead of moving its node; only the far layer (bg_vp) stays unsnapped
#  · live background: fire tribe = the painted flames + embers cut into pieces and rigged (fire_rig.gd): still at rest,
#    flames flow/sway/stretch + throw bits, embers rise while hovered
#  · lift: the card grows a little while hovered — off since round 8 (owner B2), slider kept
# PC = hover. Phone (touch) = only while the finger is down (press-hold / drag); `touch_test` fakes that with the mouse.
# The real scenes/shop_card.tscn is drawn into a SubViewport (sharp at any size: oversample follows the screen scale);
# this Control stays the card's flat size, so layout + hit area are the same as today. Values: owner "กลาง" start (339t).

const SHOP_CARD := preload("res://scenes/shop_card.tscn")
const SHOP_THEME := "res://data/ui_shop/shop_theme.tres"
const TILT := preload("res://scripts/ui/card3d/card_tilt.gdshader")
const SMOOTH := preload("res://scripts/ui/card3d/pixel_smooth.gdshader")
const RIG := preload("res://scripts/ui/card3d/fire_rig.gd")
const ORE := preload("res://scripts/ui/card3d/ore_rig.gd") # r13 steel = rock + ore crystals (owner GPT pick 2)
const BOLT := preload("res://scripts/ui/card3d/bolt_rig.gd") # r14 bolt = light runs along the bolts (owner C1)
const SPIRIT := preload("res://scripts/ui/card3d/spirit_rig.gd") # 339u spirit = wisps flow slowly + orbs blink (owner H1)
const WIND := preload("res://scripts/ui/card3d/wind_rig.gd") # 339u wind = colour flows along the wisps + dust (owner A1 B1 C1)
const FIEND := preload("res://scripts/ui/card3d/fiend_rig.gd") # 339u fiend = dark smoke flows up slowly + pink sparks (owner F1)
# set 339v (owner: tribe_live.json values become constants in the game; sliders stay in the test window only)
const TRIBE_LIVE := {"เพลิงเผา": [0.7, 1.0], "เหล็กกล้า": [1.55, 0.5], "สายฟ้า": [2.0, 0.25], "วายุ": [2.0, 1.0], "ภูติ": [0.85, 0.8], "อสูร": [1.65, 1.1]}
const PAD := 10.0 # room around ShopCard inside the viewport (its soft shadow reaches past the card)
const MARGIN := 0.2 # the shown rect grows this share each side, so tilted corners are not cut

@export var max_tilt_deg := 15.0 ## owner picks set 339t r9d
@export var parallax_px := 5.0
@export var bg_px := 4.0 ## the far fire slides this far against the creature (0 = fixed on screen)
@export var bg_zoom := 0.08 ## the far fire is always this share bigger than the window (room for the window to move)
@export var live_strength := 1.5
@export var live_freq := 1.0 # r14b (owner): how often the live events happen (bolt strikes, crystal glints, fire bits), all tribes
@export var lift := 0.0
@export var vp_mult := 2.0 ## set 342e TEST (owner G1): card viewports drawn at this × the screen scale, so a tilted read has more texels
@export var mix_full_tilt := 0.03 ## set 342f (owner B1+): vp_lo → vp hand-over ends by this tilt (was soft_full_tilt 0.2: a wide cross-fade of two pictures whose glyph edges differ softened the text)
@export var soft_full_tilt := 0.2 ## set 342d (owner B1): flat = creature edges sharp; the pixel_smooth edge blend grows to full by this tilt (0.2 × parallax_px = 1 unit of slide)
@export var shade := 0.5 ## round 9: frame light/shade at full tilt (0.15 = 15 %)
@export var tribe_consts := true ## 339v: strength + frequency from TRIBE_LIVE (the test window turns this off: its sliders win)
@export var touch_test := false ## PC check of the phone rule: effect only while the left button is held

var force_point := Vector2(-1, -1) # shots only (card3d_shot.gd): a fixed pointer spot instead of the mouse
var card: Control # the ShopCard instance (call card.fill(...) through fill_card)
var vp: SubViewport # the card without its body
var vp_lo: SubViewport # set 342e (owner J1): the same card at exactly the screen scale (= the still card's pixels); card_tilt mixes it with vp (vp_mult ×) by the tilt
var card_lo: Control # the second ShopCard instance, drawn in vp_lo
var bg_vp: SubViewport # the body (+ fire rig), flat, in view space
var mask_vp: SubViewport # the ClipMask window shape, in card space
var back_vp: SubViewport # the card's soft Shadow, in card space (drawn under the far fire, not over it)
var back_rect: TextureRect
var bg_body: NineFrame # copy of Card/ClipMask/Body drawn in bg_vp
var mask_rect: TextureRect
var win_vp: SubViewport # r13 (owner L1): the painted body alone, in card space = the real window; the far layer is cut by it
var win_body: NineFrame
var frame_vp: SubViewport # round 9b: the card Frame art alone, in card space = where the tilt light/shade falls
var frame_rect: TextureRect
var chip_vp: SubViewport # round 9d: the stat chip plates alone (no icon/digits), in card space = their light/shade
var _chip_src: Array = [] # the card's Plate nodes, copied into chip_vp
var _chip_dst: Array = []
var view: ColorRect
var rig: Control # fire_rig.gd / ore_rig.gd under bg_body (fire + steel cards only)
var _rig_kind := ""
var hover := 0.0
var tilt := Vector2.ZERO # normalised -1…1 (x = right side away, y = bottom away)
var original := false # shots: show the plain painted card (body back on the card, no window)
var _os := 0.0
var _pic_base := []
var _touch := false
var _down := false
var _fire := false

static func _vp(snap := true) -> SubViewport:
	var v := SubViewport.new()
	v.transparent_bg = true
	v.disable_3d = true
	v.gui_snap_controls_to_pixels = snap # set 342b: snap like the main viewport (the still card); bg_vp moves smoothly → off
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	return v

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp = _vp()
	add_child(vp)
	card = _make_card(vp)
	vp_lo = _vp()
	add_child(vp_lo)
	card_lo = _make_card(vp_lo)
	var body := card.get_node("Card/ClipMask/Body") as NineFrame
	bg_vp = _vp(false)
	add_child(bg_vp)
	bg_body = NineFrame.new()
	bg_body.margin_px = body.margin_px
	bg_body.corner_scale = body.corner_scale
	bg_body.grow_left = body.grow_left
	bg_body.grow_top = body.grow_top
	bg_body.grow_right = body.grow_right
	bg_body.grow_bottom = body.grow_bottom
	bg_body.texture_filter = body.texture_filter
	bg_vp.add_child(bg_body)
	mask_vp = _vp()
	add_child(mask_vp)
	var clip := card.get_node("Card/ClipMask") as TextureRect
	mask_rect = TextureRect.new()
	mask_rect.texture = clip.texture
	mask_rect.expand_mode = clip.expand_mode
	mask_rect.stretch_mode = clip.stretch_mode
	mask_rect.texture_filter = clip.texture_filter
	mask_vp.add_child(mask_rect)
	win_vp = _vp()
	add_child(win_vp)
	win_body = NineFrame.new()
	win_body.margin_px = body.margin_px
	win_body.corner_scale = body.corner_scale
	win_body.grow_left = body.grow_left
	win_body.grow_top = body.grow_top
	win_body.grow_right = body.grow_right
	win_body.grow_bottom = body.grow_bottom
	win_body.texture_filter = body.texture_filter
	win_vp.add_child(win_body)
	frame_vp = _vp()
	add_child(frame_vp)
	frame_rect = TextureRect.new()
	frame_vp.add_child(frame_rect)
	chip_vp = _vp()
	add_child(chip_vp)
	back_vp = _vp()
	add_child(back_vp)
	var sh := card.get_node("Card/Shadow") as TextureRect
	back_rect = sh.duplicate(0) as TextureRect
	back_rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
	back_vp.add_child(back_rect)
	view = ColorRect.new()
	view.name = "View"
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vm := ShaderMaterial.new()
	vm.shader = TILT
	view.material = vm
	add_child(view)
	resized.connect(_layout)
	_layout()

func _make_card(v: SubViewport) -> Control:
	var c := SHOP_CARD.instantiate() as Control
	if ResourceLoader.exists(SHOP_THEME):
		c.theme = load(SHOP_THEME)
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	v.add_child(c)
	var pic := c.get_node("Card/ClipMask/Pic") as CanvasItem
	var sm := ShaderMaterial.new()
	sm.shader = SMOOTH
	pic.material = sm
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return c

func fill_card(c: Dictionary, vals: Dictionary, cant: bool, owned := false, upstar := false) -> void:
	card.fill(c, vals, cant, owned, upstar)
	card_lo.fill(c, vals, cant, owned, upstar)
	var tribe := str(c.get("tribe", ""))
	var kind: String = {"เพลิงเผา": "fire", "เหล็กกล้า": "steel", "สายฟ้า": "bolt", "วายุ": "wind", "ภูติ": "spirit", "อสูร": "fiend"}.get(tribe, "") # 339t: fire, steel (r11), bolt (r14), wind + spirit (339u)
	_fire = kind != ""
	if tribe_consts and TRIBE_LIVE.has(tribe):
		live_strength = float(TRIBE_LIVE[tribe][0])
		live_freq = float(TRIBE_LIVE[tribe][1])
	var body := card.get_node("Card/ClipMask/Body") as NineFrame
	if kind != "" and kind != _rig_kind:
		if rig != null:
			rig.queue_free()
		rig = {"fire": RIG, "steel": ORE, "bolt": BOLT, "wind": WIND, "spirit": SPIRIT, "fiend": FIEND}[kind].new()
		rig.name = {"fire": "FireRig", "steel": "OreRig", "bolt": "BoltRig", "wind": "WindRig", "spirit": "SpiritRig", "fiend": "FiendRig"}[kind]
		rig.body = bg_body
		bg_body.add_child(rig)
		_rig_kind = kind
	if rig != null:
		rig.visible = _fire
	bg_body.texture = rig.base_tex if _fire and rig.base_tex != null else body.texture
	win_body.texture = body.texture
	_copy_chips()
	_apply_original()

# set 339v: copy the shop cell card's Card box (anchors, offsets, size, scale: prep._fit_card shrinks it in a narrow dock)
func match_card(src: Control) -> void:
	var s := src.get_node_or_null("Card") as Control
	if s == null:
		return
	for k: Control in [card, card_lo]:
		_match_box(s, k.get_node("Card") as Control)

func _match_box(s: Control, d: Control) -> void:
	d.set_anchors_preset(Control.PRESET_TOP_LEFT if s.anchor_right == 0.0 else Control.PRESET_FULL_RECT)
	d.offset_left = s.offset_left
	d.offset_top = s.offset_top
	d.offset_right = s.offset_right
	d.offset_bottom = s.offset_bottom
	if s.anchor_right == 0.0:
		d.size = s.size
	d.scale = s.scale

# set 339v: viewports render only while this card is in use (the shop keeps a hidden spare)
func set_live(on: bool) -> void:
	var m := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	for v: SubViewport in [vp, vp_lo, bg_vp, mask_vp, back_vp, frame_vp, chip_vp, win_vp]:
		v.render_target_update_mode = m
	process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED # the rig under bg_body stops too
	if not on:
		hover = 0.0
		tilt = Vector2.ZERO
		_down = false

# round 9d: copy the card's chip plates into chip_vp (the shader lights them; icons + digits stay as they are, owner M1)
func _copy_chips() -> void:
	for d in _chip_dst:
		(d as Node).queue_free()
	_chip_src.clear()
	_chip_dst.clear()
	for n in card.get_node("Card/Chips").find_children("Plate", "", true, false):
		var dup := (n as Control).duplicate() as Control # default flags: keeps the PX_PLATE script (0 drops it = draws nothing)
		dup.set_anchors_preset(Control.PRESET_TOP_LEFT)
		chip_vp.add_child(dup)
		_chip_src.append(n)
		_chip_dst.append(dup)

func _apply_original() -> void:
	for k: Control in [card, card_lo]:
		_apply_original_to(k)
	(view.material as ShaderMaterial).set_shader_parameter("use_bg", not original)

func _apply_original_to(k: Control) -> void:
	(k.get_node("Card/ClipMask/Body") as CanvasItem).visible = original
	(k.get_node("Card/Shadow") as CanvasItem).visible = original
	# Godot's clip-children group fills the whole mask opaque black wherever the body is missing (checked: base px
	# (0,0,0,1), without Pic (0,0,0,0)) → in window mode the mask is applied in card_tilt.gdshader instead, and the
	# ClipMask itself is not drawn
	var clip := k.get_node("Card/ClipMask") as CanvasItem
	clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY if original else CanvasItem.CLIP_CHILDREN_DISABLED
	clip.self_modulate.a = 1.0 if original else 0.0
	(k.get_node("Card/ClipMask/Pic").material as ShaderMaterial).set_shader_parameter("use_win", not original) # r13c

func set_original(on: bool) -> void:
	original = on
	_apply_original()

func _layout() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	for k: Control in [card, card_lo]:
		k.position = Vector2(PAD, PAD)
		k.size = size
	var plane := size + Vector2(PAD, PAD) * 2.0
	var shown := plane * (1.0 + MARGIN * 2.0)
	view.size = shown
	view.position = (size - shown) * 0.5
	view.pivot_offset = shown * 0.5
	var pic := card.get_node("Card/ClipMask/Pic") as Control
	_pic_base = [pic.offset_left, pic.offset_top, pic.offset_right, pic.offset_bottom]
	var m := view.material as ShaderMaterial
	m.set_shader_parameter("rect_size", shown)
	m.set_shader_parameter("card_size", plane)
	m.set_shader_parameter("card_tex", vp.get_texture())
	m.set_shader_parameter("card_lo_tex", vp_lo.get_texture())
	m.set_shader_parameter("bg_tex", bg_vp.get_texture())
	m.set_shader_parameter("mask_tex", mask_vp.get_texture())
	m.set_shader_parameter("back_tex", back_vp.get_texture())
	m.set_shader_parameter("frame_tex", frame_vp.get_texture())
	m.set_shader_parameter("win_tex", win_vp.get_texture())
	for k: Control in [card, card_lo]:
		(k.get_node("Card/ClipMask/Pic").material as ShaderMaterial).set_shader_parameter("win_tex", win_vp.get_texture())
	m.set_shader_parameter("chip_tex", chip_vp.get_texture())
	_os = 0.0 # re-pick the oversample next frame

func _oversample() -> void:
	var k := get_global_transform_with_canvas().get_scale().x * get_viewport().get_final_transform().get_scale().x
	# set 342 (owner G1): exactly the screen scale (was ceil(k × 1.25)), so the flat 3D card draws its name / price / stat
	# digits with the same font size as the still card; fonts are rasterised at o× too (oversampling_override —
	# canvas_transform alone left them blurry), and each viewport's scale is its pixel size / the plane (whole texels)
	var o := clampf(k * (1.0 + maxf(lift, 0.0)) * maxf(vp_mult, 1.0), 1.0, 16.0)
	if is_equal_approx(o, _os):
		return
	_os = o
	var plane := size + Vector2(PAD, PAD) * 2.0
	var shown := plane * (1.0 + MARGIN * 2.0)
	var ps := Vector2i(roundi(plane.x * o), roundi(plane.y * o))
	var ct := Transform2D(0.0, Vector2(ps) / plane, 0.0, Vector2.ZERO)
	for v: SubViewport in [vp, mask_vp, back_vp, frame_vp, chip_vp, win_vp]:
		v.size = ps
		v.canvas_transform = ct
		v.oversampling_override = o
	var ol := o / maxf(vp_mult, 1.0) # set 342e: vp_lo = the screen scale, like the still card
	var pl := Vector2i(roundi(plane.x * ol), roundi(plane.y * ol))
	vp_lo.size = pl
	vp_lo.canvas_transform = Transform2D(0.0, Vector2(pl) / plane, 0.0, Vector2.ZERO)
	vp_lo.oversampling_override = ol
	var bs := Vector2i(roundi(shown.x * o), roundi(shown.y * o))
	bg_vp.size = bs
	bg_vp.canvas_transform = Transform2D(0.0, Vector2(bs) / shown, 0.0, Vector2.ZERO)

# set 342b: where a card node is drawn in the snapping card viewport — each Control's local origin rounded
# (floor(x + 0.5)) down the chain, like Godot does (get_global_rect() is the unrounded spot)
func _snap_pos(n: Control) -> Vector2:
	var chain: Array = []
	var x: Node = n
	while x != null and x != vp:
		chain.push_front(x)
		x = x.get_parent()
	var t := Transform2D.IDENTITY
	for c in chain:
		if c is Control:
			var l := (c as Control).get_transform()
			l.origin = (l.origin + Vector2(0.5, 0.5)).floor()
			t = t * l
	return t.origin

# set 342c: the canvas transform a CanvasItem is really drawn with in this (main) viewport — Control local origins
# rounded (floor(x + 0.5)) up the whole chain when the viewport snaps, then the CanvasLayer's or the viewport's canvas transform
func _drawn_xform(n: CanvasItem) -> Transform2D:
	var snap := get_viewport().gui_snap_controls_to_pixels
	var t := Transform2D.IDENTITY
	var x: Node = n
	while x is CanvasItem:
		var l := (x as CanvasItem).get_transform()
		if snap and x is Control:
			l.origin = (l.origin + Vector2(0.5, 0.5)).floor()
		t = l * t
		if (x as CanvasItem).top_level:
			break
		x = x.get_parent()
	if x is CanvasLayer:
		return (x as CanvasLayer).get_final_transform() * t
	return get_viewport().get_canvas_transform() * t

# the far layer: the body's rect from the card, moved into view space, grown while hovered, slid against the creature
func _place_layers() -> void:
	var body := card.get_node("Card/ClipMask/Body") as Control
	var clip := card.get_node("Card/ClipMask") as Control
	mask_rect.position = _snap_pos(clip)
	mask_rect.size = clip.size
	var br := Rect2(_snap_pos(body), body.get_global_rect().size)
	win_body.position = br.position
	win_body.size = br.size
	var fr := card.get_node("Card/Frame") as TextureRect
	frame_rect.texture = fr.texture
	frame_rect.expand_mode = fr.expand_mode
	frame_rect.stretch_mode = fr.stretch_mode
	frame_rect.texture_filter = fr.texture_filter
	frame_rect.position = _snap_pos(fr)
	frame_rect.size = fr.size
	for i in _chip_src.size():
		var src := _chip_src[i] as Control
		var dst := _chip_dst[i] as Control
		if is_instance_valid(src):
			dst.position = _snap_pos(src)
			dst.size = src.size
	var sh := card.get_node("Card/Shadow") as Control
	back_rect.position = _snap_pos(sh)
	back_rect.size = sh.size
	var plane := size + Vector2(PAD, PAD) * 2.0
	var shown := plane * (1.0 + MARGIN * 2.0)
	var r := br
	# set 342 (owner D1): the extra size is only needed while the card is tilted, so it follows the tilt — flat = the
	# still card's exact size, and the hand-back to the still card no longer shrinks the far layer in one frame
	var z := 1.0 + bg_zoom * clampf(maxf(absf(tilt.x), absf(tilt.y)), 0.0, 1.0)
	var centre := r.get_center() + (shown - plane) * 0.5 + tilt * bg_px
	bg_body.size = r.size
	bg_body.pivot_offset = r.size * 0.5
	bg_body.scale = Vector2(z, z)
	bg_body.position = centre - r.size * 0.5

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
	m.set_shader_parameter("max_rot", rad)
	m.set_shader_parameter("shade", shade)
	m.set_shader_parameter("fade", modulate.a) # set 342: shop_card3d.gd sets modulate.a; the tilt shader writes COLOR itself
	view.scale = Vector2.ONE * (1.0 + lift * hover)
	# set 342b: the viewport snaps each Control's local origin to whole UI units (floor(x + 0.5), gui_snap_controls_to_pixels);
	# View sits at a fractional spot (e.g. -32.4 → -32), which drew the whole 3D card ~0.4 unit (~0.75 screen px) off the
	# still card → the shader samples back by that shift
	var vo := view.get_transform().origin
	var ss := ((vo + Vector2(0.5, 0.5)).floor() - vo) if get_viewport().gui_snap_controls_to_pixels else Vector2.ZERO
	# set 342c (owner B1): the canvas scale (1600/854 = 1.87) puts the card plane's top-left between screen pixels
	# (x 496.49: every Control origin up the chain is rounded too, the shop cell 275.21 → 275), so the linear read mixed
	# every texel with its neighbour (~20 % softer than the still card). Now the card viewports draw with that same
	# fraction as their origin (so each part rounds onto the same pixels as the still card) and the plane is drawn from
	# the whole pixel below it: flat, each screen pixel reads exactly one texel centre; tilted stays smooth.
	var sx := get_viewport().get_final_transform() * _drawn_xform(view)
	var tl := sx * ((view.size - (size + Vector2(PAD, PAD) * 2.0)) * 0.5 - ss)
	var k := sx.get_scale()
	var fr := Vector2.ZERO
	if k.x > 0.0 and k.y > 0.0:
		fr = tl - tl.floor()
		ss += fr / k
	var vfr := fr * maxf(vp_mult, 1.0) # set 342e TEST: the screen fraction in card-viewport pixels
	for v: SubViewport in [vp, mask_vp, back_vp, frame_vp, chip_vp, win_vp]:
		var ct := v.canvas_transform
		if not ct.origin.is_equal_approx(vfr):
			ct.origin = vfr
			v.canvas_transform = ct
	var lt := vp_lo.canvas_transform
	if not lt.origin.is_equal_approx(fr):
		lt.origin = fr
		vp_lo.canvas_transform = lt
	m.set_shader_parameter("snap_shift", ss)
	var tn := clampf(maxf(absf(tilt.x), absf(tilt.y)) / maxf(soft_full_tilt, 1e-3), 0.0, 1.0)
	m.set_shader_parameter("hi_mix", clampf(maxf(absf(tilt.x), absf(tilt.y)) / maxf(mix_full_tilt, 1e-3), 0.0, 1.0)) # set 342e (owner J1): flat = vp_lo (the still card's pixels), tilted = the sharper vp
	if _pic_base.size() == 4:
		var d := -tilt * parallax_px
		for kc: Control in [card, card_lo]:
			var pic := kc.get_node("Card/ClipMask/Pic") as Control
			# set 342b: the node stays put (the snapping viewport would move it in whole units); the shader slides the drawing
			(pic.material as ShaderMaterial).set_shader_parameter("shift", Vector2(-d.x if bool(pic.get("flip_h")) else d.x, d.y))
			(pic.material as ShaderMaterial).set_shader_parameter("soft", tn)
	_place_layers()
	if _fire and rig != null:
		rig.amount = hover * live_strength
		rig.set("freq", live_freq)
