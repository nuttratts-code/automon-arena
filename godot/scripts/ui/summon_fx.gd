extends Node3D
# s342r ⑤ (owner D1, 6 Dec): SAMPLE — light when a card is dropped onto a board tile, 3 styles to pick, tribe colour,
# original (no ball, no red beam). Key G (prep.gd) cycles the style, key H replays it on the first board unit.
#  1 = light pillar from above, the creature fades white → its colours
#  2 = a light orb drops onto the tile and bursts (ring + sparks) into the creature
#  3 = a glow ring opens on the tile, the creature rises out of it
# One node per summon; frees itself when done. Claude's own code, no outside source.

static var style := 1
const NAMES := ["", "1 light pillar", "2 orb burst", "3 ring rise"]
const DUR := [0.0, 0.9, 1.0, 1.0]
const TB := 0.3 # style 2: the orb bursts (board_star_fx.BURST_T)

const SH_SPRITE := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform sampler2D tex : filter_nearest, source_color;
uniform vec3 col = vec3(1.0);
uniform float amt = 0.0;
uniform float near = 1.0; // set 407r: as near as the creature (stage3d.gd near_set)
void vertex() { Z_CLIP_SCALE = near; }
void fragment() {
	float a = texture(tex, UV).a;
	ALBEDO = col * amt * a;
	ALPHA = a;
}"""
# vertical soft beam (UV.x across, UV.y top → bottom)
const SH_BEAM := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec3 col = vec3(1.0);
uniform float amt = 0.0;
void fragment() {
	float x = (UV.x - 0.5) * 2.0;
	float core = exp(-x * x * 18.0);
	float halo = exp(-x * x * 3.0) * 0.45;
	float v = smoothstep(0.0, 0.55, UV.y) * (1.0 - smoothstep(0.93, 1.0, UV.y) * 0.6);
	vec3 c = mix(col, vec3(1.0), core * 0.7);
	ALBEDO = c * (core + halo) * v * amt;
	ALPHA = 1.0;
}"""
# flat ground disc / ring (UV 0..1 → radius 0..1): ring at r0 with width w, plus a soft fill
const SH_DISC := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec3 col = vec3(1.0);
uniform float amt = 0.0;
uniform float r0 = 0.8;
uniform float w = 0.08;
uniform float fill = 0.3;
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float ring = exp(-pow((r - r0) / max(w, 0.001), 2.0));
	float f = (1.0 - smoothstep(0.0, r0, r)) * fill;
	float edge = 1.0 - smoothstep(0.92, 1.0, r);
	vec3 c = mix(col, vec3(1.0), ring * 0.5);
	ALBEDO = c * (ring + f) * edge * amt;
	ALPHA = 1.0;
}"""
# round soft dot (billboard): orb + sparks
const SH_DOT := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec3 col = vec3(1.0);
uniform float amt = 0.0;
uniform float near = 1.0; // set 407r
varying float up;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	up = (INV_VIEW_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	Z_CLIP_SCALE = near;
}
void fragment() {
	if (up < 0.0) discard; // under the ground
	float r = length(UV - 0.5) * 2.0;
	float core = exp(-r * r * 14.0);
	float halo = exp(-r * r * 3.5) * 0.5;
	vec3 c = mix(col, vec3(1.0), core * 0.8);
	ALBEDO = c * (core + halo) * (1.0 - smoothstep(0.85, 1.0, r)) * amt;
	ALPHA = 1.0;
}"""

const ST3 := preload("res://scripts/ui/stage3d.gd")
static var _shaders := {}
static var _live: Array = [] # running summons (a replay ends the one on the same sprite)
static func _sh(code: String) -> Shader:
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	return _shaders[code]

var spr: Sprite3D
var home := Vector3.ZERO
var feet := Vector3.ZERO
var col := Color.WHITE
var st := 1
var t := 0.0
var tall := 2.0
var flash: Sprite3D
var beam: MeshInstance3D
var disc: MeshInstance3D
var orb: MeshInstance3D
var sparks: Array = [] # [node, dir]
var swap := Callable() # 339zzm-2 (owner B1): style 2 onto a unit that stands there: called once at the burst, gives the new form's sprite (null = the unit is gone)

static func play(parent: Node3D, s: Sprite3D, at_feet: Vector3, c: Color, use_style := -1, at_burst := Callable()) -> void: # s342s: use_style 3 = summon · 2 = merge (owner)
	if s == null or not is_instance_valid(s):
		return
	# s342s: a replay first ends any summon still running on this sprite (it would keep calling _p on a freed flash,
	# and its moved/hidden sprite would become the new "home") → put the sprite back, free its flash, stop it
	for n in _live.duplicate():
		if is_instance_valid(n) and n.spr == s:
			n._end()
	for n in s.get_children(): # a replay restarts
		if n.has_meta("summon_flash"):
			n.queue_free()
	var fx: Node3D = load("res://scripts/ui/summon_fx.gd").new()
	fx.spr = s
	fx.home = s.position
	fx.feet = at_feet
	fx.col = c
	fx.st = use_style if use_style > 0 else style
	if at_burst.is_valid(): # the old form is not touched: it stands until the burst
		fx.swap = at_burst
		fx.spr = null
	parent.add_child(fx)

func _mat(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sh(code)
	m.set_shader_parameter("col", Vector3(col.r, col.g, col.b))
	return m

func _quad(code: String, sz: Vector2) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = sz
	mi.mesh = q
	mi.material_override = _mat(code)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _end() -> void: # put the sprite back as it was and remove this summon
	_live.erase(self)
	set_process(false)
	if is_instance_valid(spr):
		_see(true)
		spr.position = home
		ST3.near_set(spr, 1.0) # set 407r
	if is_instance_valid(flash):
		flash.queue_free()
	flash = null
	queue_free()

func _see(on: bool) -> void: # 339zzm-2: a light that still runs when the fight begins must not show the prep unit there
	var g: Variant = get_parent().get("shown") if get_parent() != null else null
	spr.visible = on and (g == null or str(g) == "prep")

func _burst() -> void: # 339zzm-2: the old form goes, the new one stands there in the light
	var s: Variant = swap.call()
	swap = Callable()
	if s is Sprite3D and is_instance_valid(s):
		spr = s
		home = spr.position
		_flash_on()

func _ready() -> void:
	_live.append(self)
	if spr != null:
		tall = spr.pixel_size * float(spr.texture.get_height()) if spr.texture != null else 2.0
		_flash_on()
	_lights()

func _flash_on() -> void:
	flash = Sprite3D.new() # additive copy of the creature over it (white → its colours)
	flash.set_meta("summon_flash", true)
	flash.texture = spr.texture
	flash.hframes = spr.hframes
	flash.frame = spr.frame
	flash.pixel_size = spr.pixel_size
	flash.flip_h = spr.flip_h
	flash.centered = spr.centered
	flash.offset = spr.offset
	flash.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	flash.position = Vector3(0, 0, 0.02) # a hair toward the camera
	var fm := _mat(SH_SPRITE)
	fm.set_shader_parameter("tex", spr.texture)
	ST3.near_mat(fm, ST3.near_now(spr)) # set 407r
	flash.material_override = fm
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spr.add_child(flash)

func _lights() -> void:
	var fq := 0.0
	match st:
		1:
			beam = _quad(SH_BEAM, Vector2(1.5, 10.0))
			beam.position = feet + Vector3(0, 5.0, 0)
			beam.rotation = Vector3(deg_to_rad(-8.5), 0, 0) # faces the camera like the sprites
			disc = _quad(SH_DISC, Vector2(2.4, 2.4))
		2:
			orb = _quad(SH_DOT, Vector2(0.9, 0.9))
			ST3.near_mat(orb.material_override, ST3.NEAR) # set 407r
			disc = _quad(SH_DISC, Vector2(3.2, 3.2))
			for i in 10:
				var sp := _quad(SH_DOT, Vector2(0.28, 0.28))
				ST3.near_mat(sp.material_override, ST3.NEAR)
				var a := TAU * float(i) / 10.0 + 0.3 * sin(float(i) * 2.1)
				sparks.append([sp, Vector3(cos(a), 0.55 + 0.35 * absf(sin(float(i) * 1.7)), sin(a) * 0.6)])
			if spr != null:
				spr.visible = false
		3:
			disc = _quad(SH_DISC, Vector2(2.6, 2.6))
			spr.position = home - Vector3(0, tall, 0)
	if disc != null:
		disc.rotation = Vector3(-PI / 2.0, 0, 0) # lie flat
		disc.position = feet + Vector3(0, 0.06, 0)
	_tick(fq)

func _process(dt: float) -> void:
	t += dt
	if swap.is_valid() and t >= TB:
		_burst()
	if not swap.is_valid() and not is_instance_valid(spr):
		queue_free()
		return
	_tick(t)
	if t >= DUR[st]:
		_end()

static func _env(x: float, a: float, b: float, c: float) -> float: # 0 → 1 by a, hold to b, → 0 by c
	if x < a:
		return smoothstep(0.0, a, x)
	if x < b:
		return 1.0
	return 1.0 - smoothstep(b, c, x)

func _p(n: Object, k: String, v: Variant) -> void: # untyped so the freed-check below can run
	if not is_instance_valid(n): # s342s guard: flash may be freed by a replay
		return
	((n as GeometryInstance3D).material_override as ShaderMaterial).set_shader_parameter(k, v)

func _tick(x: float) -> void:
	if is_instance_valid(flash):
		flash.frame = spr.frame
	match st:
		1: # pillar 0–0.12 in, hold to 0.3, out by 0.75 · creature white from 0.1, back to colour by 0.8
			var b := _env(x, 0.12, 0.3, 0.75)
			beam.scale = Vector3(0.3 + 0.7 * smoothstep(0.0, 0.12, x), 1, 1)
			_p(beam, "amt", 1.6 * b)
			_p(disc, "amt", 1.2 * _env(x, 0.12, 0.35, 0.85))
			_p(disc, "r0", 0.55 + 0.25 * smoothstep(0.0, 0.5, x))
			spr.visible = x >= 0.1
			_p(flash, "amt", 1.4 * (1.0 - smoothstep(0.15, 0.8, x)) if x >= 0.1 else 0.0)
		2: # orb drops 0–0.3 from above (ease-in), burst at 0.3: ring out + sparks + white creature, back to colour by 0.95
			var tb := TB
			if x < tb:
				var k := x / tb
				orb.visible = true
				orb.position = feet + Vector3(0, 2.8 * (1.0 - k * k) + 0.4, 0.6 * (1.0 - k))
				orb.scale = Vector3.ONE * (0.8 + 0.4 * k)
				_p(orb, "amt", 1.5 * smoothstep(0.0, 0.08, x))
			else:
				var k2 := (x - tb) / 0.25
				orb.position = feet + Vector3(0, 0.4, 0)
				orb.scale = Vector3.ONE * (1.2 + 2.0 * k2)
				_p(orb, "amt", 1.8 * maxf(0.0, 1.0 - k2))
			var y := maxf(0.0, x - tb)
			if is_instance_valid(spr):
				_see(x >= tb)
			_p(disc, "amt", 1.4 * (1.0 - smoothstep(0.0, 0.5, y)) if x >= tb else 0.0)
			_p(disc, "r0", 0.15 + 0.8 * (1.0 - pow(1.0 - minf(y / 0.4, 1.0), 2.0)))
			_p(disc, "fill", 0.15)
			for s in sparks:
				var n: MeshInstance3D = s[0]
				var d: Vector3 = s[1]
				n.visible = x >= tb
				var e := 1.0 - pow(1.0 - minf(y / 0.55, 1.0), 2.0)
				n.position = feet + Vector3(0, 0.5, 0) + d * 1.6 * e + Vector3(0, -0.6 * y * y, 0)
				_p(n, "amt", 1.3 * (1.0 - smoothstep(0.1, 0.6, y)))
			_p(flash, "amt", 1.5 * (1.0 - smoothstep(0.0, 0.65, y)) if x >= tb else 0.0)
		3: # ring opens 0–0.25, creature rises 0.15–0.6 (ease-out), white while rising → colour by 0.95, ring fades by 1.0
			_p(disc, "r0", 0.2 + 0.6 * smoothstep(0.0, 0.25, x))
			_p(disc, "amt", 1.5 * _env(x, 0.15, 0.6, 1.0))
			_p(disc, "fill", 0.45)
			var k := clampf((x - 0.15) / 0.45, 0.0, 1.0)
			k = 1.0 - pow(1.0 - k, 3.0)
			spr.position = home - Vector3(0, tall * (1.0 - k), 0)
			ST3.near_set(spr, smoothstep(0.6, 0.7, x)) # set 407r: the ground cuts it while it comes up, what lies under its feet shows when it stands
			_p(flash, "amt", 1.3 * (1.0 - smoothstep(0.3, 0.95, x)))
