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

func splash(s: Dictionary, dir: float) -> void:
	s.v += 1.6 * dir

func _process(dt: float) -> void:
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
