extends Control
# Set 411b SAMPLE (owner 25 Dec: D1): the damage number of a hit, on the creature that was hit. Shown only, changes no result.
# Timing measured on the look reference: it comes up right after the flash, stands still 0.17 s after the hit, then fades.
# Digits = dmg_digits.gd (the game's own px_num digits). Every move is a whole dot, so the digits stay sharp.
# 411zzk, the owner's rule: damage = symbol + white digits · got back (heal, armor, revive) = coloured digits only · buff = symbol + digits in the colour of the stat.
# Place: the creature's own centre line, middle of its body (above the head they land on the HP bar of the lane behind); more hits at once stack upwards (3 at most).
const PXN := preload("res://scripts/ui/dmg_digits.gd")
const AFX := preload("res://scripts/ui/attack_fx.gd")
const BUF := preload("res://scripts/ui/afx_buf.gd") # 411zc: why = "+" and what it is
const MOST := 4
const T_IN := 0.10
const T_REST := 0.17
const T_OUT := 0.62
const T_END := 0.86
const SUMS := ["shock", "burn"] # 411v: several of one beat = one number. 411zzk: they stand on the body like a hit (r63c), what is taken = the next row on top; a row under the hit is cut by the stat tags
const ROW := 13.0 # dots from one number to the next: a symbol is 12 high + its shadow
const SYMS := {"hit": "atk", "reflect": "atk", "burn": "burn", "shock": "shock",
	"+atkUp": "atk", "+multiUp": "multi", "+burnHitUp": "burn", "+shockHitUp": "shock", "+armorHitUp": "armor", "+healHitUp": "heal", "+hpUp": "hp"} # not in here = no symbol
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

func pop(group: String, id: Variant, text: String, why: String, big: bool) -> void:
	if stage == null or stage.unit(group, id) == null:
		return
	var mine := live.filter(func(f): return f["g"] == group and f["id"] == id)
	var good := why.begins_with("+") # 411zc: at most MOST of each sort, a buff never pushes a damage number out
	var same := mine.filter(func(f): return str(f["why"]).begins_with("+") == good)
	if same.size() >= MOST:
		(same[0]["n"] as Node).queue_free()
		live.erase(same[0])
		mine.erase(same[0])
	var used := mine.map(func(f): return f["slot"])
	var slot := 0
	while slot in used: slot += 1
	if big and not used.is_empty(): slot = maxi(slot, int(used.max()) + 1) # never squeezed in between small ones
	var n: Control = PXN.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.text = text
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if SYMS.has(why): n.icon = load("res://data/ui_icons/px12s_%s.png" % SYMS[why])
	n.shade = 1
	var c: Array = WHITE if not good else TEAL
	if good and why != "+healHitUp":
		var m: Color = BUF.color(BUF.WHAT.get(why.substr(1), "heal"))
		c = [m, m.lerp(Color.WHITE, 0.30), Color(m.r * 0.55, m.g * 0.55, m.b * 0.55)]
	n.color = c[0]
	n.light = c[1]
	n.dark = Color.WHITE.lerp(Color8(92, 170, 235), 0.55) if big else c[2]
	n.modulate.a = 0.0
	add_child(n)
	live.append({"n": n, "g": group, "id": id, "t": -0.05 * maxi(slot, 0), "slot": slot, "why": why, "base": 0.0, "px": 4 if big else 3})
	for f in mine: # big numbers under it (and itself, when big) take half a big row more on each side
		if f["px"] == 4 and int(f["slot"]) < slot: live[-1]["base"] += 1.0 if int(f["slot"]) == 0 else 2.0
	if big and slot > 0: live[-1]["base"] += 1.0
	_step(0.0)

# 411za: a white number that climbs: text i from i * gap on, it stays that much longer and hops at every step
func climb(f: Dictionary, steps: Array, gap: float) -> void:
	f["steps"] = steps
	f["gap"] = gap
	f["stay"] = gap * (steps.size() - 1)
	f["n"].text = steps[0]
	_step(0.0)

# 411v: several shock (or burn) damages of one beat on one creature = one number, their sum. null = there is none to add to
func same_beat(id: Variant, why: String) -> Variant:
	for f in live:
		if f["id"] == id and f["why"] == why and (why in SUMS or why.begins_with("+")) and float(f["t"]) < 0.04: return f
	return null

func seek(dt: float) -> void:
	_step(dt)

func _process(delta: float) -> void:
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
		var t: float = maxf(0.0, f["t"])
		var hop := 0.0
		if stay > 0.0:
			var i := clampi(int(t / float(f["gap"]) + 0.001), 0, f["steps"].size() - 1)
			if n.text != f["steps"][i]: n.text = f["steps"][i]
			if i > 0 and t - i * float(f["gap"]) < 0.05: hop = 2.0
			if t > T_REST: t = maxf(T_REST, t - stay)
		var small := maxf(1.0, roundf(3.0 * tall / 1061.0)) / one # dot of the small numbers: all rows of a pile are counted in it
		var large := maxf(1.0, roundf(4.0 * tall / 1061.0)) / one
		var dot := large if f["px"] == 4 else small
		if not is_equal_approx(n.dot, dot): n.dot = dot
		n.size = n.custom_minimum_size
		var b: Rect2 = AFX.body(v["spr"])
		var p: Vector2 = stage.on_screen((BUF.stands(v) if str(f["why"]).begins_with("+") or f["why"] == "reflect" else v["home"]) + Vector3.RIGHT * b.get_center().x + AFX._up() * b.get_center().y)
		# rises 5 dots, 2 dots too far, back, stands; drifts up while it fades
		var up := lerpf(-5.0, 2.0, t / T_IN) if t < T_IN else (lerpf(2.0, 0.0, (t - T_IN) / (T_REST - T_IN)) if t < T_REST else (0.0 if t < T_OUT else 4.0 * (t - T_OUT) / (T_END - T_OUT)))
		var at := inv * p - Vector2(n.size.x * 0.5, n.size.y * 0.5 + (roundf(up) + hop) * dot + ROW * (small * float(f["slot"]) + (large - small) * 0.5 * float(f["base"])))
		n.position = (at * one).round() / one
		n.modulate.a = 0.0 if float(f["t"]) < 0.0 else minf(smoothstep(0.0, T_IN, t), 1.0 - smoothstep(T_OUT, T_END, t))
	live = keep
