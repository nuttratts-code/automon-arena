extends Control
# s342zb SAMPLE (owner C, 7 Dec): on a merge (star-up) the other copies — board units, bench cards and the bought shop card
# (owner C-2) — fly into the unit that stays, THEN the merge light plays (owner C-3: copies first, light after).
# Look = orb (owner pick of 3 styles, s342zb; styles 1 slide / 2 hop + key K removed s342zc B1): the picture shrinks into a
# tribe-colour light orb (first 35 %), the orb flies in with a short trail.
# Picture = a board copy's own sprite frame (same size + facing as on the board, so it does not jump) · a bench / shop / dragged
# copy = hub ★ picture + hub facing (shop_card.unit_pic / mirror_of), same as the drag preview. Canvas (viewport px) coords,
# drawn on a CanvasLayer over the prep screen. Glow = standard recipe (additive core + halo, Gaussian to 0, flicker 80–100 %).
# Claude's own code, no outside source.

const SC := preload("res://scripts/ui/shop_card.gd")
const FLY_S := 0.3 # fly time; the merge light starts when the last copy arrives (sample value)
const GAP_S := 0.05 # start gap between copies (sample value)

const ORB_SH := """shader_type canvas_item;
render_mode blend_add, unshaded;
uniform vec4 col : source_color = vec4(1.0);
uniform float a = 1.0;
void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r2 = dot(d, d);
	vec3 c = mix(col.rgb, vec3(1.0), 0.8) * exp(-r2 * 14.0) + col.rgb * exp(-r2 * 3.5) * 0.7;
	COLOR = vec4(c * a * (1.0 - smoothstep(0.6, 1.0, sqrt(r2))), 1.0);
}"""
static var _orb_sh: Shader

var _t := 0.0
var _wait := 0.0
var _from := Rect2()
var _to := Vector2.ZERO
var _col := Color.WHITE
var _pic: TextureRect
var _orbs: Array = [] # [head, trail 1, trail 2]
var _left := Callable() # 339zzl (owner D1): called once when this copy is an orb and leaves its place
var _done: Array = [] # Callables run when this copy arrives (the last copy carries the merge light)

# one copy: from = its picture rect now (canvas px), to = centre of the unit that stays
static func play(layer: Node, id: String, from: Rect2, to: Vector2, col: Color, wait := 0.0, done: Array = [], tex: Texture2D = null, flip := false, left := Callable()) -> Control:
	if layer == null or from.size.x <= 0.0:
		if left.is_valid():
			left.call()
		for f in done:
			(f as Callable).call()
		return null
	var f: Control = load("res://scripts/ui/merge_fly_fx.gd").new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f._from = from
	f._to = to
	f._col = col
	f._wait = wait
	f._done = done
	f._left = left
	layer.add_child(f)
	f._build(id, tex, flip)
	return f

func _build(id: String, tex: Texture2D, flip: bool) -> void:
	_pic = TextureRect.new()
	_pic.texture = tex if tex != null else SC.unit_pic(id)
	_pic.flip_h = flip if tex != null else SC.mirror_of(id)
	# s342ze D1: a card snapshot (ImageTexture, screen-res) shrinks smoothly; pixel sprites (hub / board AtlasTexture) stay nearest
	_pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if tex is ImageTexture else CanvasItem.TEXTURE_FILTER_NEAREST
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pic.size = _from.size
	_pic.pivot_offset = _from.size * 0.5
	add_child(_pic)
	if _orb_sh == null:
		_orb_sh = Shader.new()
		_orb_sh.code = ORB_SH
	for i in 3:
		var o := ColorRect.new()
		o.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = _orb_sh
		m.set_shader_parameter("col", _col)
		o.material = m
		o.visible = false
		add_child(o)
		_orbs.append(o)
	_place()

func _path(x: float) -> Vector2: # centre at fly share x (0..1)
	var e := x * x # speeds up into the target
	return _from.get_center().lerp(_to, e)

func _place() -> void:
	var x := clampf((_t - _wait) / FLY_S, 0.0, 1.0)
	var k := smoothstep(0.0, 0.35, x) # picture shrinks into the orb where it stood
	_pic.scale = Vector2.ONE * lerpf(1.0, 0.1, k)
	_pic.modulate.a = 1.0 - k
	_pic.position = _from.get_center() - _from.size * 0.5
	var r := _from.size.y * 0.42
	for i in 3:
		var o: ColorRect = _orbs[i]
		var xi := clampf(x - 0.06 * float(i), 0.0, 1.0)
		var on := smoothstep(0.15, 0.35, x) * (1.0 - smoothstep(0.9, 1.0, x))
		var fl := 0.8 + 0.2 * sin(_t * 47.0 + float(i) * 1.3)
		var ri := r * (1.0 - 0.25 * float(i))
		o.size = Vector2(ri, ri) * 2.0
		o.position = (_path(xi) if x > 0.35 else _from.get_center()) - Vector2(ri, ri)
		(o.material as ShaderMaterial).set_shader_parameter("a", on * fl * (1.0 - 0.35 * float(i)))
		o.visible = on > 0.001

func _process(dt: float) -> void:
	_t += minf(dt, 1.0 / 30.0) # a long frame (the merge re-render) slows the fly instead of skipping it
	_place()
	if _t >= _wait + FLY_S * 0.35 and _left.is_valid():
		_left.call()
		_left = Callable()
	if _t >= _wait + FLY_S:
		for f in _done:
			if (f as Callable).is_valid():
				(f as Callable).call()
		_done = []
		queue_free()
