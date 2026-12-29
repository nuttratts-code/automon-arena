# set 411j SAMPLE, look 5: many cards of ONE wispy picture, as in the owner's tutorial clip (Le Lu, "Fire Dynamic"), own code.
# 5 = fine strands · 6 = the same fire on the creatures' own pixel size, flat colours (shown to the owner as 5B).
# Every card is worked out from seed + time, so seek() works. Picture = Effect Texture Maker, "Explosion2", CC0.
const BELOW := "stencil_mode read, compare_not_equal, 7;"
static var tex: Texture2D = null

const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform sampler2D pic : filter_linear_mipmap, repeat_disable;
uniform float px_w = 0.02;
uniform vec3 up_v = vec3(0.0, 1.0, 0.0);
uniform bool pixel = false;
varying flat vec4 card; // age 0..1 · turn · heat · strength
varying flat vec2 size;
varying vec2 at;
void vertex() { card = COLOR; size = UV2; at = vec2(VERTEX.x, dot(VERTEX, up_v)); }
void fragment() {
	vec2 uv = UV;
	if (pixel) {
		vec2 d = (floor(at / px_w) + 0.5) * px_w - at;
		uv += vec2(d.x, -d.y) / size;
	}
	vec2 c = uv - 0.5;
	float r = length(c) * 2.0;
	float an = card.g * 6.2832;
	vec2 q = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * c * 0.46 + 0.13 * vec2(sin(an * 7.0), cos(an * 11.0)); // closer in than the whole picture: strands stay wide enough to be seen
	float l = pixel ? textureLod(pic, q + 0.5, 2.6).r : texture(pic, q + 0.5, 0.0).r;
	float age = card.r;
	// the older the card, the more of it is eaten away: first the thin parts, last the bright strands
	float eat = mix(0.15, 0.58, smoothstep(0.05, 0.80, age)) + 0.75 * smoothstep(0.45, 1.0, r);
	float a = smoothstep(eat, eat + (pixel ? 0.02 : 0.16), l);
	float hot = clamp(card.b * (0.24 + 0.72 * l) * (1.14 - 0.88 * age), 0.0, 1.0);
	vec3 col;
	if (pixel) {
		if (hot < 0.24) col = vec3(0.40, 0.03, 0.03);
		else if (hot < 0.40) col = vec3(0.80, 0.12, 0.02);
		else if (hot < 0.62) col = vec3(0.98, 0.36, 0.03);
		else if (hot < 0.86) col = vec3(1.0, 0.66, 0.12);
		else col = vec3(1.0, 0.88, 0.42);
	} else {
		col = mix(vec3(0.30, 0.02, 0.01), vec3(0.80, 0.11, 0.01), smoothstep(0.10, 0.30, hot));
		col = mix(col, vec3(0.98, 0.34, 0.02), smoothstep(0.30, 0.52, hot));
		col = mix(col, vec3(1.0, 0.66, 0.12), smoothstep(0.55, 0.80, hot));
		col = mix(col, vec3(1.0, 0.90, 0.50), smoothstep(0.84, 1.0, hot));
	}
	// smoke: what is left of the oldest cards, dark and thin
	float sm = smoothstep(0.80, 0.92, age);
	col = mix(col, vec3(0.07, 0.035, 0.04), sm);
	a *= card.a * mix(1.0, 0.42, sm);
	ALBEDO = col * a;
	ALPHA = a;
}
"""

static func mats(fx: Node3D) -> void:
	if tex == null: # 411l: one place for the demo, perf411.gd and the shots
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://art/fx411/wisp.png"))
		im.convert(Image.FORMAT_L8)
		im.generate_mipmaps()
		tex = ImageTexture.create_from_image(im)
	for l in [5, 6]:
		for k in ["xu", "xf"]:
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = SH.replace("%s", BELOW if k == "xu" else "")
			m.set_shader_parameter("pic", tex)
			m.set_shader_parameter("pixel", l == 6)
			m.render_priority = 116 if k == "xu" else 121
			fx._mats[k + str(l)] = m

# one flame = a stream of cards from the foot up, wide low, narrow at the tip. Cards go into `out`, the caller sorts them (old ones first)
static func _flame(out: Array, r: RandomNumberGenerator, foot: Vector3, up: Vector3, hi: float, wide: float, lean: float, n: int, t: float, heat: float) -> void:
	var ph := r.randf() * TAU
	for i in n:
		var life := r.randf_range(0.42, 0.60)
		var age := fposmod((float(i) + r.randf() * 0.7) / float(n) + t / life, 1.0)
		var side := r.randf_range(-1.0, 1.0)
		var turn := r.randf()
		var s := r.randf_range(0.82, 1.18)
		var w := wide * s * lerpf(0.50, 1.0, smoothstep(0.0, 0.25, age)) * lerpf(1.0, 0.42, smoothstep(0.30, 0.95, age))
		var h := w * lerpf(1.45, 2.5, age)
		var y := hi * pow(age, 0.88)
		var x := lean * age * age + side * wide * 0.30 * (1.0 - 0.45 * age) + sin(ph + age * 5.0 - t * 9.0) * wide * 0.24 * age
		out.append([age, foot + Vector3.RIGHT * x + up * (y + h * 0.34), w, h, Color(age, turn, heat * (1.0 - 0.42 * absf(side)), 1.0)])

static func _lay(fx: Node3D, key: String, cards: Array, strength := 1.0) -> void:
	if not fx._mats.has(key): return
	var up: Vector3 = fx._up()
	cards.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	if not fx._q.has(key): fx._q[key] = []
	for c in cards:
		var x: Vector3 = Vector3.RIGHT * c[2] * 0.5
		var y: Vector3 = up * c[3] * 0.5
		var p: Vector3 = c[1]
		var k: Color = c[4]
		k.a *= strength
		fx._q[key].append([p - x + y, p + x + y, p + x - y, p - x - y, k, Vector2(c[2], c[3])])

static func fire(fx: Node3D, f: Dictionary, look: int, foot: Vector3, hw: float, h: float) -> void:
	var up: Vector3 = fx._up()
	var tall: float = f["tall"]
	for k in ["xu", "xf"]:
		fx._mats[k + str(look)].set_shader_parameter("px_w", f["px"])
		fx._mats[k + str(look)].set_shader_parameter("up_v", up)
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 11
	var t := h + 0.6
	var back := []
	for a in BACK: _flame(back, r, foot + Vector3.RIGHT * hw * a[0] + up * -0.12, up, tall * a[1], hw * a[2], hw * a[3], a[4], t, 1.0)
	_lay(fx, "xu%d" % look, back)
	var front := []
	for a in FRONT: _flame(front, r, foot + Vector3.RIGHT * hw * a[0] + up * (a[5] - 0.10), up, tall * a[1], hw * a[2], hw * a[3], a[4], t, 0.95)
	_lay(fx, "xf%d" % look, front)

# across · height · width · lean at the tip · cards (· up from the feet). Unequal on purpose: gaps between the tips
static var BACK := [[-0.80, 1.00, 0.46, -0.14, 8], [-0.44, 1.95, 0.56, -0.22, 11], [0.02, 1.35, 0.56, 0.10, 9], [0.40, 2.45, 0.62, 0.24, 13], [0.84, 1.20, 0.48, 0.20, 8]]
static var FRONT := [[-0.88, 0.62, 0.34, -0.05, 7, 0.00], [-0.52, 0.30, 0.24, 0.04, 5, -0.14], [0.50, 0.34, 0.26, -0.04, 5, -0.16], [0.90, 0.74, 0.38, 0.08, 8, -0.02]]

static func way(fx: Node3D, f: Dictionary, look: int, foot: Vector3, along: Vector3, h: float, al: float) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 5
	var cards := []
	for i in 21:
		var q := (float(i) + r.randf()) / 21.0
		var k := smoothstep(0.05, 1.0, q) * r.randf_range(0.55, 1.0)
		if k < 0.12: continue
		_flame(cards, r, foot + along * q + fx._up() * r.randf_range(-0.06, 0.05), fx._up(), 0.66 * k, 0.34 * k, -0.20 * k, 6, h + 0.6, 0.95)
	_lay(fx, "xf%d" % look, cards, al)
