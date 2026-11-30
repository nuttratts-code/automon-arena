extends Node3D
# Set 325 step 3: the r38 arena "live look" — ported from the set 239 sample (automon-scratch g286 tests/s239_prep.gd,
# look target out/s302_s321eq11_pc made by shoot_s302r43.sh). Every sample env switch is a constant here with the
# shoot_s302r43.sh value; switches that were off there are dropped (butterflies, arch birds, mist, clouds, haze, layers).
#   setup_cards(): BEFORE stage3d moves GameCam's cards to the world — picture v43 on MatteS3 with the soft-edge / tree-sway
#     shader, the drifting sky sheet behind it, the lake water sheet behind the hole (all in GameCam space)
#   setup_world(): after the move — light shafts mirrored right + breathing, foreground grass/bush gust + tone, petals in each
#     gust, the backdrop breathing, the bird flock that bursts out of the right-hand bushes when a fight starts
# _process drives one shared clock (gust, sky drift, water, sway). Shaders = our own files (art/arena_r38/shader/s239_*).

const DIR := "res://art/arena_r38/"
const PIC := DIR + "backdrop/one_nosky_v43.png"       # S3TEX
const SKY := DIR + "backdrop/sky_tex_v29.png"         # SKYTEX
const TREE_MASK := DIR + "backdrop/tree_mask_v35.png" # TREEMASK
const PIC_W := 2000.0 # picture px (the card spans the whole picture)
const PIC_H := 1116.0
# water.txt (backdrop/): lake rows top/bottom + x left/right on the picture — baked here (txt files are not exported)
const LAKE := [285.0, 362.0, 458.0, 1249.0]
const WPAD := 50.0       # water reaches past the hole so the camera move never opens a gap
const WBLUE := 0.7       # owner: water bluer
const SKY_H := 185.0     # SKYH: sky sheet height in picture px
const SWAY := 0.0015
const GUST_P := 15.0     # gust period (s), same as gust_period in the shaders
const GUST_X := 4.0      # GUSTX: sweep seconds
const GUST_W := 0.10     # GUSTW
const CARD_G := Vector2(1.65, 1.30) # CARDG: card gamma, saturation
const FG_WIND := Vector3(0.35, 0.08, 2.0) # FGWIND: grass lean, bush lean, flutter
const FG_TONE := [1.1, Vector3(0.92, 0.90, 0.80)] # FGTONE: sat, rgb
const PETALS := 12
const BIRDS := 7         # BIRDS=bush NB=7
const BATTLE_FOV := 19.2
const ASPECT := 1920.0 / 1061.0 # the look target's window (petal/bird screen spots)

var t := 0.0
var cam_xf := Transform3D() # the battle pose (GameCam spot) — the arena is composed for it
var mats := []      # ShaderMaterials that take the clock as "t"
var fg := []        # foreground grass/bush materials: clock as "gt"
var water: ShaderMaterial = null
var shafts := []    # [node, material, base rot z, phase]
var breath := []    # [node, base transform]
var petals := []    # [node, mat, depth, v0, dur, delay, spin, tumble]
var birds := []     # {n, m, p0, t0, up, dx, rate, ph}
var bird_tex := []
var bird_t := -1.0  # seconds since the flock took off (< 0 = sitting in the bushes)

static func _pic_xy(S: Vector2, D: float, px: float, py: float) -> Vector3: # picture px -> GameCam-local point on the card
	return Vector3((px / PIC_W - 0.5) * S.x, (0.5 - py / PIC_H) * S.y, -D)

func setup_cards(gc: Camera3D) -> void:
	var c3 := gc.get_node_or_null("MatteS3") as MeshInstance3D
	if c3 == null or not (c3.mesh is QuadMesh):
		return
	var S: Vector2 = (c3.mesh as QuadMesh).size
	var D := -c3.position.z
	var pic: Texture2D = load(PIC)
	# water sheet just behind the card (WFLAT: same parallax as the picture), drawn first through the lake hole
	var top: float = LAKE[0] - WPAD
	var bot: float = LAKE[1] + WPAD * 0.6
	var xl: float = LAKE[2] - WPAD * 1.6
	var xr: float = LAKE[3] + WPAD * 1.6
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 24
	for i in n:
		for kq in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			var u := float(i + kq[0]) / n
			var v := float(kq[1])
			st.set_uv(Vector2(u, v))
			st.add_vertex(_pic_xy(S, D, lerpf(xl, xr, u), lerpf(top, bot, v)) * ((D + 0.5) / D))
	var mw := MeshInstance3D.new()
	mw.name = "MatteW"
	mw.mesh = st.commit()
	mw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mw.extra_cull_margin = 16384.0
	mw.sorting_offset = -100.0
	water = ShaderMaterial.new()
	water.shader = load(DIR + "shader/s239_water2.gdshader")
	water.set_shader_parameter("px", Vector2(xr - xl, bot - top))
	water.set_shader_parameter("card", pic)
	water.set_shader_parameter("rect_o", Vector2(xl, top))
	water.set_shader_parameter("shore", LAKE[0])
	water.set_shader_parameter("base_col", Vector3(0.47, 0.56, 0.62).lerp(Vector3(0.36, 0.55, 0.74), WBLUE))
	water.set_shader_parameter("streak_col", Vector3(0.72, 0.79, 0.83).lerp(Vector3(0.64, 0.80, 0.93), WBLUE))
	water.set_shader_parameter("spark_col", Vector3(0.86, 0.93, 0.96).lerp(Vector3(0.84, 0.94, 1.0), WBLUE))
	water.set_shader_parameter("refl", 0.0) # NOREFL: owner kept the v32 water look
	water.set_shader_parameter("foam", 0.0)
	mw.material_override = water
	gc.add_child(mw)
	# sky sheet behind the card (the picture has its sky cut out), drifting slowly left
	var sq := MeshInstance3D.new()
	sq.name = "MatteSky"
	var qm := QuadMesh.new()
	var kk := (D + 2.0) / D
	qm.size = Vector2(S.x, S.y * SKY_H / PIC_H) * kk
	sq.mesh = qm
	sq.position = Vector3(0, (S.y * 0.5 - S.y * SKY_H / PIC_H * 0.5) * kk, -(D + 2.0))
	sq.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sq.extra_cull_margin = 16384.0
	sq.sorting_offset = -200.0
	var skm := ShaderMaterial.new()
	skm.shader = load(DIR + "shader/s239_sky.gdshader")
	skm.set_shader_parameter("tex", load(SKY))
	sq.material_override = skm
	gc.add_child(sq)
	mats.append(skm)
	# the picture card: soft lake-hole edge over the water + gentle tree sway in the gust (tree mask)
	var sm := ShaderMaterial.new()
	sm.shader = load(DIR + "shader/s239_mattesoft2.gdshader")
	sm.set_shader_parameter("tex", pic)
	sm.set_shader_parameter("mask", load(TREE_MASK))
	sm.set_shader_parameter("gust_cross", GUST_X)
	sm.set_shader_parameter("gust_w", GUST_W)
	sm.set_shader_parameter("card_gamma", CARD_G.x)
	sm.set_shader_parameter("card_sat", CARD_G.y)
	sm.set_shader_parameter("sway", SWAY)
	c3.material_override = sm
	mats.append(sm)

func setup_world(ar: Node3D, battle_xf: Transform3D) -> void:
	cam_xf = battle_xf
	var b := cam_xf.basis
	# light shafts (the 40 m tall quads): mirrored to the right (RAYR), then they breathe and sway a little (LFX)
	var ki := 0
	for ch in ar.get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is QuadMesh and is_equal_approx(((ch as MeshInstance3D).mesh as QuadMesh).size.y, 40.0):
			var mi := ch as MeshInstance3D
			mi.position.x = -mi.position.x
			mi.rotation.z = -mi.rotation.z
			if mi.material_override is StandardMaterial3D:
				var smat := (mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				mi.material_override = smat
				shafts.append([mi, smat, mi.rotation.z, float(ki) * 2.1])
				ki += 1
	# the backdrop drifts a little toward the lens and back (BREATH)
	for nm in ["MatteS3", "MatteW", "MatteSky"]:
		var c := ar.get_node_or_null(nm) as Node3D
		if c != null:
			breath.append([c, c.transform]) # the arena root sits at the stage origin
	_fg_setup(ar)
	# petals / small leaves blown across in each gust
	var rp := RandomNumberGenerator.new()
	rp.seed = 2391
	var cols := [Color(1.0, 0.88, 0.92), Color(1.0, 0.97, 0.9), Color(1.0, 0.93, 0.6), Color(0.62, 0.78, 0.42)]
	var psh: Shader = load(DIR + "shader/s239_petal.gdshader")
	for i in PETALS:
		var pm := MeshInstance3D.new()
		pm.name = "Petal%d" % i
		var q := QuadMesh.new()
		q.size = Vector2(0.48, 0.34)
		pm.mesh = q
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pm.extra_cull_margin = 64.0
		var m := ShaderMaterial.new()
		m.shader = psh
		var cc: Color = cols[rp.randi_range(0, cols.size() - 1)]
		m.set_shader_parameter("col", Vector3(cc.r, cc.g, cc.b))
		pm.material_override = m
		pm.visible = false
		add_child(pm)
		petals.append([pm, m, rp.randf_range(55.0, 115.0), rp.randf_range(0.18, 0.62), rp.randf_range(3.4, 5.2), rp.randf_range(0.0, 1.6), rp.randf_range(2.0, 6.0) * (1.0 if rp.randf() < 0.5 else -1.0), rp.randf_range(2.5, 7.0)])
	# the flock sits hidden in the right-hand bushes (140 m deep) and bursts up when a fight starts (burst())
	for k in 4:
		bird_tex.append(load(DIR + "fx/s239_bird%d.png" % k))
	var rng := RandomNumberGenerator.new()
	rng.seed = 239
	var spots := []
	for k in BIRDS:
		spots.append(Vector2(rng.randf_range(1500.0, 1820.0) / 1920.0, rng.randf_range(335.0, 405.0) / 1061.0))
	for sp in spots:
		var bm := StandardMaterial3D.new()
		bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		bm.disable_fog = true
		bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		bm.albedo_texture = bird_tex[0]
		var q2 := QuadMesh.new()
		q2.size = Vector2(0.5, 0.25) * rng.randf_range(0.85, 1.15) * 1.4 * 1.3
		var bn := MeshInstance3D.new()
		bn.name = "Bird"
		bn.mesh = q2
		bn.material_override = bm
		bn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bn.visible = false
		add_child(bn)
		var p0 := screen_point(cam_xf, sp, 140.0)
		bn.position = p0
		var ph := rng.randf() * 4.0
		rng.randf_range(7.0, 10.0) # keep the sample's random sequence (rate + speed draws)
		rng.randf_range(0.85, 1.15)
		birds.append({"n": bn, "m": bm, "p0": p0, "ph": ph, "t0": rng.randf_range(0.15, 1.1), "up": rng.randf_range(9.0, 12.5), "dx": rng.randf_range(-2.0, 4.0), "rate": rng.randf_range(10.0, 13.0)})
	_tick(0.0)

# a point at depth d along the battle camera's ray through screen spot uv (0..1, look-target aspect) = Camera3D.project_position
static func screen_point(xf: Transform3D, uv: Vector2, d: float) -> Vector3:
	var th := tan(deg_to_rad(BATTLE_FOV) * 0.5)
	var dir := Vector3((uv.x * 2.0 - 1.0) * th * ASPECT, (1.0 - uv.y * 2.0) * th, -1.0)
	return xf.origin + xf.basis * (dir * d)

func burst() -> void: # a fight starts: the flock takes off from the bushes and climbs out of the top
	bird_t = 0.0

func _fg_setup(root: Node) -> void: # foreground grass patches (s231_patch) + bush cards (s_eb88c55) lean with the gust, take the backdrop tone
	var seen := {}
	var stack: Array = [root]
	while stack.size() > 0:
		var nd: Node = stack.pop_back()
		stack.append_array(nd.get_children())
		if not (nd is MeshInstance3D):
			continue
		var mi := nd as MeshInstance3D
		var ms: Array = [mi.material_override]
		if mi.mesh:
			for si in mi.mesh.get_surface_count():
				ms.append(mi.get_active_material(si))
		for m in ms:
			if not (m is ShaderMaterial) or seen.has(m) or (m as ShaderMaterial).shader == null:
				continue
			var path := String((m as ShaderMaterial).shader.resource_path)
			var grass := path.ends_with("s231_patch.gdshader")
			if not grass and not path.ends_with("s_eb88c55.gdshader"):
				continue
			seen[m] = true
			var sm := m as ShaderMaterial
			sm.set_shader_parameter("gust_lean", FG_WIND.x if grass else FG_WIND.y)
			sm.set_shader_parameter("gust_amp", FG_WIND.z)
			sm.set_shader_parameter("gust_cross", GUST_X)
			sm.set_shader_parameter("gust_w", GUST_W)
			sm.set_shader_parameter("fg_sat", FG_TONE[0])
			sm.set_shader_parameter("fg_tone", FG_TONE[1])
			fg.append(sm)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	t += delta
	if bird_t >= 0.0:
		bird_t += delta
	_tick(t)

func _tick(tv: float) -> void:
	for m in mats:
		(m as ShaderMaterial).set_shader_parameter("t", tv)
	for m in fg:
		(m as ShaderMaterial).set_shader_parameter("gt", tv)
	if water != null:
		water.set_shader_parameter("t", tv)
	var b := cam_xf.basis
	var o := cam_xf.origin
	var fwd := -b.z
	var br := 0.6 * (0.5 + 0.5 * sin(TAU * tv / 11.0)) # up to 0.6 m toward the lens, 11 s cycle
	for e in breath:
		var g: Transform3D = e[1]
		(e[0] as Node3D).transform = Transform3D(g.basis, g.origin - fwd * br)
	for sh in shafts:
		var lb := 1.0 + 0.28 * sin(tv * 1.1 + float(sh[3])) + 0.10 * sin(tv * 2.9 + float(sh[3]) * 1.7)
		(sh[1] as StandardMaterial3D).albedo_color = Color(lb, lb, lb, 1.0)
		(sh[0] as Node3D).rotation.z = float(sh[2]) + deg_to_rad(1.3) * sin(tv * 0.6 + float(sh[3]))
	# gust k peaks on the right edge at k*P + 0.25*P - GUST_X (same clock as gust_at() in s239_mattesoft2)
	var kg := floorf((tv + GUST_X - 0.25 * GUST_P + 2.0) / GUST_P)
	var t0 := kg * GUST_P + 0.25 * GUST_P - GUST_X - 0.8
	for e in petals:
		var nd: Node3D = e[0]
		var mat: ShaderMaterial = e[1]
		var d: float = e[2]
		var pr: float = (tv - t0 - float(e[5])) / float(e[4])
		if pr < 0.0 or pr > 1.0:
			nd.visible = false
			continue
		nd.visible = true
		var hh := d * tan(deg_to_rad(BATTLE_FOV) * 0.5)
		var hw := hh * ASPECT
		var u := lerpf(1.06, -0.06, pr)
		var v: float = float(e[3]) - 0.10 * pr + 0.035 * sin(tv * 2.3 + float(e[6]) * 3.0)
		nd.position = o + fwd * d + b.x * ((u - 0.5) * 2.0 * hw) + b.y * ((0.5 - v) * 2.0 * hh)
		mat.set_shader_parameter("ang", tv * float(e[6]))
		mat.set_shader_parameter("flip", 0.3 + 0.7 * absf(cos(tv * float(e[7]))))
		mat.set_shader_parameter("alpha", smoothstep(0.0, 0.08, pr) * (1.0 - smoothstep(0.92, 1.0, pr)))
	for bd in birds:
		var bn: MeshInstance3D = bd["n"]
		var tu := bird_t - float(bd["t0"])
		bn.visible = bird_t >= 0.0 and tu > 0.0 and tu < 6.0
		if not bn.visible:
			continue
		(bd["m"] as StandardMaterial3D).albedo_color.a = clampf(tu / 0.2, 0.0, 1.0)
		var climb := float(bd["up"]) * tu + 2.0 * (1.0 - exp(-tu * 4.0))
		bn.position = (bd["p0"] as Vector3) + b.y * climb + b.x * (float(bd["dx"]) * tu + sin(tu * 2.5 + float(bd["ph"])) * 0.3)
		(bd["m"] as StandardMaterial3D).albedo_texture = bird_tex[int(floor(tu * float(bd["rate"]) + float(bd["ph"]))) % 4]
