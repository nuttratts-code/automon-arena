extends Node3D
# Set 411 SAMPLE: attack effects of the fight, all drawn by code (owner 411c: B1, no pictures). Families: "bolt" = lightning (drawn here,
# closed, owner OK 411d) · "fire" = afx_fire.gd (411e). Time, run, dark scene, limits = shared, in this file.
# Shown only: reads nothing from the rules, changes no result. battle_view.gd calls hit() LEAD s BEFORE the attack's event, so the
# strike lands on the picture where the number appears.
# lv = the attacker's form (set 411d, owner): EVERY attack of a form has that form's strength, plain or skill.
# 1 = light: one short bolt, a small star, the scene stays bright. 2 = half of 3: half dark, 2 bolts. 3 = the full one below.
# 3: the attacker runs in (dust), the scene turns to blue night, the hit lights the screen once,
# bolts from the sky that bend round the body, a star of rays on the middle of the body + a white cloud at the feet, a filled disc on the ground,
# square sparks over the whole body.
# Timing (s, 0 = the hit) measured picture by picture on the look reference (claude/preview-set411/notes.md, G1-G7).
# Everything is built from a seed + the time, so the same moment always gives the same picture (shots, replays).

const FIRE := preload("res://scripts/ui/afx_fire.gd")
const BOLT := preload("res://scripts/ui/afx_bolt.gd") # 411zza, 411zzb: the lightning forms
const HIT := preload("res://scripts/ui/afx_hit.gd") # 411za
const BUF := preload("res://scripts/ui/afx_buf.gd") # 411zc
const REV := preload("res://scripts/ui/afx_rev.gd") # 411zi
const FALL := preload("res://scripts/ui/afx_fall.gd") # 415n
var falls: Array = [] # 415n: creatures falling right now
const STENCIL := 7          # stage3d.gd: creatures mark their pixels with it, the dark layer and ground lights leave them out
const PITCH := 8.5
const LEAD := 0.36          # s between the start and the hit
const LEAD3 := 0.90         # 411zzc (owner D1; 411zzb: 0.70): lightning form 3 starts this long before the hit, its balls go round and rest first
const THIN2 := 0.70 # 411zzk (owner L1): width of the lines of lightning form 2
const LAST := [0.50, 0.72, 0.95] # s after the hit until everything is gone, per form
const SIZE := [0.0, 0.64, 1.0]   # reach of light, rays, disc (form 1 has its own small drawing)
const DARK := [0.0, 0.5, 1.0]    # how much of the night, per form
const FIRE_2 := 0.6              # 411zt (owner A1): fire form 2 gets only this much of its half night (= 0.3); lightning form 2 stays 0.5
const STEP := 0.034         # a bolt keeps one shape this long
const MAX_BIG := 2          # more form 2-3 strikes at once are drawn as form 1 (screen stays readable)
const NIGHT := Color(0.10, 0.20, 0.50) # the scene is multiplied by this at full dark
const NIGHT_UNIT := Color(0.60, 0.68, 0.90) # creatures that are not part of the strike, at full dark
const PRE := 0.86           # how dark it is at the hit (1 = NIGHT)
# 411zza: the colours of the lightning. 0 = blue as before (kept to compare), 1 = yellow with a violet edge, 2 = yellow only
# main = halo, ray = rays of the star, core = the middle of a bolt, edge (a = how much) = the rim of the halo, solid = how much a halo covers what is behind it
static var look := 1
static var violet_night := true # 411zzb (owner): the dark scene of the lightning is violet; false = blue as before
const LOOKS := [
	{"main": Color(0.16, 0.60, 1.0), "ray": Color(0.25, 0.85, 1.0), "core": Color(0.86, 0.97, 1.0), "rim": Color(0.05, 0.30, 0.90), "edge": Color(0, 0, 0, 0), "solid": 0.35, "disc": Color(0.45, 0.85, 1.0), "spark": [Color(0.95, 1.0, 1.0), Color(0.40, 0.90, 1.0), Color(0.40, 0.90, 1.0)],
		"flash": Color(0.40, 0.72, 1.0), "near": Color(0.72, 1.25, 1.55), "hit": Color(3.6, 4.2, 4.6), "mark": 1.0},
	{"main": Color(1.0, 0.80, 0.0), "ray": Color(1.0, 0.82, 0.02), "core": Color(1.0, 1.0, 0.80), "rim": Color(0.36, 0.10, 0.86), "edge": Color(0.36, 0.10, 0.86, 1.0), "solid": 1.0, "disc": Color(1.0, 0.90, 0.30), "spark": [Color(1.0, 1.0, 0.82), Color(1.0, 0.88, 0.10), Color(0.62, 0.34, 1.0)],
		"flash": Color(1.0, 0.88, 0.42), "near": Color(1.40, 1.30, 0.80), "hit": Color(4.4, 4.2, 3.0), "mark": 2.0},
	{"main": Color(1.0, 0.82, 0.0), "ray": Color(1.0, 0.84, 0.02), "core": Color(1.0, 1.0, 0.80), "rim": Color(0.90, 0.58, 0.0), "edge": Color(0.90, 0.58, 0.0, 1.0), "solid": 1.0, "disc": Color(1.0, 0.90, 0.30), "spark": [Color(1.0, 1.0, 0.82), Color(1.0, 0.88, 0.10), Color(1.0, 0.88, 0.10)],
		"flash": Color(1.0, 0.88, 0.42), "near": Color(1.40, 1.30, 0.80), "hit": Color(4.4, 4.2, 3.0), "mark": 3.0},
]
static var COL: Color = LOOKS[1]["main"]
static var RAY: Color = LOOKS[1]["ray"]
var _worn := -1
func _wear() -> void: # the materials take the colours of the look
	if _worn == look: return
	_worn = look
	var p: Dictionary = LOOKS[look]
	COL = p["main"]
	RAY = p["ray"]
	BOLT.wear(self)
	for k in [0, 1, 5, "b1", "b1a", "g3"]:
		var m: ShaderMaterial = _mats[k]
		m.set_shader_parameter("core_col", Vector3(p["core"].r, p["core"].g, p["core"].b))
		m.set_shader_parameter("edge", Vector4(p["edge"].r, p["edge"].g, p["edge"].b, p["edge"].a))
		m.set_shader_parameter("solid", p["solid"] if k in [0, 5] else (0.6 if k in [1, "b1a"] and look > 0 else 0.35))
static func lead(lv: int, kind: String) -> float: return LEAD3 if lv == 3 and kind == "bolt" else LEAD
const NIGHT_V := Color(0.27, 0.14, 0.50)
const NIGHT_UNIT_V := Color(0.74, 0.64, 0.94)
static func _night_c() -> Color: return NIGHT_V if violet_night else NIGHT
static func _night_u() -> Color: return NIGHT_UNIT_V if violet_night else NIGHT_UNIT
const GO := [-0.33, -0.18]  # the attacker runs in …
const BACK := [0.17, 0.33]  # … and back home
static var runs := false    # 411zs (owner A, "for now"): nobody runs to its target, every attacker leans forward a little instead. true = the run as it was
const LEAN := 0.45          # how far (the fight's own short step is as far)
const LEAN_CAST := -0.22    # fire, lightning: all the way forward at this moment, the ball leaves
const LEAN_HIT := -0.01     # plain hit: together with the slash

const SH_LIGHT := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform vec3 night_dust = vec3(0.62, 0.70, 0.92);
uniform vec3 core_col = vec3(0.86, 0.97, 1.0);
uniform vec4 edge = vec4(0.0); // 411zza: colour of the halo's rim, a = how much
uniform float solid = 0.35;
uniform int kind = 0; // 6 plain colour with a clean edge (411za) · 0 bolt (UV.x across) · 1 round light · 2 square · 3 filled disc · 4 dust · 5 ray
varying flat vec4 tint;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() { tint = COLOR; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float core = 0.0; float halo = 0.0;
	if (kind == 0) {
		float d = abs(p.x);
		core = 1.0 - smoothstep(0.24, 0.34, d);
		halo = (exp(-d * d * 9.0) + 0.35 * exp(-d * d * 3.0)) * (1.0 - smoothstep(0.7, 1.0, d));
	} else if (kind == 1) {
		float d = length(p);
		core = 1.0 - smoothstep(0.10, 0.62, d);
		halo = exp(-d * d * 4.0) * (1.0 - smoothstep(0.6, 1.0, d));
	} else if (kind == 2) {
		core = 0.75; halo = 1.0;
	} else if (kind == 3) {
		float d = length(p);
		float in_ = 1.0 - smoothstep(0.97, 1.0, d);
		core = smoothstep(0.88, 0.96, d) * in_ * 0.75;
		halo = (0.42 + 0.58 * smoothstep(0.45, 0.97, d)) * in_;
	} else if (kind == 5) {
		float d = abs(p.x);
		core = 1.0 - smoothstep(0.10, 0.30, d);
		halo = (1.0 - smoothstep(0.35, 0.60, d)) * 0.85 + exp(-d * d * 5.0) * 0.3 * (1.0 - smoothstep(0.7, 1.0, d));
	}
	core *= tint.a; halo *= tint.a;
	vec3 body = tint.rgb;
	if (edge.a > 0.5 && (kind == 0 || kind == 5)) { // 411zza: white middle, yellow, then a soft glow in the rim colour
		float d = abs(p.x); float s = kind == 0 ? 1.0 : 0.85;
		core = (1.0 - smoothstep(0.17 * s, 0.24 * s, d)) * tint.a;
		float in_ = 1.0 - smoothstep(0.46 * s, 0.54 * s, d);
		halo = max(in_, 0.55 * exp(-d * d * 3.2) * (1.0 - smoothstep(0.70, 1.0, d))) * tint.a;
		body = kind == 5 ? tint.rgb : mix(edge.rgb, tint.rgb, in_); // rays lie close together: a rim in another colour turns grey there
	} else if (edge.a > 0.5 && kind == 1) core *= 0.45;
	else if (edge.a > 0.5 && kind == 3) body = mix(tint.rgb, edge.rgb, 0.55);
	ALBEDO = body * halo * (1.0 - core) + core_col * core;
	ALPHA = clamp(core + halo * solid, 0.0, 1.0);
	if (kind == 4) { // tint = seed, age 0..1, night, strength: a puff that is eaten away by noise
		vec2 q = UV * vec2(3.4, 2.4) + tint.r * 61.0;
		float n = vn(q) * 0.6 + vn(q * 2.3 + 7.0) * 0.3 + vn(q * 5.1) * 0.1;
		float body = 1.0 - smoothstep(0.0, 1.0, length(p + (vec2(vn(q * 0.8 + 3.0), vn(q * 0.8 + 11.0)) - 0.5) * 0.9));
		float a = smoothstep(0.12 + tint.g * 0.35, 0.62 + tint.g * 0.35, body * (0.15 + 1.35 * n)) * tint.a;
		ALBEDO = mix(vec3(0.52, 0.52, 0.60), vec3(0.98, 0.95, 0.92), n) * mix(vec3(1.0), night_dust, tint.b) * a; ALPHA = a;
	}
	if (kind == 2) { ALBEDO = tint.rgb * tint.a; ALPHA = tint.a; }
	if (kind == 7) { float d7 = abs(p.x); float a7 = tint.a * exp(-d7 * d7 * 4.0) * (1.0 - smoothstep(0.72, 1.0, d7)); ALBEDO = tint.rgb * a7; ALPHA = a7; } // 411zza: soft glow
	if (kind == 6) { float d6 = abs(p.x); float a6 = tint.a * (1.0 - smoothstep(1.0 - min(1.5 * fwidth(p.x), 0.9), 1.0, d6)); ALBEDO = tint.rgb * a6; ALPHA = a6; }
}
"""
const SH_NIGHT := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_mul, fog_disabled, shadows_disabled;
stencil_mode read, compare_not_equal, 7;
uniform vec3 col = vec3(1.0);
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
void fragment() { ALBEDO = col; }
"""
const SH_FLASH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_add, fog_disabled, shadows_disabled;
uniform vec4 col = vec4(0.0);     // a = strength
uniform vec2 at = vec2(0.5);      // the strike on the screen, 0..1
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
void fragment() {
	vec2 d = (SCREEN_UV - at) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float l = dot(d, d);
	ALBEDO = col.rgb * col.a * (0.06 + 0.17 * exp(-l * 2.4) + 0.10 * exp(-l * 10.0));
}
"""

var stage: Node3D
var hold := false           # shots: time moves only by seek()
var rate := 1.0             # the fight's speed (view.speed)
var live: Array = []        # running strikes
var hits: Array = []        # 411za: plain hits (afx_hit.gd)
var revs: Array = []        # 411zi: creatures that get up again (afx_rev.gd)
var bufs: Array = []        # 411zc: shield, buffs, heal (afx_buf.gd)
var cards := {}             # 411zc: quads of afx_buf.gd, used again every picture
var jerks: Array = []       # 411w: creatures jerking back because they were hurt
# 411x, measured (FF Re: amplitude 0.20 m, sin(100 t), dying out evenly to 0; 1 s there, 0.5 s with its x2)
const JERK := 0.50          # s of fight time (owner A1)
const JERK_FAR := 0.20      # world units to each side, rounded to whole picture pixels
const JERK_W := 100.0       # rad per real second = 16 times there and back; never faster at x2 x4 (the screen could not show it)
var tinted := {}            # unit id → true while its colour is ours
var _n := 0
var count := [0, 0, 0]      # strikes shown as form 1, 2, 3
var _mats := {}
var _night: MeshInstance3D
var _flash: MeshInstance3D
var _ground: MeshInstance3D
var _air: MeshInstance3D

func _ready() -> void:
	for k in 7:
		_mats[k] = _mat(k, false, 121 if k != 1 else 120)
	for k in [1, 3, 4]:
		_mats["g%d" % k] = _mat(k, true, 112)
	_mats["b1"] = _mat(1, true, 112) # 411zza: light of the lightning on the ground (g1 = the burn's)
	_mats["b1a"] = _mat(1, true, 116)
	for k in 3: # bolts of forms 1 + 2 in three layers: z = in front, y = behind the creature
		_mats["z%d" % (k + 1)] = _mat(7 if k == 0 else 6, false, 122 + k)
		_mats["y%d" % (k + 1)] = _mat(7 if k == 0 else 6, true, 115 + k)
	BOLT.mats(self)
	_wear()
	FIRE.mats(self)
	_night = _screen(SH_NIGHT, 110)
	_flash = _screen(SH_FLASH, 118)
	_ground = MeshInstance3D.new()
	_air = MeshInstance3D.new()
	for m in [_ground, _air]:
		m.mesh = ArrayMesh.new()
		m.extra_cull_margin = 16000.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
	BUF.warm(self) # 411zc: needs _air
	FIRE.SWIRL.warm(self) # 411zm
	BOLT.warm(self) # 411zzb

# 411zzn (owner): app.gd calls this once while the game loads. _ready() has set out what the four warm() draw; here comes every material that was
# only made ready at its first strike (burnt mark, fire light on the ground, dark scene, flash). All at strength 0, two pictures long, then all is put away.
# The node must stay: Godot translates the shaders again for a new one (0.23 s), even while the old one is still there.
func prepare() -> void:
	var m := MeshInstance3D.new()
	m.mesh = ArrayMesh.new()
	m.extra_cull_margin = 16000.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	for k in ["xu9", "xf9", "xg8"]: # the fire's own warm() mesh is gone after 0.3 s, the first picture may take longer
		FIRE.V8._build(self, m.mesh, k, [[Vector3.ZERO, Color(12, 0, 0, 0), Color(0, 0, 0.5, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)]])
	m.set_instance_shader_parameter("fade", 0.0)
	m.material_overlay = FALL.white(null)
	BAR.warm(self)
	var flat := _mats.keys().filter(func(k: Variant) -> bool: return not str(k).begins_with("x"))
	for k in flat:
		if not _q.has(k): quads(k).add(Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0))
	_put(_ground, flat)
	var small := _first_looks()
	_night.visible = true # their colours are still the ones that change nothing (x 1, + 0)
	_flash.visible = true
	for i in 2: await RenderingServer.frame_post_draw
	m.queue_free()
	for n in small: n.queue_free()
	if live.is_empty() and hits.is_empty() and bufs.is_empty() and revs.is_empty(): clear()

# 415y (owner F1): what the first fight draws besides the strikes: a creature with its white shape, its two shadows, a lit ring on a tile, a bird, the
# fight's own bars. Too small to be seen. The materials stay in _kept: Godot throws a look away with its last material
var _kept := []
func _first_looks() -> Array:
	var out := []
	var tex := PlaceholderTexture2D.new()
	tex.size = Vector2(4, 4)
	var s := Sprite3D.new()
	s.texture = tex
	s.pixel_size = 0.0001
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.material_override = stage.unit_mat(tex)
	s.material_overlay = FALL.white(null)
	out.append(s)
	var oval := StandardMaterial3D.new()
	oval.albedo_texture = tex
	oval.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	oval.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bird := oval.duplicate() as StandardMaterial3D
	bird.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bird.disable_fog = true
	bird.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var cast := ShaderMaterial.new()
	cast.shader = load(stage.UNIT_SHADOW)
	cast.set_shader_parameter("strength", 0.0)
	for mat in [oval, bird, cast, stage._mat(Color.WHITE, 0.25)]:
		var n := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.0002, 0.0002)
		n.mesh = q
		n.material_override = mat
		out.append(n)
	for n in out:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 16000.0
		_kept.append(n.material_override)
		add_child(n)
	_kept.append(s.material_overlay)
	var bars := ColorRect.new()
	bars.color = Color(0, 0, 0, 0.004)
	bars.size = Vector2.ONE
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bars.material = ShaderMaterial.new()
	(bars.material as ShaderMaterial).shader = load("res://scripts/ui/hole407.gdshader")
	_kept.append(bars.material)
	add_child(bars)
	out.append(bars)
	return out

func _screen(code: String, prio: int) -> MeshInstance3D: # one layer over the whole 3D picture
	var n := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	n.mesh = q
	n.extra_cull_margin = 16000.0
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	m.render_priority = prio
	n.material_override = m
	n.visible = false
	add_child(n)
	return n

func _mat(kind: int, on_ground: bool, prio: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SH_LIGHT % ("stencil_mode read, compare_not_equal, 7;" if on_ground else "")
	m.set_shader_parameter("kind", kind)
	m.render_priority = prio
	return m

# ---------- calls from the fight ----------
static var _shapes := {} # texture path -> frame 1 itself (411zze)
static var _bodies := {} # texture path → painted box of frame 1, picture px
# painted box of a creature in world units, seen from the sprite's middle (x right, y up)
static func body(s: Sprite3D) -> Rect2:
	var key := s.texture.resource_path
	var fw := int(s.texture.get_width() / float(maxi(1, s.hframes)))
	if not _bodies.has(key) or key == "":
		var im := s.texture.get_image()
		if im.is_compressed():
			im.decompress()
		_shapes[key] = im.get_region(Rect2i(0, 0, fw, im.get_height()))
		_bodies[key] = (_shapes[key] as Image).get_used_rect()
	var u: Rect2i = _bodies[key]
	var x0 := float(u.position.x) - fw / 2.0
	if s.flip_h:
		x0 = -x0 - float(u.size.x)
	var y0 := s.texture.get_height() / 2.0 - float(u.end.y)
	return Rect2(Vector2(x0, y0) * s.pixel_size, Vector2(u.size) * s.pixel_size)

# 411zze: share of the way from the middle of the box to its edge (way = half the box) where the picture ends
static func rim(s: Sprite3D, way: Vector2) -> float:
	var b := body(s)
	var im: Image = _shapes[s.texture.resource_path]
	for i in range(20, 5, -1):
		var p := (b.get_center() + way * (i / 20.0)) / s.pixel_size
		var x := int(im.get_width() / 2.0 + (-p.x if s.flip_h else p.x))
		var y := int(im.get_height() / 2.0 - p.y)
		if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height() and im.get_pixel(x, y).a > 0.5: return i / 20.0
	return 0.3

func hit(group: String, from_id: Variant, to_id: Variant, lv: int, run: bool = true, kind: String = "bolt", ahead: float = -1.0, all: bool = false) -> void: # ahead = s until the hit, -1 = as long as this kind needs
	var v: Variant = stage.unit(group, to_id)
	if v == null:
		return
	if ahead < 0.0: ahead = lead(lv, kind)
	if lv >= 2:
		var n := 0
		for f in live:
			if f["big"]: n += 1
		if n >= MAX_BIG and not all: lv = 1 # all (415u): a whole team gets the same
	_n += 1
	count[lv - 1] += 1
	var s: Sprite3D = v["spr"]
	var b := body(s)
	live.append({"kind": kind, "g": group, "from": from_id, "to": to_id, "lv": lv, "big": lv >= 2, "t": LEAD - ahead, "wait": false, "seed": _n * 7919 + 17, "px": s.pixel_size,
		"feet": (v["shadow"] as Node3D).position, "tall": b.size.y, "mid": Vector2(BUF.axis(self, v), b.get_center().y), "own": b.get_center(), "wide": b.size.x, "off": _rest(s), "run": null, "src": _source(group, from_id, v)})
	if run and ahead > LEAD + 0.001: live[-1]["wait"] = true # 411zzb: a long start does not move the attacker earlier than any other strike
	elif run: _set_out(live[-1], v, b)

# 415p, 415u: a small moment, weaker than any strike = life lost to burn / shock: half the burst, no ball, nobody leans.
# Lightning comes down from right above it, fire just flares up; it hits LEAD s after this call, like a strike
const SMALL := 0.5
func small(group: String, to_id: Variant, kind: String) -> void:
	var had := live.size()
	hit(group, null, to_id, 1, false, kind, LEAD)
	if live.size() == had: return
	live[-1]["k"] = SMALL
	live[-1]["drop"] = true
	live[-1]["src"] = null

# 415u (owner H2 G2): burn / shock put on without an attack, the full strike of the form. from_id null = it comes up at the target
func put_on(group: String, from_id: Variant, to_id: Variant, kind: String, lv: int, all: bool) -> void:
	var had := live.size()
	hit(group, from_id, to_id, lv, false, kind, -1.0, all)
	if live.size() > had and from_id == null and int(live[-1]["lv"]) == 1: live[-1]["drop"] = true

func _set_out(f: Dictionary, v: Dictionary, b: Rect2) -> void:
	f["wait"] = false
	for o in hits: # 411za: a big strike of the same creature takes over its way
		if o["from"] == f["from"] and o["g"] == f["g"]: o["run"] = null
	f["run"] = _plan_run(f["g"], f["from"], v, b)

# 411za: a plain attack. many = target id → how often it is hit; the attacker runs to "main" only, the others just get their slashes
# back (411zg) = reflect: many = {the attacker: how often}, the slashes go where it stands, the one that reflects does not move
func plain(group: String, from_id: Variant, main: Variant, many: Dictionary, run: bool = true, back: bool = false, steps: Dictionary = {}) -> void: # steps (411zzq) = target -> 0 small, 1 middle, 2 big
	var most := 1
	for id in many: most = maxi(most, HIT.shown(int(many[id])))
	for f in hits:
		if run and f["from"] == from_id and f["g"] == group: f["run"] = null
	for id in many:
		var v: Variant = stage.unit(group, id)
		if v == null or not is_instance_valid(v["spr"]):
			continue
		_n += 1
		var s: Sprite3D = v["spr"]
		var b := body(s)
		var nth := 0 # how many are on their way to the same target right now
		for f in hits:
			if f["to"] == id and f["g"] == group and float(f["t"]) < LEAD + float(f["stay"]) + 0.2: nth += 1
		for f in live:
			if f["to"] == id and f["g"] == group and f["run"] != null and float(f["t"]) < LEAD + 0.2: nth += 1
		var g := HIT.gap(rate)
		var h := {"g": group, "from": from_id, "to": id, "back": back, "t": 0.0, "seed": _n * 7919 + 17, "lv": 1, "px": s.pixel_size, "tall": b.size.y, "wide": b.size.x, "mid": b.get_center(),
			"n": HIT.shown(int(many[id])), "most": most, "gap": g, "stay": g * (most - 1), "rate": rate, "nth": nth, "late": HIT.LATE * mini(nth, 3) * maxf(1.0, rate / 2.0), "way": -1.0 if int(v["side"]) == 0 else 1.0, "run": null, "step": int(steps.get(id, 1))}
		if run and id == main:
			h["run"] = _plan_run(group, from_id, v, b, LEAN_HIT)
			if h["run"] != null and runs:
				var o: Vector2 = HIT.SPOTS[nth % HIT.SPOTS.size()]
				h["run"]["to"] += Vector3(float(h["run"]["side"]) * o.x, 0.0, o.y)
		hits.append(h)

func buf(group: String, id: Variant, kind: String) -> void: # 411zc: kind = "shield" or a key of BUF.TAG
	BUF.add(self, group, id, kind)

func revive(group: String, id: Variant, quick: bool = false) -> void: # 411zi: quick = the short one of x8 x16
	REV.add(self, group, id, quick)
	REV.light(self)

func fall(group: String, id: Variant, away: float) -> void: # 415n
	FALL.add(self, group, id, away)

# 411x: hurt = a fast shake left and right that dies out, once per beat, the same for every damage and under the big strikes too (owner B1)
static func _rest(s: Sprite3D) -> Vector2: # the offset it stands on when nothing moves it
	if not s.has_meta("off411"): s.set_meta("off411", s.offset)
	return s.get_meta("off411")

func jerk(group: String, id: Variant, away: float, part: float = 1.0) -> void: # part (415z F1): burn / shock = half
	_jerk(group, id, away, part)
func _jerk(group: String, id: Variant, away: float, part: float) -> void: # away: -1 = to the left, 1 = to the right
	var v: Variant = stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]) or v.get("down") == true:
		return
	for j in jerks:
		if j["to"] == id and j["g"] == group:
			var far := maxf(1.0, roundf(JERK_FAR * part / (v["spr"] as Sprite3D).pixel_size))
			if float(j["t"]) >= 0.05:
				j["t"] = 0.0
				j["px"] = away * far
			else: j["px"] = away * maxf(absf(j["px"]), far) # the stronger one of the moment
			return
	_rest(v["spr"])
	jerks.append({"g": group, "to": id, "t": 0.0, "w": 0.0, "px": away * maxf(1.0, roundf(JERK_FAR * part / (v["spr"] as Sprite3D).pixel_size))})

func _jerk_home() -> void:
	for j in jerks:
		var v: Variant = stage.unit(j["g"], j["to"])
		if v != null and is_instance_valid(v["spr"]): 
			(v["spr"] as Sprite3D).offset = _rest(v["spr"])
			stage._follow(v)

static func _jerk_at(j: Dictionary) -> float: # -1..1, the first swing goes away from the other team
	return sin(float(j["w"])) * maxf(0.0, 1.0 - float(j["t"]) / JERK)

func _jerk_draw() -> void: # after _draw(): on top of what a strike did to the same creature
	for j in jerks:
		var v: Variant = stage.unit(j["g"], j["to"])
		if v != null and is_instance_valid(v["spr"]): 
			(v["spr"] as Sprite3D).offset.x += roundf(float(j["px"]) * _jerk_at(j))
			stage._follow(v) # 415u (owner): its shadow goes with it, in the same picture

# the attacker's way to the target: it stops beside the target's body, a little nearer to the camera
static func _lean_to(ah: Vector3, th: Vector3) -> Vector3: # forward on the screen, whatever row the target stands in
	return Vector3(signf(th.x - ah.x) * LEAN, 0.0, clampf((th.z - ah.z) * 0.04, -0.10, 0.10))

# 411zs: where a thrown fire starts: the front of the attacker's body while it leans. null = nobody there
func _source(group: String, from_id: Variant, v: Dictionary) -> Variant:
	var a: Variant = stage.unit(group, from_id)
	if a == null or not is_instance_valid(a["spr"]):
		return null
	var ab := body(a["spr"])
	var d: Vector3 = v["home"] - a["home"]
	return (a["home"] as Vector3) + _lean_to(a["home"], v["home"]) + _to_cam() * 0.5 + Vector3.RIGHT * (ab.get_center().x + signf(d.x) * ab.size.x * 0.42) + _up() * (ab.get_center().y + ab.size.y * 0.12)

func _plan_run(group: String, from_id: Variant, v: Dictionary, b: Rect2, go: float = LEAN_CAST) -> Variant:
	var a: Variant = stage.unit(group, from_id)
	if a == null or a.get("down") == true:
		return null
	var ab := body(a["spr"])
	var ah: Vector3 = a["home"]
	var th: Vector3 = v["home"]
	var side := signf(ah.x - th.x)
	if not runs:
		return {"lean": go, "from": (a["spr"] as Sprite3D).position - ah, "to": _lean_to(ah, th), "side": side, "feet": (a["shadow"] as Node3D).position}
	var x := th.x + b.get_center().x + side * (b.size.x * 0.5 + ab.size.x * 0.5 + 0.12) - ab.get_center().x
	var z := (v["shadow"] as Node3D).position.z - (a["shadow"] as Node3D).position.z + 0.35
	return {"from": (a["spr"] as Sprite3D).position - ah, "to": Vector3(x - ah.x, 0.0, z), "side": side, "feet": (a["shadow"] as Node3D).position}

func running(id: Variant) -> bool: # the fight's own short step is left out while this one runs
	for f in live:
		if f["run"] != null and f["from"] == id: return true
	for f in hits:
		if f["run"] != null and f["from"] == id: return true
	return false

static func _lean_off(r: Dictionary, h: float, stay: float = 0.0) -> Vector3: # 411zs: a little back, forward, wait for the hit, home
	var go: float = r["lean"]
	var to: Vector3 = r["to"]
	if h < go:
		return (r["from"] as Vector3).lerp(to * -0.25, smoothstep(go - 0.14, go - 0.08, h)).lerp(to, smoothstep(go - 0.08, go, h))
	return to * (1.0 - smoothstep(0.05 + stay, 0.24 + stay, h))

static func _run_off(r: Dictionary, h: float) -> Vector3: # where the attacker is, from its home
	if r.has("lean"): return _lean_off(r, h)
	if h < BACK[0]:
		var q := clampf((h - GO[0]) / (GO[1] - GO[0]), 0.0, 1.0)
		var o: Vector3 = (r["from"] as Vector3).lerp(r["to"], 1.0 - pow(1.0 - q, 2.0))
		return o - Vector3(float(r["side"]) * 0.28 * smoothstep(-0.05, 0.0, h) * (1.0 - smoothstep(0.05, 0.14, h)), 0, 0) # the blow
	var q := clampf((h - BACK[0]) / (BACK[1] - BACK[0]), 0.0, 1.0)
	return (r["to"] as Vector3).lerp(Vector3.ZERO, 1.0 - pow(1.0 - q, 1.6))

func _place(group: String, id: Variant, o: Vector3) -> void:
	var a: Variant = stage.unit(group, id)
	if a == null or not is_instance_valid(a["spr"]):
		return
	(a["spr"] as Sprite3D).position = a["home"] + o
	var c: Variant = a.get("cast")
	if c != null and is_instance_valid(c):
		c.position = (c.get_meta("rest")[0] as Vector3) + Vector3(o.x, 0.0, o.z)

func clear() -> void:
	_jerk_home()
	jerks = []
	for f in live: _end(f)
	live = []
	after = []
	for f in hits:
		if f["run"] != null: _place(f["g"], f["from"], Vector3.ZERO)
	hits = []
	bufs = []
	dull = {}
	REV.clear(self)
	BAR.clear(self)
	FALL.clear(self)
	_draw()

func seek(dt: float) -> void: # shots: move the time by hand
	_step(dt)

func _process(delta: float) -> void:
	if not hold and (not live.is_empty() or not tinted.is_empty() or not after.is_empty() or not jerks.is_empty() or not hits.is_empty() or not bufs.is_empty() or not revs.is_empty() or not falls.is_empty() or not breaks.is_empty() or not dull.is_empty()):
		_step(delta * clampf(rate, 0.0, 4.0))

const BAR := preload("res://scripts/ui/afx_bar.gd") # 415z
var breaks := []
var brk_node: Variant = null
var after := [] # 411o: strikes that have ended and left a mark on the ground (fire forms 2 + 3, lightning form 3: afx_look8.gd MARKS)
func _step(dt: float) -> void:
	var keep := []
	for f in after: f["t"] = float(f["t"]) + dt
	for j in jerks:
		j["t"] = float(j["t"]) + dt
		j["w"] = float(j["w"]) + JERK_W * dt / clampf(rate, 1.0, 4.0)
	_jerk_home()
	jerks = jerks.filter(func(j: Dictionary) -> bool:
		var v: Variant = stage.unit(j["g"], j["to"])
		return float(j["t"]) < JERK and v != null and v.get("down") != true)
	for f in live:
		f["t"] = float(f["t"]) + dt
		if float(f["t"]) - LEAD < LAST[f["lv"] - 1]:
			keep.append(f)
		else:
			_end(f)
			after.append(f)
	live = keep
	after = after.filter(func(f: Dictionary) -> bool: return FIRE.V8.stays(f, float(f["t"]) - LEAD))
	for f in live:
		if f["wait"] and float(f["t"]) >= 0.0:
			var v: Variant = stage.unit(f["g"], f["to"])
			if v != null and is_instance_valid(v["spr"]): _set_out(f, v, body(v["spr"]))
	for f in live: # the newest strike of an attacker moves it
		if f["run"] != null:
			var a: Variant = stage.unit(f["g"], f["from"])
			_place(f["g"], f["from"], Vector3.ZERO if a == null or a.get("down") == true else _run_off(f["run"], float(f["t"]) - LEAD))
	for f in hits: f["t"] = float(f["t"]) + dt
	for f in hits:
		if f["run"] == null: continue
		var a: Variant = stage.unit(f["g"], f["from"])
		var over: bool = float(f["t"]) - LEAD >= HIT.life(f) or a == null or a.get("down") == true
		_place(f["g"], f["from"], Vector3.ZERO if over else HIT.off(self, f, float(f["t"]) - LEAD))
	hits = hits.filter(func(f: Dictionary) -> bool: return float(f["t"]) - LEAD < HIT.life(f))
	BUF.step(self, dt)
	REV.step(self, dt)
	FALL.step(self, dt)
	BAR.step(self, dt)
	_draw()
	_jerk_draw()
	BAR.draw(self)
	FALL.draw(self)

func _end(f: Dictionary) -> void:
	var v: Variant = stage.unit(f["g"], f["to"])
	if v != null and is_instance_valid(v["spr"]):
		(v["spr"] as Sprite3D).offset = f["off"]
	if f["run"] != null:
		_place(f["g"], f["from"], Vector3.ZERO)

# ---------- drawing ----------
static var _up_v := Vector3(0.0, cos(deg_to_rad(PITCH)), -sin(deg_to_rad(PITCH)))
static var _cam_v := Vector3(0.0, sin(deg_to_rad(PITCH)), cos(deg_to_rad(PITCH)))
static func _up() -> Vector3: return _up_v
static func _to_cam() -> Vector3: return _cam_v

# set 416b (speed): the quads of a material as whole lists, sent in one go
class Quads extends RefCounted:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var u := PackedVector2Array() # UV2, the balls only
	func add(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, col: Color) -> void:
		v.push_back(p0); v.push_back(p1); v.push_back(p2); v.push_back(p3)
		c.push_back(col); c.push_back(col); c.push_back(col); c.push_back(col)
	func add2(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, col: Color, uv2: Vector2) -> void:
		add(p0, p1, p2, p3, col)
		u.push_back(uv2); u.push_back(uv2); u.push_back(uv2); u.push_back(uv2)

var _q := {} # material key → Quads collected for this picture

func quads(key: Variant) -> Quads:
	var l: Quads = _q.get(key)
	if l == null:
		l = Quads.new()
		_q[key] = l
	return l

func _quad(key: Variant, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	if col.a <= 0.003:
		return
	quads(key).add(a, b, c, d, col)

func _disc(key: Variant, at: Vector3, r: float, col: Color, squash: float = 1.0) -> void:
	var x := Vector3.RIGHT * r
	var y := _up() * r * squash
	_quad(key, at - x + y, at + x + y, at + x - y, at - x - y, col)

func _flat(key: Variant, at: Vector3, r: float, col: Color) -> void:
	var x := Vector3.RIGHT * r
	var z := Vector3.BACK * r
	_quad(key, at - x - z, at + x - z, at + x + z, at - x + z, col)

# a jagged ribbon through screen-plane points (Vector2 from "at"), w = half width of the halo at each point
func _ribbon(at: Vector3, pts: Array, w: Array, col: Color, gaps: float = 0.0, rng: RandomNumberGenerator = null, key: int = 0) -> void:
	var n := pts.size()
	var side := []
	for i in n:
		var a: Vector2 = pts[maxi(0, i - 1)]
		var b: Vector2 = pts[mini(n - 1, i + 1)]
		side.append((b - a).normalized().orthogonal())
	var up := _up()
	for i in n - 1:
		if gaps > 0.0 and rng.randf() < gaps:
			continue
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var s0: Vector2 = side[i] * float(w[i])
		var s1: Vector2 = side[i + 1] * float(w[i + 1])
		var a0 := p0 - s0
		var a1 := p0 + s0
		var b1 := p1 + s1
		var b0 := p1 - s1
		_quad(key, at + Vector3.RIGHT * a0.x + up * a0.y, at + Vector3.RIGHT * a1.x + up * a1.y, at + Vector3.RIGHT * b1.x + up * b1.y, at + Vector3.RIGHT * b0.x + up * b0.y, col)

# lightning path from a to b: midpoints pushed sideways, less and less with each split
static func _path(rng: RandomNumberGenerator, a: Vector2, b: Vector2, wild: float, splits: int) -> Array:
	var pts := [a, b]
	var amp := (b - a).length() * wild
	for s in splits:
		var out := [pts[0]]
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			var side := (q - p).normalized().orthogonal()
			out.append(p.lerp(q, rng.randf_range(0.38, 0.62)) + side * rng.randf_range(-amp, amp))
			out.append(q)
		pts = out
		amp *= 0.52
	return pts

# way = points the bolt goes through; few, hard corners (splits) like the reference
func _bolt(rng: RandomNumberGenerator, at: Vector3, way: Array, w: float, al: float, twigs: int, gaps: float, pointed: bool, splits: int = 3, wild: float = 0.13) -> void:
	var pts := [way[0]]
	for i in way.size() - 1:
		pts.append_array(_path(rng, way[i], way[i + 1], wild, splits).slice(1))
	var ws := []
	for i in pts.size():
		var q := float(i) / float(pts.size() - 1)
		ws.append(w * (smoothstep(0.0, 0.5, q) if pointed else 1.0) * rng.randf_range(0.82, 1.18)) # pointed: starts in the air
	_ribbon(at, pts, ws, Color(COL.r, COL.g, COL.b, al), gaps, rng)
	for t in twigs:
		var i := rng.randi_range(1, pts.size() - 3)
		var o: Vector2 = pts[i]
		var dir := ((pts[i + 1] as Vector2) - o).normalized().rotated(rng.randf_range(0.5, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0))
		var tw := _path(rng, o, o + dir * rng.randf_range(0.8, 2.2), 0.16, 2)
		var tws := []
		for j in tw.size():
			tws.append(w * 0.5 * (1.0 - float(j) / float(tw.size())) + 0.012)
		_ribbon(at, tw, tws, Color(COL.r, COL.g, COL.b, al * 0.9), gaps, rng)

func _spike(at: Vector3, o: Vector2, dir: Vector2, r0: float, r1: float, w: float, al: float) -> void: # thin ray, pointed at both ends
	var a := o + dir * r0
	var m := o + dir * lerpf(r0, r1, 0.22)
	var b := o + dir * r1
	_ribbon(at, [a, m, b], [w * 0.5, w, 0.0], Color(RAY.r, RAY.g, RAY.b, al), 0.0, null, 5)

# puffs left behind on the ground where the attacker started, ran in and ran back
func _dust(f: Dictionary, h: float, stay: float = 0.0) -> void: # stay: how much later it goes home (411za)
	var r: Dictionary = f["run"]
	if r.has("lean"): return # 411zs: no way, no dust
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f["seed"]) + 1300
	var way: Vector3 = r["to"]
	if way.length() < 0.3:
		return
	for leg in 2:
		var t0: float = (GO if leg == 0 else BACK)[0]
		var dur: float = (GO if leg == 0 else BACK)[1] - t0
		var back := leg == 1
		var many := 11 if back else 26
		for i in many:
			var q := clampf((float(i) + rng.randf_range(-0.6, 0.6)) / float(many), 0.0, 1.0)
			var burst := i < (2 if back else 6) # the push-off is the thickest
			var life := rng.randf_range(0.09, 0.16) if back else rng.randf_range(0.24, 0.40)
			var grow := rng.randf_range(0.34, 0.74) * (1.35 if burst else 1.0) * (0.62 if back else 1.0)
			var jz := rng.randf_range(-0.22, 0.22)
			var sd := rng.randf()
			var a := h - stay * leg - (t0 + dur * (1.0 - sqrt(1.0 - q * 0.96)))
			if a < 0.0 or a > life:
				continue
			var k := a / life
			var p: Vector3 = (r["feet"] as Vector3) + (way * q if leg == 0 else way * (1.0 - q)) + Vector3(0, 0, jz)
			var rx := grow * (0.65 + 0.75 * sqrt(k)) * 1.25
			var ry := grow * (0.35 + 0.45 * sqrt(k))
			var m := p + _up() * (ry * 0.62 + 0.12 * k)
			var x := Vector3.RIGHT * rx
			var y := _up() * ry
			_quad("g4", m - x + y, m + x + y, m + x - y, m - x - y, Color(sd, k, _dark_of(f, h), (0.42 if back else 0.80) * (1.0 - smoothstep(0.55, 1.0, k))))

func _draw() -> void:
	_q = {}
	_wear()
	BUF.begin(self)
	var dark := 0.0
	var flash := 0.0
	var flash_at := Vector2(0.5, 0.5)
	var flash_col: Color = LOOKS[look]["flash"]
	var red := 0.0 # dark of the fire strikes, dark of the lightning strikes
	var blue := 0.0
	var tint := {} # unit → [white 0..1, glow 0..1, night 0..1, 1 = lit by fire]
	for f in live:
		var v: Variant = stage.unit(f["g"], f["to"])
		if v == null:
			continue
		var big: bool = f["big"]
		var h := float(f["t"]) - LEAD
		var fire: bool = f["kind"] == "fire"
		if f["run"] != null:
			_dust(f, h)
		if big:
			var dk := _dark_of(f, h)
			dark = maxf(dark, dk)
			if fire:
				red = maxf(red, dk)
				FIRE.SWIRL.draw(self, f, h)
			else:
				blue = maxf(blue, dk)
				if f["lv"] == 3: # 411zzb
					BOLT.orbs(self, f, v, h)
					BOLT.sky(self, f, v, h)
			var fl: float = _flash_at(h) * SIZE[f["lv"] - 1]
			if fl > flash:
				flash = fl
				flash_col = FIRE.FLASH if fire else LOOKS[look]["flash"]
				var p: Vector2 = stage.on_screen(v["home"])
				flash_at = p / get_viewport().get_visible_rect().size
		elif fire: FIRE.SWIRL.draw(self, f, h) # 411zs: the thrown ball of form 1
		elif f.get("drop", false): BOLT.drop(self, f, v, h) # 415p
		else: BOLT.shot(self, f, v, h) # 411zzb: the ball of form 1
		if h < 0.0:
			continue
		if fire:
			(v["spr"] as Sprite3D).offset = f["off"] # 411x: the shake is jerk(), the same for every damage
		else:
			_strike(f, v, h, f["lv"])
			FIRE.V8.mark(self, f, h) # 411u: form 3 only (MARKS)
		_light_up(f, v, h, big, tint)
	for f in after: FIRE.V8.mark(self, f, float(f["t"]) - LEAD)
	dark = maxf(dark, BAR.dark(self))
	for f in hits:
		var v: Variant = stage.unit(f["g"], f["to"])
		if f["run"] != null: _dust(f, float(f["t"]) - LEAD, f["stay"])
		if v != null and is_instance_valid(v["spr"]): HIT.draw(self, f, v, float(f["t"]) - LEAD, tint)
	BUF.draw(self)
	_body_col(tint)
	REV.draw(self)
	BUF.end(self)
	if dark > 0.002:
		var g: Dictionary = stage.groups.get(stage.shown, {})
		var part := {}
		for f in live:
			if f["big"]:
				part[f["from"]] = true
				part[f["to"]] = true
		for id in g:
			var key := [stage.shown, id]
			var t: Array = tint.get(key, [0.0, 0.0, 0.0, 0.0])
			t[2] = dark * (0.35 if part.has(id) else 1.0)
			tint[key] = t
	_night.visible = dark > 0.002
	var mix_ := 0.0 if red <= 0.0 else (1.0 if blue <= 0.0 else red / (red + blue)) # both kinds at once: the colours blend, no jump
	_night_unit = _night_u() if mix_ == 0.0 else _night_u().lerp(FIRE.NIGHT_UNIT, mix_)
	var nd := Vector3(0.62, 0.70, 0.92) if mix_ == 0.0 else Vector3(0.62, 0.70, 0.92).lerp(Vector3(0.92, 0.55, 0.50), mix_)
	(_mats["g4"] as ShaderMaterial).set_shader_parameter("night_dust", nd)
	var nc := Color.WHITE.lerp(_night_c() if mix_ == 0.0 else _night_c().lerp(FIRE.NIGHT, mix_), dark)
	(_night.material_override as ShaderMaterial).set_shader_parameter("col", Vector3(nc.r, nc.g, nc.b))
	_cool(blue) # fire keeps the warm screen pass
	_flash.visible = flash > 0.002
	(_flash.material_override as ShaderMaterial).set_shader_parameter("col", Vector4(flash_col.r, flash_col.g, flash_col.b, flash))
	(_flash.material_override as ShaderMaterial).set_shader_parameter("at", flash_at)
	_put(_ground, ["g1", "b1", "u1", "g3", "g4", "oa", "b1a", "y1", "y2", "y3"])
	_put(_air, ["ob", 1, 5, 0, 6, 2, "z1", "z2", "z3"])
	_paint(tint)
	REV.light(self) # 411zi: after _paint, both write the body's colour

# the screen pass warms every pixel (white turns cream): cooler while it is night, back to its own value after
var _night_unit := NIGHT_UNIT
var _warm: Variant = null
func _cool(k: float) -> void:
	var post: Variant = stage.get_parent().get("post") if stage != null and stage.get_parent() != null else null
	if not (post is CanvasItem) or not ((post as CanvasItem).material is ShaderMaterial):
		return
	var m := (post as CanvasItem).material as ShaderMaterial
	if k > 0.002:
		if _warm == null:
			_warm = m.get_shader_parameter("warm")
			if _warm == null: _warm = Vector3(1.05, 1.0, 0.9) # the shader's own default
		var w: Vector3 = Vector3(_warm.r, _warm.g, _warm.b) if _warm is Color else _warm
		m.set_shader_parameter("warm", w.lerp(Vector3(0.96, 1.0, 1.06), k))
	elif _warm != null:
		m.set_shader_parameter("warm", _warm)
		_warm = null

func _exit_tree() -> void:
	if stage != null and is_instance_valid(stage): _jerk_home()
	if stage != null and is_instance_valid(stage): _cool(0.0)

static func _dark_of(f: Dictionary, h: float) -> float:
	if f["kind"] == "bolt" and int(f["lv"]) == 3 and h < 0.0: return PRE * smoothstep(-LEAD3, -0.54, h) # 411zzb: dark while the balls go round
	return _dark_at(h, f["lv"]) * (FIRE_2 if f["kind"] == "fire" and int(f["lv"]) == 2 else 1.0)

static func _dark_at(h: float, lv: int) -> float: # night falls while the attacker runs, darkest 0.3 s after the hit, day again at 0.55
	if lv < 3:
		return DARK[lv - 1] * _dark_at(h * 1.4 if h > 0.0 else h, 3) # form 2: half as dark, day again at 0.40
	if h < 0.0:
		return PRE * smoothstep(-LEAD, -0.12, h)
	if h < 0.30:
		return lerpf(PRE, 1.0, smoothstep(0.06, 0.28, h))
	return (1.0 - smoothstep(0.32, 0.56, h))

static func _flash_at(h: float) -> float: # ONE pulse per big hit, never repeated (no strobe)
	if h < 0.0:
		return 0.0
	return 1.0 if h < 0.03 else 1.0 - smoothstep(0.03, 0.16, h)

func _curl(rng: RandomNumberGenerator, at: Vector3, mid: Vector2, r: Vector2, w: float, al: float) -> void: # a bent little arc near the body's edge
	var a0 := rng.randf_range(0.0, TAU)
	var span := rng.randf_range(0.5, 1.3)
	var rr := rng.randf_range(0.75, 1.1)
	var pts := []
	var ws := []
	for i in 7:
		var q := float(i) / 6.0
		var an := a0 + span * q
		pts.append(mid + Vector2(cos(an) * r.x, sin(an) * r.y) * (rr + rng.randf_range(-0.13, 0.13)))
		ws.append(w * (1.0 - absf(q * 2.0 - 1.0) * 0.6))
	_ribbon(at, pts, ws, Color(COL.r, COL.g, COL.b, al))

func _strike(f: Dictionary, v: Dictionary, h: float, lv: int) -> void:
	var big := lv >= 2
	var z: float = SIZE[lv - 1]
	var tall: float = f["tall"]
	var feet: Vector3 = f["feet"]
	var at: Vector3 = v["home"] + _to_cam() * 0.5 # the sprite's middle; everything on the body is measured from here
	var mid: Vector2 = f["mid"]
	var low := Vector2(mid.x, mid.y - tall * 0.5) # under the body
	var star := mid # the bolts meet on the middle of the body (411d A1; before: above the head), from there the light runs to the ground
	var top := maxf(2.25 * z, tall * 0.72) # how high the sparks fly
	var rng := RandomNumberGenerator.new()
	var step := int(h / STEP)
	var blue := func(al: float) -> Color: return Color(COL.r, COL.g, COL.b, clampf(al, 0.0, 1.0))
	var pt := func(p: Vector2) -> Vector3: return at + Vector3.RIGHT * p.x + _up() * p.y
	if big:
		_strike_big(f, at, star, low, h, step, rng, blue, pt, z)
		# ground: light + filled disc, 4 bodies wide 0.13 s after the hit, then gone
		_flat("b1", feet + Vector3(0, 0.05, 0), 4.2 * z, blue.call(0.32 * exp(-h * 4.0) if lv == 3 else 0.60 * exp(-h * 5.0)))
		if h > 0.035 and h < 0.19:
			var q := (h - 0.035) / 0.155
			_flat("g3", feet + Vector3(0, 0.06, 0), lerpf(1.1, 4.3 * z, pow(q, 0.8)), Color(LOOKS[look]["disc"], 0.36 * (1.0 - smoothstep(0.55, 1.0, q))))
		if lv == 3: BOLT.burst3(self, f, v, h) # 411zzb
	else: BOLT.burst1(self, f, at, star, low, h) # 411zza (before: one short bolt from above)
	# square sparks: the same squares as the creatures' own pixels, over the whole body and above its head
	rng.seed = int(f["seed"]) + 41
	var px: float = f["px"] if lv == 2 else minf(float(f["px"]), 0.05) # 411zzc: a placeholder boss has huge pixels (creatures 0.029-0.048); form 2 stays as it was
	var reach := Vector2(maxf(float(f["wide"]) * 0.5, 0.7) + 0.9 * z, top * 0.5 + 1.1 * z) if big else Vector2(float(f["wide"]) * 0.5 + 0.2, tall * 0.5 + 0.2)
	var heart := Vector2(mid.x, low.y + (reach.y * 1.0 if big else tall * 0.5))
	for i in int([14, 44, 84][lv - 1] * float(f.get("k", 1.0))):
		var an := rng.randf_range(0.0, TAU)
		var rr := pow(rng.randf(), 0.6)
		var born := rng.randf_range(0.05, 0.15) if big else rng.randf_range(0.0, 0.06)
		var life := rng.randf_range(0.18, 0.50) if big else rng.randf_range(0.14, 0.30)
		var o := heart + Vector2(cos(an) * reach.x, sin(an) * reach.y) * rr
		var fly := Vector2(cos(an), sin(an) * 0.7) * rng.randf_range(0.5, 2.6) + Vector2(0, 0.5)
		var sc: Color = LOOKS[look]["spark"][0 if rng.randf() < 0.45 else (2 if i % 3 == 0 else 1)]
		var sz := px * float([1, 1, 2, 2, 2, 3, 3, 4, 5][rng.randi_range(0, 8)]) * (1.0 if big else 0.7)
		var a := h - born
		if a < 0.0 or a > life:
			continue
		var p := o + fly * (1.0 - exp(-a * 5.0)) / 5.0
		if p.y < low.y:
			p.y = low.y + (low.y - p.y) * 0.3 # nothing goes under the ground
		var q := a / life
		var al := 1.0 if q < 0.6 else (1.0 if int(a / 0.045) % 2 == 0 else 0.4) * (1.0 - (q - 0.6) / 0.4)
		_disc(2, pt.call(p), sz * 0.5 * (1.0 if q < 0.7 else 0.7), Color(sc.r, sc.g, sc.b, al))
	# arcs that crawl over the body afterwards
	var arc_from := 0.12 if big else 0.08
	var arc_to: float = [0.34, 0.60, 0.85][lv - 1]
	if lv > 1 and h > arc_from and h < arc_to: # 411zzc (owner A1): no lines at all in the burst of form 1
		var k := 1.0 - (h - arc_from) / (arc_to - arc_from)
		rng.seed = int(f["seed"]) + 500 + int(h / (0.09 if lv == 3 else 0.055))
		for i in (int(ceil((5.0 if lv == 3 else 3.0) * k)) if big else 2):
			_curl(rng, at, f.get("own", mid), Vector2(float(f["wide"]), tall) * 0.52, 0.045 if lv == 3 else 0.11, 0.55 + 0.45 * k)
	(v["spr"] as Sprite3D).offset = f["off"] # 411x: the shake is jerk(), the same for every damage

func _strike_big(f: Dictionary, at: Vector3, star: Vector2, low: Vector2, h: float, step: int, rng: RandomNumberGenerator, blue: Callable, pt: Callable, z: float) -> void:
	var full := z > 0.9
	var thin := 0.35 if full else 1.0 # 411zzc (owner B1): every line of form 3 is thin
	# wide blue air light behind everything, from the star
	_disc(1, pt.call(star), 4.6 * z, blue.call(0.20 * exp(-h * 14.0)))
	# second light centre: the white cloud at the feet, wide and low, gone after 3 pictures
	var cl := 1.0 - (smoothstep(0.015, 0.06, h) if full else smoothstep(0.045, 0.12, h)) # form 3: short, its lines must be seen
	if cl > 0.0:
		rng.seed = int(f["seed"]) + 210
		for i in 6:
			var x: float = [0.0, -1.0, 1.0, -0.5, 0.55, 0.0][i]
			var r: float = [1.75, 1.05, 1.05, 1.2, 1.2, 1.1][i] * rng.randf_range(0.9, 1.1) * (0.80 + 0.20 * cl) * z * (0.6 if full else 1.0)
			_disc(1, pt.call(low + Vector2(x * 1.25 * z * (0.6 if full else 1.0), 0.30 + (0.45 * z if i > 2 else 0.0))), r, blue.call(cl), 0.72)
	# bolts of form 2, as before 411zza. 411zzb: those of form 3 come earlier = BOLT.sky()
	if step < 2 and not full: # first pictures: 4 from the sky into the star, from there round the body to the ground on both sides
		rng.seed = int(f["seed"]) + step * 131
		for i in (0 if full else 2):
			var x: float = [-2.0, 1.1][i] + rng.randf_range(-0.5, 0.5)
			_bolt(rng, at, [Vector2(star.x + x, 10.5), star + Vector2(x * 0.42, rng.randf_range(1.6, 2.6)), star], 0.32 * 0.8 * THIN2 * (1.0 - 0.35 * step), 1.0, 1, 0.0, false, 3, 0.17)
		for i in (4 if full else 2):
			var sd := -1.0 if i % 2 == 0 else 1.0
			var out := rng.randf_range(2.3, 2.9) * z if i < 2 else rng.randf_range(1.2, 1.7)
			_bolt(rng, at, [star, star + Vector2(sd * out * 0.72, -0.35), Vector2(low.x + sd * out * 1.08, low.y + 0.75), Vector2(low.x + sd * out * 0.98, low.y - 0.10)], (0.24 if i < 2 else 0.14) * THIN2 * (1.0 - 0.4 * step), 1.0, 0, 0.0, false, 2, 0.20)
	if not full and h >= 0.028 and h < 0.135: # then one thick bolt, a new shape every picture
		var q := (h - 0.028) / 0.107
		rng.seed = int(f["seed"]) + 40 + step * 131
		var w := 0.74 * 0.62 * THIN2 * (1.0 - q * 0.62)
		_bolt(rng, at, [Vector2(star.x + rng.randf_range(0.2, 1.3), 10.5), star + Vector2(rng.randf_range(0.3, 1.0), 3.0), star, low + Vector2(rng.randf_range(-0.15, 0.15), 0.1)], w, 1.0, 1, 0.0, false, 2, 0.17)
	# star: thin cyan rays, longest to the sides, a white heart
	var ray_end := 0.16
	if h < ray_end:
		rng.seed = int(f["seed"]) + 77
		var q := h / ray_end
		for i in (14 if full else 16):
			var an := rng.randf_range(-0.62, 0.62) + (PI if i % 2 == 0 else 0.0) if i < 18 else rng.randf_range(0.0, TAU)
			var ln := (rng.randf_range(1.8, 4.7) if i < 18 else rng.randf_range(1.2, 3.0)) * z
			var life := rng.randf_range(0.40, 1.0)
			if q < life:
				_spike(at, star, Vector2.from_angle(an), 0.0, ln * (0.80 + 0.35 * q), rng.randf_range(0.10, 0.19) * thin * (1.0 - q / life * 0.75), 1.0)
		_disc(1, pt.call(star), 1.15 * z * (1.0 - 0.6 * q), blue.call(1.0 - q * q))
	# what stays at the feet: a crown of white-blue spikes that sinks away
	var gone := 0.46 if full else 0.34
	if h > 0.05 and h < gone:
		var k := 1.0 - (h - 0.05) / (gone - 0.05)
		rng.seed = int(f["seed"]) + 300 + int(h / 0.067)
		_disc(1, pt.call(low + Vector2(0, 0.25)), 0.85 * z * (0.6 + 0.4 * k), blue.call(k * 1.5), 0.75)
		for i in (0 if full else 13):
			var an := lerpf(0.10, PI - 0.10, (float(i) + rng.randf()) / 13.0)
			_spike(at, low + Vector2(0, 0.08), Vector2.from_angle(an), 0.0, rng.randf_range(0.8, 1.85) * z * (0.45 + 0.55 * k), 0.30 * (0.35 + 0.65 * k), minf(1.0, k * 1.6))

# 415w (owner M1 N3): a buff colours the whole body for a moment, a debuff makes it dull; no skills = dull as long as it lasts
var dull := {} # unit id → true (set by battle_team.gd _run_chips)
func _body_col(tint: Dictionary) -> void:
	for id in dull: _add_col(tint, ["battle", id], Color(0.46, 0.48, 0.58), 0.85)
	for f in bufs:
		var h: float = f["t"]
		var c: Color = BUF.color(f["kind"])
		var back: bool = BUF.BACK.has(f["kind"])
		var m := c * (1.0 if back else lerpf(1.5, 3.2, 1.0 - smoothstep(0.05, 0.20, h)))
		_add_col(tint, [f["g"], f["to"]], Color(m.r, m.g, m.b), (0.80 if back else 0.72) * smoothstep(0.0, 0.05, h) * (1.0 - smoothstep(0.45, 0.85, h)))

func _add_col(tint: Dictionary, key: Array, c: Color, k: float) -> void: # t[4] = colour, t[5] = how much of it; the strongest one counts
	var t: Array = tint.get(key, [0.0, 0.0, 0.0, 0.0])
	if t.size() < 6: t.append_array([c, 0.0])
	if k >= float(t[5]):
		t[4] = c
		t[5] = k
	tint[key] = t

func _light_up(f: Dictionary, v: Dictionary, h: float, big: bool, tint: Dictionary) -> void:
	var g: Dictionary = stage.groups.get(f["g"], {})
	var home: Vector3 = v["home"]
	for id in g:
		var u: Dictionary = g[id]
		var t: Array = tint.get([f["g"], id], [0.0, 0.0, 0.0, 0.0])
		var was := float(t[0]) + float(t[1])
		if id == f["to"]:
			t[0] = maxf(t[0], (1.0 - smoothstep(0.05, 0.13 if big else 0.08, h)) * float(f.get("k", 1.0)))
			if f["kind"] == "fire": t[1] = maxf(t[1], float(f.get("k", 1.0)) * [0.5, 0.75, 1.0][f["lv"] - 1] * (1.0 - smoothstep(0.38, 0.85, h * FIRE.V8.PACE[f["lv"] - 1]))) # 411g: gold as long as it burns
		elif big:
			var d := (u["home"] as Vector3).distance_to(home)
			t[1] = maxf(t[1], SIZE[f["lv"] - 1] * exp(-h * 6.0) * clampf(1.0 - d / 9.0, 0.0, 1.0))
		if float(t[0]) + float(t[1]) > was: t[3] = 1.0 if f["kind"] == "fire" else 0.0
		tint[[f["g"], id]] = t

func _paint(tint: Dictionary) -> void:
	var lit: Color = stage.LIT
	for k in tint:
		var v: Variant = stage.unit(k[0], k[1])
		if v == null or v.get("down") == true:
			continue
		var t: Array = tint[k]
		if t[0] + t[1] + t[2] + (t[5] if t.size() > 5 else 0.0) < 0.004:
			continue
		if not tinted.has(k) and not (v["spr"] as Sprite3D).modulate.is_equal_approx(lit):
			continue # someone else colours it right now (tribe highlight, skill flash)
		tinted[k] = true
		var c := (lit * Color.WHITE.lerp(_night_unit, float(t[2]))).lerp(FIRE.NEAR if t[3] > 0.5 else LOOKS[look]["near"], float(t[1]) * 0.8).lerp(FIRE.HIT if t[3] > 0.5 else LOOKS[look]["hit"], float(t[0]))
		if t.size() > 5: c = c.lerp(t[4], float(t[5]))
		(v["spr"] as Sprite3D).modulate = Color(c.r, c.g, c.b, 1.0)
	for k in tinted.keys():
		var t: Array = tint.get(k, [0.0, 0.0, 0.0])
		if t[0] + t[1] + t[2] + (t[5] if t.size() > 5 else 0.0) >= 0.004:
			continue
		tinted.erase(k)
		var v: Variant = stage.unit(k[0], k[1])
		if v != null and v.get("down") != true:
			(v["spr"] as Sprite3D).modulate = lit

func _put(node: MeshInstance3D, order: Array) -> void:
	var im: ArrayMesh = node.mesh
	if im.get_surface_count() > 0: im.clear_surfaces()
	for key in order:
		var q: Quads = _q.get(key)
		if q == null: continue
		var ar := []
		ar.resize(Mesh.ARRAY_MAX)
		ar[Mesh.ARRAY_VERTEX] = q.v
		ar[Mesh.ARRAY_COLOR] = q.c
		if q.u.size() == q.v.size(): ar[Mesh.ARRAY_TEX_UV2] = q.u
		FIRE.V8.corners(ar, q.v.size() / 4)
		im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
		im.surface_set_material(im.get_surface_count() - 1, _mats[key])
