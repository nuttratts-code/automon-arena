# set 411zzm: the picked VFX of s411fx/g -> the main sample s339zzf/g, without the fires that were not picked and without Vefects.
# python -I build.py   (reads s411fx/g only; can be run again; back-up of the main sample = s339zzf/bak-411zzm-*)
import re, os
S = 'D:/GitHub/automon-scratch/s411fx/g/'
T = 'D:/GitHub/automon-scratch/s339zzf/g/'
U = 'scripts/ui/'


def rd(p): return open(p, 'rb').read().decode('utf-8').replace('\r\n', '\n')


def wr(p, s):
    crlf = os.path.exists(p) and b'\r\n' in open(p, 'rb').read()
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'wb').write((s.replace('\n', '\r\n') if crlf else s).encode('utf-8'))
    print('wrote', p[len(T):], s.count('\n'), 'lines', 'crlf' if crlf else 'lf')


def one(s, a, b):  # exactly one place
    assert s.count(a) == 1, (s.count(a), a[:90])
    return s.replace(a, b)


def cut(s, a, b, put=''):  # from a (gone) up to b (stays)
    assert s.count(a) == 1, (s.count(a), a[:90])
    i = s.index(a)
    j = s.index(b, i + len(a))
    return s[:i] + put + s[j:]


# ---------- afx_look8.gd: only the parts the others use: burnt mark, kept meshes, neighbours ----------
s = rd(S + U + 'afx_look8.gd')
head = '''extends RefCounted
# set 411: what the effects share: the burnt mark on the ground, meshes that are built once per strike and then moved by the shader, the bodies beside the target.
# 411zzm: the flames that once were look 8 are not here any more (they stay in the s411fx sample).
const BELOW := "stencil_mode read, compare_not_equal, 7;"
'''
s = head + s[s.index('const GONE :='):]
s = cut(s, 'const TALL := [0.46', 'const PACE :=')
s = cut(s, 'const SH := """', '# the ground is hit too')
s = one(s, 'SH_MARK.replace("%s", V5.BELOW)', 'SH_MARK.replace("%s", BELOW)')
s = cut(s, '\tfor k in ["xu", "xf"]:\n', '# ---------- parts:', '\n')
s = cut(s, 'static func _flame(', '# ---------- 411m')
near = s[s.index('# 411r: the bodies beside the target'):s.index('# does this flame or strand ever lie')]
s = s[:s.index('# across · height · width · lean')] + near.rstrip('\n') + '\n'
wr(T + U + 'afx_look8.gd', s)

# ---------- afx_fire.gd: colours + the round light on the ground ----------
s = rd(S + U + 'afx_fire.gd')
consts = s[s.index('const NIGHT :='):s.index('const GLOW :=')]
k1 = s[s.index('\t} else if (kind == 1) {\n') + len('\t} else if (kind == 1) {\n'):s.index('\t} else if (kind == 2)')]
k1 = re.sub(r'^\t\t', '\t', k1, flags=re.M)
s = '''extends RefCounted
# set 411: the fire of attack_fx.gd: its colours and the light it throws on the ground. The fire itself = afx_swirl.gd (all three forms).
const V8 := preload("res://scripts/ui/afx_look8.gd")
const SWIRL := preload("res://scripts/ui/afx_swirl.gd")
''' + consts + '''
# a round light on the ground, under the creatures
const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
varying flat vec4 tint; // colour · strength
void vertex() { tint = COLOR; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float al = tint.a;
	vec3 c; float a;
''' + k1 + '''	ALBEDO = c * al;
	ALPHA = clamp(a * al, 0.0, 1.0);
}
"""

static func mats(fx: Node3D) -> void:
	V8.mats(fx)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SH % V8.BELOW
	m.render_priority = 112
	fx._mats["u1"] = m
'''
wr(T + U + 'afx_fire.gd', s)

# ---------- afx_swirl.gd: the picked fire ----------
s = rd(S + U + 'afx_swirl.gd')
s = '''extends RefCounted
# set 411: the fire of the three forms (OK by the owner 27 Dec): ribbons of flame wound into a ball that bursts into square pixels at the hit (number + jolt = the burst).
# form 1 = a small ball thrown in an arc, form 2 = one big shooting star, form 3 = the ball closes round the target.
# Drawn from seed + time only. One mesh per strike and part (Keep of afx_look8.gd); everything moves in the shader.
const V8 := preload("res://scripts/ui/afx_look8.gd")
const ROWS := 9 # a sheet of flame bends round the ball, so it is cut across too
const END := 0.95
''' + s[s.index('# 411zs: form 1 = a small ball'):]
s = cut(s, 'varying vec2 axv;', 'varying vec2 ll;')
s = cut(s, 'vec3 tones5(', 'vec3 fire(float h)')
s = cut(s, 'void vertex() {\n\tk0 = CUSTOM0; vis_all();\n}\n', '"""\n')
s = cut(s, '# the way of a ribbon. The same sums', 'const PATH := """')
s = cut(s, '// look 5, F2\'s cone:', '// look 8 (set 411zq)')
s = cut(s, '// out: x, y (from the foot), side, half width\n', '"""\n\nconst REST')
s = one(s, ' axv = vec2(0.0, 1.0);', '')
s = cut(s, '\t} else if (k0.x < 0.25) { // look 6: as a ribbon', '\t} else if (k0.x < 10.5) { // square')
s = cut(s, '\t} else { // 12 = the flash · 13 = the ball', '\t\tfloat r = CUSTOM1.z * 2.0;', '\t} else { // 12 = the flash | x · y · radius\n')
s = cut(s, '\t\tif (k0.x > 13.5) p +=', '\t\tg = vec4(c2 * 2.0')
s = cut(s, '\t} else if (k0.x < 0.4) { // looks 6 + 7: e =', '\t} else if (k0.x < 10.5) {\n\t\tfloat r = max')
s = one(s, '\t} else if (k0.x < 12.5) { // the flash', '\t} else { // the flash')
s = cut(s, '\t} else if (k0.x > 13.5) { // look 5: warm light', '\tALBEDO = c * fade;', '\t}\n')
s = one(s, 'var head := SH.substr(0, SH.find("void vertex()"))', 'var head := SH')
s = one(s, 'V5.BELOW', 'V8.BELOW')
s = one(s, ' * (BALL[int(f["lv"]) - 1] if pick == 8 else 1.0)', ' * BALL[int(f["lv"]) - 1]')
s = one(s, '"way9", [pick, r["feet"], r["to"]]', '"way9", [r["feet"], r["to"]]')
s = one(s, '"way9", [pick], Vector3.ZERO', '"way9", [], Vector3.ZERO')
assert s.count('"fire9", [pick, hw, foot]') == 2
s = s.replace('"fire9", [pick, hw, foot]', '"fire9", [hw, foot]')
# the way of a runner: pixel sparks only (nobody runs "for now", attack_fx.gd runs)
i = s.index('\tif pick >= 5: # owner 411zn')
j = s.index('\t\treturn [["xu9", sp]]\n', i)
body = s[i:j].split('\n', 1)[1]
k = s.index('static func _square(')
s = s[:i] + re.sub(r'^\t', '', body, flags=re.M) + '\treturn [["xu9", sp]] # low on the ground: the creatures stand before it\n\n' + s[k:]
s = one(s, '\tvar sd := s.randf()\n\tvar px := minf(float(f["px"]), 0.05)\n\tvar sp', '\ts.randf() # kept: the squares stay where the owner saw them\n\tvar px := minf(float(f["px"]), 0.05)\n\tvar sp')
s = cut(s, '# where a ribbon is at the hit:', 'static func _make(')
s = cut(s, '\tvar m := pick\n', '\tvar bz: float', '\tvar lv: int = f["lv"]\n\tvar many := 2 + lv\n')
s = cut(s, '\tvar ball := _ball(f) # look 8\n', '\tvar cut: int', '''	var ball := _ball(f)
	var right: bool = (f["run"]["to"] as Vector3).x > 0.0 if f["run"] != null else int(fx.stage.unit(f["g"], f["to"])["side"]) == 1
	var bits := (0.0 if right else 8.0) + (4.0 if lv < 3 else 0.0)
''')
s = cut(s, '\tvar seg: int = {5: 96', '\tvar front := rib.duplicate()', '''	for i in many:
		for k in cut:
			for r in ROWS:
				rib.append([foot, Color(20.0 + bits, i, float(k) / cut, float(k + 1) / cut), Color(ball, tall, sd, many), Color(lo, hi, px, r), Color(1, 1, 1, 1)])
''')
s = cut(s, '\tif m >= 5 and m < 8: rib.push_front', '\t# streaks: the first moment', '''	var heart := Vector2(0, maxf(tall * 0.52, ball * 0.88))
	front.push_front([foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
	if lv == 2:
		var d := (_path(fx, f, foot, 0.0) - foot).normalized()
		front.push_front([foot, Color(60, sd * 50.0, 0, 0), Color(d.x, d.dot(fx._up()), TAIL, ball), Color(heart.y, 0, 0, 0), Color(1, 1, 1, 1)])
''')
s = cut(s, '\tvar rays: int = [0, 9, 14', '\t\tvar d := Vector2(cos(a), sin(a))\n', '''	var rays: int = [7, 11, 14][lv - 1]
	for i in rays:
		s.randf_range(-0.25, PI + 0.25) # kept, as above
		var a := -0.3 + (PI + 0.6) * (i + s.randf_range(0.2, 0.8)) / float(rays)
''')
s = cut(s, '\t\tvar o := heart if m != 4', '\t\tfront.append([foot, Color(11,', '\t\tvar o := heart\n')
s = cut(s, '\tfor i in ([0, 170, 190', '\t\tvar n: int = [1, 1, 2, 2, 2, 2, 3, 3, 4]', '\tfor i in [80, 150, 220][lv - 1]:\n')
s = cut(s, '\t\tvar p := at(m, s.randi_range', '\t\tvar born := s.randf_range(0.0, 0.05)', '''		s.randi_range(0, many - 1) # these two are kept too
		s.randf_range(0.10, 0.97)
''')
m8 = s[s.index('\t\t\t\tvar a := s.randf_range(0.0, TAU)\n'):s.index('\t\t\t5, 6, 7: # the whole cone')]
m8 = re.sub(r'^\t\t', '', m8, flags=re.M).replace('\t\to = heart', '\t\tvar o := heart').replace('\t\tv = Vector2', '\t\tvar v := Vector2')
s = cut(s, '\t\tmatch m:\n', '\t\t_square(front, foot, o, v, px', m8)
s = one(s, 'heart.y if m != 3 else tall * 0.35, [0.0, 1.10, 1.25, 0.95, 1.0, 1.15, 1.15, 1.15, 1.15][m] * hw', 'heart.y, 1.15 * hw')
wr(T + U + 'afx_swirl.gd', s)
for w in [r'\bpick\b', r'\bm\b *[=<>!]', r'V5', r'\bat\(', r'\baxv\b', r'\bcone\(', r'\bsheet\(', r'\bpath\(']:
    for l in [x for x in s.split('\n') if re.search(w, x)]: print('LEFT', w, l[:120])

# ---------- attack_fx.gd ----------
s = rd(S + U + 'attack_fx.gd')
s = one(s, '\t\t\t\tFIRE.charge(self, f, h)\n\t\t\t\tFIRE.ring(self, f, h)\n', '\t\t\t\tFIRE.SWIRL.draw(self, f, h)\n')
s = one(s, 'elif fire: FIRE.charge(self, f, h)', 'elif fire: FIRE.SWIRL.draw(self, f, h)')
s = one(s, '\t\t\tFIRE.strike(self, f, v, h)\n', '\t\t\t(v["spr"] as Sprite3D).offset = f["off"] # 411x: the shake is jerk(), the same for every damage\n')
s = s.replace('FIRE.LOOK.V8.', 'FIRE.V8.')
s = one(s, 'FIRE.LOOK.stays(', 'FIRE.V8.stays(')
s = one(s, '["u4", "g1", "b1", "u1", "u2", "g3", "g4", "u3", "u7", "u0", "u6", "tu", "oa", "b1a", "y1", "y2", "y3"] + FIRE.LOOK.order(true)', '["g1", "b1", "u1", "g3", "g4", "oa", "b1a", "y1", "y2", "y3"]')
s = one(s, '["ob", 1, "f1", "f8", 5, 0, "f6", 6, 2, "f0", "f5", "tf", "z1", "z2", "z3"] + FIRE.LOOK.order(false)', '["ob", 1, 5, 0, 6, 2, "z1", "z2", "z3"]')
s = cut(s, '\t\tif key is String and key.begins_with("t"):', '\t\tim.surface_begin(')
assert 'LOOK.' not in s.replace('LOOKS', '')
wr(T + U + 'attack_fx.gd', s)

# ---------- as they are ----------
for n in ['afx_bolt', 'afx_buf', 'afx_hit', 'afx_rev', 'dmg_digits', 'dmg_num', 'battle_view', 'stage3d']:
    wr(T + U + n + '.gd', rd(S + U + n + '.gd'))

# 411zzm: the UI tests play a fight on a screen that is not in the tree yet: no effects and no climbing number then (_num had that check already)
p = T + U + 'battle_view.gd'
s = rd(p)
s = one(s, 'func _fx_ahead() -> void:\n\tif fast or stage == null:\n', 'func _fx_ahead() -> void:\n\tif fast or stage == null or not is_inside_tree():\n')
s = one(s, '\tif not nums.live.is_empty(): nums.climb(', '\tif nums != null and not nums.live.is_empty(): nums.climb(')
wr(p, s)

# ---------- the test page: fx411.tscn (the project still opens main.tscn) ----------
s = rd(S + 'scripts/fx411_demo.gd')
s = cut(s, 'const SWIRL := preload(', 'var app: Control')
s = one(s, '\tSWIRL.pick = 8\n', '')
s = cut(s, '\tlab.text = "ไฟร่าง 3: %s', '\tlab.text += " · H')
s = cut(s, 'var only3 := false', 'func plain(many: int)')
s = one(s, '\t\tKEY_V: look(1)\n\t\tKEY_C: look(0)\n', '')
s = cut(s, 'func _process(d: float) -> void:', '\tif fx == null or app.battle.view.playing', 'func _process(d: float) -> void: # nothing pressed: a strike every 1.6 s, forms 1, 2, 3 in turn\n')
s = one(s, 'strike(3 if only3 and kind == "fire" else n % 3 + 1)', 'strike(n % 3 + 1)')
wr(T + 'scripts/fx411_demo.gd', s)
wr(T + 'scenes/fx411.tscn', rd(S + 'scenes/fx411.tscn'))
