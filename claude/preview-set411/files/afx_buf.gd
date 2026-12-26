extends RefCounted
# Set 411zc SAMPLE (owner 26 Dec: S1): shield, buffs and heal. Buffs + heal = thin beams of light that rise from the feet, the colour says which one;
# shield = a shell of honeycomb. Both: a torn ring on the ground, squares as big as the creature's own pixels, white -> colour -> deeper colour, no black edge.
# The blade of the plain hit (afx_hit.gd) is drawn here too (kinds 6 + 7). Shown only: reads nothing from the rules.
# Owner's answers: 0.40 real s at least at any speed · one picture per colour, at most 2 on one creature, the numbers all.
const LAST := 0.66    # s of fight time at x1
const LEAST := 0.40   # real seconds on screen at any speed
const MOST := 2       # pictures on one creature
const JOIN := 0.30    # s: the same colour again within this time belongs to the picture that is running
const LATE := 0.40    # s: from here on a picture is fading and may give its place to another colour
const CUT := 0.08     # s: how fast it gives way
# what the fight logs -> colour of the tag under the creature (battle_team.gd TAG_COL3)
const WHAT := {"armor": "shield", "heal": "heal", "hpUp": "heal", "healHitUp": "heal", "atkUp": "atk", "burnHitUp": "burn", "shockHitUp": "shock", "multiUp": "multi", "armorHitUp": "armhit"}
const TAG := {"shield": Color(0.25, 0.66, 1.0), "armhit": Color(0.25, 0.66, 1.0), "heal": Color("#7ee08f"), "atk": Color("#ff6b6b"), "burn": Color(1.0, 0.46, 0.08), "shock": Color("#ffe066"), "multi": Color("#b99cff")}
const HUE := {"shield": 0.05, "armhit": 0.05, "heal": 0.09, "atk": -0.04, "burn": -0.05, "shock": -0.07, "multi": 0.05} # the deeper colour at the end
const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform int kind = 0;
uniform vec3 col = vec3(1.0);
uniform vec3 deep = vec3(0.3);
uniform float h = 0.0;     // s since the start
uniform float seed = 0.0;
uniform vec2 size = vec2(2.0); // quad, world units
uniform vec2 body = vec2(0.6, 1.5); // half width, height of the creature
uniform float way = 1.0;
uniform float front = 0.0;
uniform float fade = 1.0;   // 1 = full, 0 = given way to a newer one
uniform float turn = 0.0;   // blade: how it lies
uniform float flip = 1.0;   // blade: -1 = goes upwards
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
vec3 ramp(float x) { vec3 c = mix(deep, col, smoothstep(0.05, 0.42, x)); return mix(c, vec3(1.0), smoothstep(0.50, 0.92, x)); }
float hexd(vec2 p) { p = abs(p); return max(dot(p, vec2(0.5, 0.8660254)), p.x); } // 0 middle .. 0.5 edge
vec4 hexa(vec2 p) { vec2 r = vec2(1.0, 1.7320508); vec2 a = mod(p, r) - r * 0.5; vec2 b = mod(p - r * 0.5, r) - r * 0.5; vec2 g = dot(a, a) < dot(b, b) ? a : b; return vec4(g, p - g); }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, -1.0);
	vec2 w = vec2(p.x * size.x * 0.5, (1.0 - UV.y) * size.y); // from the feet
	vec3 c = vec3(0.0); float a = 0.0;
	float on = smoothstep(0.0, 0.05, h);
	if (kind == 0) { // strands of light round the body
		float y = w.y / body.y; float x = w.x / body.x; // straight thin beams side by side, each with its own height, soft at the top: not flames
		float cn = 0.0; float best = 0.0; float ht = 0.0;
		for (int o = 0; o < 3; o++) {
			float fo = float(o); float N = 5.5 + 4.0 * fo; float u = (w.x + (hash(vec2(fo, seed)) - 0.5) * 0.4) * N; float id = floor(u); float f = fract(u) - 0.5;
			float r1 = hash(vec2(id, seed + fo * 13.0)); float r2 = hash(vec2(id + 41.0, seed + fo * 7.0));
			float t = h - r2 * 0.13; float top = mix(0.45, 1.30, r1) * smoothstep(0.0, 0.15, t) * (1.0 + 0.35 * max(t, 0.0)); float bot = 1.25 * smoothstep(0.20, 0.62, t) * mix(0.6, 1.0, r1);
			float half_ = mix(0.16, 0.40, r2) * (1.0 - smoothstep(0.30, 0.66, h) * 0.6);
			float core = 1.0 - smoothstep(half_ * 0.55, half_, abs(f));
			float al = core * (1.0 - smoothstep(top * 0.35, top, y)) * smoothstep(bot - 0.10, bot + 0.18, y + 0.10) * step(0.30, r1 + 0.22 * fo) * (1.0 - 0.28 * fo);
			best = max(best, al); cn += al * 0.35;
		}
		float wide = 1.0 - smoothstep(0.86, 1.22, abs(x));
		float low = front > 0.5 ? (1.0 - smoothstep(0.12, 0.42 + 0.35 * abs(x), y)) * mix(0.45, 1.0, smoothstep(0.35, 0.95, abs(x))) : 1.0;
		float off = 1.0 - smoothstep(0.40, 0.66, h);
		float v = clamp(best * 0.85 + cn * 0.45, 0.0, 1.15) * wide * low * off * on * smoothstep(0.0, 0.03, y);
		float heat = clamp(v * 0.95 - h * 0.62 - y * 0.12 + 0.10, 0.0, 1.0);
		float mist = (1.0 - smoothstep(0.0, 0.9, y)) * wide * low * off * on * 0.30;
		c = ramp(heat) * v * 0.98 + col * mist * 0.8; a = clamp(v * 0.80 + mist * 0.35, 0.0, 1.0);
	} else if (kind == 1) { // light on the ground (flat quad): a torn ring that opens + a soft pool
		float r = length(p);
		float rr = mix(0.25, 0.80, smoothstep(0.0, 0.20, h));
		float an = atan(p.y, p.x);
		float n = vn(vec2(cos(an), sin(an)) * 5.0 + seed + r * 2.0) * 0.6 + vn(vec2(cos(an), sin(an)) * 13.0 + seed) * 0.4;
		float off = 1.0 - smoothstep(0.28, 0.66, h);
		float ring = smoothstep(0.10, 0.42, (1.0 - abs(r - rr) / 0.085) * 0.75 + (n - 0.5) * 1.1 - (1.0 - off) * 0.7);
		float pool = exp(-r * r * 5.0) * (1.0 - smoothstep(0.7, 1.0, r)) * off * 0.75;
		ring *= 1.0 - smoothstep(0.90, 1.0, r);
		c = ramp(clamp(0.58 - h * 0.85 + n * 0.20, 0.0, 1.0)) * ring * on * 0.85 + col * pool * on * 0.9; a = ring * on * 0.62 + pool * on * 0.30;
	} else if (kind == 3) { // honeycomb shell: only some cells light up, a wave runs over it, the middle stays free
		float grow = mix(1.30, 1.0, smoothstep(0.0, 0.10, h)); p *= 1.28 * grow;
		float r = length(p);
		float z = sqrt(max(0.0, 1.0 - r * r));
		vec2 s = p / (0.62 + 0.38 * z); s = p * (1.0 + 0.55 * (1.0 - z)); 
		vec4 g = hexa(s * vec2(size.x / size.y, 1.0) * 3.3 + vec2(seed * 0.0, 0.5));
		float e = hexd(g.xy); float id = hash(floor(g.zw * 4.0 + 0.5) + 3.0);
		float wave = (g.z * 0.10 * way + g.w * 0.13) + 0.5; // low behind → high in front
		float t = h - wave * 0.20 - id * 0.05;
		float lit = smoothstep(0.0, 0.03, t) * exp(-max(t, 0.0) * mix(4.0, 9.0, id));
		float off = 1.0 - smoothstep(0.34, 0.66, h + id * 0.12);
		float inside = 1.0 - smoothstep(0.985, 1.0, r);
		float line = smoothstep(0.425, 0.475, e);
		float edge = smoothstep(0.55, 1.0, r);
		float rim = smoothstep(0.90, 0.975, r) * inside;
		float broken = smoothstep(0.30, 0.55, vn(vec2(atan(p.y, p.x) * 2.6 + seed, h * 4.0)) + off * 0.35);
		float patch_ = smoothstep(0.42, 0.62, vn(g.zw * 0.55 + seed)); // whole areas of the honeycomb stay dark
		float la = line * (0.04 + 0.50 * edge * patch_ + 1.0 * lit * patch_) * off;
		float fill = (0.03 + 0.16 * edge + 0.95 * lit * patch_ * (0.45 + 0.55 * smoothstep(0.1, 0.5, e))) * off;
		float ra = rim * mix(0.25, 1.0, broken) * off;
		float cool = 0.55 - h * 0.55;
		c = (ramp(clamp(cool + lit * 0.55, 0.05, 1.0)) * la * 0.9 + ramp(clamp(cool * 0.7 + lit * 0.30, 0.08, 0.7)) * fill * 0.75 + ramp(clamp(cool + 0.22, 0.0, 1.0)) * ra) * inside * on;
		a = clamp(la * 0.65 + fill * 0.55 + ra * 0.85, 0.0, 1.0) * inside * on;
	} else if (kind == 6) { // the plain hit: a swept blade of light, torn at the tail, with a soft dark copy behind it
		p *= 1.25; p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; // room for a turned blade
		vec2 s = p; s.x *= way; float c0 = cos(-0.35); float s0 = sin(-0.35); s = mat2(vec2(c0, s0), vec2(-s0, c0)) * s;
		vec2 o = s - vec2(-0.80, -0.52); float r = length(o); float an = atan(o.y, o.x); // 0 = right, 1.57 = up
		float q = (1.75 - an) / 2.15; // 0 start above-behind .. 1 low in front
		float head = smoothstep(0.0, 0.075, h) * 1.02; float tail = smoothstep(0.05, 0.24, h) * 0.98;
		float along = clamp((q - tail) / max(head - tail, 0.02), 0.0, 1.0);
		float inq = smoothstep(0.0, 0.02, q - tail) * (1.0 - smoothstep(0.0, 0.012, q - head));
		float fat = 0.330 * pow(along, 0.75) * pow(max(0.0, 1.0 - along), 0.62) * 1.75;
		float streak = vn(vec2(r * 34.0 + seed, q * 2.4 - h * 6.0)) * 0.6 + vn(vec2(r * 80.0 + seed, q * 4.0 - h * 9.0)) * 0.4;
		float R = 1.02; float dd = (R - r) / max(fat, 0.002); // 0 outer edge .. 1 inner
		float body_ = smoothstep(0.0, 0.10, dd) * (1.0 - smoothstep(0.25, 1.0, dd + (streak - 0.5) * 1.5 * (1.15 - along * 0.6)));
		float v = body_ * inq * smoothstep(0.02, 0.22, along + (streak - 0.5) * 0.45);
		float heat = clamp(1.10 - dd * 0.75 - (1.0 - along) * 0.45 - h * 1.1, 0.0, 1.0);
		float glow = exp(-pow((R - r - 0.03) / 0.085, 2.0)) * inq * along * 0.55 * (1.0 - smoothstep(0.12, 0.26, h));
		float dark = exp(-pow((R - r - fat * 0.45) / (fat * 0.85 + 0.035), 2.0)) * inq * smoothstep(0.05, 0.5, along) * 0.62;
		c = ramp(heat) * v * 1.05 + col * glow * 0.6; a = max(v * 0.94, 0.0); 
		c += deep * 0.16 * dark * (1.0 - a); a = a + dark * (1.0 - a);
	} else if (kind == 7) { // light point of the hit: short needles from one point
		float r = length(p); float an = atan(p.y, p.x) / 6.2831853 + 0.5; float N = 15.0; float id = floor(an * N); float f = fract(an * N) - 0.5;
		float L = mix(0.25, 1.0, hash(vec2(id, seed))) * smoothstep(0.0, 0.06, h); float ww = 0.17 * (1.0 - r / max(L, 0.01));
		float off = 1.0 - smoothstep(0.06, 0.17, h);
		float v = (1.0 - smoothstep(ww * 0.6, ww, abs(f))) * step(r, L) * step(0.10 + 0.5 * smoothstep(0.02, 0.17, h), r + 0.1);
		float g = exp(-r * r * 16.0) * front; // the soft light only with the first blade (no strobe)
		c = (ramp(clamp(1.1 - h * 3.0, 0.3, 1.0)) * v + mix(col, vec3(1.0), 0.6) * g * 0.75) * off; a = clamp(v * 0.8 + g * 0.35, 0.0, 1.0) * off;
	}
	ALBEDO = c * fade; ALPHA = clamp(a, 0.0, 1.0) * fade;
}
"""

static func color(kind: String) -> Color:
	var c: Color = TAG[kind]
	return c if kind in ["shield", "armhit", "burn"] else Color.from_hsv(c.h, minf(1.0, c.s * 1.45), 1.0)
static func deep(kind: String) -> Color:
	return Color.from_hsv(fposmod(color(kind).h + float(HUE[kind]), 1.0), 0.95, 0.62)
static func speed(rate: float) -> float: # how fast a picture runs through its fight time, so that it stays LEAST
	return minf(1.0, LAST / (LEAST * maxf(rate, 0.01)))
static func left(f: Dictionary) -> float:
	return 1.0 - smoothstep(0.0, CUT, float(f["t"]) - float(f["cut"])) if f.has("cut") else 1.0
static func stands(v: Dictionary) -> Vector3: # where the creature is right now (it may be running)
	return (v["spr"] as Sprite3D).position

static func add(fx: Node3D, group: String, id: Variant, kind: String) -> void:
	var v: Variant = fx.stage.unit(group, id)
	if v == null or not is_instance_valid(v["spr"]) or v.get("down") == true:
		return
	var mine: Array = fx.bufs.filter(func(f: Dictionary) -> bool: return f["to"] == id and f["g"] == group and not f.has("cut"))
	for f in mine:
		if f["kind"] != kind: continue
		if float(f["t"]) < JOIN: return
		f["cut"] = float(f["t"])
		mine.erase(f)
		break
	if mine.size() >= MOST:
		if float(mine[0]["t"]) < LATE: return # the oldest is still bright: only the number of this one is shown
		mine[0]["cut"] = float(mine[0]["t"])
	fx._n += 1
	var b: Rect2 = fx.body(v["spr"])
	fx.bufs.append({"g": group, "to": id, "kind": kind, "t": 0.0, "seed": fx._n * 7919 + 17, "px": (v["spr"] as Sprite3D).pixel_size, "box": b,
		"tall": clampf(b.size.y, 0.9, 6.0), "rx": clampf(b.size.x * 0.5 + 0.14, 0.55, 4.0), "way": 1.0 if int(v["side"]) == 0 else -1.0})

static func step(fx: Node3D, dt: float) -> void:
	for f in fx.bufs: f["t"] = float(f["t"]) + dt * speed(fx.rate)
	fx.bufs = fx.bufs.filter(func(f: Dictionary) -> bool:
		var v: Variant = fx.stage.unit(f["g"], f["to"])
		return float(f["t"]) < LAST and left(f) > 0.0 and v != null and is_instance_valid(v["spr"]) and v.get("down") != true)

static func draw(fx: Node3D) -> void:
	for f in fx.bufs:
		var v: Dictionary = fx.stage.unit(f["g"], f["to"])
		var b: Rect2 = f["box"]
		var rx: float = f["rx"]
		var tall: float = f["tall"]
		var here := stands(v)
		var go: Vector3 = here - (v["home"] as Vector3)
		var at: Vector3 = here + fx._to_cam() * 0.5
		var foot: Vector3 = at + Vector3.RIGHT * b.get_center().x + fx._up() * b.position.y
		var o := {"col": color(f["kind"]), "deep": deep(f["kind"]), "h": f["t"], "seed": f["seed"], "way": f["way"], "body": Vector2(rx, tall), "fade": left(f)}
		card(fx, 1, true, 112, Vector2(rx, rx) * 3.3, (v["shadow"] as Node3D).position + Vector3(go.x, 0.04, go.z), o, true)
		if f["kind"] == "shield":
			card(fx, 3, false, 122, Vector2(rx * 2.0 * 1.12, tall + 0.36) * 1.28, at + Vector3.RIGHT * b.get_center().x + fx._up() * b.get_center().y, o)
		else:
			var wide := Vector2(rx * 3.0, tall * 1.7)
			card(fx, 0, true, 113, wide, foot + fx._up() * wide.y * 0.5, o)
			card(fx, 0, false, 122, wide, foot + fx._up() * wide.y * 0.5, o.merged({"front": 1.0}))
		_squares(fx, f, foot, o)

static func _squares(fx: Node3D, f: Dictionary, foot: Vector3, o: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"])
	for i in 14:
		var x := r.randf_range(-1.1, 1.1) * float(f["rx"])
		var t := float(f["t"]) - r.randf_range(0.02, 0.30)
		var stays := r.randf_range(0.24, 0.42)
		var y := r.randf_range(0.0, 0.8) * float(f["tall"])
		var sz: float = minf(float(f["px"]), 0.05) * float([1, 2, 2, 3][r.randi_range(0, 3)])
		if t < 0.0 or t > stays: continue
		var q := t / stays
		var c := Color.WHITE.lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.6, 1.0, q))
		fx._disc(2, foot + Vector3.RIGHT * x + fx._up() * (y + t * 1.8), sz * 0.5, Color(c.r, c.g, c.b, float(o["fade"]) * (1.0 - smoothstep(0.56, LAST, float(f["t"])))))

# ---------- quads with the shader above; one Shader for each stencil rule, the quads are used again (no compiling in the fight) ----------
static func _pool(fx: Node3D, below: bool, prio: int) -> Dictionary:
	var key := "%s%d" % ["u" if below else "", prio]
	if not fx.cards.has(key):
		fx.cards[key] = {"n": 0, "all": []}
	return fx.cards[key]

static func _shader(fx: Node3D, below: bool) -> Shader:
	var key := "shader_u" if below else "shader"
	if not fx.has_meta(key):
		var s := Shader.new()
		s.code = SHADER % ("stencil_mode read, compare_not_equal, 7;" if below else "")
		fx.set_meta(key, s)
	return fx.get_meta(key)

static func begin(fx: Node3D) -> void:
	for k in fx.cards: fx.cards[k]["n"] = 0
static func end(fx: Node3D) -> void:
	for k in fx.cards:
		var p: Dictionary = fx.cards[k]
		for i in range(p["n"], p["all"].size()): (p["all"][i][0] as Node3D).visible = false

static func card(fx: Node3D, kind: int, below: bool, prio: int, size: Vector2, at: Vector3, o: Dictionary, flat_: bool = false) -> void:
	var p := _pool(fx, below, prio)
	if p["n"] >= p["all"].size():
		var n := MeshInstance3D.new()
		if not fx.has_meta("card_mesh"):
			var q := QuadMesh.new()
			q.size = Vector2.ONE
			fx.set_meta("card_mesh", q)
		n.mesh = fx.get_meta("card_mesh")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 100.0
		var m := ShaderMaterial.new()
		m.shader = _shader(fx, below)
		m.render_priority = prio
		n.material_override = m
		fx.add_child(n)
		p["all"].append([n, m])
	var it: Array = p["all"][p["n"]]
	p["n"] += 1
	var n: MeshInstance3D = it[0]
	n.visible = true
	n.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2 if flat_ else -deg_to_rad(fx.PITCH)).scaled_local(Vector3(size.x, size.y, 1.0)), at)
	var c: Color = o["col"]
	var d: Color = o["deep"]
	var set_ := {"kind": kind, "col": Vector3(c.r, c.g, c.b), "deep": Vector3(d.r, d.g, d.b), "h": o["h"], "seed": float(int(o["seed"]) % 97), "size": size, "body": o.get("body", Vector2(0.6, 1.5)),
		"way": o["way"], "front": o.get("front", 0.0), "fade": o.get("fade", 1.0), "turn": o.get("turn", 0.0), "flip": o.get("flip", 1.0)}
	for k in set_: (it[1] as ShaderMaterial).set_shader_parameter(k, set_[k])

static func warm(fx: Node3D) -> void: # every look is drawn once when the fight opens (strength 0, nothing to see), so that nothing is prepared at the first shield
	begin(fx)
	var o := {"col": Color.WHITE, "deep": Color.WHITE, "h": 0.1, "seed": 0, "way": 1.0, "fade": 0.0}
	for k in [0, 1]: card(fx, k, true, 112 + (1 - k), Vector2.ONE, Vector3.ZERO, o)
	for k in [0, 3, 6]: card(fx, k, false, 122, Vector2.ONE, Vector3.ZERO, o)
	card(fx, 7, false, 121, Vector2.ONE, Vector3.ZERO, o)
	fx._disc(2, Vector3.ZERO, 0.01, Color(1.0, 1.0, 1.0, 0.004)) # the squares' material (shared with the big strikes) cost one frame of 0.2-0.3 s at its first use
	fx._put(fx._air, [2])
	fx._q = {}
