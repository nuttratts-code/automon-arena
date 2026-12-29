# Set 206 (plan-set206 step 1 · user picks A2 B1 C1): the shared 3D arena under the prep and battle screens.
# Set 215 (J2): the floor is now the Blender rune plaza scene (see _scene); the code floor below is its stand-in when it cannot load.
# Placeholder look made only from code (B1): sky gradient, grass, a round stone plaza, 12 slot tiles with a rune rim, a midline,
# one key light from the top-left (it matches the light painted into the sprites, art-style §2). Units are Sprite3D (A2):
# Nearest filter, alpha-cut Discard, unshaded, one height for every unit, the quad leaned back so it faces camera angle A,
# a soft blob shadow under the feet. The camera keeps one angle (C1) and only dollies: prep pose = your half fills the prep field,
# battle pose = both halves fill the battle field. The 2D cells (taps, drag/drop, stars, HP bars, numbers) are placed on the
# projected slot rects — project() is the same math as Camera3D (KEEP_HEIGHT, vertical fov) so headless tests need no renderer.
# Display only: nothing here reads or changes the run or a battle result.
extends Node3D

const TH := preload("res://scripts/ui/theme.gd")
const UV := preload("res://scripts/ui/unit_view.gd")
const SHAPE := preload("res://scripts/ui/shape.gd")

# set 325 (r38 port, plan-set325 step 2): numbers = the r38 arena scene (art/arena_r38/arena_r38.tscn GameCam + Slots markers;
# test_stage_r38 checks they still match). Pre-325: PITCH 40 · FOV 34 · SPR_H 1.7 · COL_X 1.35/3.35/5.35 · LANE_Z ±1.4.
const PITCH := 8.5 # degrees the camera looks down (angle A) = GameCam
const FOV := 19.2 # vertical field of view, degrees = GameCam
const SPR_H := 2.0 # every unit stands this tall (world units)
const TILE := 1.8
const COL_X := [1.8, 4.2, 6.6] # row 0 front … 2 back: distance from the midline
const LANE_Z := [-5.2, 3.2] # lane 0 = far line (top of the screen), lane 1 = near line
const FAR_SHIFT := 1.2 # the far lane stands this much further from the midline (staggered: nobody hides anybody)
# s347 r7b SAMPLE (owner A1, 11 Dec): far lane x = COL_X * FAR_K + FAR_B → on the prep screen the far gaps = the near gaps and
# every far slot sits the same 1/4 near gap further out (was FAR_SHIFT: +52 / -42 / -135 px, columns leaned both ways)
const FAR_K := 1.367
const FAR_B := -0.018
const ARENA := "res://art/arena_r38/arena_r38.tscn"
const ArenaFx := preload("res://scripts/ui/arena_fx.gd")
const UNIT_SHADOW := "res://art/arena_r38/shader/s239_unitshadow.gdshader"
const BATTLE_POS := Vector3(0.0, 6.8, 29.4) # battle pose = GameCam spot (the arena is composed for this one view)
const PREP_DOLLY := 0.5 # v47 D1 (owner set 324 B1): prep = dolly this share of the way to the full zoom, a lens crop does the rest
const PREP_BAND := Rect2(0.15, 0.27, 0.70, 0.50) # fractions of the view: your half fills this band in the prep pose (v47 sample)
const FLOOR_MARKS := false # owner set 325 B1: flat ground — no idle rune rings, foot stars, tribe marks or rarity rings

signal moved # the camera changed: the screens put their cells on the new projected rects

var cam: Camera3D
var sun: DirectionalLight3D
var env_node: WorldEnvironment
var rims := {} # set 212 (note 12 + C1): "side:row:lane" → rim mesh · hidden unless a state lights it or a drag is on
var lit := {} # keys whose rim a state lights now
var rims_drag := false
var tiles := {} # "side:row:lane" → rim material (the rune rim shows idle / state colours)
var groups := {} # name → {id → {spr, shadow, ring, home}}
var shown := ""
var vp := Vector2(854, 480) # the app's size in canvas units (the camera covers the whole window)
var pose_prep := Transform3D()
var pose_battle := Transform3D()
var k := 0.0 # 0 = prep pose … 1 = battle pose
var built := false
var foe_tiles: Array = [] # set 207 P1: [mesh, rest y] of the enemy half's rims + tiles
const FOE_SINK := 0.3
var rim_idle := Color(0.36, 0.78, 0.84)
var _blob: Texture2D = blob_tex()

# ---------- pure helpers (tests call these) ----------
static func key(side: int, row: int, lane: int) -> String:
	return "%d:%d:%d" % [side, row, lane]

# s342zf SAMPLE (owner G1 + B-a): the overflow slot = row -1. Placement system: one row step (2.4) ahead of the front
# row's middle (x 1.8 near / 3.0 far → 2.4) = 0.0 from the midline, half-way between the two lanes in depth
const XS_X := 0.0
const XS_COL := Color("#ffa820")
const XK := "0:-1:-1"
var xs_on := false
# s347 r8d SAMPLE (owner B2 B3 B4, 11 Dec): placement variants so the board does not run under the detail panel.
# column distance = back column + R8D_D - (back - COL_X) * R8D_K → B2 shift all 6 out (D) · B3 squeeze, back column fixed (K)
# · B4 half of each. Default 0 / 1 = today's slots. The prep camera keeps today's framing (prep_lens uses the default slots).
static var r8d_d := -0.5290 # s347 r8i: one table, solved at 1600 with r8d_k (was 0)
static var r8d_k := 0.6533 # s347 r8i one table (r8f shop 0.7268) · s347 r8f: SHOP squeeze K, solved at 1600 (1920 needs 0.7339); battle K = r8e_k_battle
static var r8d_b1 := false # B1: only the right column's tap zones are cut at the panel (prep._board_zones)
# s347 r8f SAMPLE (owner A1 B1 C1, 11 Dec): shop and battle get their own slots. Shop = far line leads 1/2 squeezed gap
# (r8e_lead 2) + its own K (r8d_k); battle stays as r8e (K 0.7929, lead 1/4 gap). cam_k = the camera k (0 shop … 1 battle),
# set by set_k; slot_pos blends both tables, so units glide while the camera moves (set_k re-places them).
static var cam_k := 0.0
static var r8e_k_battle := 0.7929
static var r8e_lead_battle := 1.0
static func _kk() -> float:
	return r8d_k # s347 r8i: one slot table for shop + battle (was lerp to r8e_k_battle by cam_k)
static func _ll() -> float:
	return r8e_lead # s347 r8i: one table (was lerp to r8e_lead_battle by cam_k)
static func col_x(row: int) -> float:
	var back := float(COL_X[2])
	return back + r8d_d - (back - float(COL_X[row])) * _kk()

# s347 r8e SAMPLE (owner B3 + A1 B1, 11 Dec): the far line LEADS the near line by 1/4 of the (squeezed) near gap toward the
# midline (r8e_lead +1; -1 = r7b, 1/4 gap further out). FAR_K keeps far gaps = near gaps on the prep screen; FAR_B0 = no stagger.
# 0.6 = 1/4 of the 2.4 column step. r8e_k = the squeeze solved by tools/s347/s347r8d_shot.gd search (front zones end before the panel).
const FAR_B0 := FAR_B - 0.6 * FAR_K
static var r8e_lead := 2.0 # s347 r8f: shop lead 1/2 gap (r8e: 1 = 1/4)
# s347 r8g SAMPLE (owner A1 B1, 11 Dec): shop near line only — the front near unit stays, middle + back step out (away from the
# midline) so the near rim rings keep an equal ~16 px gap at 1600 (they overlapped 6-8 px). World x added per row in the
# shop, faded out by cam_k (battle = r8e). Far line unchanged (uses col_x). Solved by tools/s347/s347r8g_probe.gd solve.
# s347 r8h SAMPLE (owner A1, 11 Dec): r8g re-solved — near ring gaps = far ring gaps (~62 px at 1600, was 16), front stays.
static var r8g_near_dx := [0.0, 0.4836, 0.9828] # solved at 1600 (1920: 0.4828 / 0.9816) by tools/s347/s347r8h_probe.gd solve
# s347 r8h SAMPLE (owner B1c, 11 Dec): battle near line — ring gaps = far ring gaps, the back near ring stops 10 px (at 900 high)
# from the screen edge, the front near unit moves in. World x per [side][row] (+ = away from the midline), × cam_k (shop = 0).
static var r8h_bdx := [[-0.5655, -0.0545, 0.4693], [-0.5777, -0.0668, 0.4568]] # solved at 1600 (wider 1920 keeps more edge room) by tools/s347/s347r8h_probe.gd solve
# s347 r8i SAMPLE (owner A1, 11 Dec): units never move between shop and battle = ONE slot table (r8f split + glide off: the
# glide now moves 0). Far line leads 1/2 gap (r8e_lead 2) on the ground. Near line world x per [side][row] (+ = away from the
# midline): shop front zones end at the panel, battle back near ring 10 px from the edge, near/far ring gaps balanced over
# both cameras. Solved by tools/s347/s347r8i_solve.gd.
static var r8i_ndx := [[0.0, 0.4922, 0.9983], [0.0, 0.4922, 0.9983]] # solved at 1600 (1920 fits wider: K 0.6782)
static func slot_pos(side: int, row: int, lane: int) -> Vector3:
	if row < 0:
		return Vector3((-1.0 if side == 0 else 1.0) * XS_X, 0.0, (float(LANE_Z[0]) + float(LANE_Z[1])) / 2.0)
	var cx := col_x(row) # s347 r8d
	var x := FAR_K * (cx - 0.6 * _kk() * _ll()) + FAR_B0 if lane == 0 else cx # s347 r8e (r7b: cx * FAR_K + FAR_B)
	if lane == 1:
		x += float(r8i_ndx[side][row]) # s347 r8i (r8g/r8h: shop r8g_near_dx × (1 − cam_k) + battle r8h_bdx × cam_k)
	return Vector3((-1.0 if side == 0 else 1.0) * x, 0.0, float(LANE_Z[lane]))

static func cam_basis() -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(-PITCH), 0.0, 0.0))

static func lean() -> Vector3: # a sprite's up direction: leaned back so the quad faces the camera
	var p := deg_to_rad(PITCH)
	return Vector3(0.0, cos(p), -sin(p))

# lens (set 325, v47): ls = zoom of a frustum crop centred on lc (screen point of the plain view) — 1 = no crop
static func project(p: Vector3, xf: Transform3D, size: Vector2, ls: float = 1.0, lc: Vector2 = Vector2.ZERO) -> Vector2:
	var q := xf.affine_inverse() * p
	var z := maxf(0.001, -q.z)
	var f := 1.0 / tan(deg_to_rad(FOV) / 2.0)
	var x := q.x / z * f / (size.x / maxf(1.0, size.y))
	var y := q.y / z * f
	var o := Vector2((x + 1.0) / 2.0 * size.x, (1.0 - y) / 2.0 * size.y)
	return o if absf(ls - 1.0) < 0.000001 else size / 2.0 + (o - lc) * ls

# the tile corners + the head of a unit standing on it: the rect that holds both on screen
static func slot_points(side: int, row: int, lane: int) -> Array:
	var c := slot_pos(side, row, lane)
	var h := TILE / 2.0
	var top := c + lean() * SPR_H
	return [c + Vector3(-h, 0, -h), c + Vector3(h, 0, -h), c + Vector3(-h, 0, h), c + Vector3(h, 0, h),
		top + Vector3(-h * 0.8, 0, 0), top + Vector3(h * 0.8, 0, 0)]

static func side_points(sides: Array) -> Array:
	var out := []
	for s in sides:
		for row in 3:
			for lane in 2:
				out.append_array(slot_points(s, row, lane))
	return out

static func rect_of(points: Array, xf: Transform3D, size: Vector2, ls: float = 1.0, lc: Vector2 = Vector2.ZERO) -> Rect2:
	var r := Rect2(project(points[0], xf, size, ls, lc), Vector2.ZERO)
	for p in points:
		r = r.expand(project(p, xf, size, ls, lc))
	return r

# set 325 (v47 D1): the prep pose = dolly PREP_DOLLY of the way from the battle spot to the full zoom on your half, then a
# lens crop (frustum offset) so your half fills PREP_BAND. Returns [camera origin, lens zoom, lens centre].
static func prep_lens(size: Vector2) -> Array:
	var b := cam_basis()
	var keep := [r8d_d, r8d_k, r8e_lead, cam_k, r8i_ndx] # s347 r8d/r8e (owner B1): frame on the r7b slots, so the units move on screen, not the camera
	r8i_ndx = [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]] # s347 r8i
	r8d_d = 0.0
	r8d_k = 1.0
	r8e_lead = -1.0
	cam_k = 0.0
	var pts := side_points([0])
	r8d_d = keep[0]
	r8d_k = keep[1]
	r8e_lead = keep[2]
	cam_k = keep[3]
	r8i_ndx = keep[4]
	var tgt := Rect2(PREP_BAND.position * size, PREP_BAND.size * size)
	var full: Transform3D = fit_pose(pts, tgt, size)
	var org := BATTLE_POS.lerp(full.origin, PREP_DOLLY)
	var r := rect_of(pts, Transform3D(b, org), size)
	if r.size.x < 1.0 or r.size.y < 1.0:
		return [org, 1.0, size / 2.0]
	var s := minf(tgt.size.x / r.size.x, tgt.size.y / r.size.y)
	var c := r.get_center() + (size / 2.0 - tgt.get_center()) / s
	var hw := size / (2.0 * s)
	c = Vector2(clampf(c.x, hw.x, size.x - hw.x), clampf(c.y, hw.y, size.y - hw.y)) # the crop stays inside the battle view (no card edge)
	return [org, s, c]

# lens at the move share amt (1 = full prep crop, 0 = plain battle view): even zoom speed, the centre slides with it
static func lens_at(amt: float, s_full: float, c_full: Vector2, size: Vector2) -> Array:
	if amt <= 0.0001 or absf(s_full - 1.0) < 0.000001:
		return [1.0, size / 2.0]
	var s := pow(s_full, amt)
	return [s, size / 2.0 + (c_full - size / 2.0) * ((1.0 - 1.0 / s) / (1.0 - 1.0 / s_full))]

# a camera with the fixed angle placed so the points just fit inside target (centred): dolly + slide, no turning
static func fit_pose(points: Array, target: Rect2, size: Vector2) -> Transform3D:
	var b := cam_basis()
	var fwd := -b.z
	var c := Vector3.ZERO
	for p in points:
		c += p
	c /= float(points.size())
	var pos := c - fwd * 20.0
	if target.size.x < 4.0 or target.size.y < 4.0 or size.x < 4.0 or size.y < 4.0:
		return Transform3D(b, pos)
	for i in 48:
		var r := rect_of(points, Transform3D(b, pos), size)
		var d := (c - pos).dot(fwd)
		var wpp := 2.0 * d * tan(deg_to_rad(FOV) / 2.0) / size.y # world units per screen px at the centre's depth
		var dc := target.get_center() - r.get_center()
		pos += b.x * (-dc.x * wpp) + b.y * (dc.y * wpp)
		var s := maxf(r.size.x / target.size.x, r.size.y / target.size.y)
		pos += fwd * (d - d * s)
	return Transform3D(b, pos)

static func lerp_pose(a: Transform3D, b: Transform3D, t: float) -> Transform3D:
	return Transform3D(a.basis, a.origin.lerp(b.origin, t))

# ---------- build ----------
func build() -> void:
	if built:
		return
	built = true
	name = "Stage"
	var dark := TH.dark
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	# set 215 (J2): day colours from the Blender scene's world ramp (art/scene/runeplaza-v5.blend); dark theme = dusk (owner C1)
	sky_mat.sky_top_color = Color("#232a55") if dark else Color("#3a6fc4")
	sky_mat.sky_horizon_color = Color("#8a6f8c") if dark else Color("#bcd0e6")
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color("#2b3326") if dark else Color("#6d8a4c")
	sky_mat.sun_angle_max = 0.0
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# set 214 (find-cause): with AMBIENT_SOURCE_SKY, ambient_light_energy changed nothing (measured) — the sky alone sets
	# the ambient, so the old 0.55 / 0.8 knob is gone; ambient_light_sky_contribution is the real one (1.0 = default).
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# a little depth haze toward the back only (art-look §1 item 4). Set 214: the old exponential fog (density 0.012) is
	# counted from the camera, which sits 20–36 units away, so the board itself got ~30 % near-white haze. Depth mode
	# starts the haze behind the board (the farthest slot is < 30 units away in both poses).
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = sky_mat.sky_horizon_color
	env.fog_depth_begin = 34.0
	env.fog_depth_end = 110.0
	env.fog_density = 0.6 # depth mode: the most haze reached at fog_depth_end
	env_node = WorldEnvironment.new()
	env_node.environment = env
	add_child(env_node)
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_energy = 0.75 if dark else 1.15
	sun.light_color = Color("#ffb98a") if dark else Color("#fff1d6") # dusk: a low warm sun
	# set 214 (find-cause): in the gl_compatibility renderer a shadowed sun is drawn in an extra pass that is added in
	# sRGB space, not linear (measured: the added light matches sRGB addition to the unit) → 3–5× too bright, the plaza
	# went pure white. Glow / HDR 2D did not change it. Units keep their blob shadow, so the sun casts no shadow.
	sun.shadow_enabled = false
	add_child(sun)
	sun.basis = Basis.looking_at(Vector3(0.55, -0.72, -0.42).normalized(), Vector3.UP)
	cam = Camera3D.new()
	cam.name = "Cam"
	cam.fov = FOV
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.3
	cam.far = 2600.0 # set 215: the far hills of the rune plaza scene reach ~2,200 units
	add_child(cam)
	cam.transform = Transform3D(cam_basis(), Vector3(0, 9, 14))
	_floor(dark)

func _mat(col: Color, glow: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 1.0
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = glow
	return m

func _box(sz: Vector3, at: Vector3, m: Material, nm: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = m
	mi.position = at
	if nm != "":
		mi.name = nm
	add_child(mi)
	return mi

# set 215 (J2, owner A2 + B1): the rune plaza scene made in Blender (art/blender/export_godot.py → art/arena/runeplaza.glb +
# plaza.png). Its meshes carry their colour as vertex colours; the code gives each part its material here. When the scene
# cannot load (a headless run on a fresh checkout without the import step) the old code floor stands in — same slots.
const SCENE := "res://art/arena/runeplaza.glb"
const PLAZA_TEX := "res://art/arena/plaza.png"
const RING_R := 0.84 # rune ring around a slot (outer radius, world) — the tile is TILE wide
const RING_W := 0.09
var scene_loaded := false

func _floor(dark: bool) -> void:
	arena_loaded = _arena()
	scene_loaded = arena_loaded or _scene(dark)
	if not scene_loaded:
		_code_floor(dark)
	rim_idle = Color("#4fd0ff") if dark else Color("#5bd3e6")
	for s in 2:
		for row in 3:
			for lane in 2:
				var c := slot_pos(s, row, lane)
				var rk := key(s, row, lane)
				# the carved rune ring that always shows (owner B1: round rings like the target picture) — off since set 325 B1
				var t1: MeshInstance3D = null
				if FLOOR_MARKS:
					t1 = _ring(RING_R, RING_W, c + Vector3(0, 0.04, 0), _mat(rim_idle.darkened(0.25), 0.55 if dark else 0.35), "Tile" + rk.replace(":", "_"))
				# the lit ring: shows while dragging or when a state lights the slot (tint)
				var rm := _mat(rim_idle, 0.25)
				var r1 := _ring(RING_R + 0.05, RING_W * 2.0, c + Vector3(0, 0.05, 0), rm, "Rim" + rk.replace(":", "_"))
				tiles[rk] = rm
				rims[rk] = r1
				r1.set_meta("key", rk)
				r1.visible = false
				if s == 1:
					foe_tiles.append([r1, r1.position.y])
					if t1 != null:
						foe_tiles.append([t1, t1.position.y])
	var xm := _mat(XS_COL, 1.1) # s342zf: the overflow slot's gold ring (shows while a unit stands on it)
	var xr := _ring(RING_R + 0.05, RING_W * 2.0, slot_pos(0, -1, -1) + Vector3(0, 0.05, 0), xm, "RimXS")
	tiles[XK] = xm
	rims[XK] = xr
	xr.set_meta("key", XK)
	xr.visible = false
	if not scene_loaded: # the scene's plaza picture has its own midline
		_box(Vector3(0.08, 0.04, 5.2), Vector3(0, 0.02, 0), _mat(Color("#cfc3a8") if dark else Color("#efe6d0"), 0.1), "Mid")

func _ring(r: float, w: float, at: Vector3, m: Material, nm: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r - w
	tm.outer_radius = r
	tm.rings = 48
	tm.ring_segments = 6
	mi.mesh = tm
	mi.material_override = m
	mi.scale = Vector3(1, 0.12, 1) # flat, lying in the stone
	mi.position = at
	mi.name = nm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

# set 325 (plan-set325 step 2): the r38 arena (baked sample scene, owner AI art). Env + Sun come from the scene; the picture
# cards that rode on GameCam move to the world at the battle spot (owner set 239: FF way, fixed in the world); GameCam,
# Guides and Slots are editor helpers (Slots = the same numbers as COL_X/LANE_Z/FAR_SHIFT, test_stage_r38 checks).
var arena: Node3D = null
var arena_loaded := false
var fx: Node3D = null # ArenaFx (r38 only)
var arena_post := {} # the HD-2D screen pass values baked in the scene (meta "post") — app.gd hands them to the pass

func _arena() -> bool:
	if not ResourceLoader.exists(ARENA):
		return false
	var ps: Variant = ResourceLoader.load(ARENA)
	if not (ps is PackedScene):
		return false
	var ar: Node3D = (ps as PackedScene).instantiate()
	ar.name = "Arena"
	arena = ar
	arena_post = ar.get_meta("post", {})
	var en := ar.get_node_or_null("Env") as WorldEnvironment
	if en != null:
		env_node.environment = en.environment
		ar.remove_child(en)
		en.free()
	var bs := ar.get_node_or_null("Sun") as DirectionalLight3D
	if bs != null:
		for pr in ["transform", "light_color", "light_energy", "light_indirect_energy", "shadow_enabled"]:
			sun.set(pr, bs.get(pr))
		ar.remove_child(bs)
		bs.free()
	var gc := ar.get_node_or_null("GameCam") as Camera3D
	var gx := Transform3D(cam_basis(), BATTLE_POS)
	fx = ArenaFx.new() # set 325 step 3: the live look (picture v43, water, sky, sway, petals, birds, shafts)
	fx.name = "ArenaFx"
	if gc != null:
		fx.setup_cards(gc) # water + sky sheets are made in GameCam space, then travel with the cards
	if gc != null: # the arena root sits at the origin: card transform in the world = GameCam pose * local
		for ch in gc.get_children():
			if ch is Node3D:
				var g: Transform3D = gx * (ch as Node3D).transform
				ch.owner = null # no scene-owner warning on the move
				gc.remove_child(ch)
				ar.add_child(ch)
				(ch as Node3D).transform = g
		ar.remove_child(gc)
		gc.free()
	for nm in ["Guides", "Slots"]:
		var n := ar.get_node_or_null(nm) as Node3D
		if n != null:
			n.visible = false
	var s2 := ar.get_node_or_null("MatteS2") as Node3D # owner set 239: one picture card (S3) carries everything, no S2
	if s2 != null:
		s2.visible = false
	add_child(ar)
	add_child(fx)
	fx.setup_world(ar, gx)
	return true

func _scene(dark: bool) -> bool:
	if not ResourceLoader.exists(SCENE):
		return false
	var ps: Variant = ResourceLoader.load(SCENE)
	if not (ps is PackedScene):
		return false
	var root: Node3D = (ps as PackedScene).instantiate()
	root.name = "Plaza3D"
	add_child(root)
	var vc := func(rough: float) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = rough
		return m
	var mats := {
		"Near": vc.call(1.0), "Far": vc.call(1.0), "Flowers": vc.call(1.0), "Rocks": vc.call(0.95),
		"Arch": vc.call(0.95), "Woods": vc.call(1.0),
	}
	var rune := StandardMaterial3D.new() # the carved runes on the standing stones glow (art-look §1 item 3: bright accents)
	rune.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rune.albedo_color = Color("#8fe8ff")
	rune.emission_enabled = true
	rune.emission = Color("#5fd6ff")
	rune.emission_energy_multiplier = 2.2 if dark else 1.2
	mats["Runes"] = rune
	var plaza := StandardMaterial3D.new()
	var tex: Variant = ResourceLoader.load(PLAZA_TEX) if ResourceLoader.exists(PLAZA_TEX) else null
	if tex is Texture2D:
		plaza.albedo_texture = tex
	plaza.albedo_color = Color(0.8, 0.8, 0.78) if not dark else Color(0.62, 0.6, 0.66) # the picture is drawn unlit: tone it down under the sun + sky light
	plaza.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	plaza.alpha_scissor_threshold = 0.5
	plaza.roughness = 1.0
	mats["Plaza"] = plaza
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: Variant = mats.get(String(mi.name))
		if m == null:
			m = mats.get(String(mi.get_parent().name)) # some importers wrap a mesh in a node of the object's name
		if m != null:
			mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # set 214: no shadowed sun in Compatibility
	return true

func _code_floor(dark: bool) -> void:
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var pm := PlaneMesh.new()
	pm.size = Vector2(160, 160)
	ground.mesh = pm
	ground.material_override = _mat(Color("#3b4a2f") if dark else Color("#6f8f4e"))
	ground.position = Vector3(0, -0.06, 0)
	add_child(ground)
	var plaza := MeshInstance3D.new()
	plaza.name = "Plaza"
	var cy := CylinderMesh.new()
	cy.top_radius = 8.8
	cy.bottom_radius = 9.0
	cy.height = 0.1
	cy.radial_segments = 48
	plaza.mesh = cy
	plaza.material_override = _mat(Color("#5d574e") if dark else Color("#a59a88"))
	plaza.position = Vector3(0, -0.05, 0)
	add_child(plaza)

func _ready() -> void:
	if cam != null:
		cam.make_current()

# ---------- camera ----------
# fit both poses: prep_target / battle_target = where the board must sit on screen (canvas rects, app space)
func refit(size: Vector2, prep_target: Variant, battle_target: Variant) -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	vp = size
	# set 325: fixed r38 views — battle = the GameCam spot, prep = v47 D1 (dolly + lens crop on PREP_BAND); the app's
	# field rects (prep_target / battle_target) no longer move the camera (the arena is painted for this one view)
	pose_battle = Transform3D(cam_basis(), BATTLE_POS)
	var pl := prep_lens(size)
	pose_prep = Transform3D(cam_basis(), pl[0])
	lens_full_s = pl[1]
	lens_full_c = pl[2]
	set_k(k)

var lens_full_s := 1.0 # prep crop zoom (k = 0)
var lens_full_c := Vector2(427, 240)

var last_lens: Variant = null # 415z: [zoom, centre] of the last fall (battle_view.gd _last_step)
func lens_now() -> Array: # [zoom, centre] at the current k
	if last_lens != null and k >= 1.0: return last_lens
	return lens_at(1.0 - k, lens_full_s, lens_full_c, vp)

func _apply_lens() -> void:
	if cam == null:
		return
	var l := lens_now()
	var s: float = l[0]
	if absf(s - 1.0) < 0.000001:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		return
	var c: Vector2 = l[1]
	var hh := 2.0 * cam.near * tan(deg_to_rad(cam.fov) / 2.0)
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = hh / s
	cam.frustum_offset = Vector2((c.x / vp.x - 0.5) * hh * vp.x / vp.y, -(c.y / vp.y - 0.5) * hh)

func set_k(v: float) -> void:
	var was := k
	k = clampf(v, 0.0, 1.0)
	_r8f_glide() # s347 r8f: shop slots → battle slots with the camera
	if fx != null and was <= 0.0 and k > 0.0:
		fx.burst() # set 325: the flock bursts out of the bushes as the camera leaves prep for a fight
	if cam != null:
		cam.transform = lerp_pose(pose_prep, pose_battle, k)
		_apply_lens()
	_foe_rise()
	moved.emit()

func _r8f_glide() -> void: # s347 r8f SAMPLE: move rims + units from the old blend of the slot tables to the new one
	if is_equal_approx(cam_k, k):
		return
	var old := {}
	for s in 2:
		for row in 3:
			for lane in 2:
				old[key(s, row, lane)] = slot_pos(s, row, lane)
	cam_k = k
	for rk in old:
		var p: Array = (rk as String).split(":")
		var d: Vector3 = slot_pos(int(p[0]), int(p[1]), int(p[2])) - old[rk]
		if rims.has(rk) and is_instance_valid(rims[rk]):
			(rims[rk] as Node3D).position += d
		for g in groups:
			for id in groups[g]:
				var v: Dictionary = groups[g][id]
				if v.get("slot", "") != rk:
					continue
				v["home"] += d
				for n in [v.get("spr"), v.get("shadow"), v.get("ring")]:
					if n != null and is_instance_valid(n):
						(n as Node3D).position += d

# set 207 P1: the prep pose shows only your half — the enemy tiles sit sunk under the plaza and rise in with the dolly
static func foe_rise_of(v: float) -> float: # 0 = hidden under the plaza … 1 = in place (reached halfway through the move)
	return clampf(v / 0.5, 0.0, 1.0)

func _foe_rise() -> void:
	var r := foe_rise_of(k)
	for it in foe_tiles:
		var m: MeshInstance3D = it[0]
		m.visible = r > 0.0 and (not m.name.begins_with("Rim") or _rim_on(m))
		m.position.y = float(it[1]) - FOE_SINK * (1.0 - r)

func pose() -> Transform3D:
	return lerp_pose(pose_prep, pose_battle, k)

# the screen rect (app canvas space) of a slot at the current camera — trimmed to 84 % of its width so the labels
# of neighbouring tiles keep a gap (the fit still uses the full points)
func slot_rect(side: int, row: int, lane: int) -> Rect2:
	var l := lens_now()
	var r := rect_of(slot_points(side, row, lane), pose(), vp, l[0], l[1])
	return r.grow_individual(-r.size.x * 0.08, 0.0, -r.size.x * 0.08, 0.0)

func on_screen(p: Vector3) -> Vector2:
	var l := lens_now()
	return project(p, pose(), vp, l[0], l[1])

# ---------- floor marks ----------
func tint(side: int, row: int, lane: int, col: Variant, at: Variant = null) -> void: # at (415m) = where the ring lies when not on its own slot (a boss on several cells)
	var m: StandardMaterial3D = tiles.get(key(side, row, lane))
	if m == null:
		return
	var rk := key(side, row, lane)
	if col is Color:
		lit[rk] = true
	else:
		lit.erase(rk)
	var rim: Variant = rims.get(rk)
	if rim != null and is_instance_valid(rim):
		var p: Vector3 = at if at is Vector3 else slot_pos(side, row, lane)
		(rim as Node3D).position = Vector3(p.x, (rim as Node3D).position.y, p.z)
	_rim_show(rk)
	var c: Color = col if col is Color else (XS_COL if rk == XK else rim_idle)
	m.albedo_color = c
	m.emission = c
	m.emission_energy_multiplier = (1.1 if rk == XK else 0.9) if col is Color or rk == XK else 0.25

# own-side rims show while a unit is dragged (prep.drag_started / drag_ended); a lit rim always shows
func show_rims(on: bool) -> void:
	rims_drag = on
	for rk in rims:
		_rim_show(rk)

func _rim_on(m: MeshInstance3D) -> bool:
	var rk := str(m.get_meta("key", ""))
	if rk == XK:
		return lit.has(rk) or xs_on
	return lit.has(rk) or (rims_drag and rk.begins_with("0:"))

func xs_mark(on: bool) -> void:
	xs_on = on
	_rim_show(XK)

func _rim_show(rk: String) -> void:
	var m: MeshInstance3D = rims.get(rk)
	if m == null:
		return
	m.set_meta("key", rk)
	var on := _rim_on(m)
	if rk.begins_with("1:"):
		on = on and foe_rise_of(k) > 0.0
	m.visible = on

# ---------- units ----------
# set 240 (owner E1 + A1): per-creature shadow from the asset hub (tools/asset-hub → data/unit_shadows.json).
# oval = one blob under the feet (tile units) · feet = the picture point that stands on the slot (fraction, y down),
# applied only when the unit texture has the size the owner set it on · cast = sun-shadow numbers for the r38 port.
const SHADOW_FILE := "res://data/unit_shadows.json"
const SHADOW_DEF := {"feet": Vector2(0.5, 1.0), "size": Vector2i.ZERO, "dx": 0.0, "dy": 0.0, "w": 0.8, "h": 0.45, "a": 0.0, "len": 1.0, "str": 0.5, "ox": 0.0, "oy": 0.0, "blur": 0.3, "mirror": false, "k": 0.0}
# set 325 step 4 (owner C1, look = the set 239 sample v44 + s268 hub feet): arena pictures = data/units_stage (export_pics.py:
# starred idle sheet or the uncropped still = the picture the hub feet + size were set on) · size: hub team k = screen px per
# picture px at the battle camera when the view is 1061 px tall · sun shadow = the sprite silhouette cast on the ground.
const STAGE_PICS := "res://data/units_stage/%s.png"
const STAGE_META := "res://data/units_stage.json"
const K_VIEW_H := 1061.0
const F3 := "_f3" # set 393 (owner D1): form 3 = file + value key "<ID>_f3", shown at 3 stars (art-style: stars 1-2 = form 1, 3 = form 3)
const USHADOW := Vector3(0.5, 1.4, 0.06) # sample USHADOW: strength (x hub str / 0.5), max length (x unit height), lift (set 406: 0.15 → 0.06,
# the sun shines toward the camera, so a sheet above the feet lay over the shins)
const STENCIL := 7 # set 406: creatures mark their pixels with it, the shadow shader leaves those out (= the hub: creature drawn over the shadow)
const LIT := Color(0.97, 0.96, 0.93) # sample: sprites a touch warm-dim under the sun
static var _stage_meta := {}
static var _sun_ground := Vector2.ZERO # hub "sun" = ground direction [x, z] the cast shadow goes
static var _shadows := {}
static var _shadow_lift := 0.065
static var _shadows_loaded := false

static func _fnum(v: Variant, lo: float, hi: float, d: float) -> float:
	return clampf(float(v), lo, hi) if (v is float or v is int) else d

static func load_shadows(d: Variant = null) -> void: # d = parsed JSON (tests pass one); null = read the data file
	_shadows = {}
	_shadow_lift = 0.065
	_shadows_loaded = true
	if d == null:
		d = TH._json(SHADOW_FILE)
	if not (d is Dictionary) or not (d.get("units") is Dictionary):
		return
	_shadow_lift = _fnum(d.get("lift"), 0.0, 0.5, 0.065)
	var sg: Variant = d.get("sun")
	_sun_ground = Vector2(_fnum(sg[0], -1.0, 1.0, 0.0), _fnum(sg[1], -1.0, 1.0, 0.0)) if sg is Array and sg.size() == 2 else Vector2.ZERO
	_load_form(d.get("units"), d.get("scale"), "")
	_load_form(d.get("units_f3"), d.get("scale_f3"), F3) # set 393: form 3 (3 stars)

static func _load_form(units: Variant, scale: Variant, suffix: String) -> void:
	if not (units is Dictionary):
		return
	var sc: Dictionary = scale if scale is Dictionary else {}
	for id in units:
		var u: Variant = units[id]
		if not (id is String) or id.length() > 40 or not (u is Dictionary):
			continue
		var s := SHADOW_DEF.duplicate()
		s["mirror"] = u.get("mirror") == true
		var kv: Variant = sc.get(id)
		if kv is Dictionary:
			s["k"] = _fnum(kv.get("k"), 0.0, 32.0, 0.0)
		var f: Variant = u.get("feet")
		if f is Array and f.size() == 2:
			s["feet"] = Vector2(_fnum(f[0], 0.0, 1.0, 0.5), _fnum(f[1], 0.0, 1.0, 1.0))
		var z: Variant = u.get("size")
		if z is Array and z.size() == 2:
			s["size"] = Vector2i(int(_fnum(z[0], 0.0, 8192.0, 0.0)), int(_fnum(z[1], 0.0, 8192.0, 0.0)))
		var o: Variant = u.get("oval")
		if o is Dictionary:
			s["dx"] = _fnum(o.get("dx"), -1.0, 1.0, 0.0)
			s["dy"] = _fnum(o.get("dy"), -1.0, 1.0, 0.0)
			s["w"] = _fnum(o.get("w"), 0.1, 2.0, 0.8)
			s["h"] = _fnum(o.get("h"), 0.05, 2.0, 0.45)
			s["a"] = 0.0 # under-feet oval always off (owner rule)
		var c: Variant = u.get("cast")
		if c is Dictionary:
			s["len"] = _fnum(c.get("len"), 0.0, 2.0, 1.0)
			s["str"] = _fnum(c.get("str"), 0.0, 1.0, 0.5)
			s["ox"] = _fnum(c.get("ox"), -2.0, 2.0, 0.0)
			s["oy"] = _fnum(c.get("oy"), -2.0, 2.0, 0.0)
			s["blur"] = _fnum(c.get("blur"), 0.0, 2.0, 0.3)
		_shadows[id + suffix] = s

static func unit_shadow(id: String) -> Dictionary:
	if not _shadows_loaded:
		load_shadows()
	return _shadows.get(id, SHADOW_DEF)

# sprite centre offset (world) that puts the feet point on the slot; zero unless the texture matches the size it was set on
static func feet_shift(s: Dictionary, tex_size: Vector2i, tall: float, flip: bool) -> Vector3:
	if s["size"] != tex_size or tex_size.y <= 0:
		return Vector3.ZERO
	var wide := tall * float(tex_size.x) / float(tex_size.y)
	var f: Vector2 = s["feet"]
	var x := (0.5 - f.x) * wide * (-1.0 if flip else 1.0)
	return Vector3(x, 0, 0) - lean() * ((1.0 - f.y) * tall)

static func stage_meta(id: String) -> Dictionary: # {n, ms, pingpong, fw, fh} of data/units_stage/<id>.png, {} = none
	if not _stage_meta.has("_loaded"):
		_stage_meta = {"_loaded": true}
		var d: Variant = TH._json(STAGE_META)
		for part in [["units", ""], ["units_f3", F3]]:
			var us: Variant = d.get(part[0]) if d is Dictionary else null
			if not (us is Dictionary):
				continue
			for k in us:
				var m: Variant = us[k]
				if k is String and k.length() <= 40 and m is Dictionary:
					_stage_meta[k + part[1]] = {"n": int(_fnum(m.get("n"), 1.0, 64.0, 1.0)), "ms": _fnum(m.get("ms"), 20.0, 2000.0, 150.0), "pingpong": m.get("pingpong") == true, "fw": int(_fnum(m.get("fw"), 1.0, 1024.0, 1.0)), "fh": int(_fnum(m.get("fh"), 1.0, 1024.0, 1.0))}
					var pd: Variant = m.get("pad") # 415l: empty room around the still in a sheet [left, top, right, bottom]
					if pd is Array and pd.size() == 4:
						_stage_meta[k + part[1]]["pad_h"] = int(_fnum(pd[1], 0.0, 512.0, 0.0) + _fnum(pd[3], 0.0, 512.0, 0.0))
	return _stage_meta.get(id, {})

static func wpp() -> float: # world size of one screen px at the board centre in the battle view, 1061 px tall
	var d0 := (Vector3.ZERO - BATTLE_POS).dot(-cam_basis().z)
	return 2.0 * d0 * tan(deg_to_rad(FOV) / 2.0) / K_VIEW_H

# idle frame at time t (s): hub order 1..n (ping-pong 1..n..2), every frame shows ms (art-style V3.8, same as the hub players)
static func idle_frame(n: int, ms: float, pingpong: bool, t: float) -> int:
	if n <= 1:
		return 0
	var seq: Array = range(n)
	if pingpong and n > 2:
		seq += range(n - 2, 0, -1)
	var step := ms / 1000.0
	return int(seq[mini(seq.size() - 1, int(floor(fposmod(t, step * seq.size()) / step)))])

static func sun_dir(sun_node: DirectionalLight3D) -> Array: # [ground direction (unit, xz), reach (ground per height)]
	var sd := Vector3(0.55, -0.72, -0.42).normalized()
	if sun_node != null:
		sd = -sun_node.transform.basis.z
	var g := Vector3(sd.x, 0.0, sd.z)
	var reach := g.length() / maxf(0.15, -sd.y)
	if _sun_ground.length() > 0.01: # the hub's shared sun direction wins (it was set on the r38 arena)
		g = Vector3(_sun_ground.x, 0.0, _sun_ground.y)
	return [g.normalized(), reach]

static func blob_tex() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.42))
	g.set_color(1, Color(0, 0, 0, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 32
	t.height = 32
	return t

static func shape_tex(col: Color) -> Texture2D: # no sprite for an id → a plain tribe-coloured block (placeholder)
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(3, 2, 10, 13), col)
	return ImageTexture.create_from_image(img)

# units: [{id, side, row, lane, c (character dict), big (bool, boss), at (Vector3 feet, optional)}] — rebuilds that group
func set_units(group: String, units: Array) -> void:
	for id in (groups.get(group, {}) as Dictionary).keys():
		remove_unit(group, id)
	groups[group] = {}
	for u in units:
		add_unit(group, u)

func remove_unit(group: String, id: Variant) -> void:
	var g: Dictionary = groups.get(group, {})
	var v: Variant = g.get(id)
	if v == null:
		return
	for n in ["spr", "shadow", "ring"]:
		if v.get(n) != null and is_instance_valid(v[n]):
			v[n].queue_free()
	g.erase(id)

static func pic_key(cid: String, level: int) -> String: # the hub picture + values a unit of this level uses
	return cid + F3 if level >= 3 and not stage_meta(cid + F3).is_empty() and _has(cid + F3) else cid

static func _has(id: String) -> bool:
	if not _shadows_loaded:
		load_shadows()
	return _shadows.has(id)

func add_unit(group: String, u: Dictionary) -> void:
	if not groups.has(group):
		groups[group] = {}
	remove_unit(group, u["id"])
	var c: Dictionary = u["c"]
	var side := int(u["side"])
	var big: bool = u.get("big", false) == true
	var feet := slot_pos(side, int(u["row"]), int(u["lane"]))
	if u.get("at") is Vector3:
		feet = u["at"]
	var tall := SPR_H * (1.5 if big else 1.0)
	var cid := str(c.get("id"))
	var pk := pic_key(cid, int(u.get("level", u.get("form_level", 1))))
	var us := unit_shadow(pk) # set 240: per-creature feet + oval from the asset hub
	var sm9 := stage_meta(pk)
	var tex: Texture2D = null
	var fsize := Vector2i.ZERO # one frame of the picture
	if not sm9.is_empty() and ResourceLoader.exists(STAGE_PICS % pk):
		tex = load(STAGE_PICS % pk)
		fsize = Vector2i(int(sm9["fw"]), int(sm9["fh"]))
		if tex != null and (tex.get_width() != fsize.x * int(sm9["n"]) or tex.get_height() != fsize.y):
			tex = null # sheet and meta disagree: fall back
	if tex == null:
		sm9 = {}
		fsize = Vector2i.ZERO
		tex = TH.art("unit", cid)
	if tex == null:
		var sp: Array = TH.TRIBE_SHAPE.get(c.get("tribe"), ["square", "mute"])
		tex = shape_tex(TH.c(sp[1]))
	var s := Sprite3D.new()
	s.name = "U%s" % str(u["id"])
	s.texture = tex
	if fsize == Vector2i.ZERO:
		fsize = Vector2i(tex.get_width(), tex.get_height())
	if int(sm9.get("n", 1)) > 1:
		s.hframes = int(sm9["n"])
	s.pixel_size = tall / float(maxi(1, fsize.y - int(sm9.get("pad_h", 0)))) # 415l: no hub size (bosses) = the still is this tall, the empty room of its sheet does not count
	tall = s.pixel_size * float(fsize.y)
	if not sm9.is_empty() and float(us["k"]) > 0.0: # hub team size: k screen px per picture px in the battle view
		s.pixel_size = wpp() * float(us["k"]) * (1.5 if big else 1.0)
		tall = s.pixel_size * float(fsize.y)
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = false
	s.double_sided = true
	s.flip_h = (side == 1) != bool(us["mirror"]) # the sprites face right (art-style §2): the enemy turns to face you · hub flip
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.rotation = Vector3(deg_to_rad(-PITCH), 0, 0)
	s.modulate = LIT
	s.material_override = unit_mat(tex)
	var home := feet + lean() * (tall / 2.0) + Vector3(0, 0.05, 0) + feet_shift(us, fsize, tall, s.flip_h)
	s.position = home
	near_set(s, 1.0) # set 407r
	add_child(s)
	var sh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(TILE * float(us["w"]), TILE * float(us["h"])) * (1.4 if big else 1.0)
	sh.mesh = pm
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = _blob
	sm.albedo_color = Color(1, 1, 1, float(us["a"]))
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sh.material_override = sm
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var oval := 1.0 if float(us["a"]) > 0.0 else 0.0 # set 406: an oval that is off moves nothing (the HP bar hangs on this node; HL-1's stood 122 px off)
	var odx := float(us["dx"]) * TILE * (-1.0 if side == 1 else 1.0) * oval # the enemy faces the other way: mirror the oval offset
	sh.position = feet + Vector3(odx, _shadow_lift, float(us["dy"]) * TILE * oval)
	add_child(sh)
	var cast: MeshInstance3D = null
	if arena_loaded and not sm9.is_empty():
		cast = _sun_shadow(sh, s, us, fsize, feet)
	var ring: MeshInstance3D = null
	var rt := UV.rarity_token(c)
	if rt != "" and FLOOR_MARKS: # rarity = a thin coloured ring on the tile around the feet (it was a 2D ring before set 206)
		ring = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.62
		tm.outer_radius = 0.7
		ring.mesh = tm
		ring.material_override = _mat(TH.c(rt), 0.6)
		ring.scale = Vector3(1, 0.15, 0.62) * (1.4 if big else 1.0)
		ring.position = feet + Vector3(0, 0.07, 0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)
	if u.has("level") and not big and FLOOR_MARKS: # set 212 (notes 14/16/18): tribe shape + stars at the feet, children of the sprite (depth-tested)
		foot_marks(s, c, int(u["level"]), tall)
	var vis := shown == group
	s.visible = vis
	sh.visible = vis
	if ring != null:
		ring.visible = vis
	groups[group][u["id"]] = {"spr": s, "shadow": sh, "cast": cast, "ring": ring, "home": home, "feet": feet, "side": side, "cid": cid,
		"slot": "" if u.get("at") is Vector3 else key(side, int(u["row"]), int(u["lane"]))} # s347 r8f: glide key
	if s.hframes > 1:
		s.set_meta("idle", [int(sm9["n"]), float(sm9["ms"]), bool(sm9["pingpong"]), float(absi(hash(str(u["id"]))) % 1000) / 1000.0 * 1.2])

# the unit's silhouette laid on the ground away from the sun (sample v44, s239_unitshadow): child of the blob, follows it
func _sun_shadow(blob: MeshInstance3D, s: Sprite3D, us: Dictionary, fsize: Vector2i, feet: Vector3) -> MeshInstance3D:
	var tall := float(fsize.y) * s.pixel_size
	var wide := float(fsize.x) * s.pixel_size
	var sdr: Array = sun_dir(sun)
	var g2: Vector3 = sdr[0]
	var f: Vector2 = us["feet"]
	var mi := MeshInstance3D.new()
	mi.name = "SunShadow"
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 8.0
	var m := ShaderMaterial.new()
	m.shader = load(UNIT_SHADOW)
	m.set_shader_parameter("tex", s.texture)
	m.set_shader_parameter("hframes", float(s.hframes))
	m.set_shader_parameter("frame", float(s.frame))
	m.set_shader_parameter("flip", 1.0 if s.flip_h else 0.0)
	m.set_shader_parameter("feet_v", f.y)
	m.set_shader_parameter("feet_u", f.x)
	m.set_shader_parameter("blur_px", float(us["blur"]) * 0.12 * float(fsize.y))
	m.set_shader_parameter("tex_px", Vector2(fsize))
	m.set_shader_parameter("width", wide)
	m.set_shader_parameter("strength", USHADOW.x * float(us["str"]) / 0.5)
	var dir := g2 * tall * f.y * minf(float(sdr[1]), USHADOW.y) * float(us["len"])
	m.set_shader_parameter("dir", dir)
	mi.material_override = m
	var ht := TILE * tall / SPR_H # set 393: the hub measures ox / oy against the picture height, so they grow with the size
	var at := feet + Vector3(float(us["ox"]) * ht * (-1.0 if s.flip_h else 1.0), USHADOW.z, float(us["oy"]) * ht)
	mi.position = at - blob.position # the blob carries the hub oval offset; the cast starts at the feet
	mi.set_meta("rest", [mi.position, f.y, dir, tall]) # _follow
	blob.add_child(mi)
	return mi

# set 406: a creature's own look (= Sprite3D's: unshaded, nearest, hard edge, modulate) + its stencil mark
static func unit_mat(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
	m.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
	m.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS
	m.stencil_reference = STENCIL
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

# set 406 (owner C1): the cast shadow does what the creature does: same picture, same place on the ground, gone while it is hidden;
# a creature coming up out of the ground (summon light) casts only the part that is out. The HP bar's node stays on the slot.
func _follow(v: Dictionary) -> void:
	var c: Variant = v.get("cast")
	if c == null or not is_instance_valid(c) or not is_instance_valid(v["spr"]):
		return
	var s: Sprite3D = v["spr"]
	var r: Array = c.get_meta("rest")
	var d: Vector3 = s.position - v["home"] + Vector3.RIGHT * (s.offset - (s.get_meta("off411", s.offset) as Vector2)).x * s.pixel_size # 415u (owner): a shake moves the shadow too
	var feet_row := maxf(float(r[1]), 0.01)
	var rows := clampf(feet_row + minf(d.y, 0.0) / float(r[3]), 0.0, 1.0) # picture rows above the ground
	c.position = r[0] + Vector3(d.x, 0.0, d.z)
	c.visible = s.visible and rows > 0.02
	var now := [s.frame, rows]
	if c.get_meta("now", []) == now:
		return
	c.set_meta("now", now)
	var m: ShaderMaterial = c.material_override
	m.set_shader_parameter("frame", float(s.frame))
	m.set_shader_parameter("feet_v", rows)
	m.set_shader_parameter("dir", (r[2] as Vector3) * (rows / feet_row))

var _clock := 0.0
func _process(delta: float) -> void: # idle frames of the units on show
	if not is_visible_in_tree():
		return
	_clock += delta
	var g: Dictionary = groups.get(shown, {})
	for id in g.keys():
		var s: Sprite3D = g[id]["spr"]
		if is_instance_valid(s) and s.has_meta("idle") and g[id].get("down") != true:   # set 407m (owner): a fallen one stays in the picture it fell in
			var a: Array = s.get_meta("idle")
			if g[id].get("still") == true: a[3] = float(a[3]) - delta # 415y-2 (owner): stunned = keeps its picture and goes on from it
			s.frame = idle_frame(int(a[0]), float(a[1]), bool(a[2]), _clock + float(a[3]))
		_follow(g[id])

# set 212 foot marks (prep units pass "level"; battle units do not — they show HP bars): tribe shape (main tribe, dark outline)
# then gold stars, centred under the sprite at its feet. They are children of the sprite and depth-tested, so a unit standing
# in front hides them like it hides the unit (owner: "ของใครของมัน"). Shape side = the star glyph's height.
const FOOT_PX := 0.0058 # world size of one font pixel of the stars
const MARK := 0.34 # tribe shape side (world)
const FOOT_DY := 0.05 # shape 5 % lower to sit level with the star centres
const FOOT_Y := 0.14 # mark row above the sprite's bottom edge
const FOOT_FS := 64
const FOOT_GAP := 0.06

static func in_shape(kind: String, x: float, y: float) -> bool: # x, y in 0..1 (same shapes as shape.gd)
	if kind == "circle":
		return Vector2(x - 0.5, y - 0.5).length() <= 0.5
	if not SHAPE.POLY.has(kind):
		return x >= 0.06 and x <= 0.94 and y >= 0.06 and y <= 0.94
	var poly: Array = SHAPE.POLY[kind]
	var inside := false
	var j := poly.size() - 1
	for i in poly.size():
		var a: Array = poly[i]
		var b: Array = poly[j]
		if (a[1] > y) != (b[1] > y) and x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]:
			inside = not inside
		j = i
	return inside

static var _marks := {} # "kind:colour" → texture (made once)
static func shape_mark(kind: String, col: Color, n: int = 16) -> Texture2D: # tribe shape with a 2 px dark outline
	var id := kind + ":" + col.to_html()
	if _marks.has(id):
		return _marks[id]
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var dark := Color(0.05, 0.05, 0.08, 0.95)
	var ins := 2.0 / float(n)
	for py in n:
		for px in n:
			var x := (float(px) + 0.5) / float(n)
			var y := (float(py) + 0.5) / float(n)
			if in_shape(kind, x, y):
				var inner := in_shape(kind, 0.5 + (x - 0.5) / (1.0 - 2.0 * ins), 0.5 + (y - 0.5) / (1.0 - 2.0 * ins))
				img.set_pixel(px, py, col if inner else dark)
	var t := ImageTexture.create_from_image(img)
	_marks[id] = t
	return t

func foot_marks(s: Sprite3D, c: Dictionary, level: int, tall: float) -> void:
	var sp: Array = TH.TRIBE_SHAPE.get(c.get("tribe"), ["square", "mute"])
	var n := maxi(1, level)
	var star := Label3D.new()
	star.name = "FootStars"
	star.text = "★".repeat(n)
	star.font = TH.font("body")
	star.font_size = FOOT_FS
	star.outline_size = 14
	star.modulate = UV.star_col(n) # s342zk A1: level colour (was old gold UV.STAR)
	star.outline_modulate = Color(0.05, 0.04, 0.02, 0.95)
	star.pixel_size = FOOT_PX
	star.shaded = false
	star.double_sided = true
	star.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	star.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	star.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var shp := Sprite3D.new()
	shp.name = "FootTribe"
	shp.texture = shape_mark(sp[0], TH.c(sp[1]))
	shp.pixel_size = MARK / 16.0
	shp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	shp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	shp.shaded = false
	shp.double_sided = true
	var star_w := float(FOOT_FS) * 0.82 * float(n) * FOOT_PX
	var total := MARK + FOOT_GAP + star_w
	var y := -tall / 2.0 + FOOT_Y
	shp.position = Vector3(-total / 2.0 + MARK / 2.0, y - MARK * FOOT_DY, 0.04)
	star.position = Vector3(-total / 2.0 + MARK + FOOT_GAP, y, 0.04)
	s.add_child(shp)
	s.add_child(star)

func show_group(group: String) -> void:
	shown = group
	for gn in groups:
		for v in groups[gn].values():
			for n in ["spr", "shadow", "ring"]:
				if v.get(n) != null and is_instance_valid(v[n]):
					v[n].visible = gn == group

# 415z-8 (owner B1): where a creature belongs. A lean (attack_fx.gd _place, lunge) moves its picture and its shadow only; numbers, chips, lights and
# slashes stay here. Straight above / under its place = it comes up out of the ground (summon_fx.gd): they come up with it
static func stand_at(v: Dictionary) -> Vector3:
	var p: Vector3 = (v["spr"] as Sprite3D).position
	var h: Vector3 = v["home"]
	return p if is_equal_approx(p.x, h.x) and is_equal_approx(p.z, h.z) else h

func unit(group: String, id: Variant) -> Variant:
	return groups.get(group, {}).get(id)

func count(group: String) -> int:
	return (groups.get(group, {}) as Dictionary).size()

func set_down(group: String, id: Variant, down: bool) -> void:
	var v: Variant = unit(group, id)
	if v == null:
		return
	v["down"] = down
	if down and v.get("flash") is Tween:   # set 407m: a skill flash still running ended in LIT, the fallen one stayed bright
		(v["flash"] as Tween).kill()
		v.erase("flash")
	# alpha-cut sprites vanish below half alpha: a fallen unit is darkened instead of faded
	if down: v["spr"].modulate = Color(0.32, 0.32, 0.36)
	elif v.get("rev") != true: v["spr"].modulate = LIT # 411zi: while it gets up afx_rev.gd owns the colour
	v["shadow"].visible = shown == group # 415z-8 (owner A1): a fallen one keeps its shadow to the end of the fight

const OUTLINE := preload("res://scripts/ui/unit_outline.gdshader")
func outline(group: String, id: Variant, on: bool) -> void: # r4m (owner B1): white 1-picture-px line around the picked unit
	var v: Variant = unit(group, id)
	if v == null:
		return
	var s: Sprite3D = v["spr"]
	var plain := s.material_override is StandardMaterial3D
	if not on:
		if not plain:
			s.material_override = unit_mat(s.texture)
			near_mat(s.material_override, near_now(s))
		return
	if plain:
		var m := ShaderMaterial.new()
		m.shader = OUTLINE
		m.set_shader_parameter("tex", s.texture)
		m.set_shader_parameter("hframes", s.hframes)
		near_mat(m, near_now(s))
		s.material_override = m

const MERGE_LINE := preload("res://scripts/ui/merge_line_3d.gdshader")
const ML := preload("res://scripts/ui/merge_line.gd")
func merge_line(group: String, id: Variant, k: float, lv: int, body: Rect2) -> void: # 339zzm: k 0 = off
	var v: Variant = unit(group, id)
	if v == null:
		return
	var s: Sprite3D = v["spr"]
	var m := s.material_override as ShaderMaterial
	var on := m != null and m.shader == MERGE_LINE
	if k <= 0.0:
		if on:
			s.material_override = unit_mat(s.texture)
			near_mat(s.material_override, near_now(s))
		return
	if not on:
		m = ShaderMaterial.new()
		m.shader = MERGE_LINE
		m.set_shader_parameter("tex", s.texture)
		m.set_shader_parameter("hframes", s.hframes)
		m.set_shader_parameter("body", Vector4(body.position.x, body.position.y, body.size.x, body.size.y))
		m.set_shader_parameter("flip", s.flip_h)
		near_mat(m, near_now(s))
		s.material_override = m
	ML.dress(m, k, lv)

func shade(group: String, id: Variant, dim: bool) -> void: # tribe highlight: the other units step back
	var v: Variant = unit(group, id)
	if v != null:
		v["spr"].modulate = Color(0.45, 0.45, 0.5) if dim else LIT

# a short step toward the target and back (the 2D card lunges with it)
func lunge(group: String, id: Variant, to_id: Variant, sec: float) -> void:
	var v: Variant = unit(group, id)
	if v == null or not is_inside_tree():
		return
	var s: Sprite3D = v["spr"]
	var dir := Vector3(0.45 if int(v["side"]) == 0 else -0.45, 0, 0)
	var t: Variant = unit(group, to_id)
	if t != null:
		var d: Vector3 = t["home"] - v["home"]
		if d.length() > 0.1:
			dir = d.normalized() * 0.45
	var tw := s.create_tween()
	var c: Variant = v.get("cast") # set 406: moved in the same tween (_follow runs before tweens = one picture late)
	var rest: Vector3 = c.get_meta("rest")[0] if c != null else Vector3.ZERO
	tw.tween_property(s, "position", v["home"] + dir, sec * 0.4)
	if c != null:
		tw.parallel().tween_property(c, "position", rest + Vector3(dir.x, 0.0, dir.z), sec * 0.4)
	tw.tween_property(s, "position", v["home"], sec * 0.6)
	if c != null:
		tw.parallel().tween_property(c, "position", rest, sec * 0.6)

func flash(group: String, id: Variant) -> void: # a skill fired
	var v: Variant = unit(group, id)
	if v == null or not is_inside_tree():
		return
	var s: Sprite3D = v["spr"]
	if s.modulate != LIT or v.get("down") == true:
		return
	if v.get("flash") is Tween: (v["flash"] as Tween).kill()   # two skills in one picture = two flashes, only one was known to set_down
	var tw := s.create_tween()
	v["flash"] = tw
	tw.tween_property(s, "modulate", Color(1.6, 1.6, 1.3), 0.08)
	tw.tween_property(s, "modulate", LIT, 0.25)
