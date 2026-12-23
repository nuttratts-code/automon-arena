extends Control
# Set 339u fiend (owner F1: the 3 dark smoke pieces flow up slowly inside their own shape — fire method, slow + dark ·
# extra = pink sparks rising · D1 bottom dash strip removed · only while hovered). Claude's own code, no outside source.
# Set 339v: moved from tools/card3d_test into the game (shop hover card). Child of the fiend card's Body (NineFrame), same placement as wind_rig.gd:
# Body shows card_body_fiend_base.png (r10 base, smoke taken out, rows >= 344 cleared) and this node draws the 3 smoke
# pieces back on top with fiend_smoke.gdshader → at rest = the painted card. Child "Sparks" = pink sparks drawn with the
# standard glow recipe (339u e): additive, Gaussian dot that reaches 0 at its edge, core + halo, smooth fade in/out, each
# spark on its own life/phase and a new random path every cycle (never all together).
# Pieces: data/ui_shop/card3d/fiend_rig/ (claude/preview-set339/s339t/r19/prep_fiend.py).
# 339u fiend e (owner: GPT redraw v2 = empty base + thin smoke streaks · "float + swirl like smoke"): pieces = 6 streak
# groups (r22/prep_fiend_gpt.py); like the approved spirit wisps the still streak fades out as the hover fades in and two
# copies half a life apart rise + sway + fade in/out, each streak on its own speed/phase; fiend_smoke.gdshader adds the
# swirl (S-waves travelling up the streak + slow curl). 339u fiend f (owner I1 J1 "too sharp, hazy"): streaks softened in
# prep (blur + 0.6 opacity + wide haze) and a copy spreads more (mip blur) the higher it rises.

const DIR := "res://data/ui_shop/card3d/fiend_rig/"
const SHADER := preload("res://scripts/ui/card3d/fiend_smoke.gdshader")
const MIST := preload("res://scripts/ui/card3d/fiend_mist.gdshader")
# 339u fiend g (owner: the GPT streaks read as "lines, not smoke" → M1 standard 2D smoke recipe, research: soft
# noise-shaped puffs that rise, grow, turn slowly and fade late; or a domain-warped noise mist). Streaks no longer drawn.
# Keys 1/2/3 while the window is focused switch the sample: 1 = puffs · 2 = mist · 3 = mist + puffs.
static var shared_gain := 1.2 # fiend m: owner picked 1.2 · # fiend k (owner: streaks "cut against the scene too much" → own slider; 1.1 = half of j)
static var shared_mode := 10 # fiend m: owner picked sample 10 · # fiend h: owner O1 = mist + puffs · fiend i: one mode for every fiend card (test-window buttons)
var smoke_mode: int:
	get: return shared_mode
	set(v): shared_mode = clampi(v, 1, 10)
# fiend i (owner: h "looks like steam, not smoke" → "make several versions"): keys 4–8 = smoke-vs-steam variants.
# mist = mist strength (0 = off) · mo/mt/mr = mist opacity/tint/rim · pa = puff alpha (0 = no puffs) · cf/cn = puff
# colour far/near the floor · bil = two-tone billow (shadow puff + lit puff on top, light from above) · slow = slow,
# lingering, curling · emp = share of empty cycles.
const H_FAR := Color(0.88, 0.50, 0.86)
const H_NEAR := Color(1.0, 0.62, 0.86)
const M_FAR := Color(0.46, 0.16, 0.54)
const M_NEAR := Color(0.70, 0.28, 0.66)
const LIT := Color(1.0, 0.60, 0.88)
const MODES := {
	1: {"mist": 0.0, "pa": 0.38, "cf": H_FAR, "cn": H_NEAR},
	2: {"mist": 1.0, "pa": 0.0},
	3: {"mist": 0.6, "pa": 0.285, "cf": H_FAR, "cn": H_NEAR},
	4: {"mist": 0.0, "pa": 0.8, "cf": Color(0.50, 0.20, 0.58), "cn": Color(0.62, 0.24, 0.64), "bil": true}, # billow two-tone
	5: {"mist": 0.6, "mo": 0.5, "mt": Color(0.42, 0.15, 0.50), "mr": Color(1.0, 0.55, 0.85), "pa": 0.5, "cf": M_FAR, "cn": M_NEAR}, # mid violet core, pink rim
	6: {"mist": 0.9, "mo": 0.75, "mt": Color(0.42, 0.15, 0.50), "mr": Color(1.0, 0.55, 0.85), "pa": 0.85, "cf": M_FAR, "cn": M_NEAR, "emp": 0.0}, # dense
	7: {"mist": 0.6, "mo": 0.5, "mt": Color(0.42, 0.15, 0.50), "mr": Color(1.0, 0.55, 0.85), "pa": 0.5, "cf": M_FAR, "cn": M_NEAR, "slow": true}, # slow lingering curls
	# fiend j (owner: "streaky like the other tribes + smoky haze; this one is blobs" → GPT streaks of e back, softer ·
	# both haze ideas to compare · colours of 4/8): st = GPT streaks drawn (recoloured shadow violet → lit pink in
	# fiend_smoke.gdshader) · sp = spread mode (streaks blur + widen + fade into haze as they rise).
	9: {"mist": 0.7, "mo": 0.5, "mt": Color(0.50, 0.20, 0.58), "mr": Color(1.0, 0.60, 0.88), "pa": 0.0, "st": true}, # streaks over thin mist
	10: {"mist": 0.0, "pa": 0.0, "st": true, "sp": true}, # streaks that spread into haze
	8: {"mist": 0.35, "mo": 0.6, "mt": Color(0.42, 0.15, 0.50), "mr": Color(1.0, 0.55, 0.85), "pa": 0.85, "cf": Color(0.50, 0.20, 0.58), "cn": Color(0.62, 0.24, 0.64), "bil": true, "slow": true, "emp": 0.0}, # all four
}
var _solid_tex := [] # fiend i: firmer puffs for the billow modes
var puff_count := 26
var _puffs := [] # {life, ph, side, seed}
var _puff_tex := [] # 3 noise puffs
var _puff_node := Control.new()
var _mist_node := Control.new()
var _mist_mat := ShaderMaterial.new()
var _white: ImageTexture

var amount := 0.0 # hover fade × strength (card3d.gd sets it); 0 = still
var freq := 1.0 # frequency slider: here = how often sparks rise (life ÷ freq)
var spark_count := 18
var rise_px := 130.0 # texture px a spark rises per life
var smoke_rise_px := 40.0 # fiend e: texture px a streak copy rises per life
var rise_life := 4.2 # fiend e: clock seconds per rise (× own speed 0.8–1.25)
var sway_px := 7.0 # fiend e: sideways sway while rising

var body: NineFrame
var base_tex: Texture2D
var _tw := 460.0
var _th := 364.0
var _pieces := [] # {tex, pos}
var _mat := ShaderMaterial.new()
var _spark_node := Control.new()
var _sparks := [] # {life, ph, size, seed}
var _dot: ImageTexture
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat.shader = SHADER
	material = _mat
	_spark_node.name = "Sparks"
	_spark_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spark_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_spark_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_spark_node.material = add
	_spark_node.draw.connect(_draw_sparks)
	add_child(_spark_node)
	_mist_mat.shader = MIST
	for n in [_mist_node, _puff_node]:
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(n)
		move_child(n, 0) # under the sparks
	_mist_node.material = _mist_mat
	_puff_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_mist_node.draw.connect(_draw_mist)
	_puff_node.draw.connect(_draw_puffs)
	var wimg := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	wimg.fill(Color.WHITE)
	_white = ImageTexture.create_from_image(wimg)
	if OS.get_environment("FIEND_SMOKE") != "": # shots: pick the sample without keys
		smoke_mode = clampi(int(OS.get_environment("FIEND_SMOKE")), 1, 10)
	for sd in 3:
		_puff_tex.append(_make_puff(339100 + sd))
		_solid_tex.append(_make_puff(339200 + sd, true))
	_dot = _make_dot()
	var f := FileAccess.open(DIR + "fiend_rig.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if not data is Dictionary or not (data as Dictionary).get("pieces") is Array:
		push_warning("fiend_rig.json missing or bad")
		return
	_tw = float(data["size"][0])
	_th = float(data["size"][1])
	base_tex = _load(DIR + str(data.get("base", "card_body_fiend_base.png")))
	for p in data["pieces"]:
		if not p is Dictionary:
			continue
		var tex := _load(DIR + str(p.get("file", "")))
		if tex != null:
			_pieces.append({"tex": tex, "pos": Vector2(float(p["x"]), float(p["y"])), "pts": _opaque_pts(tex)})
	var rng := RandomNumberGenerator.new()
	rng.seed = 339019
	for e in _pieces: # fiend e: own speed + phase per streak (never all together)
		e["sp"] = rng.randf_range(0.8, 1.25)
		e["ph"] = rng.randf()
		e["sw"] = rng.randf() * TAU
	for k in spark_count:
		_sparks.append({"life": rng.randf_range(2.6, 4.2), "ph": rng.randf(), "size": rng.randf_range(2.0, 3.4), "seed": rng.randf() * 100.0, "tail": rng.randf_range(0.04, 0.16)})
	for k in puff_count:
		_puffs.append({"life": rng.randf_range(3.6, 5.6), "ph": rng.randf(), "side": k % 2, "seed": rng.randf() * 100.0})

# fiend g: soft puff = Gaussian falloff (to 0 at the edge) × fbm noise → irregular, cloudy edge (not a clean dot)
static func _make_puff_raw(sd: int, solid := false) -> ImageTexture:
	var n := 128
	var nz := FastNoiseLite.new()
	nz.seed = sd
	nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	nz.fractal_type = FastNoiseLite.FRACTAL_FBM
	nz.fractal_octaves = 3 # fiend h: smoother (owner "too sooty")
	nz.frequency = 0.022
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var e := exp(-3.0)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			var g := maxf((exp(-3.0 * r * r) - e) / (1.0 - e), 0.0) if r < 1.0 else 0.0
			var v := clampf(nz.get_noise_2d(x, y) * 0.9 + 0.55, 0.0, 1.0)
			var a := clampf(g * (0.7 + 0.35 * v) - 0.05, 0.0, 1.0)
			if solid: # fiend i: firmer body, still a soft (smoothstep) edge
				a = smoothstep(0.12, 0.5, g * (0.6 + 0.6 * v))
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _unhandled_key_input(ev: InputEvent) -> void:
	# fiend i: physical key → works with the Thai layout too (keycode there = Thai letters) · keypad 1–8 too
	if not (ev is InputEventKey and ev.pressed and not ev.echo):
		return
	var pk: int = ev.physical_keycode
	if pk >= KEY_1 and pk <= KEY_8:
		smoke_mode = pk - KEY_0
	elif ev.keycode >= KEY_KP_1 and ev.keycode <= KEY_KP_8:
		smoke_mode = ev.keycode - KEY_KP_0
	else:
		return
	print("fiend smoke sample ", smoke_mode)

# Gaussian dot exp(-4.6 r²) shifted + rescaled to exactly 0 at the edge (standard glow recipe, 339u e)
static func _make_dot_raw() -> ImageTexture:
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var e := exp(-4.6)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			var a := maxf((exp(-4.6 * r * r) - e) / (1.0 - e), 0.0) if r < 1.0 else 0.0
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

# fiend l (owner: sparks come out of the smoke streaks): up to 160 spots inside the streak (alpha > 0.35), texture px
static func _opaque_pts_raw(tex: Texture2D) -> PackedVector2Array:
	var img := tex.get_image()
	var out := PackedVector2Array()
	if img == null:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = 339300
	for i in 4000:
		var x := rng.randi_range(0, img.get_width() - 1)
		var y := rng.randi_range(0, img.get_height() - 1)
		if img.get_pixel(x, y).a > 0.12: # fiend m: soft streaks rarely pass 0.35
			out.append(Vector2(x, y))
			if out.size() >= 160:
				break
	return out

static func _load_raw(path: String) -> Texture2D:
	var t := load(path) as Texture2D if ResourceLoader.exists(path) else null
	var img: Image = t.get_image() if t != null else null
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _process(dt: float) -> void:
	if body == null:
		return
	# fiend n (owner: rest and hover "not continuous"): the clock starts from 0 at every hover start, so the streak
	# copies and the rest sparks begin exactly at their painted spots and move away from there
	if amount <= 0.001:
		_t = 0.0
	_t += dt * clampf(amount, 0.0, 1.5)
	_mat.set_shader_parameter("amount", amount)
	_mat.set_shader_parameter("t", _t)
	var m: Dictionary = MODES[smoke_mode]
	_mist_mat.set_shader_parameter("amount", amount * float(m["mist"]) * (shared_gain / 2.2 if m.get("st", false) else 1.0))
	_mist_mat.set_shader_parameter("opacity", float(m.get("mo", 0.42)))
	var mt: Color = m.get("mt", Color(0.86, 0.48, 0.84))
	var mr: Color = m.get("mr", Color(1.0, 0.75, 0.95))
	_mist_mat.set_shader_parameter("tint", Vector3(mt.r, mt.g, mt.b))
	_mist_mat.set_shader_parameter("rim", Vector3(mr.r, mr.g, mr.b))
	_mist_mat.set_shader_parameter("t", _t)
	_mist_node.queue_redraw()
	_puff_node.queue_redraw()
	queue_redraw()
	_spark_node.queue_redraw()

# texture px → Body-local units (same split as NineFrame.paint_nine, as in fire_rig.gd)
func _map(p: Vector2) -> Vector2:
	var r := body.frame_rect()
	var m := body.margin_px
	var d := minf(m * body.corner_scale, minf(r.size.x, r.size.y) * 0.5)
	return Vector2(_axis(p.x, m, d, _tw, r.position.x, r.size.x), _axis(p.y, m, d, _th, r.position.y, r.size.y))

static func _axis(v: float, m: float, d: float, t: float, o: float, s: float) -> float:
	if v < m:
		return o + v / m * d
	if v > t - m:
		return o + s - d + (v - (t - m)) / m * d
	return o + d + (v - m) / (t - 2.0 * m) * (s - 2.0 * d)

func _slope() -> Vector2:
	var r := body.frame_rect()
	var d := minf(body.margin_px * body.corner_scale, minf(r.size.x, r.size.y) * 0.5)
	return Vector2((r.size.x - 2.0 * d) / (_tw - 2.0 * body.margin_px), (r.size.y - 2.0 * d) / (_th - 2.0 * body.margin_px))

func _draw() -> void:
	if body == null:
		return
	var sl := _slope()
	var w := clampf(amount, 0.0, 1.0)
	var m: Dictionary = MODES[smoke_mode]
	if not m.get("st", false): # fiend g: modes 1–8 draw no streaks (owner: "lines, not smoke")
		return
	# fiend j: the fiend e/f streak drawing back (still streak fades out as the hover fades in; two copies half a life
	# apart rise + sway + fade) · sp = rise further, grow 1 → 1.4 × and blur more (shader spread_lod) = turn into haze
	var sp: bool = m.get("sp", false)
	_mat.set_shader_parameter("spread_lod", 4.5 if sp else 2.5)
	_mat.set_shader_parameter("gain", shared_gain)
	var rise := smoke_rise_px * (2.0 if sp else 1.0)
	for p in _pieces:
		# fiend n (owner ก1): the still streak stays in place while hovered (was: faded out as the copies faded in,
		# and the copies were already part-way up → the picture jumped); copies peel off it one after another
		draw_set_transform_matrix(Transform2D(Vector2(sl.x, 0), Vector2(0, sl.y), _map(p["pos"])))
		draw_texture(p["tex"], Vector2.ZERO, Color(1, 1, 1, 1))
		if w > 0.001:
			var ts: Vector2 = (p["tex"] as Texture2D).get_size()
			for k in 2:
				var raw := _t * float(p["sp"]) / rise_life - float(p["ph"]) * 0.5 - k * 0.5 # own delay, copies half a life apart
				if raw < 0.0:
					continue
				var c := fposmod(raw, 1.0)
				var al := w * smoothstep(0.0, 0.25, c) * (1.0 - smoothstep(0.65 if sp else 0.55, 1.0, c))
				var sx := sin(c * TAU * 0.8 + float(p["sw"])) * sway_px * c
				var g := 1.0 + (0.4 * c if sp else 0.0)
				var pos: Vector2 = p["pos"] + Vector2(sx, -rise * c) - Vector2(ts.x * (g - 1.0) * 0.5, ts.y * (g - 1.0))
				draw_set_transform_matrix(Transform2D(Vector2(sl.x * g, 0), Vector2(0, sl.y * g), _map(pos)))
				draw_texture(p["tex"], Vector2.ZERO, Color(1.0 - c, 1, 1, al))
	draw_set_transform_matrix(Transform2D.IDENTITY)

static func _h(x: float) -> float: # hash 0..1
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)

func _draw_sparks() -> void:
	if body == null:
		return
	var sl := _slope()
	var w := minf(amount, 1.0)
	_draw_rest_sparks(sl, w)
	if amount <= 0.001:
		return
	var fq := clampf(freq, 0.25, 3.0)
	var from_smoke: bool = MODES[smoke_mode].get("st", false) and not _pieces.is_empty()
	for e in _sparks:
		var cyc := _t * fq / float(e["life"]) - float(e["ph"]) # fiend n: own delay, first cycle starts at the bottom
		if cyc < 0.0:
			continue
		var c := fposmod(cyc, 1.0)
		var k := floorf(cyc) + float(e["seed"]) # new random path each cycle
		if _h(k * 1.7) < 0.25: # some cycles stay empty → irregular
			continue
		var s := float(e["size"]) * lerpf(0.7, 1.3, _h(k * 2.9))
		# fiend l: tail = earlier points of the same path, smaller + fainter (own length per spark), drawn first
		var tl := float(e["tail"]) if from_smoke else 0.0
		var n := 6 if tl > 0.0 else 0
		for j in range(n, -1, -1):
			var cj := c - tl * float(j) / 6.0
			if cj < 0.0:
				continue
			var f := 1.0 - float(j) / 7.0 # 1 at the head → small at the tail end
			var env := smoothstep(0.0, 0.18, cj) * (1.0 - smoothstep(0.45, 1.0, cj))
			var at := _map(_spark_pos(k, cj, from_smoke))
			var sj := s * (1.0 - 0.3 * cj) * lerpf(0.35, 1.0, f)
			var aj := env * w * (1.0 if j == 0 else 0.45 * f * f)
			var rh := sj * 3.0 # halo
			_spark_node.draw_texture_rect(_dot, Rect2(at - Vector2(rh * sl.x, rh * sl.y), Vector2(rh * sl.x, rh * sl.y) * 2.0), false, Color(1.0, 0.35, 0.7, 0.35 * aj))
			var rc := sj * 1.1 # core, whiter
			_spark_node.draw_texture_rect(_dot, Rect2(at - Vector2(rc * sl.x, rc * sl.y), Vector2(rc * sl.x, rc * sl.y) * 2.0), false, Color(1.0, 0.75, 0.9, 0.9 * aj))

# fiend m (owner: "the still should have sparks too, like fire", ~8): 8 still sparks at fixed spots inside the streaks,
# own size, short tail below (as if rising); they fade out as the hover fades in (the rising sparks take over).
func _draw_rest_sparks(sl: Vector2, w: float) -> void:
	if _pieces.is_empty() or not MODES[smoke_mode].get("st", false):
		return
	for i in 8:
		var k := 339.0 + float(i) * 13.7
		var pc: Dictionary = _pieces[i % _pieces.size()]
		var pts: PackedVector2Array = pc["pts"]
		if pts.is_empty():
			continue
		var p0 := Vector2(-1, -1)
		for tr in 40: # a spot outside the creature (it covers the middle): x < 120 or > 340 tex px, above the stats
			var q: Vector2 = pc["pos"] + pts[int(_h(k * 6.7 + tr * 1.3) * pts.size()) % pts.size()]
			if (q.x < 120.0 or q.x > 340.0) and q.y > 30.0 and q.y < 290.0:
				p0 = q
				break
		if p0.x < 0.0:
			continue
		var s := lerpf(2.4, 3.8, _h(k * 2.9))
		var tail := lerpf(4.0, 12.0, _h(k * 5.1))
		# fiend n (owner ก1): on hover each still spark rises from its own spot once (one life, then the rising sparks
		# take over): drawn at the spot × (1 − w) + on its path × w → the two meet at the start, no jump either way
		var life := lerpf(2.6, 4.2, _h(k * 8.3)) / clampf(freq, 0.25, 3.0)
		var c := _t / life
		var up := Vector2((_h(k * 7.7) - 0.5) * 30.0 * c + sin((c * 1.3 + _h(k * 5.3)) * TAU) * 6.0 - sin(_h(k * 5.3) * TAU) * 6.0, -rise_px * 0.7 * c)
		var rise_a := w * (1.0 - smoothstep(0.45, 1.0, c)) if c < 1.0 else 0.0
		for v in 2:
			var va := (1.0 - w) if v == 0 else rise_a
			if va <= 0.001:
				continue
			_draw_rest_spark(sl, p0 + (up if v == 1 else Vector2.ZERO), s * (1.0 - 0.3 * c if v == 1 else 1.0), tail, va)

func _draw_rest_spark(sl: Vector2, p0: Vector2, s: float, tail: float, va: float) -> void:
	for j in range(4, -1, -1):
		var f := 1.0 - float(j) / 5.0
		var at := _map(p0 + Vector2(0, tail * float(j) / 4.0))
		var sj := s * lerpf(0.35, 1.0, f)
		var aj := va * (0.85 if j == 0 else 0.4 * f * f)
		var rh := sj * 3.0
		_spark_node.draw_texture_rect(_dot, Rect2(at - Vector2(rh * sl.x, rh * sl.y), Vector2(rh * sl.x, rh * sl.y) * 2.0), false, Color(1.0, 0.35, 0.7, 0.35 * aj))
		var rc := sj * 1.1
		_spark_node.draw_texture_rect(_dot, Rect2(at - Vector2(rc * sl.x, rc * sl.y), Vector2(rc * sl.x, rc * sl.y) * 2.0), false, Color(1.0, 0.75, 0.9, 0.9 * aj))

# spark path: from the pink floor glow (modes 1–8) or, fiend l, from a spot inside a smoke streak (modes 9/10)
func _spark_pos(k: float, c: float, from_smoke: bool) -> Vector2:
	var x0 := lerpf(40.0, _tw - 40.0, _h(k))
	var y0 := lerpf(285.0, 320.0, _h(k * 3.1))
	var up := rise_px
	if from_smoke:
		var pc: Dictionary = _pieces[int(_h(k * 4.1) * _pieces.size()) % _pieces.size()]
		var pts: PackedVector2Array = pc["pts"]
		if not pts.is_empty():
			var q: Vector2 = pc["pos"] + pts[int(_h(k * 6.7) * pts.size()) % pts.size()]
			x0 = q.x
			y0 = q.y
			up = rise_px * 0.7
	var drift := sin((c * 1.3 + _h(k * 5.3)) * TAU) * 6.0 + (_h(k * 7.7) - 0.5) * 30.0 * c
	return Vector2(x0 + drift, y0 - up * c)

func _draw_mist() -> void:
	if body == null or amount <= 0.001 or float(MODES[smoke_mode]["mist"]) <= 0.0:
		return
	var a := _map(Vector2(body.margin_px * 0.5, 0))
	var b := _map(Vector2(_tw - body.margin_px * 0.5, 344.0))
	_mist_node.draw_texture_rect(_white, Rect2(a, b - a), false)

# fiend g: puffs rise from the floor on both sides, grow 0.35 → 1.1 ×, turn slowly, alpha in fast / out late (new path
# every cycle, some cycles empty → irregular). Normal blend (dark smoke), own life + phase each.
func _draw_puffs() -> void:
	var m: Dictionary = MODES[smoke_mode]
	var pa := float(m["pa"])
	if body == null or amount <= 0.001 or pa <= 0.0:
		return
	var sl := _slope()
	var w := minf(amount, 1.0)
	var fq := clampf(freq, 0.25, 3.0)
	var slow: bool = m.get("slow", false)
	var bil: bool = m.get("bil", false)
	var tex: Array = _solid_tex if bil else _puff_tex
	for e in _puffs:
		var cyc := _t * fq * (0.33 if slow else 0.6) / float(e["life"]) + float(e["ph"])
		var c := fposmod(cyc, 1.0)
		var k := floorf(cyc) + float(e["seed"])
		if _h(k * 2.3) < float(m.get("emp", 0.15)):
			continue
		var left := int(e["side"]) == 0
		var x0 := lerpf(20.0, 120.0, _h(k)) if left else lerpf(340.0, 440.0, _h(k))
		var y0 := lerpf(300.0, 330.0, _h(k * 3.7))
		var drift := (_h(k * 5.1) - 0.5) * 50.0 * c + sin((c + _h(k * 9.1)) * TAU * 0.7) * 8.0
		if slow: # fiend i: curl = the puff circles around its path while rising
			drift += sin((c * 1.6 + _h(k * 3.3)) * TAU) * 14.0 * c
		var pos := Vector2(x0 + drift, y0 - lerpf(170.0, 250.0, _h(k * 4.3)) * (0.7 if slow else 1.0) * (1.0 - pow(1.0 - c, 1.6)))
		var size := lerpf(70.0, 110.0, _h(k * 6.6)) * lerpf(0.35, 1.35 if slow else 1.1, sqrt(c))
		var rot := _h(k * 8.8) * TAU + (_h(k * 1.9) - 0.5) * (4.0 if slow else 1.6) * c
		var al := pa * w * smoothstep(0.0, 0.15, c) * (1.0 - smoothstep(0.55 if slow else 0.35, 1.0, c))
		var col: Color = (m["cf"] as Color).lerp(m["cn"] as Color, 0.5 * (1.0 - c)) # fiend h N1 / fiend i variants
		col.a = al
		var at := _map(pos)
		var ti := int(_h(k * 7.3) * 3.0) % 3
		_puff_node.draw_set_transform(at, rot, Vector2(sl.x, sl.y) * size / 128.0)
		_puff_node.draw_texture(tex[ti], Vector2(-64, -64), col)
		if bil: # fiend i: lit top = smaller pink puff shifted up (light from above), same turn
			var lc := LIT
			lc.a = al * 0.85
			var up := _map(pos + Vector2(-0.05, -0.16) * size)
			_puff_node.draw_set_transform(up, rot, Vector2(sl.x, sl.y) * size * 0.72 / 128.0)
			_puff_node.draw_texture(tex[(ti + 1) % 3], Vector2(-64, -64), lc)
	_puff_node.draw_set_transform_matrix(Transform2D.IDENTITY)

# s342n (owner A1, 6 Dec): reroll hitch = every card that changed tribe rebuilt this rig's pictures in one frame
# (fiend 115 ms, fire 37 ms ...). The slow helpers now keep their result in one cache shared by every card (same files +
# fixed seeds = same pictures); shop_card3d.gd builds each rig once at start so a reroll only reuses them.
static var _cache := {}
static func _load(path: String) -> Texture2D:
	var k = ["_load", path]
	if not _cache.has(k):
		_cache[k] = _load_raw(path)
	return _cache[k]

static func _make_dot() -> ImageTexture:
	var k = ["_make_dot", 0]
	if not _cache.has(k):
		_cache[k] = _make_dot_raw()
	return _cache[k]

static func _make_puff(sd: int, solid := false) -> ImageTexture:
	var k = ["_make_puff", str(sd, solid)]
	if not _cache.has(k):
		_cache[k] = _make_puff_raw(sd, solid)
	return _cache[k]

static func _opaque_pts(tex: Texture2D) -> PackedVector2Array:
	var k = ["_opaque_pts", tex.get_instance_id()]
	if not _cache.has(k):
		_cache[k] = _opaque_pts_raw(tex)
	return _cache[k]
