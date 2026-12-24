# set 339zzn: python p15.py <game root> — round / trophy / heart box: bench-style shadow, no wins / lives numbers, fizz.
# Works from the *.bak-s339zzn copies (made on the first run), so it can run again. Undo = put the copies back.
import os, re, shutil, sys
G = sys.argv[1]
def rd(p):
    f = os.path.join(G, p); b = f + '.bak-s339zzn'
    if not os.path.exists(b): shutil.copy2(f, b)
    return open(b, encoding='utf-8', newline='').read().replace('\r\n', '\n')
def wr(p, t): open(os.path.join(G, p), 'w', encoding='utf-8', newline='').write(t.replace('\n', '\r\n'))
def sub(t, a, b):
    assert t.count(a) == 1, (t.count(a), a[:90])
    return t.replace(a, b)
def cut(t, a, z, b=''): # from a up to (not with) z
    assert t.count(a) == 1, a[:90]
    i = t.index(a); return t[:i] + b + t[t.index(z, i):]

# 1 round_box.gd
p = 'scripts/ui/round_box.gd'; t = rd(p)
t = cut(t, '@export var num_size', '@export_group("Water")', '@export var shade_right := 17.0     # 339zzn: heart -> the shadow\'s half-dark line (= "รอบ" from the screen\'s left edge)\n')
t = sub(t, '@export var wave_per_speed := 0.012\n', '''@export var wave_per_speed := 0.012
@export_group("Fizz")              # 339zzn (owner C1 D1): soda bubbles in the coloured part, always; more and faster while pointed at
@export var fizz_rest := 0.4       # share of the bubbles alive while nothing points at the icon
@export var fizz_fast := 2.4       # clock speed while pointed at (1 = rest)
@export var fizz_in := 0.18        # s
@export var fizz_out := 0.7        # s
''')
t = sub(t, 'const TIP_GAP :=', 'const SHADE := preload("res://scripts/ui/bench_shadow.gd") # 339zzn (owner A1): the bench\'s own shadow = same ink, darkness, softness\nconst TIP_GAP :=')
t = sub(t, '# per icon: [node, level now, tilt, tilt speed]', '# per icon: [node, level now, tilt, tilt speed, pointed at 0..1, bubble clock]')
t = sub(t, '{"node": "Wins", "lv": -1.0, "t": 0.0, "v": 0.0}', '{"node": "Wins", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "ft": 3.0}')
t = sub(t, '{"node": "Lives", "lv": -1.0, "t": 0.0, "v": 0.0}', '{"node": "Lives", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "ft": 8.0}')
t = sub(t, 'func _ready() -> void:\n\t_texts()\n', 'func _ready() -> void:\n\t_make_shade()\n\t_texts()\n')
t = sub(t, '\tfor p in [["WinsNum", wins], ["LivesNum", lives]]:\n\t\tvar l := _num(p[0], rn)\n\t\tif l: l.text = str(p[1])\n', '')
t = cut(t, '# s339x G2: the two number labels', '# set 339q (game port)', '''# 339zzn: made here, not saved into the scene (shows in the editor too)
func _make_shade() -> void:
	if get_node_or_null("BoxShade") != null:
		return
	var c := ColorRect.new()
	c.name = "BoxShade"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADE.CODE
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("sig", SHADE.SIG)
	m.set_shader_parameter("reach", SHADE.REACH)
	m.set_shader_parameter("ink", SHADE.INK)
	m.set_shader_parameter("dark", SHADE.DARK)
	c.material = m
	add_child(c)
	move_child(c, 0)

''')
t = cut(t, '\t\tvar nl := get_node_or_null(String(ic.name) + "Num") as Label\n', '\t\tx += gap\n')
t = cut(t, '\tvar bd := get_node_or_null("Q1Band")', 'func _ink_w(', '''	var bs := get_node_or_null("BoxShade") as Control # from past the screen's left edge to the heart, dividers' height
	if bs:
		var pad := SHADE.SIG * SHADE.REACH # the blur outside the box
		var x0: float = (get_global_transform().affine_inverse() * Vector2.ZERO).x - pad.x
		var bh := dh + 2.0 * SHADE.GROW.y
		var r := Rect2(x0, yc - bh / 2.0, li.position.x + li.size.x + shade_right - x0, bh).grow_individual(pad.x, pad.y, pad.x, pad.y)
		if not bs.position.is_equal_approx(r.position) or not bs.size.is_equal_approx(r.size):
			bs.position = r.position; bs.size = r.size
			(bs.material as ShaderMaterial).set_shader_parameter("px", r.size)

''')
t = sub(t, '\t\tmat.set_shader_parameter("wave", idle_wave + absf(s.v) * wave_per_speed)\n', '''		mat.set_shader_parameter("wave", idle_wave + absf(s.v) * wave_per_speed)
		if not Engine.is_editor_hint():
			s.f = move_toward(s.f, 1.0 if over else 0.0, dt / (fizz_in if over else fizz_out))
			s.ft += dt * lerpf(1.0, fizz_fast, s.f)
			mat.set_shader_parameter("fizz_t", s.ft)
			mat.set_shader_parameter("fizz", lerpf(fizz_rest, 1.0, s.f))
			mat.set_shader_parameter("stir", s.f)
''')
assert 'Num"' not in t.replace('"RoundNum"', '') and 'num_gap' not in t and 'band_' not in t
wr(p, t)

# 2 bench_hand.gd: the box ends at the heart again
p = 'scripts/ui/bench_hand.gd'; t = rd(p)
t = cut(t, '\tvar num := get_node_or_null(String(info_path) + "Num")', '\tvar fight :=')
t = sub(t, '(inv * (num if num else info).get_global_rect().end).x + (gap * 0.5 if num else gap)', '(inv * info.get_global_rect().end).x + gap')
assert not re.search(r'\bnum\b', t), 'num still used'
wr(p, t)

# 3 water shader: bubbles + the light that leans with the water
p = 'data/ui_shop/s339p/liquid_fill.gdshader'; t = rd(p)
t = sub(t, '\nfloat ink(sampler2D tex, vec2 uv) {', '''
// set 339zzn (owner C1 D1): soda bubbles rise in the coloured part; pointed at = more of them, faster, and a light that leans with the water
uniform float fizz_t = 0.0;        // bubble clock (round_box.gd)
uniform float fizz : hint_range(0.0, 1.0) = 0.4; // share of the bubbles alive
uniform float stir : hint_range(0.0, 1.0) = 0.0; // pointed at
const int BUBBLES = 16;

float rnd(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

float ink(sampler2D tex, vec2 uv) {''')
t = sub(t, '\t// 1 px dark outline outside the icon ink\n', '''	// light in the water: flat, slanted with the tilt (the only thing that shows a slosh when the icon is full)
	float ly = uv.y + tilt * 1.6 * (uv.x - 0.5) + 0.02 * sin(uv.x * 7.0 + fizz_t * 1.7);
	float lit = smoothstep(0.34, 0.36, ly) * (1.0 - smoothstep(0.44, 0.46, ly)) + smoothstep(0.50, 0.52, ly) * (1.0 - smoothstep(0.54, 0.56, ly));
	col = mix(col, vec3(1.0), lit * wet * stir * 0.16);
	float asp = TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x; // icon width / height
	float px = fwidth(uv.y);
	vec2 q = vec2(uv.x * asp, uv.y);
	float bub = 0.0;
	for (int i = 0; i < BUBBLES; i++) {
		float n = float(i);
		float t = fizz_t * mix(0.15, 0.25, rnd(n + 1.0)) + rnd(n + 40.0);
		float k = fract(t);                              // 0 = bottom, 1 = top
		float s = n * 7.0 + mod(floor(t), 64.0) * 3.7;   // a new place and size on every trip
		float y = 1.04 - 1.08 * pow(k, 1.2);
		float x = 0.06 + 0.88 * rnd(s) + 0.012 * sin(k * 16.0 + n) + tilt * 0.6 * k;
		float r = mix(0.03, 0.066, rnd(s + 2.0)) * mix(0.6, 1.0, k) * smoothstep(n / float(BUBBLES), (n + 1.0) / float(BUBBLES), fizz);
		vec2 c0 = vec2(x * asp, y);
		float d = distance(q, c0);
		if (r < px || d > r + px) continue;
		float inside = 0.0; // fades out before it touches the icon's edge
		for (int j = 0; j < 8; j++) {
			float a = float(j) * 0.7854;
			vec2 dir = vec2(cos(a) / asp, sin(a));
			inside += ink(TEXTURE, vec2(x, y) + dir * (r + 0.015)) + ink(TEXTURE, vec2(x, y) + dir * (r + 0.05));
		}
		float sy = 1.0 - level - tilt * calm * (x - 0.5); // pops at the surface
		float vis = smoothstep(0.7, 1.0, inside / 16.0) * smoothstep(0.0, 0.05, y - r - sy + 0.05 * (1.0 - calm)) * smoothstep(0.0, 0.08, k);
		float disc = 1.0 - smoothstep(r - 0.5 * px, r + 0.5 * px, d);
		float rim = disc * smoothstep(r - 1.8 * px, r - 0.8 * px, d);
		float glint = 1.0 - smoothstep(0.22 * r, 0.22 * r + px, distance(q, c0 + vec2(-0.32, -0.36) * r));
		bub = max(bub, vis * max(max(disc * 0.24, rim * 0.62), glint * 0.9));
	}
	col = mix(col, vec3(1.0), bub * wet);
	// 1 px dark outline outside the icon ink
''')
wr(p, t)

# 4 prep_layout.tscn: the baked band and the old corner darkness under it go
p = 'scenes/prep_layout.tscn'; t = rd(p)
for n in ('E4Fade" type="TextureRect" parent="Tray"]', 'Q1Band" type="Control" parent="Tray/RoundBox"]'):
    t = cut(t, '[node name="' + n, '\n[node ')
    t = t.replace('\n\n\n[node ', '\n\n[node ')
for i in ('339_e4', '339zm_band'):
    t, k = re.subn(r'\[ext_resource [^\n]*id="%s"\]\n' % i, '', t); assert k == 1 and i not in t, i
wr(p, t)
print('p15 ok', G)
