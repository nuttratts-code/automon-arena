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
@export var parallax_px := 5.0 # s342l: N1 (0.0) tried and reverted by the owner (P1, 6 Dec)
@export var bg_px := 4.0 ## the far fire slides this far against the creature (0 = fixed on screen)
@export var bg_zoom := 0.08 ## the far fire is always this share bigger than the window (room for the window to move)
@export var live_strength := 1.5
@export var live_freq := 1.0 # r14b (owner): how often the live events happen (bolt strikes, crystal glints, fire bits), all tribes
@export var lift := 0.0 ## s342k (owner C1, 6 Dec): scale off — the 4 % grow made the name hop 2 px and back (frames F07/F12); rise only
@export var lift_px := 5.0 ## s342h sample: the card rises this many UI units on hover
@export var drop_alpha := 0.55 ## s342h: extra flat drop shadow under the lifted card (0 = off)
@export var drop_down := 0.6 ## s342h: drop shadow offset down = lift_px × this
@export var drop_grow := 1.0 ## s342h: drop shadow grows this × lift_px each side (softer, longer)
var drop_clip_y := -1.0 # s339u-detail r4r cont. 4 (owner A1): screen-px row where the drop shadow stops (shop cards: the
# shop frame's gold line top, set by shop_card3d.gd each frame) · < 0 = no cut (bench hand / drag card: no frame there)
static var _drop_clip_sh: Shader
@export var shake_mode := 5 ## 5 (s342m owner "make several") = the static shake_pick list, key U cycles · s342h: 0 none · 1 soft sway while hovered · 2 short settle wobble after the lift · 3 (s342m B1, owner: jerky) whole-pixel bob · 4 (s342m owner C1) light 3D tilt wobble while hovered
@export var wob_deg := 1.2 ## s342m C1: wobble size in degrees of 3D tilt (max_tilt_deg = 15)
@export var wob_hz := 3.0 ## s342m D1: wobble speed, cycles per second
@export var lift_in_s := 0.18 ## s342m owner A1 (was 0.3): seconds to lift on hover
@export var lift_out_s := 0.25 ## s342m owner A1 (was 0.45): seconds to drop on leave
@export var bob_px := 1.0 ## s342m owner B1: bob size in SCREEN pixels (rounded to whole pixels, so the art stays sharp)
@export var shake_deg := 0.5
@export var shake_px := 0.5
var _st := 0.0
var _kick := 0.0
var _prev_on := false
var _on_t := -9.0 # s342m: _st when the pointer came onto the card (jiggle / overshoot clock)
var _tv := Vector2.ZERO
var _deal_t := -99.0 # s342m (owner G1): _st when the deal swing starts
const SWAY_DEG := 6.0 # s342n (owner A1 B1 C2 D1): a duplicate / up-star shop card sways all the time in 3D, ~6°, stops while hovered
const SWAY_HZ := 0.5 # slow left-right (rot_y) + 0.3× up-down at 0.37× speed
var _sway_on := false # fill_card: owned or upstar
const GLOW_DUP := [Color(1.0, 0.80, 0.42), 1.1] # s342o (owner B2): duplicate = pale gold, softer
const GLOW_UP := [Color(1.0, 0.70, 0.16), 1.5] # up-star = bright gold
const GLOW_R := 3.0 # halo radius, UI units (owner C1 thin)
const MLINE := preload("res://scripts/ui/merge_line.gd")
var _ml := 0.0
var _glow_kind := 0 # 0 none · 1 duplicate · 2 up-star (fill_card)
var _glow := 0.0 # eases in/out 0.3 s
var _sway := 0.0 # 0…1, eases in/out over ~0.3 s (no snap when a card becomes / stops being a duplicate)
const DEAL_T := 0.4 # R8f M1 (was 0.5) · s342m: deal motion length, seconds (R8e K1: jump 0.28 s + bounce 0.17 s)
const PICK_H := 8.0 # r4m (owner A3): the card whose detail panel is open stands this many UI units up (= deal jump height)
const PICK_IN := 0.2 # r4m A3: seconds to pop up (ease-out-back = a little past, then back); down = lift_out_s
var pick_on := false # r4m: set by shop_card3d.gd from the cell's picked flag
var _pk := 0.0
const DEAL_H := 8.0 # s342m R8e (owner L1): jump height, UI units (hover lift = lift_px 5)
const DEAL_H2 := 1.5 # s342m R8e (owner K1): small second bounce, UI units

func _deal_h() -> float: # s342m R8e (owner K1): hop + small bounce, parabolas, height in UI units
	var t := _st - _deal_t
	if t < 0.0 or t >= 0.35: # R8f (owner M1): hop 0.20 s (peak at 0.10) + bounce 0.15 s (was 0.28 + 0.17)
		return 0.0
	if t < 0.20:
		var u := t / 0.20
		return DEAL_H * 4.0 * u * (1.0 - u)
	var v := (t - 0.20) / 0.15
	return DEAL_H2 * 4.0 * v * (1.0 - v) # s342m E5: tilt spring speed
static var shake_pick := 0 ## s342m TEST: index into SHAKE_NAMES; key U cycles (shop_card3d.gd)
const SHAKE_NAMES := ["E1 jiggle + slow breath", "E2 jiggle only", "E3 slow breath only", "E4 lift overshoot (springy rise)", "E5 jelly tilt (springy follow)", "E6 still (no motion)"]
var drop: TextureRect
var drop_hold: Node2D # s342i ②: Node2D positions are not snapped to whole UI units (Controls are) → the drop shadow moves smoothly
var _vfr_hold := Vector2(-9, -9) # s342i ①: card-viewport pixel fraction kept while the card is lifted / moving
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
var frame_star: Label # s342p f (owner A1): copy of Card/UpStar in frame_vp → the stars get the frame tilt light, nothing else does
var chip_vp: SubViewport # round 9d: the stat chip plates alone (no icon/digits), in card space = their light/shade
var _chip_src: Array = [] # the card's Plate nodes, copied into chip_vp
var _chip_dst: Array = []
var view: ColorRect
var rig: Control # fire_rig.gd / ore_rig.gd under bg_body (fire + steel cards only)
var _rig_kind := ""
var hover := 0.0
var drive := false # s342r ② (owner A1): drag_card.gd holds this card up and sets the tilt itself (drive_tilt), the pointer spot is ignored
var drive_tilt := Vector2.ZERO
var live_hold := 0.0 # s339u-detail r4r 5c (owner E1 D1): 1 = the tribe background lives as on a hovered card, no tilt (detail-panel card)
var _live := 0.0
var allow := true # s342j B1: shop_card3d.gd says whether this card may react (a popup over the shop = false)
var _hm := 0.0 # s342j: 2x picture share; 1 while lifted/tilted, eases to 0 only once the card is down and flat
static var all_lo := true ## s342l TEST (owner M2): the whole card reads the 1x picture; key Y toggles (off = J1 chips only)
static var chip_lo := true ## s342l TEST (owner J1): chips in the 2x picture read the 1x picture; key Y toggles
static var one_step := true ## s342i TEST (owner A1 B1): leave = 2x picture straight to the still card, lift done before the fade; key T toggles (old = false)
const LIFT_FADE := 0.27 # = shop_card3d.FADE
var tilt := Vector2.ZERO # normalised -1…1 (x = right side away, y = bottom away)
var original := false # shots: show the plain painted card (body back on the card, no window)
var _os := 0.0
var _ks := Vector2.ZERO # s342zn: the screen scale per axis vp_lo was last sized for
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
	frame_star = (card.get_node("Card/UpStar") as Label).duplicate() as Label
	frame_vp.add_child(frame_star)
	chip_vp = _vp(false) # s342zm: plate copies sit on _snap_pos exactly (chips are on whole px via Node2D holders, not whole units)
	add_child(chip_vp)
	back_vp = _vp()
	add_child(back_vp)
	var sh := card.get_node("Card/Shadow") as TextureRect
	back_rect = sh.duplicate(0) as TextureRect
	back_rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
	back_vp.add_child(back_rect)
	drop = (card.get_node("Card/Shadow") as TextureRect).duplicate(0) as TextureRect
	drop.set_anchors_preset(Control.PRESET_TOP_LEFT)
	drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop.visible = true
	if _drop_clip_sh == null: # s339u4r4: window-pixel cut (FRAGCOORD = window px) — exact on any screen size, no Control snapping
		_drop_clip_sh = Shader.new()
		_drop_clip_sh.code = "shader_type canvas_item;
uniform float clip_y = 1.0e9;
void fragment() {
	COLOR = texture(TEXTURE, UV) * COLOR;
	if (FRAGCOORD.y > clip_y) {
		COLOR.a = 0.0;
	}
}
"
	var dm := ShaderMaterial.new()
	dm.shader = _drop_clip_sh
	drop.material = dm
	drop_hold = Node2D.new()
	add_child(drop_hold)
	drop_hold.add_child(drop)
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

# s342k G1 (owner, 6 Dec): the 2x picture (vp) and the 1x one (vp_lo) laid the name out at different raster sizes, so
# hinting + whole-pixel glyph positions (subpixel AUTO = off above ~20 raster px) put the letters up to 2 px apart = "two
# different pictures" on hover/leave. Card text uses unhinted copies with quarter-pixel positions, so both lay out alike.
static var _uh := {}
static func _unhinted(f: Font) -> Font:
	var id := f.get_instance_id()
	if f is FontVariation: # the shop theme wraps the .ttf in a FontVariation (tnum) → copy it onto an unhinted base
		if not _uh.has(id):
			var v := (f as FontVariation).duplicate() as FontVariation
			if v.base_font != null:
				v.base_font = _unhinted(v.base_font)
			v.fallbacks = v.fallbacks.map(func(x: Font) -> Font: return _unhinted(x))
			_uh[id] = v
			_uh[v.get_instance_id()] = v
		return _uh[id]
	if not (f is FontFile):
		return f
	if not _uh.has(id):
		var d := (f as FontFile).duplicate() as FontFile
		d.hinting = TextServer.HINTING_NONE
		d.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
		d.fallbacks = d.fallbacks.map(func(x: Font) -> Font: return _unhinted(x))
		_uh[id] = d
		_uh[d.get_instance_id()] = d
	return _uh[id]

func _unhint(n: Node) -> void:
	if n is Label or n is RichTextLabel or n is Button or n is LineEdit:
		var c := n as Control
		var key := "normal_font" if n is RichTextLabel else "font"
		var f := c.get_theme_font(key)
		if f != null:
			var u := _unhinted(f)
			if u != f:
				c.add_theme_font_override(key, u)
	for k in n.get_children():
		_unhint(k)

func fill_card(c: Dictionary, vals: Dictionary, cant: bool, owned := false, upstar := false, up_lv := 2, stars := false, locked := false, pick := false, sil := false) -> void:
	card.fill(c, vals, cant, owned, upstar, up_lv, stars, locked, pick, sil) # s339r D1: the 3D card shows M3 too
	# s339s (owner G1): measured — the locked 3D card's chips already match the dim still card (no change needed)
	_sway_on = owned or upstar # s342n
	_glow_kind = 2 if upstar else (1 if owned else 0) # s342o
	card_lo.fill(c, vals, cant, owned, upstar, up_lv, stars, locked, pick, sil)
	_unhint(card)
	_unhint(card_lo)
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
func merge_line(k: float, lv: int) -> void: # 339zzm: the running line round the card (card_tilt.gdshader, tilts with it); 0 = off
	if view != null and not (k <= 0.0 and _ml <= 0.0):
		_ml = k
		MLINE.dress(view.material, k, lv, "ml_")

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
	_ks = Vector2.ZERO

func _oversample() -> void:
	var kv := get_global_transform_with_canvas().get_scale() * get_viewport().get_final_transform().get_scale() # s342zn: per axis (1600×900: x 1.87354, y 1.875)
	var k := kv.x
	# set 342 (owner G1): exactly the screen scale (was ceil(k × 1.25)), so the flat 3D card draws its name / price / stat
	# digits with the same font size as the still card; fonts are rasterised at o× too (oversampling_override —
	# canvas_transform alone left them blurry), and each viewport's scale is its pixel size / the plane (whole texels)
	var o := clampf(k * (1.0 + maxf(lift, 0.0)) * maxf(vp_mult, 1.0), 1.0, 16.0)
	if is_equal_approx(o, _os) and kv.is_equal_approx(_ks):
		return
	_os = o
	_ks = kv
	var plane := size + Vector2(PAD, PAD) * 2.0
	var shown := plane * (1.0 + MARGIN * 2.0)
	var ps := Vector2i(roundi(plane.x * o), roundi(plane.y * o))
	var ct := Transform2D(0.0, Vector2(ps) / plane, 0.0, Vector2.ZERO)
	for v: SubViewport in [vp, mask_vp, back_vp, frame_vp, chip_vp, win_vp]:
		v.size = ps
		v.canvas_transform = ct
		v.oversampling_override = o
	var ol := k # s342j B1: vp_lo = exactly the screen scale (no lift share), so the resting card = the still card's pixels
	# s342zn (owner C, 8 Dec): canvas scale = the screen scale per axis exactly, 1 texel = 1 screen px (was round(plane × k) / plane
	# = 0.998–1.0015 px per texel: the flat read drifted up to 0.43 texel off the texel centres across the card → soft);
	# + 1 spare texel for the fraction shift (_process puts the origin at fr < 1); the shader reads cuv × lo_uv
	var pl := Vector2i(ceili(plane.x * kv.x) + 1, ceili(plane.y * kv.y) + 1)
	vp_lo.size = pl
	vp_lo.canvas_transform = Transform2D(0.0, kv, 0.0, Vector2.ZERO)
	vp_lo.oversampling_override = ol
	(view.material as ShaderMaterial).set_shader_parameter("lo_uv", plane * kv / Vector2(pl))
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
		elif c is Node2D: # s342zm: the chips' Node2D holders (shop_card.px_snap) are not rounded
			t = t * (c as Node2D).get_transform()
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
# s342h: smooth noise -1..1 (two sines at unrelated rates, no hard steps)
func _nz(t: float, sd: float) -> float:
	return 0.62 * sin(t + sd) + 0.38 * sin(t * 2.37 + sd * 1.7)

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
	var up := card.get_node("Card/UpStar") as Label # s342p f: stars follow the card's own (text, colour, shown)
	frame_star.visible = false # s342q (owner C1): stars no longer take the frame tilt light (own shine instead)
	frame_star.text = up.text
	frame_star.add_theme_color_override("font_color", up.get_theme_color("font_color"))
	frame_star.position = _snap_pos(up)
	frame_star.size = up.size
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

# s342o b (owner A1): the glow sits around the CREATURE — one ColorRect per card copy behind Card/ClipMask, over the Pic's picture rect, grown past it
const CGLOW := preload("res://scripts/ui/card3d/creature_glow.gdshader")
func _glow_set(amt: float, col: Color, core: float, white: float) -> void:
	for kc: Control in [card, card_lo]:
		var pic := kc.get_node_or_null("Card/ClipMask/Pic") as Control
		if pic == null:
			continue
		var cardn := kc.get_node("Card") as Control
		var clip := kc.get_node("Card/ClipMask") as Control
		var g := cardn.get_node_or_null("PicGlow") as ColorRect
		if g == null:
			if amt <= 0.0:
				continue
			g = ColorRect.new()
			g.name = "PicGlow"
			g.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sm := ShaderMaterial.new()
			sm.shader = CGLOW
			g.material = sm
			cardn.add_child(g) # behind ClipMask (its clip_children drops alpha-0 light): shows only where the window is see-through
			cardn.move_child(g, clip.get_index())
		g.visible = amt > 0.0
		if not g.visible:
			continue
		var pr: Rect2 = pic.call("pic_rect")
		var mg := GLOW_R * 1.6
		g.global_position = pic.global_position + pr.position - Vector2(mg, mg)
		g.size = pr.size + Vector2(mg, mg) * 2.0
		var gm := g.material as ShaderMaterial
		gm.set_shader_parameter("pic_tex", pic.get("texture"))
		gm.set_shader_parameter("pic_pos", Vector2(mg, mg))
		gm.set_shader_parameter("pic_size", pr.size)
		gm.set_shader_parameter("rect_size", g.size)
		gm.set_shader_parameter("flip", bool(pic.get("flip_h")))
		var shv: Variant = (pic.material as ShaderMaterial).get_shader_parameter("shift") if pic.material is ShaderMaterial else null
		var sh: Vector2 = shv if shv is Vector2 else Vector2.ZERO # s342r: not set yet on a card's first frame (bench glow)
		gm.set_shader_parameter("shift", Vector2(-sh.x if bool(pic.get("flip_h")) else sh.x, sh.y)) # Pic's shift is in its flipped space
		gm.set_shader_parameter("glow_amt", amt)
		gm.set_shader_parameter("glow_col", Vector3(col.r, col.g, col.b))
		gm.set_shader_parameter("glow_core", core)
		gm.set_shader_parameter("glow_white", white)
		gm.set_shader_parameter("glow_r", GLOW_R)

# s342j B1: true when nothing moves any more (shop_card3d.gd freezes the viewports then; the last picture stays shown)
func deal(delay: float) -> void: # s342m (owner G1): swing in place in 3D when the shop deals this card
	_deal_t = _st + delay

func settled() -> bool:
	return (_st - _deal_t) > DEAL_T and _sway <= 0.0 and not _sway_on and _glow <= 0.0 and _glow_kind == 0 and hover <= 0.0 and ((_pk <= 0.0 and not pick_on) or (_pk >= 1.0 and pick_on)) and tilt.length() < 0.0005 and _hm <= 0.0 and (not _fire or rig == null or (hover <= 0.0 and _live <= 0.0))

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
	var on := allow and Rect2(Vector2.ZERO, size).has_point(mp) and (_down if (_touch or touch_test) else true)
	if drive:
		on = true
	hover = move_toward(hover, 1.0 if on else 0.0, dt / (lift_in_s if on else lift_out_s))
	var want := Vector2.ZERO
	if on:
		want = ((mp / size) - Vector2(0.5, 0.5)) * 2.0
		want = want.clamp(Vector2(-1, -1), Vector2(1, 1))
	if drive:
		want = drive_tilt.clamp(Vector2(-1, -1), Vector2(1, 1))
	if on and not _prev_on:
		_on_t = _st
	var sp := shake_pick if shake_mode == 5 else -1
	if sp == 4: # s342m E5: under-damped spring = the card overshoots the pointer a little and settles
		_tv += (want - tilt) * 260.0 * dt
		_tv *= exp(-11.0 * dt)
		tilt += _tv * dt
	else:
		_tv = Vector2.ZERO
		tilt = tilt.lerp(want, 1.0 - exp(-dt * 12.0))
	if not on and tilt.length() < 0.0005 and _tv.length() < 0.01:
		tilt = Vector2.ZERO # s342j: end exactly flat, so the hand-back to vp_lo can finish
	var rad := deg_to_rad(max_tilt_deg)
	var m := view.material as ShaderMaterial
	var tw := tilt
	var djt := _st - _deal_t
	if false and djt >= 0.0 and djt < DEAL_T: # s342m G1 swing — replaced by the jump (R8e, owner); kept off for the port note: damped 3D pendulum, 4° → 0 (τ 0.22 s, 1.8 Hz), mostly left-right
		var da := 4.0 * exp(-djt / 0.22) * sin(TAU * 1.8 * djt) / maxf(max_tilt_deg, 0.001)
		tw += Vector2(da, 0.3 * da)
	var hs_sw := hover * hover * (3.0 - 2.0 * hover)
	_sway = move_toward(_sway, 1.0 if _sway_on else 0.0, dt / 0.3)
	if _sway > 0.0 and SWAY_DEG > 0.0: # s342n: duplicate / up-star sway, fades out as the card lifts (D1: hover = E1 only)
		var ph := float(get_instance_id() % 97) * 0.37 # own phase per card, not all in step
		var sw := TAU * SWAY_HZ * _st + ph
		tw += Vector2(sin(sw), 0.3 * sin(sw * 0.37 + 1.1)) * (SWAY_DEG / maxf(max_tilt_deg, 0.001)) * _sway * (1.0 - hs_sw)
	# s342o (owner A3 B2 C1 D1): glowing edge, always on (also while hovered); standard glow recipe = smooth noise of
	# 3 slow sines (speed 1 : 1.618 : 2.718, own phases per card) -> smoothstep -> 55-100 %, never dark
	_glow = move_toward(_glow, 1.0 if _glow_kind > 0 else 0.0, dt / 0.3)
	if _glow > 0.0:
		var gp := float(get_instance_id() % 89) * 0.71
		var gs := 1.1 * _st
		var nz := (sin(gs + gp) + sin(gs * 1.618 + gp * 1.7) + sin(gs * 2.718 + gp * 2.3)) / 3.0
		var nb := smoothstep(-0.7, 0.7, nz)
		var gk: Array = GLOW_UP if _glow_kind == 2 else GLOW_DUP
		_glow_set(_glow * float(gk[1]) * (0.55 + 0.45 * nb), gk[0], 1.0 + 0.08 * nb, 0.3 * nb) # white 30 % (recipe 60 % read grey-white on a thin edge)
	else:
		_glow_set(0.0, Color.WHITE, 1.0, 0.0)
	if sp >= 0:
		# s342m sample list (all through the 3D tilt = smooth, art read the same way as the hover tilt)
		var hs5 := hover * hover * (3.0 - 2.0 * hover)
		var inv := 1.0 / maxf(max_tilt_deg, 0.001)
		var jt := _st - _on_t
		if (sp == 0 or sp == 1) and on and jt < 0.6: # jiggle: 2.2° damped 7 Hz shake right when the card lifts
			var a := 2.2 * exp(-jt / 0.13) * sin(TAU * 7.0 * jt)
			tw += Vector2(a, -0.45 * a) * inv
		if sp == 0 or sp == 2: # slow breath: ~1° at 0.4 Hz (+ 0.6° at 0.29 Hz on the other axis), fades in with the lift
			tw += Vector2(sin(TAU * 0.4 * _st), 0.6 * sin(TAU * 0.29 * _st + 1.3)) * 1.0 * inv * hs5
	elif shake_mode == 4 and wob_deg > 0.0:
		# s342m (owner C1 D1): light 3D wobble while hovered — added to the tilt the shader draws (tilt itself untouched,
		# so the leave/hand-back logic is the same); two near-3 Hz sines so it does not look like a loop; fades in with the lift
		var hs := hover * hover * (3.0 - 2.0 * hover)
		var w := TAU * wob_hz * _st
		tw += Vector2(sin(w), 0.7 * sin(w * 0.77 + 1.3)) * (wob_deg / maxf(max_tilt_deg, 0.001)) * hs
	m.set_shader_parameter("rot_y", tw.x * rad)
	m.set_shader_parameter("rot_x", tw.y * rad)
	m.set_shader_parameter("max_rot", rad)
	m.set_shader_parameter("shade", shade)
	m.set_shader_parameter("fade", modulate.a) # set 342: shop_card3d.gd sets modulate.a; the tilt shader writes COLOR itself
	var e := hover * hover * (3.0 - 2.0 * hover)
	if sp == 3 and on: # s342m E4: ease-out-back on the way up = the card rises ~10 % past its height and settles
		var h1 := hover - 1.0
		e = 1.0 + 2.70158 * h1 * h1 * h1 + 1.70158 * h1 * h1
	# s342j C1 (owner): the lift moves in whole screen pixels — e is cut into N steps (N = lift height in screen px), and the
	# offset is set so the name row lands on a whole pixel at every step (s342j frames: sub-pixel steps made the text
	# alternate sharp/soft every frame = the "text sways" look)
	var kpx := get_global_transform_with_canvas().get_scale().y * get_viewport().get_final_transform().get_scale().y
	var steps := maxf(roundf(lift_px * kpx), 1.0)
	e = roundf(e * steps) / steps
	_pk = move_toward(_pk, 1.0 if pick_on else 0.0, dt / (PICK_IN if pick_on else lift_out_s))
	if _pk > 0.0: # r4m A3: picked pop, whole screen px; the higher of hover lift and pick wins (no 5 + 8)
		var p1 := _pk - 1.0
		var pe := (1.0 + 2.70158 * p1 * p1 * p1 + 1.70158 * p1 * p1) if pick_on else _pk * _pk * (3.0 - 2.0 * _pk)
		var hp := PICK_H * pe
		if kpx > 0.0:
			hp = roundf(hp * kpx) / kpx
		e = maxf(e, hp / maxf(lift_px, 0.001))
	view.scale = Vector2.ONE * (1.0 + lift * e)
	_st += dt
	if on and not _prev_on:
		_kick = 1.0
	_prev_on = on
	_kick = maxf(_kick - dt / 0.45, 0.0)
	var hj := _deal_h() # s342m R8e: deal jump; the name-row snap below keeps it on whole screen pixels
	var off := Vector2(0.0, -lift_px * e - hj)
	if kpx > 0.0:
		var nm := card.get_node("Card/Name") as Control
		var cc0 := card.get_node("Card") as Control
		var ay := cc0.position.y + (nm.position.y + nm.size.y * 0.5) * cc0.scale.y # name row centre, card units
		var ds := (ay - size.y * 0.5) * lift * e # how far the scale moves the name row
		off.y = roundf((ds + off.y) * kpx) / kpx - ds
	var rot := 0.0
	if shake_mode == 1:
		off += Vector2(_nz(_st * 1.7, 0.0), _nz(_st * 1.3, 4.1)) * shake_px * e
		rot = _nz(_st * 1.1, 9.3) * shake_deg * e
	elif shake_mode == 3 and kpx > 0.0:
		# s342m (owner B1): slow bob while the card is up — whole screen pixels only (no sub-pixel, no rotation = art stays sharp);
		# only once fully lifted, so the lift/drop steps of s342j C1 are untouched
		var full := 1.0 if e >= 1.0 else 0.0
		off += Vector2(roundf(_nz(_st * 1.1, 0.0) * bob_px * full), roundf(_nz(_st * 1.6, 4.1) * bob_px * full)) / kpx
	elif shake_mode == 2:
		var a := _kick * _kick
		off += Vector2(_nz(_st * 9.0, 0.0), _nz(_st * 7.5, 4.1)) * shake_px * 2.0 * a
		rot = _nz(_st * 8.0, 9.3) * shake_deg * 2.0 * a
	view.position = (size - view.size) * 0.5 + off
	view.rotation = deg_to_rad(rot)
	if drop != null:
		var sh := card.get_node("Card/Shadow") as Control
		var cc := card.get_node("Card") as Control
		var es := minf(e + hj / maxf(lift_px, 0.001), 2.0) # s342m R8e: the drop shadow follows the jump too (card up = shadow down/wider)
		var g := lift_px * es * drop_grow
		var dmove := Vector2(-g, lift_px * es * drop_down - g)
		if kpx > 0.0:
			dmove = (dmove * kpx).round() / kpx # s342j C1: the drop shadow moves in whole screen pixels too
		var dp := cc.position + sh.position * cc.scale + dmove
		if one_step:
			drop_hold.position = dp
			drop.position = Vector2.ZERO
		else:
			drop_hold.position = Vector2.ZERO
			drop.position = dp
		drop.size = sh.size * cc.scale + Vector2(g, g) * 2.0
		drop.modulate.a = drop_alpha * minf(es, 1.0)
		(drop.material as ShaderMaterial).set_shader_parameter("clip_y", drop_clip_y if drop_clip_y >= 0.0 else 1.0e9)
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
		if one_step: # s342i ①: keep the fraction from the resting card while lifted / easing, so glyphs do not hop each frame
			var moving := e > 0.0005 or shake_mode != 0
			if moving and _vfr_hold.x > -5.0:
				fr = _vfr_hold
			elif not moving:
				_vfr_hold = fr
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
	var hm := clampf(maxf(absf(tilt.x), absf(tilt.y)) / maxf(mix_full_tilt, 1e-3), 0.0, 1.0)
	# s342j B1: no still-card swap any more — the 2x picture stays while the card is up or tilted, and hands back to
	# vp_lo (= the still card's pixels) only once it is down and flat, in place, over ~0.1 s
	if e > 0.0 and on: # s342k B1 (owner): on leave the hand-back to vp_lo follows the tilt and ends while the card still drops,
		hm = 1.0 # so nothing changes after it lands (was: 0.1 s fade after landing, F24–F29)
	_hm = hm if hm >= _hm else move_toward(_hm, hm, dt / 0.1)
	m.set_shader_parameter("chip_lo", chip_lo)
	m.set_shader_parameter("all_lo", all_lo)
	m.set_shader_parameter("hi_mix", _hm) # set 342e (owner J1): flat = vp_lo (the still card's pixels), tilted = the sharper vp
	if _pic_base.size() == 4:
		var d := -tilt * parallax_px
		for kc: Control in [card, card_lo]:
			var pic := kc.get_node("Card/ClipMask/Pic") as Control
			# set 342b: the node stays put (the snapping viewport would move it in whole units); the shader slides the drawing
			(pic.material as ShaderMaterial).set_shader_parameter("shift", Vector2(-d.x if bool(pic.get("flip_h")) else d.x, d.y))
			(pic.material as ShaderMaterial).set_shader_parameter("soft", tn)
	_place_layers()
	_live = move_toward(_live, live_hold, dt / lift_in_s) # 5c: eases in like a hover lift
	if _fire and rig != null:
		rig.amount = maxf(hover, _live) * live_strength
		rig.set("freq", live_freq)
