# set 407r (round 23, owner A1): the ground does not cut a standing creature.   python -I p20.py <game root>   (after p19a-d)
# How: the creature is drawn a little nearer to the camera (Z_CLIP_SCALE: same place + size on the screen, only the depth changes), the
# same share for all. While it comes up out of the ground (summon light) that is off = cut as before.
# Every file is patched from its *.bak-s407r copy (made on the first run). Undo = put those copies back.
import os, shutil, sys

root = sys.argv[1]
done = {}


def dot(t):   # SH_DOT gets the two names (its uniform lines are the same text as in the other shaders)
    a = t.index('const SH_DOT'); i = t.index("void vertex()", a)
    return t[:i] + "uniform float near = 1.0; // set 407r\nvarying float up;\n" + t[i:]


def patch(rel, edits, also=None):
    p = os.path.join(root, rel); bak = p + ".bak-s407r"
    if not os.path.exists(bak): shutil.copy2(p, bak)
    raw = open(bak, "rb").read().decode("utf-8")
    crlf = "\r\n" in raw; t = raw.replace("\r\n", "\n")
    for old, new, n in edits:
        assert t.count(old) == n, (rel, t.count(old), old[:110])
        t = t.replace(old, new)
    if also: t = also(t)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")


patch("scripts/ui/stage3d.gd", [
    ("\tm.stencil_reference = STENCIL\n\treturn m\n", """	m.stencil_reference = STENCIL
	m.use_z_clip_scale = true # set 407r: 1.0 = off, near_set()
	return m

# set 407r (owner): the ground does not cut a standing creature. What the picture shows under the feet point lies under the plaza, so every
# creature is drawn a little nearer to the camera: same place and size on the screen, only the depth changes. ONE share for all = who
# stands in front of whom stays as it was. summon_fx turns it off while one comes up out of the ground.
# Need of a picture = near_need(); worst now 0.953 (Ifrira 3 stars). A bigger creature in the hub → run t407r.gd "l", lower this if it says so.
const NEAR := 0.95
static func near_need(s: Sprite3D, fh: int, ground: float) -> float: # for the check only (reads the picture)
	var y := s.position.y + lean().y * (float(fh) * 0.5 - float(s.texture.get_image().get_used_rect().end.y) - 1.0) * s.pixel_size # lowest drawn row + 1
	return 5.0 / (5.0 + ground - y + 0.03) if y < ground else 1.0 # 5.0 = the shop camera's height (5.4) and a bit

static func near_mat(m: Material, z: float) -> void:
	if m is StandardMaterial3D:
		(m as StandardMaterial3D).z_clip_scale = z
	elif m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("near", z)

static func near_set(s: Sprite3D, k: float) -> void: # k 1 = stands, 0 = off; what hangs on the sprite (flash, line) goes with it
	var z := lerpf(1.0, NEAR, k)
	s.set_meta("near_now", z)
	near_mat(s.material_override, z)
	for c in s.get_children():
		if c is GeometryInstance3D:
			near_mat((c as GeometryInstance3D).material_override, z)

static func near_now(s: Sprite3D) -> float:
	return float(s.get_meta("near_now", 1.0))
""", 1),
    ("\ts.position = home\n\tadd_child(s)\n", "\ts.position = home\n\tnear_set(s, 1.0) # set 407r\n\tadd_child(s)\n", 1),
    ("\t\t\ts.material_override = unit_mat(s.texture)\n", "\t\t\ts.material_override = unit_mat(s.texture)\n\t\t\tnear_mat(s.material_override, near_now(s))\n", 2),
    ("\t\ts.material_override = m\n", "\t\tnear_mat(m, near_now(s))\n\t\ts.material_override = m\n", 2),
])

patch("scripts/ui/battle_team.gd", [
    ("\t\t\to.material_override = ST.unit_mat(sil) # set 406: no shadow on the picked unit's line\n",
     "\t\t\to.material_override = ST.unit_mat(sil) # set 406: no shadow on the picked unit's line\n\t\t\tST.near_mat(o.material_override, ST.near_now(s)) # set 407r\n", 1),
])

patch("scripts/ui/summon_fx.gd", [
    ("uniform sampler2D tex : filter_nearest, source_color;\nuniform vec3 col = vec3(1.0);\nuniform float amt = 0.0;\nvoid fragment() {\n\tfloat a = texture(tex, UV).a;",
     "uniform sampler2D tex : filter_nearest, source_color;\nuniform vec3 col = vec3(1.0);\nuniform float amt = 0.0;\nuniform float near = 1.0; // set 407r: as near as the creature (stage3d.gd near_set)\nvoid vertex() { Z_CLIP_SCALE = near; }\nvoid fragment() {\n\tfloat a = texture(tex, UV).a;", 1),
    # orb + sparks of the merge light: as near as the creature (else it would hide them), still cut by the ground as before
    ("vec4(0.0, 0.0, 0.0, 1.0));\n}\nvoid fragment() {\n\tfloat r = length(UV - 0.5) * 2.0;\n\tfloat core",
     "vec4(0.0, 0.0, 0.0, 1.0));\n\tup = (INV_VIEW_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).y;\n\tZ_CLIP_SCALE = near;\n}\nvoid fragment() {\n\tif (up < 0.0) discard; // under the ground\n\tfloat r = length(UV - 0.5) * 2.0;\n\tfloat core", 1),
    ("\t\t\torb = _quad(SH_DOT, Vector2(0.9, 0.9))\n", "\t\t\torb = _quad(SH_DOT, Vector2(0.9, 0.9))\n\t\t\tST3.near_mat(orb.material_override, ST3.NEAR) # set 407r\n", 1),
    ("\t\t\t\tvar sp := _quad(SH_DOT, Vector2(0.28, 0.28))\n", "\t\t\t\tvar sp := _quad(SH_DOT, Vector2(0.28, 0.28))\n\t\t\t\tST3.near_mat(sp.material_override, ST3.NEAR)\n", 1),
    ("\tflash.material_override = fm\n", "\tST3.near_mat(fm, ST3.near_now(spr)) # set 407r\n\tflash.material_override = fm\n", 1),
    ("static var _shaders := {}\n", "const ST3 := preload(\"res://scripts/ui/stage3d.gd\")\nstatic var _shaders := {}\n", 1),
    ("\t\t_see(true)\n\t\tspr.position = home\n", "\t\t_see(true)\n\t\tspr.position = home\n\t\tST3.near_set(spr, 1.0) # set 407r\n", 1),
    ("\t\t\tspr.position = home - Vector3(0, tall * (1.0 - k), 0)\n",
     "\t\t\tspr.position = home - Vector3(0, tall * (1.0 - k), 0)\n\t\t\tST3.near_set(spr, smoothstep(0.6, 0.7, x)) # set 407r: the ground cuts it while it comes up, what lies under its feet shows when it stands\n", 1),
], dot)
for f in ("unit_outline", "merge_line_3d"):
    patch("scripts/ui/%s.gdshader" % f, [
        ("uniform int hframes = 1;\n", "uniform int hframes = 1;\nuniform float near = 1.0; // set 407r: as near as the creature's own material (stage3d.gd near_set)\nvoid vertex() { Z_CLIP_SCALE = near; }\n", 1),
    ])
for p, b in done.items(): open(p, "wb").write(b)
print("patched", len(done))
