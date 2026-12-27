# set 411zw: the first squares of a buff rise from a ring on the ground round the feet (own mesh, path in the vertex shader). bak-411zv -> g
import re

def do(src, dst, pairs):
    s = open(src, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (dst, s.count(a), a[:90])
        s = s.replace(a, b)
    open(dst, "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if crlf else s)

src = open("bak-411zv/afx_buf.gd", encoding="utf-8").read().replace("\r\n", "\n")
i = src.index("\t} else if (kind == 4) { // the burst")
j = src.index("\t} else if (kind == 5) {")
burst = src[i:j]                       # the old card of the burst goes
i = src.index("\t\telif first: # out of the burst")
j = src.index("\t\telse:\n\t\t\tvar g := (a + (h - born) * 7.0)")
first_ = src[i:j]

RISE = '''# 411zw (owner's video): the first squares of a buff. They start in a ring on the ground round the feet, shoot up and a little outwards like a wall round the creature, slow down, float, get smaller and go.
# One mesh with RISE_N squares, every square finds its own way in vertex(); front > 0.5 = the half of the ring before the creature, else the half behind it (hidden by the creatures).
const RISE_N := 260      # squares of one half in the mesh, a big creature uses all of them
const RISE_END := 0.74   # s: the last square is gone
const RISE := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
uniform vec3 col = vec3(1.0);
uniform vec3 deep = vec3(0.3);
uniform float h = 0.0;     // s since the start
uniform float seed = 0.0;
uniform vec2 body = vec2(0.6, 1.5); // half width, height of the creature
uniform float px = 0.03;   // one pixel of the creature
uniform float many = 120.0;
uniform float front = 0.0;
uniform float fade = 1.0;
uniform float tilt = 0.24;
varying flat vec4 tone;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 ramp(float x) { vec3 c = mix(deep, col, smoothstep(0.05, 0.42, x)); return mix(c, vec3(1.0), smoothstep(0.50, 0.92, x)); }
void vertex() {
	float i = UV2.x; float s = seed + front * 31.0;
	float n1 = hash(vec2(i, s)); float n2 = hash(vec2(i, s + 3.7)); float n3 = hash(vec2(i, s + 7.1)); float n4 = hash(vec2(i, s + 11.3)); float n5 = hash(vec2(i, s + 17.9));
	float q = (h - 0.06 * n5 * n5) / (0.46 + 0.10 * n3 + 0.12 * n4);
	float side = n1 < 0.5 ? -1.0 : 1.0; float u = abs(n1 * 2.0 - 1.0);
	float th = 1.5708 * side * pow(u, front > 0.5 ? 0.66 : 0.90); // more at the sides: the middle stays open
	float cz = cos(th) * (front > 0.5 ? 1.0 : -1.0);
	float e = 1.0 - pow(1.0 - clamp(q, 0.0, 1.0), 3.0); // fast, then it hangs
	float high = mix(0.08, 1.22, n3) * (cz > 0.0 ? 1.0 - 0.62 * cz * cz : 1.0); // those right before the creature stay low
	float R = body.x * (1.00 + 0.34 * n5) * (1.0 + (0.08 + 0.44 * n4) * e);
	vec2 at = vec2(sin(th) * R, body.y * (high * e + 0.10 * q * q) - tilt * R * cz);
	float big = 1.0 + floor(n2 * 2.80) + (cz > 0.35 ? 1.0 : (cz < -0.35 ? -1.0 : 0.0));
	big = max(1.0, ceil(big * (1.0 - 0.75 * smoothstep(0.45, 1.0, q)))); // whole pixels
	if (q < 0.0 || q > 1.0 || i >= many) big = 0.0;
	VERTEX = vec3(at + (UV - 0.5) * big * px, 0.0);
	float heat = mix(0.86, 0.50, smoothstep(0.02, 0.45, q)) + (n2 - 0.5) * 0.34 - 0.24 * smoothstep(0.65, 1.0, q);
	tone = vec4(ramp(clamp(heat, 0.0, 1.0)), smoothstep(0.0, 0.05, q) * (1.0 - smoothstep(0.78, 1.0, q)));
}
void fragment() {
	float a = tone.a * fade * 0.96;
	ALBEDO = tone.rgb * a; ALPHA = a;
}
"""

'''

DRAW = '''static func _rise(fx: Node3D, near: bool, prio: int, foot: Vector3, o: Dictionary, px: float) -> void: # 411zw
	var key := "rise%d" % int(near)
	if not fx.cards.has(key): fx.cards[key] = {"n": 0, "all": []}
	var p: Dictionary = fx.cards[key]
	if p["n"] >= p["all"].size():
		if not fx.has_meta("rise_mesh"):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in RISE_N:
				for c in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
					st.set_uv(c)
					st.set_uv2(Vector2(i, 0))
					st.add_vertex(Vector3(c.x, c.y, 0.0))
			fx.set_meta("rise_mesh", st.commit())
		if not fx.has_meta(key):
			var s := Shader.new()
			s.code = RISE % ("" if near else "stencil_mode read, compare_not_equal, 7;")
			fx.set_meta(key, s)
		var n := MeshInstance3D.new()
		n.mesh = fx.get_meta("rise_mesh")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 100.0
		var m := ShaderMaterial.new()
		m.shader = fx.get_meta(key)
		m.render_priority = prio
		m.set_shader_parameter("front", 1.0 if near else 0.0)
		m.set_shader_parameter("tilt", TILT)
		n.material_override = m
		fx.add_child(n)
		p["all"].append([n, m])
	var it: Array = p["all"][p["n"]]
	p["n"] += 1
	(it[0] as Node3D).visible = true
	(it[0] as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(fx.PITCH)), foot)
	var b: Vector2 = o.get("body", Vector2(0.6, 1.5))
	var c: Color = o["col"]
	var d: Color = o["deep"]
	var set_ := {"col": Vector3(c.r, c.g, c.b), "deep": Vector3(d.r, d.g, d.b), "h": o["h"], "seed": float(int(o["seed"]) % 97), "body": b, "px": px,
		"many": clampf(150.0 * sqrt(b.x * b.y / 1.28), 70.0, RISE_N), "fade": o["fade"]}
	for k in set_: (it[1] as ShaderMaterial).set_shader_parameter(k, set_[k])

'''

do("bak-411zv/afx_buf.gd", "g/scripts/ui/afx_buf.gd", [
    (burst, ""),
    (first_, ""),
    ("const COOL := [", RISE + "const COOL := ["),
    ("""		if h < 0.26:
			var big := clampf(maxf(tall * 1.35, rx * 2.7), 1.3, 5.5)
			for near in [0.0, 1.0]: # 411zv: half of the squares behind the creature
				card(fx, 4, near < 0.5, 114 if near < 0.5 else 123, Vector2(big, big) * 1.6, foot + fx._up() * tall * 0.36, o.merged({"front": near, "turn": dim}))
""", """		if h < RISE_END: # 411zw
			_rise(fx, false, 114, foot, o, minf(float(f["px"]), 0.05))
			_rise(fx, true, 123, foot, o, minf(float(f["px"]), 0.05))
"""),
    ("static var dim := 0.0 # 411zv: 0 = the squares behind the body keep their colour, 1 = they are darker\n", ""),
    ("# squares of light in the size of the creature's own pixels. buff = fly apart, then go round with the light · heal = come in to the body\n",
     DRAW + "# squares of light in the size of the creature's own pixels. buff = go round with the light (the first ones: _rise) · heal = come in to the body\n"),
    ("		var first: bool = i < 18\n", "		var m2 := k * 0.45\n		if not heal and i < 18: continue # 411zw: those were the burst, _rise draws it now (the numbers of the others stay)\n"),
    ("k * 0.28 if heal else (0.03 if first else 0.16 + k * 0.45)", "k * 0.28 if heal else 0.16 + m2"),
    ("		var near := 1.0 # 1 = before the body, -1 = behind it\n", ""),
    ("		if near < 0.0: c = Color(c.r, c.g, c.b) * lerpf(1.0, 0.5, dim) + Color(0, 0, 0, c.a - lerpf(1.0, 0.5, dim)) # darker, not thinner\n", ""),
    ('fx._disc("g2" if near < 0.0 else 2, p, sz * 0.5, c) # g2 = the same squares, hidden by the creatures', "fx._disc(2, p, sz * 0.5, c)"),
    ('	fx._disc("g2", Vector3.ZERO, 0.01, Color(1.0, 1.0, 1.0, 0.004))\n	fx._put(fx._ground, ["g2"])\n',
     '	_rise(fx, false, 114, Vector3.ZERO, o, 0.03)\n	_rise(fx, true, 123, Vector3.ZERO, o, 0.03)\n'),
])
# tidy: no helper name for the birth
p = "g/scripts/ui/afx_buf.gd"
s = open(p, encoding="utf-8", newline="").read()
s = re.sub(r"\t\tvar m2 := k \* 0\.45\r?\n", "", s).replace("0.16 + m2", "0.16 + k * 0.45")
open(p, "w", encoding="utf-8", newline="").write(s)

do("bak-411zv/attack_fx.gd", "g/scripts/ui/attack_fx.gd", [
    ('	_mats["g2"] = _mat(2, true, 115) # 411zv: squares behind a creature\n', ""),
    ('"u6", "tu", "g2"] + FIRE', '"u6", "tu"] + FIRE'),
])
d = open("bak-411zv-demo.gd", encoding="utf-8").read().replace("\r\n", "\n")
line = next(l for l in d.split("\n") if "BUF.dim > 0.5" in l) + "\n"
do("bak-411zv-demo.gd", "g/scripts/fx411_demo.gd", [
    (line, ""),
    ("		KEY_D: # 411zv\n			AFX.BUF.dim = 1.0 - AFX.BUF.dim\n			_text()\n			buffs()\n", ""),
])
do("g/out/chk411zv.gd", "g/out/chk411zw.gd", [
    ("	if A.size() > 5 and what != \"ring\": AFX.BUF.dim = float(A[5])\n", ""),
])
print("ok")
