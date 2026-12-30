extends Control
# Set 411b SAMPLE (owner 25 Dec: D1): the damage number of a hit, on the creature that was hit. Shown only, changes no result.
# 411zzo (owner 28 Dec): full strength from the first picture, starts 2 dots too big and shrinks to its size in 0.12 s, drifts up without a stop until it is gone.
# Size = how much of the target's life it took (battle_view.gd _num_size): dots of 3, 4 or 5 px. Burn = 2 px and no shrinking. Got back / buffs = 3 px.
# Digits = dmg_digits.gd (the game's own px_num digits). Every move is a whole dot, so the digits stay sharp.
# 411zzk, the owner's rule: damage = symbol + white digits · got back (heal, armor, revive) = coloured digits only · buff = symbol + digits in the colour of the stat.
# Place: the creature's own centre line, middle of its body (above the head they land on the HP bar of the lane behind); more hits at once stack upwards (3 at most).
const PXN := preload("res://scripts/ui/dmg_digits.gd")
const AFX := preload("res://scripts/ui/attack_fx.gd")
const BUF := preload("res://scripts/ui/afx_buf.gd") # 411zc: why = "+" and what it is
const MOST := 4
const T_POP := 0.12 # half of it 2 dots too big, half 1 dot too big: whole dots, a smooth scale would blur the digits
const DRIFT := 10.0 # small dots per second, the same for all: rows of a pile keep their distance
const START := -3.0 # small dots under the middle of the body, so that the readable part of the way is around the middle
const APART := 0.05 # numbers of one moment on one creature come one after the other
const T_OUT := 0.62
const T_END := 0.86
const SUMS := ["shock", "burn"] # 411v: several of one beat = one number. 411zzk: they stand on the body like a hit (r63c), what is taken = the next row on top; a row under the hit is cut by the stat tags
const ROW := 13.0 # dots from one number to the next: a symbol is 12 high + its shadow
const SYMS := {"hit": "atk", "reflect": "atk", "skill": "atk", "execute": "atk", "counter": "atk", "armorBreak": "atk", "downSkill": "atk", "link": "atk", "storm": "atk", "burn": "burn", "shock": "shock",
	"+atkUp": "atk", "+multiUp": "multi", "+burnHitUp": "burn", "+shockHitUp": "shock", "+armorHitUp": "armor", "+healHitUp": "heal", "+hpUp": "hp", "hpCut": "hpcut"} # not in here = no symbol
const WHITE := [Color8(222, 226, 232), Color8(255, 255, 255), Color8(140, 140, 140)] # middle, top 2 rows, bottom 2 rows
const TEAL := [Color8(70, 190, 150), Color8(150, 240, 205), Color8(30, 110, 90)] # more heal: the three tones of its cross

var stage: Node3D
var hold := false # shots: time moves only by seek()
var rate := 1.0
var live: Array = []

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func clear() -> void:
	for f in live: (f["n"] as Node).queue_free()
	live = []
	for f in foods: (f["n"] as Node).queue_free()
	foods = []

# 415z (owner): a hit survived by a food = that food's picture comes up over the creature
const FOOD_T := 0.8
var foods: Array = []
func food(group: String, id: Variant, tex: Texture2D) -> void:
	if tex == null or stage == null or stage.unit(group, id) == null: return
	var n := TextureRect.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.texture = tex
	add_child(n)
	foods.append({"n": n, "g": group, "id": id, "t": -0.10, "y": null}) # comes with the number (battle_view.gd LATER), after the slash
	if _due: # it looks where the numbers stand
		_due = false
		_step(0.0)
	_foods(0.0)

# set 416g (speed, same look): many numbers in one picture = their places are worked out once, after the last of them (battle_view.gd advance), before: after each
var later := false
var _due := false
func _placed() -> void:
	if later: _due = true
	else: _step(0.0)
func flush() -> void:
	later = false
	if _due:
		_due = false
		_step(0.0)

func _foods(dt: float) -> void:
	var one := get_viewport().get_final_transform().get_scale().x
	var tall := float(get_viewport().get_visible_rect().size.y) * one
	var inv := get_global_transform().affine_inverse()
	var keep := []
	for f in foods:
		f["t"] = float(f["t"]) + dt
		var v: Variant = stage.unit(f["g"], f["id"])
		var n: TextureRect = f["n"]
		if v == null or not is_instance_valid(v["spr"]) or float(f["t"]) >= FOOD_T:
			n.queue_free()
			continue
		keep.append(f)
		var dot := maxf(1.0, roundf(2.0 * tall / 1061.0)) / one
		n.size = n.texture.get_size() * dot
		var b: Rect2 = AFX.body(v["spr"])
		var p: Vector2 = inv * (stage.on_screen(v["home"] + Vector3.RIGHT * b.get_center().x + AFX._up() * b.end.y) as Vector2)
		var y := p.y - 6.0 * dot * (1.0 - pow(1.0 - clampf(float(f["t"]) / 0.18, 0.0, 1.0), 2.0))
		for o in live: # it stands on top of the numbers, never under one (415z-4)
			if o["g"] == f["g"] and o["id"] == f["id"]: y = minf(y, (o["n"] as Control).position.y - 2.0 * dot)
		f["y"] = y if f["y"] == null or float(f["t"]) <= 0.0 else minf(f["y"], maxf(y, float(f["y"]) - 400.0 * dt)) # a number that comes later pushes it up, no jump
		n.position = (Vector2(p.x - n.size.x * 0.5, float(f["y"]) - n.size.y) * one).round() / one
		n.modulate.a = 0.0 if float(f["t"]) < 0.0 else 1.0 - smoothstep(FOOD_T - 0.18, FOOD_T, f["t"])
	foods = keep

static func prepare() -> void: # set 416b: while the game loads: the symbols' width is read from their pictures once
	for w in SYMS: PXN._span(load("res://data/ui_icons/px12s_%s.png" % SYMS[w]))

func pop(group: String, id: Variant, text: String, why: String, k: int, wait: float = 0.0) -> void: # k = px per dot at 1061 px screen height, wait (411zzq) = s until it is seen
	if stage == null or stage.unit(group, id) == null:
		return
	var mine := live.filter(func(f): return f["g"] == group and f["id"] == id)
	var good := why.begins_with("+") # 411zc: at most MOST of each sort, a buff never pushes a damage number out
	var same := mine.filter(func(f): return str(f["why"]).begins_with("+") == good)
	if same.size() >= MOST:
		(same[0]["n"] as Node).queue_free()
		live.erase(same[0])
		mine.erase(same[0])
	var n: Control = PXN.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.text = ("+" + text) if good else text # 415z (owner E3): everything gained has a plus
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if SYMS.has(why): n.icon = load("res://data/ui_icons/px12s_%s.png" % SYMS[why])
	n.shade = 1
	var c: Array = WHITE if not good else TEAL
	if good and why != "+healHitUp":
		var m: Color = BUF.color(BUF.WHAT.get(why.substr(1), "heal"))
		c = [m, m.lerp(Color.WHITE, 0.30), Color(m.r * 0.55, m.g * 0.55, m.b * 0.55)]
	n.color = c[0]
	n.light = c[1]
	n.dark = c[2]
	add_child(n)
	var late := APART * mine.filter(func(f): return float(f["age"]) + float(f["wait"]) < APART).size()
	live.append({"n": n, "g": group, "id": id, "t": -late - wait, "wait": wait, "age": 0.0, "off": 0.0, "why": why, "k": k})
	grow(live[-1], k)
	live[-1]["age"] = -wait # it starts to climb when it is seen: the same place as without a wait
	_placed()

# 411zzo: its size (again when more damage of the same beat is added), then the lowest free place in the pile
func grow(f: Dictionary, k: int) -> void:
	f["k"] = k
	if k > 3: f["n"].dark = Color.WHITE.lerp(Color8(92, 170, 235), 0.55) # as before: the bigger ones have a light blue foot
	var pile := live.filter(func(o): return o != f and o["g"] == f["g"] and o["id"] == f["id"])
	pile.sort_custom(func(a, b): return _height(a) < _height(b))
	var at := 0.0
	for o in pile:
		var room := ROW * (float(o["k"]) + k) / 6.0 # half of both, in small dots
		if absf(_height(o) - at) < room - 0.01: at = _height(o) + room
	f["off"] = at - DRIFT * float(f["age"])

func _height(f: Dictionary) -> float: # small dots above the start
	return float(f["off"]) + DRIFT * float(f["age"])

# px of the screen per dot. A small screen: still one px between the sizes, never less than 2
func _dot_px(k: int, s: float) -> int:
	var small := maxi(2, roundi(3.0 * s))
	return clampi(roundi(k * s), 2, small) if k < 3 else maxi(roundi(k * s), small + k - 3)

# 411za: a white number that climbs: text i from i * gap on, it stays that much longer and hops at every step
func climb(f: Dictionary, steps: Array, gap: float) -> void:
	f["steps"] = steps
	f["gap"] = gap
	f["stay"] = gap * (steps.size() - 1)
	f["n"].text = steps[0]
	_placed()

# 411v: several shock (or burn) damages of one beat on one creature = one number, their sum. null = there is none to add to
func same_beat(id: Variant, why: String) -> Variant:
	for f in live:
		if f["id"] == id and f["why"] == why and (why in SUMS or why.begins_with("+")) and float(f["t"]) < 0.04: return f
	return null

func seek(dt: float) -> void:
	_step(dt)

func _process(delta: float) -> void:
	if not hold and not foods.is_empty(): _foods(delta * clampf(rate, 0.0, 2.0))
	if not hold and not live.is_empty():
		_step(delta * clampf(rate, 0.0, 2.0))

func _step(dt: float) -> void:
	var one := get_viewport().get_final_transform().get_scale().x # screen px per unit here
	var tall := float(get_viewport().get_visible_rect().size.y) * one
	var inv := get_global_transform().affine_inverse()
	var keep := []
	for f in live:
		f["t"] = float(f["t"]) + dt
		var v: Variant = stage.unit(f["g"], f["id"])
		var n: Control = f["n"]
		var stay: float = f.get("stay", 0.0)
		if v == null or float(f["t"]) - stay >= T_END or not is_instance_valid(v["spr"]):
			n.queue_free()
			continue
		keep.append(f)
		f["age"] = float(f["age"]) + dt
		var t: float = maxf(0.0, f["t"])
		var hop := 0.0
		var more := 0 if int(f["k"]) < 3 else (2 if t < T_POP * 0.5 else (1 if t < T_POP else 0)) # burn: no shrinking
		if stay > 0.0:
			var i := clampi(int(t / float(f["gap"]) + 0.001), 0, f["steps"].size() - 1)
			if n.text != f["steps"][i]: n.text = f["steps"][i]
			if i > 0 and t - i * float(f["gap"]) < 0.05: hop = 2.0
			t = maxf(minf(t, T_POP), t - stay)
		var s := tall / 1061.0
		var small := _dot_px(3, s) / one # dot of the small numbers: the way up and the rows are counted in it
		var dot := _dot_px(int(f["k"]) + more, s) / one
		if not is_equal_approx(n.dot, dot): n.dot = dot
		n.size = n.custom_minimum_size
		var b: Rect2 = AFX.body(v["spr"])
		var p: Vector2 = stage.on_screen((BUF.stands(v) if str(f["why"]).begins_with("+") or f["why"] == "reflect" else v["home"]) + Vector3.RIGHT * b.get_center().x + AFX._up() * b.get_center().y)
		var at := inv * p - Vector2(n.size.x * 0.5, n.size.y * 0.5 + (START + _height(f)) * small + hop * dot)
		n.position = (at * one).round() / one # whole px, so the digits stay sharp
		n.modulate.a = 0.0 if float(f["t"]) < 0.0 else 1.0 - smoothstep(T_OUT, T_END, t)
	live = keep
