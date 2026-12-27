# set 411zza: lightning yellow in every part (2 looks to compare, owner A "show 2"), forms 1 + 2 with their own shapes (owner D1),
# dark scene still blue, violet only as a switch (owner skipped C). bak-411zz + bak-411zz-demo.gd + afx_bolt.src.gd -> g
import shutil


def do(src, dst, pairs):
    s = open(src, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b, *n in pairs:
        n = n[0] if n else 1
        assert s.count(a) == n, (src, s.count(a), a[:100])
        s = s.replace(a, b)
    open(dst, "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if crlf else s)


UI = "g/scripts/ui/"
LOOKS = '''# 411zza: the colours of the lightning. 0 = blue as before (kept to compare), 1 = yellow with a violet edge, 2 = yellow only
# main = halo, ray = rays of the star, core = the middle of a bolt, edge (a = how much) = the rim of the halo, solid = how much a halo covers what is behind it
static var look := 1
static var violet_night := false # 411zza: the dark scene; false = blue as before (owner has not picked yet)
const LOOKS := [
	{"main": Color(0.16, 0.60, 1.0), "ray": Color(0.25, 0.85, 1.0), "core": Color(0.86, 0.97, 1.0), "rim": Color(0.05, 0.30, 0.90), "edge": Color(0, 0, 0, 0), "solid": 0.35, "disc": Color(0.45, 0.85, 1.0), "spark": [Color(0.95, 1.0, 1.0), Color(0.40, 0.90, 1.0), Color(0.40, 0.90, 1.0)],
		"flash": Color(0.40, 0.72, 1.0), "near": Color(0.72, 1.25, 1.55), "hit": Color(3.6, 4.2, 4.6), "tick": Color(0.55, 0.94, 1.0), "mark": 1.0},
	{"main": Color(1.0, 0.80, 0.0), "ray": Color(1.0, 0.82, 0.02), "core": Color(1.0, 1.0, 0.80), "rim": Color(0.36, 0.10, 0.86), "edge": Color(0.36, 0.10, 0.86, 1.0), "solid": 1.0, "disc": Color(1.0, 0.90, 0.30), "spark": [Color(1.0, 1.0, 0.82), Color(1.0, 0.88, 0.10), Color(0.62, 0.34, 1.0)],
		"flash": Color(1.0, 0.88, 0.42), "near": Color(1.40, 1.30, 0.80), "hit": Color(4.4, 4.2, 3.0), "tick": Color(1.0, 0.90, 0.16), "mark": 2.0},
	{"main": Color(1.0, 0.82, 0.0), "ray": Color(1.0, 0.84, 0.02), "core": Color(1.0, 1.0, 0.80), "rim": Color(0.90, 0.58, 0.0), "edge": Color(0.90, 0.58, 0.0, 1.0), "solid": 1.0, "disc": Color(1.0, 0.90, 0.30), "spark": [Color(1.0, 1.0, 0.82), Color(1.0, 0.88, 0.10), Color(1.0, 0.88, 0.10)],
		"flash": Color(1.0, 0.88, 0.42), "near": Color(1.40, 1.30, 0.80), "hit": Color(4.4, 4.2, 3.0), "tick": Color(1.0, 0.90, 0.16), "mark": 3.0},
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
	for k in [0, 1, 5, "b1", "b1a", "g3"]:
		var m: ShaderMaterial = _mats[k]
		m.set_shader_parameter("core_col", Vector3(p["core"].r, p["core"].g, p["core"].b))
		m.set_shader_parameter("edge", Vector4(p["edge"].r, p["edge"].g, p["edge"].b, p["edge"].a))
		m.set_shader_parameter("solid", p["solid"] if k in [0, 5] else (0.6 if k in [1, "b1a"] and look > 0 else 0.35))
const NIGHT_V := Color(0.27, 0.14, 0.50)
const NIGHT_UNIT_V := Color(0.74, 0.64, 0.94)
static func _night_c() -> Color: return NIGHT_V if violet_night else NIGHT
static func _night_u() -> Color: return NIGHT_UNIT_V if violet_night else NIGHT_UNIT
'''

do("bak-411zz/attack_fx.gd", UI + "attack_fx.gd", [
    ('const TICK := preload(', 'const BOLT := preload("res://scripts/ui/afx_bolt.gd") # 411zza: lightning forms 1 + 2\nconst TICK := preload('),
    ("const COL := Color(0.16, 0.60, 1.0)   # lightning colour (halo)\nconst RAY := Color(0.25, 0.85, 1.0)   # rays of the star\n", LOOKS),
    ("uniform vec3 night_dust = vec3(0.62, 0.70, 0.92);\n",
     "uniform vec3 night_dust = vec3(0.62, 0.70, 0.92);\nuniform vec3 core_col = vec3(0.86, 0.97, 1.0);\nuniform vec4 edge = vec4(0.0); // 411zza: colour of the halo's rim, a = how much\nuniform float solid = 0.35;\n"),
    ("\tALBEDO = tint.rgb * halo * (1.0 - core) + vec3(0.86, 0.97, 1.0) * core;\n\tALPHA = clamp(core + halo * 0.35, 0.0, 1.0);\n",
     "\tvec3 body = tint.rgb;\n"
     "\tif (edge.a > 0.5 && (kind == 0 || kind == 5)) { // 411zza: white middle, yellow, then a soft glow in the rim colour\n"
     "\t\tfloat d = abs(p.x); float s = kind == 0 ? 1.0 : 0.85;\n"
     "\t\tcore = (1.0 - smoothstep(0.17 * s, 0.24 * s, d)) * tint.a;\n"
     "\t\tfloat in_ = 1.0 - smoothstep(0.46 * s, 0.54 * s, d);\n"
     "\t\thalo = max(in_, 0.55 * exp(-d * d * 3.2) * (1.0 - smoothstep(0.70, 1.0, d))) * tint.a;\n"
     "\t\tbody = kind == 5 ? tint.rgb : mix(edge.rgb, tint.rgb, in_); // rays lie close together: a rim in another colour turns grey there\n"
     "\t} else if (edge.a > 0.5 && kind == 1) core *= 0.45;\n\telse if (edge.a > 0.5 && kind == 3) body = mix(tint.rgb, edge.rgb, 0.55);\n"
     "\tALBEDO = body * halo * (1.0 - core) + core_col * core;\n\tALPHA = clamp(core + halo * solid, 0.0, 1.0);\n"),
    ('\tif (kind == 6) {', '\tif (kind == 7) { float d7 = abs(p.x); float a7 = tint.a * exp(-d7 * d7 * 4.0) * (1.0 - smoothstep(0.72, 1.0, d7)); ALBEDO = tint.rgb * a7; ALPHA = a7; } // 411zza: soft glow\n\tif (kind == 6) {'),
    ('\tFIRE.mats(self)\n',
     '\t_mats["b1"] = _mat(1, true, 112) # 411zza: light of the lightning on the ground (g1 = the burn\'s)\n'
     '\t_mats["b1a"] = _mat(1, true, 116)\n\tfor k in 3: # bolts of forms 1 + 2 in three layers: z = in front, y = behind the creature\n\t\t_mats["z%d" % (k + 1)] = _mat(7 if k == 0 else 6, false, 122 + k)\n\t\t_mats["y%d" % (k + 1)] = _mat(7 if k == 0 else 6, true, 115 + k)\n\t_wear()\n\tFIRE.mats(self)\n'),
    ("func _draw() -> void:\n\t_q = {}\n", "func _draw() -> void:\n\t_q = {}\n\t_wear()\n"),
    ("\tvar flash_col := Color(0.40, 0.72, 1.0)\n", "\tvar flash_col: Color = LOOKS[look][\"flash\"]\n"),
    ('6, 2, "f0", "f5", "tf"]', '6, 2, "f0", "f5", "tf", "z1", "z2", "z3"]'),
    ("FIRE.FLASH if fire else Color(0.40, 0.72, 1.0)", "FIRE.FLASH if fire else LOOKS[look][\"flash\"]"),
    ("\t\t\t\t_charge(f, h)\n", "\t\t\t\t_charge(f, h)\n\t\t\t\tif f[\"lv\"] == 2: BOLT.cage(self, f, v, h) # 411zza\n"),
    ("\t\telif fire: FIRE.charge(self, f, h) # 411zs: the thrown ball of form 1\n",
     "\t\telif fire: FIRE.charge(self, f, h) # 411zs: the thrown ball of form 1\n\t\telse: BOLT.shot(self, f, v, h) # 411zza: the bolt of form 1\n"),
    ("_night_unit = NIGHT_UNIT if mix_ == 0.0 else NIGHT_UNIT.lerp(", "_night_unit = _night_u() if mix_ == 0.0 else _night_u().lerp("),
    ("NIGHT if mix_ == 0.0 else NIGHT.lerp(FIRE.NIGHT, mix_)", "_night_c() if mix_ == 0.0 else _night_c().lerp(FIRE.NIGHT, mix_)"),
    ('["u4", "g1", "u1", "u2", "g3", "g4", "u3", "u7", "u0", "u6", "tu"]', '["u4", "g1", "b1", "u1", "u2", "g3", "g4", "u3", "u7", "u0", "u6", "tu", "b1a", "y1", "y2", "y3"]'),
    ('_flat("g1", feet + Vector3(0, 0.05, 0), 4.2 * z', '_flat("b1", feet + Vector3(0, 0.05, 0), 4.2 * z'),
    ("lerpf(1.1, 4.3 * z, pow(q, 0.8)), Color(0.45, 0.85, 1.0, 0.36 * (1.0 - smoothstep(0.55, 1.0, q))))",
     "lerpf(1.1, 4.3 * z, pow(q, 0.8)), Color(LOOKS[look][\"disc\"], 0.36 * (1.0 - smoothstep(0.55, 1.0, q))))\n\t\tif lv == 2: BOLT.burst2(self, f, v, h)"),
    ("\t\tvar sc := Color(0.95, 1.0, 1.0) if rng.randf() < 0.45 else Color(0.40, 0.90, 1.0)\n",
     "\t\tvar sc: Color = LOOKS[look][\"spark\"][0 if rng.randf() < 0.45 else (2 if i % 3 == 0 else 1)]\n"),
    ("\t# bolts\n\tif step < 2:", "\t# bolts (411zza: form 3 only, form 2 = the cage)\n\tif full and step < 2:"),
    ("\tif h >= 0.028 and h < 0.135:", "\tif full and h >= 0.028 and h < 0.135:"),
    ("else Color(0.72, 1.25, 1.55)", "else LOOKS[look][\"near\"]"),
    ("else Color(3.6, 4.2, 4.6)", "else LOOKS[look][\"hit\"]"),
])
# form 1 at the hit: its old short bolt from above goes
s = open(UI + "attack_fx.gd", encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in s else "\n"
s = s.replace("\r\n", "\n")
a = s.index("\telse:\n\t\tvar end := 0.12\n")
b = s.index("\t# square sparks: the same squares as", a)
s = s[:a] + "\telse: BOLT.burst1(self, f, at, star, low, h) # 411zza (before: one short bolt from above)\n" + s[b:]
open(UI + "attack_fx.gd", "w", encoding="utf-8", newline="").write(s.replace("\n", nl))

do("bak-411zz/afx_tick.gd", UI + "afx_tick.gd", [
    ("sz * 0.5, Color(0.55, 0.94, 1.0, (1.0 if h < life * 0.6 else 0.6) * on))", "sz * 0.5, Color(fx.LOOKS[fx.look][\"tick\"], (1.0 if h < life * 0.6 else 0.6) * on))"),
])
do("bak-411zz/afx_look8.gd", UI + "afx_look8.gd", [
    ("instance uniform float cold = 0.0; // 0 = fire, 1 = lightning", "instance uniform float cold = 0.0; // 0 = fire, 1 = lightning blue, 2 = yellow + violet, 3 = yellow (411zza)"),
    ("\tglow = mix(glow, ice, cold);\n",
     "\tif (cold > 1.5) { // yellow in the middle of a crack; what cools and shines round it: violet (2) or dull yellow (3)\n"
     "\t\tvec3 lo = cold > 2.5 ? vec3(0.40, 0.27, 0.01) : vec3(0.26, 0.05, 0.62);\n"
     "\t\tvec3 round_ = cold > 2.5 ? vec3(0.75, 0.55, 0.03) : vec3(0.42, 0.14, 1.0);\n"
     "\t\tice = mix(lo, vec3(1.0, 0.80, 0.05), smoothstep(0.22, 0.55, hot));\n"
     "\t\tice = mix(ice, vec3(1.0, 1.0, 0.72), smoothstep(0.60, 0.95, hot)) * smoothstep(0.0, 0.30, hot);\n"
     "\t\tice += round_ * (halo * 0.34 + rim * 0.16) * heat;\n\t}\n"
     "\tfloat volt = min(cold, 1.0);\n\tglow = mix(glow, ice, volt);\n"),
    ("mix(glow.r, glow.b, cold) * 0.85", "mix(glow.r, cold > 1.5 ? max(glow.r, glow.b) : glow.b, volt) * 0.85"),
    ('_mark.bind(f), 1.0, 0.0 if f["kind"] == "fire" else 1.0)', '_mark.bind(f), 1.0, 0.0 if f["kind"] == "fire" else float(fx.LOOKS[fx.look]["mark"]))'),
])
shutil.copy("afx_bolt.src.gd", UI + "afx_bolt.gd")

do("bak-411zz-demo.gd", "g/scripts/fx411_demo.gd", [
    ('var kind := "fire" # set 411e\n', 'var kind := "bolt" # set 411zza: starts with the lightning\n'),
    ('var team := ["HL-1", "PT-2", "WY-1", "PL-7", "PL-5", "PL-1"]', 'var team := ["HL-1", "PT-2", "WY-1", "SF-7", "SF-8", "SF-1"]'),
    ('\tif fx == null or kind != "fire": return\n\tSWIRL.pick', '\tif fx == null: return\n\tif kind == "bolt": # 411zza: the other yellow, form 1 2 3 in turn\n\t\tif step > 0: AFX.look = 3 - AFX.look\n\t\t_text()\n\t\tauto = 0.0\n\t\tstrike(n % 3 + 1)\n\t\treturn\n\tSWIRL.pick'),
    ('\tlab.text += " · H ', '\tif kind == "bolt": lab.text = "สายฟ้า %s (V สลับ)   ·   ฉากมืด %s (N สลับ)\\n" % [["เดิม", "A1 เหลือง + ขอบม่วง", "A2 เหลืองล้วน"][AFX.look], "ม่วง" if AFX.violet_night else "น้ำเงินเดิม"] + lab.text.get_slice("\\n", 1)\n\tlab.text += " · H '),
    ("\t\tKEY_C: look(0)\n", "\t\tKEY_C: look(0)\n\t\tKEY_N: # 411zza: the dark scene of the lightning, blue / violet\n\t\t\tAFX.violet_night = not AFX.violet_night\n\t\t\t_text()\n"),
])
print("ok")
