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
@export var text_ink_trim := 2.0   # font side bearing: measured text ink ends 2 units before the string box
@export var band_pad := 12.66      # 339zn Q1 band: 16 px over/under the dividers + 12 px soft edge (1920 px) = 28 px
@export var band_fade := 14.93     # 339zn Q1 band: heart rect end -> fades to 0 (bench gap 10.86 + card art inset 9 px@1920)
@export_group("Water")
@export var flow_speed := 0.6      # share of the icon height per second toward the new level (E1)
@export var stiffness := 60.0      # slosh spring
@export var damping := 3.2
@export var drag_push := 0.05      # tilt speed added per scene unit of mouse move while pointing
@export var max_tilt := 0.45
@export var idle_wave := 0.004     # tiny ripple so the water looks alive (0 = flat when still)
@export var wave_per_speed := 0.012

const TXT := {"th": {"round": "รอบ", "wins": "ชนะ", "lives": "ชีวิต"},
	"en": {"round": "ROUND", "wins": "Wins", "lives": "Lives"}}

# per icon: [node, level now, tilt, tilt speed]
var _wins_s := {"node": "Wins", "lv": -1.0, "t": 0.0, "v": 0.0}
var _lives_s := {"node": "Lives", "lv": -1.0, "t": 0.0, "v": 0.0}
var _last_mouse := Vector2.INF

func _ready() -> void:
	_texts()

func _texts() -> void:
	if not is_inside_tree():
		return
	var t: Dictionary = TXT.get(lang, TXT.th)
	var rl := get_node_or_null("RoundLabel") as Label
	if rl: rl.text = t.round
	var rn := get_node_or_null("RoundNum") as Label
	if rn: rn.text = str(round_no)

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
	rn.size = Vector2(cw, sn.y); rn.position = Vector2(left_pad, top + sl.y + text_gap)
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
		x += w + gap
	var bd := get_node_or_null("Q1Band") as Control # 339zn Q1: screen left edge -> heart rect end + band_fade, centred on the dividers
	if bd:
		var x0: float = (get_global_transform().affine_inverse() * Vector2.ZERO).x
		var bh := dh + 2.0 * band_pad
		var r := Rect2(x0, yc - bh / 2.0, li.position.x + li.size.x + band_fade - x0, bh)
		if not bd.position.is_equal_approx(r.position) or not bd.size.is_equal_approx(r.size):
			bd.position = r.position; bd.size = r.size

func _ink_w(rl: Label, rn: Label, cw: float) -> float:
	# widest text ink, centred in the column -> the column's right ink edge
	var f := rn.get_theme_font("font"); var fl := rl.get_theme_font("font")
	var wn := f.get_string_size(rn.text, HORIZONTAL_ALIGNMENT_LEFT, -1, rn.get_theme_font_size("font_size")).x
	var wl := fl.get_string_size(rl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, rl.get_theme_font_size("font_size")).x
	return cw / 2.0 + maxf(wn, wl) / 2.0 - text_ink_trim

func _process(dt: float) -> void:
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
		var over: bool = not Engine.is_editor_hint() and n.is_visible_in_tree() and n.get_global_rect().has_point(m)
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
	_tip(hover)

func _tip(which: String) -> void:
	var tip := get_node_or_null("Tip") as Control
	if tip == null:
		return
	if which == "" or Engine.is_editor_hint():
		tip.visible = Engine.is_editor_hint() and tip.visible
		return
	var t: Dictionary = TXT.get(lang, TXT.th)
	var lbl := tip.get_node_or_null("TipText") as Label
	if lbl:
		lbl.text = "%s %d/%d" % [t.wins, wins, wins_max] if which == "Wins" else "%s %d/%d" % [t.lives, lives, lives_max]
	tip.reset_size()
	var icon := get_node(which) as Control
	tip.position = Vector2(icon.position.x + icon.size.x / 2.0 - tip.size.x / 2.0, icon.position.y - tip.size.y - 2.0)
	tip.visible = true
