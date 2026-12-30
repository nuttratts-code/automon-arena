@tool
extends Control
# set 339p (owner, r6 OK): round / wins / lives box, bottom-left of the shop screen.
# "รอบ" + number · wins = trophy, lives = heart, each filled like WATER (liquid_fill.gdshader): level = wins/10, lives/5.
# PC: mouse over an icon = number box (B1 look) · point + drag left/right = water sloshes (D1) · wins/lives change = splash
# + the level flows to the new height (D3, E1). Phone long-press = later (owner: PC first).
# Every child is a normal scene node: move / resize them in the editor; this script only sets texts + water.
@export var round_no := 12:
	set(v): round_no = v; _texts()
@export var wins := 3:
	set(v):
		if v != wins and is_node_ready() and not Engine.is_editor_hint(): splash(_wins_s, 1.0)
		wins = v; _texts()
@export var wins_max := 10
@export var lives := 2:
	set(v):
		if v != lives and is_node_ready() and not Engine.is_editor_hint(): splash(_lives_s, -1.0)
		lives = v; _texts()
@export var lives_max := 5
@export_enum("th", "en") var lang := "th":
	set(v): lang = v; _texts()
@export_enum("th", "en") var tip_lang := "th" # 339zs: words of the hover box (prep.gd sets it)
@export_group("Layout")   # r7b owner A1 + C1: equal gaps both sides of every divider, one middle line, icons same height
@export var auto_layout := true
@export var left_pad := 18.0
@export var gap := 6.0             # icon/text ink <-> divider, every side
@export var icon_h := 29.1         # both icons (ink height) — owner 12:30 heart size (31 rect x 0.94)
@export var div_extra := 7.0       # divider = icon_h + this
@export var lives_extra_gap := 3.0 # owner 12:30: heart moved 3 units right of the equal gap
@export var text_gap := -3.0       # "รอบ" bottom -> number top (Thai line boxes have big padding)
@export var icon_pad := 0.03       # = shader pad (outline room)
@export var text_nudge_y := 2.3    # font boxes sit high: measured ink centre 2.3 units above the line (1920 render)
@export var num_nudge_y := 0.35    # 339zzn-3: font rounding, measured (1920, 1600, 1366)
@export var text_ink_trim := 2.0   # font side bearing: measured text ink ends 2 units before the string box
@export var shade_right := 17.0     # 339zzn: heart -> the shadow's half-dark line (= "รอบ" from the screen's left edge)
@export_group("Water")
@export var flow_speed := 0.6      # share of the icon height per second toward the new level (E1)
@export var stiffness := 60.0      # slosh spring
@export var damping := 3.2
@export var drag_push := 0.05      # tilt speed added per scene unit of mouse move while pointing
@export var max_tilt := 0.45
@export var idle_wave := 0.004     # tiny ripple so the water looks alive (0 = flat when still)
@export var wave_per_speed := 0.012
@export_group("Fizz")              # 339zzn .. 339zzn-3: soda bubbles (square pixel grains) in the coloured part
@export var fizz_every := 12.0     # s between two grains of one icon at rest (owner B3), x 0.7-1.3 by chance
@export var fizz_every_point := 1.0 # s between two grains while pointed at (owner C1)
@export var fizz_fast := 1.3       # rise speed while pointed at (1 = rest)
@export var fizz_in := 0.18        # s
@export var fizz_out := 0.7        # s
@export var fizz_apart := 3.0      # at rest heart and trophy never start a grain within this many s of each other
@export var grain := 0.0467        # one grain, icon heights: 3 screen px at 1920, always whole px

const TXT := {"th": {"round": "รอบ", "wins": "ชนะ", "lives": "หัวใจ", "lost": "แพ้แต่ละรอบเสีย 1 ดวง", "back": "หมดครั้งแรกได้คืน 1 ดวง"},
	"en": {"round": "Round", "wins": "Wins", "lives": "Lives", "lost": "A lost round costs 1 life", "back": "First time at 0: get 1 back"}}
const T_HEART := preload("res://data/ui_shop/s339zs_heart.png")
const T_TROPHY := preload("res://data/ui_shop/s339zs_trophy.png")
const SHADE := preload("res://scripts/ui/bench_shadow.gd") # 339zzn (owner A1): the bench's own shadow = same ink, darkness, softness
const TIP_GAP := 4.52 # 10 px at 1920: box -> icon, box -> first bench card
const TIP_LEFT := 10.86 # 24 px at 1920: box -> screen edge
const CARD_INSET := 4.07 # a bench card's painted edge inside its cell

const GRAINS := 8 # = the shader's
const NO_CELL := Vector2(-99, -99)
# 339zzn-3: the light / dark line painted in each icon: height, how much lower on the trophy's handles, light - dark (measured in the PNG)
const TWO := {"Wins": [0.218, 0.056, Vector3(31, 32, 32) / 255.0], "Lives": [0.2406, 0.0, Vector3(36, 50, 48) / 255.0]}

# per icon: node, level now, tilt, tilt speed, pointed at 0..1, pointed at now, s to the next grain, s since the last one, the grains
var _wins_s := {"node": "Wins", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "on": false, "next": 8.0, "ago": 99.0, "gr": []}
var _lives_s := {"node": "Lives", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "on": false, "next": 2.0, "ago": 99.0, "gr": []}
var _ink := {} # icon -> its picture on the CPU (where a grain can rise)
var _rng := RandomNumberGenerator.new() # its own dice: never touches the game's
var _last_mouse := Vector2.INF

func _ready() -> void:
	_make_shade()
	_texts()

func _texts() -> void:
	if not is_inside_tree():
		return
	var t: Dictionary = TXT.get(lang, TXT.th)
	var rl := get_node_or_null("RoundLabel") as Label
	if rl: rl.text = t.round
	var rn := get_node_or_null("RoundNum") as Label
	if rn: rn.text = str(round_no)

# 339zzn: made here, not saved into the scene (shows in the editor too)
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

# set 339q (game port): jump straight to the current levels, no flow / splash (first draw of the screen, a new run)
func snap() -> void:
	for s in [_wins_s, _lives_s]:
		s.lv = -1.0; s.t = 0.0; s.v = 0.0

func splash(s: Dictionary, dir: float) -> void:
	s.v += 1.6 * dir

func _layout() -> void:
	var rl := get_node_or_null("RoundLabel") as Label
	var rn := get_node_or_null("RoundNum") as Label
	var d1 := get_node_or_null("Div1") as Control
	var d2 := get_node_or_null("Div2") as Control
	var wi := get_node_or_null("Wins") as TextureRect
	var li := get_node_or_null("Lives") as TextureRect
	if not (rl and rn and d1 and d2 and wi and li):
		return
	var yc := size.y / 2.0
	# round column: label over number, block centred on the middle line
	var sl := rl.get_minimum_size(); var sn := rn.get_minimum_size()
	var cw := maxf(sl.x, sn.x)
	var top := yc - (sl.y + text_gap + sn.y) / 2.0 + text_nudge_y
	rl.size = Vector2(cw, sl.y); rl.position = Vector2(left_pad, top)
	rn.size = Vector2(cw, sn.y) # 339zzn-3 (owner): the number stands on the bottom line of the trophy and the heart
	rn.position = Vector2(left_pad, yc + icon_h / 2.0 - rn.get_theme_font("font").get_ascent(rn.get_theme_font_size("font_size")) + num_nudge_y)
	var x := left_pad + _ink_w(rl, rn, cw) + gap
	var dh := icon_h + div_extra
	for pair in [[d1, wi], [d2, li]]:
		var d: Control = pair[0]; var ic: TextureRect = pair[1]
		d.size = Vector2(1, dh); d.position = Vector2(x, yc - dh / 2.0)
		x += 1.0 + gap + (lives_extra_gap if ic.name == "Lives" else 0.0)
		var t := ic.texture
		var w := icon_h * t.get_width() / t.get_height()
		var R := Vector2(w, icon_h) / (1.0 - 2.0 * icon_pad)
		ic.size = R; ic.position = Vector2(x - (R.x - w) / 2.0, yc - R.y / 2.0)
		x += w
		x += gap
	var bs := get_node_or_null("BoxShade") as Control # from past the screen's left edge to the heart, dividers' height
	if bs:
		var pad := SHADE.SIG * SHADE.REACH # the blur outside the box
		var x0: float = (get_global_transform().affine_inverse() * Vector2.ZERO).x - pad.x
		var bh := dh + 2.0 * SHADE.GROW.y
		var r := Rect2(x0, yc - bh / 2.0, li.position.x + li.size.x + shade_right - x0, bh).grow_individual(pad.x, pad.y, pad.x, pad.y)
		if not bs.position.is_equal_approx(r.position) or not bs.size.is_equal_approx(r.size):
			bs.position = r.position; bs.size = r.size
			(bs.material as ShaderMaterial).set_shader_parameter("px", r.size)

func _ink_w(rl: Label, rn: Label, cw: float) -> float:
	# widest text ink, centred in the column -> the column's right ink edge
	var f := rn.get_theme_font("font"); var fl := rl.get_theme_font("font")
	var wn := f.get_string_size(rn.text, HORIZONTAL_ALIGNMENT_LEFT, -1, rn.get_theme_font_size("font_size")).x
	var wl := fl.get_string_size(rl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, rl.get_theme_font_size("font_size")).x
	return cw / 2.0 + maxf(wn, wl) / 2.0 - text_ink_trim

var _calm: Array = [] # set 416b: hidden and all at rest = the values it rests at

func _process(dt: float) -> void:
	if not _calm.is_empty():
		if _calm == [wins, wins_max, lives, lives_max] and not is_visible_in_tree():
			_last_mouse = get_global_mouse_position()
			return
		_calm = []
	if auto_layout:
		_layout()
	var m := get_global_mouse_position()
	var dx := 0.0 if _last_mouse == Vector2.INF else m.x - _last_mouse.x
	_last_mouse = m
	var hover := ""
	for s in [_wins_s, _lives_s]:
		var n := get_node_or_null(s.node) as TextureRect
		if n == null or not (n.material is ShaderMaterial):
			continue
		var is_w: bool = s.node == "Wins"
		var maxv := wins_max if is_w else lives_max
		var val := wins if is_w else lives
		var target := clampf(float(val) / maxf(1.0, float(maxv)), 0.0, 1.0)
		if s.lv < 0.0 or Engine.is_editor_hint():
			s.lv = target
		else:
			s.lv = move_toward(s.lv, target, flow_speed * dt)
		var over: bool = not Engine.is_editor_hint() and n.is_visible_in_tree() and n.get_global_rect().has_point(m) \
			and not get_viewport().gui_is_dragging() # s339u4r5 B1 (owner): no tilt / tip while something is held
		if over:
			hover = s.node
			s.v += dx * drag_push
		# spring: tilt pulls back to flat
		s.v += (-stiffness * s.t - damping * s.v) * dt
		s.t = clampf(s.t + s.v * dt, -max_tilt, max_tilt)
		var mat := n.material as ShaderMaterial
		mat.set_shader_parameter("level", s.lv)
		mat.set_shader_parameter("tilt", -s.t)   # mouse right = water runs right = right side higher
		mat.set_shader_parameter("wave", idle_wave + absf(s.v) * wave_per_speed)
		if not Engine.is_editor_hint():
			s.f = move_toward(s.f, 1.0 if over else 0.0, dt / (fizz_in if over else fizz_out))
			var pr := _drawn(n)
			mat.set_shader_parameter("px_rect", Vector4(pr.position.x, pr.position.y, pr.size.x, pr.size.y)) # 339zzn-2: the grains sit on whole screen px
			_fizz(s, n, mat, over, pr, dt)
			var two: Array = TWO[s.node]
			mat.set_shader_parameter("two_y", two[0])
			mat.set_shader_parameter("two_side", two[1])
			mat.set_shader_parameter("two_diff", two[2])
			mat.set_shader_parameter("slosh", absf(s.v) * wave_per_speed)
	_tip(hover)
	if not Engine.is_editor_hint() and not is_visible_in_tree():
		for s in [_wins_s, _lives_s]:
			if s.f > 0.0 or absf(s.t) > 1.0e-4 or absf(s.v) > 1.0e-4: return
		if is_equal_approx(_wins_s.lv, clampf(float(wins) / maxf(1.0, float(wins_max)), 0.0, 1.0)) and is_equal_approx(_lives_s.lv, clampf(float(lives) / maxf(1.0, float(lives_max)), 0.0, 1.0)):
			_calm = [wins, wins_max, lives, lives_max]

# where Godot really paints a node, screen px: with "snap controls to pixels" every parent's place is rounded to whole units first,
# which get_global_transform() does not tell (the icons sit 1-2 px off it at 1920)
func _drawn(n: Control) -> Rect2:
	var t := Transform2D.IDENTITY
	var c: Node = n
	while c is CanvasItem:
		var l: Transform2D = c.get_transform()
		if c is Control and get_viewport().gui_snap_controls_to_pixels:
			l.origin = (l.origin + Vector2(0.5, 0.5)).floor()
		t = l * t
		if c.top_level:
			break
		c = c.get_parent()
	return get_viewport().get_final_transform() * n.get_canvas_transform() * t * Rect2(Vector2.ZERO, n.size)

# 339zzn-3: now and then one grain rises from the bottom of the icon to the water line. A grain only enters a cell when no other
# grain is in it or next to it (sides and corners); until then it waits, so it never blinks.
func _fizz(s: Dictionary, n: TextureRect, mat: ShaderMaterial, over: bool, pr: Rect2, dt: float) -> void:
	var ink := pr.size * (1.0 - 2.0 * icon_pad)
	var org := (pr.position - pr.position.floor()) + pr.size * icon_pad
	var cell := maxf(1.0, floorf(grain * ink.y + 0.5))
	s.ago += dt
	s.next -= dt
	if over != s.on:
		s.on = over
		s.next = 0.1 if over else fizz_every * _rng.randf_range(0.7, 1.3)
	if s.next <= 0.0:
		var other: Dictionary = _lives_s if s.node == "Wins" else _wins_s
		if not over and other.ago < fizz_apart:
			s.next = fizz_apart - other.ago
		else:
			var g := _new_grain(s, n, org, ink, cell)
			if g.is_empty():
				s.next = 0.2
			else:
				s.gr.append(g)
				s.ago = 0.0
				s.next = (fizz_every_point if over else fizz_every) * _rng.randf_range(0.7, 1.3)
	var speed := lerpf(1.0, fizz_fast, s.f)
	for g: Dictionary in s.gr.duplicate(): # oldest first
		var k: float = g.k + g.v * speed * dt / g.len
		var y: float = g.y0 - g.len * pow(k, 1.2)
		var x: float = g.x + 0.012 * sin(k * 16.0 * g.len + g.ph) - s.t * 0.6 * (g.y0 - y)
		if k >= 1.0 or y < _surface(s, x):
			s.gr.erase(g)
			continue
		var c := ((org + Vector2(x, y) * ink) / cell).floor()
		for to: Vector2 in [c, Vector2(g.c.x, c.y), Vector2(c.x, g.c.y)]:
			if _alone(s, g, to):
				if to.y == c.y: g.k = k
				g.c = to
				break
	var out := PackedVector2Array()
	for i in GRAINS:
		out.append(s.gr[i].c if i < s.gr.size() else NO_CELL)
	mat.set_shader_parameter("grains", out)
	mat.set_shader_parameter("cell", cell)

func _surface(s: Dictionary, x: float) -> float: # the water line at x, as in the shader without the ripple
	return 1.0 - s.lv + s.t * clampf(minf(s.lv, 1.0 - s.lv) * 6.0, 0.0, 1.0) * (x - 0.5)

func _alone(s: Dictionary, me: Dictionary, c: Vector2) -> bool:
	for o: Dictionary in s.gr:
		if not is_same(o, me) and maxf(absf(o.c.x - c.x), absf(o.c.y - c.y)) < 2.0:
			return false
	return true

func _new_grain(s: Dictionary, n: TextureRect, org: Vector2, ink: Vector2, cell: float) -> Dictionary:
	if s.gr.size() >= GRAINS or s.lv <= 0.0:
		return {}
	var runs: Array[Vector3] = [] # x, top, bottom of the coloured part in that column
	var longest := 0.0
	for i in 24:
		var x := _rng.randf_range(0.06, 0.94)
		var r := _column(s, n, x)
		runs.append(Vector3(x, r.x, r.y))
		longest = maxf(longest, r.y - r.x)
	for r in runs:
		var l := r.z - r.y
		if l < maxf(longest * 0.35, 3.0 * cell / ink.y):
			continue # too short a way up
		var g := {"x": r.x, "y0": r.z, "len": l, "k": 0.0, "v": _rng.randf_range(0.17, 0.27), "ph": _rng.randf() * TAU}
		g.c = ((org + Vector2(r.x, r.z) * ink) / cell).floor()
		if _alone(s, g, g.c):
			return g
	return {}

# the first unbroken piece of icon below the water line in column x: (top, bottom), icon heights
func _column(s: Dictionary, n: TextureRect, x: float) -> Vector2:
	if not _ink.has(s.node):
		var im := n.texture.get_image()
		if im != null and im.is_compressed():
			im.decompress()
		_ink[s.node] = im
	var pic: Image = _ink[s.node]
	var top := _surface(s, x)
	if pic == null or pic.is_empty(): # no picture (headless)
		return Vector2(top, 0.9)
	var h := pic.get_height()
	var px := clampi(int(x * pic.get_width()), 0, pic.get_width() - 1)
	var y := clampi(int(top * h), 0, h)
	while y < h and pic.get_pixel(px, y).a < 0.9: y += 1
	var a := y
	while y < h and pic.get_pixel(px, y).a >= 0.9: y += 1
	return Vector2(float(a) / h, float(y) / h)

func _tip(which: String) -> void:
	var tip := get_node_or_null("Tip") as Control
	if tip == null:
		return
	if which == "" or Engine.is_editor_hint():
		tip.visible = Engine.is_editor_hint() and tip.visible
		return
	var t: Dictionary = TXT.get(tip_lang, TXT.th) # 339zs (owner 339zc): silver plate, icon left
	if which == "Wins":
		tip.call("fill", T_TROPHY, "%s %d/%d" % [t.wins, wins, wins_max])
	else:
		tip.call("fill", T_HEART, "%s %d/%d" % [t.lives, lives, lives_max], [t.lost, t.back])
	var ir := (get_node(which) as Control).get_global_rect()
	var x := ir.get_center().x - tip.size.x / 2.0
	var hand := get_node_or_null("../BenchHand")
	var cards: Array = hand.call("cards") if hand != null and hand.has_method("cards") else []
	if not cards.is_empty(): # never over the first bench card
		x = minf(x, (cards[0] as Control).get_global_rect().position.x + CARD_INSET - TIP_GAP - tip.size.x)
	tip.call("place", Vector2(maxf(x, TIP_LEFT), ir.position.y - TIP_GAP - tip.size.y))
	tip.visible = true
