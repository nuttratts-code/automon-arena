# set 415p (owner 28 Dec: A1 B1 C1 D1): the skill effects that never showed on the field.
# A1 = burn / shock put on one its attack did not hit: the strike of form 1, as for the others an attack hits.
# B1 = put on without an attack of its own (when hit): a half-size ball from the one that was hit to the attacker, it leaves at the hit.
# C1 = put on when it falls: a small bolt from above on every foe at once.
# D1 = every other damage (skill, instant fall by a foe, counter, armour break, when it falls, shared, boss bar): white slash + sword + white number.
#      Falls by itself (nobody did it) = only the moment of falling.
# usage: python -I p_build.py <game root>   (on top of 415o; backup: automon-scratch/s339zzf/bak-415p-scripts)
import os
import sys

UI = os.path.join(sys.argv[1], "scripts", "ui")


def patch(name, pairs):
    p = os.path.join(UI, name)
    t = open(p, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in t else "\n"
    for a, b in pairs:
        a, b = a.replace("\n", nl), b.replace("\n", nl)
        assert t.count(a) == 1, (name, t.count(a), a[:90])
        t = t.replace(a, b)
    open(p, "w", encoding="utf-8", newline="").write(t)


patch("battle_view.gd", [
    ('''	_climbed = {}
	clock = 0.0
''', '''	_climbed = {}
	_small_t = {}
	clock = 0.0
'''),
    # D1: numbers
    ('''					if why in ["hit", "shock", "burn", "reflect"] and amount > 0.0:
						if why in ["hit", "reflect"] and e.get("from") != null: _num_hit(e)
''', '''					if (why in ["hit", "shock", "burn", "reflect"] or _other_dmg(e)) and amount > 0.0: # 415p (owner D1): every damage has its number
						if why not in ["shock", "burn"] and e.get("from") != null: _num_hit(e)
'''),
    # B1 C1: what is put on without an attack of its own
    ('''				_mark_jump(v, k, before)
''', '''				_mark_jump(v, k, before, _small_put(e))
'''),
    ('''func _mark_jump(v: Dictionary, kind: String, before: float) -> void:
''', '''func _mark_jump(v: Dictionary, kind: String, before: float, later: float = 0.0) -> void: # later (415p): the small ball is still on its way
'''),
    ('''	if speed < 8.0: q["wait"] = MARK_WAIT
''', '''	if speed < 8.0: q["wait"] = MARK_WAIT + later
'''),
    # D1: slashes, A1: the ones that were not hit
    ('''		if e["k"] != "set" or e.get("target") == null:
			continue
		var a: Variant = units.get(int(e["who"]))
''', '''		if _other_dmg(e): # 415p (owner D1)
			var wk := "%s %d>%d@%d" % [e["why"], int(e["from"]), int(e["to"]), int(e["t"])]
			if not back.has(wk): back[wk] = [int(e["from"]), int(e["to"]), 0, _hit_steps(_fx_i - 1, int(e["from"]), str(e["why"]))]
			back[wk][2] += 1
		if e["k"] != "set" or e.get("target") == null:
			continue
		var a: Variant = units.get(int(e["who"]))
'''),
    ('''		also.erase(int(e["target"]))
''', '''		for o in puts: # 415p (owner A1): back row, lane … = not hit by it, the same strike as the others
			if o != int(e["target"]) and not also.has(o) and _put_when(e["who"], puts[o]) not in ["hitTaken", "selfDown"]: afx.hit("battle", int(e["who"]), o, 1, false, puts[o])
		also.erase(int(e["target"]))
'''),
    ('''# 411zzq (owner D1): target -> size of the slash''', '''# 415p (owner D1): a damage that is no hit, shock, burn or reflect, and somebody did it
func _other_dmg(e: Dictionary) -> bool:
	return e["k"] == "dmg" and str(e.get("why")) not in ["hit", "shock", "burn", "reflect"] and e.get("from") != null and float(e["amount"]) > 0.0

# 415p: when does this creature's own skill put burn / shock on ("" = no such skill: a boss rule, a food)
const PUT_DO := {"fire": ["burn", "burnOf", "burnPctArmor", "spreadBurn"], "bolt": ["shock", "shockOf", "moveShock"]}
func _put_when(who: Variant, kind: String) -> String:
	var a: Variant = units.get(int(who))
	if a == null or a["boss"]: return ""
	for s in _char_of(a).get("skills", []):
		if str(s.get("do")) in PUT_DO[kind]: return str(s.get("when"))
	return ""

# 415p (owner B1 C1): burn / shock put on without an attack of its own. Starts when it happens, so it is seen after the hit that caused it. Returns s until it lands
var _small_t := {}
func _small_put(e: Dictionary) -> float:
	if fast or speed >= 8.0 or stage == null or afx == null or not is_instance_valid(afx) or units[int(e["to"])]["down"]: return 0.0
	var kind: String = "fire" if e["k"] == "burn" else "bolt"
	var from: Variant = e.get("from")
	var t := float(e["t"])
	var drop: bool = from == null
	if not drop:
		var when := _put_when(from, kind)
		var own := false
		var j := clampi(idx, 0, events.size() - 1)
		while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
		while j < events.size() and float(events[j]["t"]) <= t + 1.0: # the same beat as _fx_beat
			var x: Dictionary = events[j]
			j += 1
			if x["k"] == "set" and x.get("target") != null and int(x["who"]) == int(from):
				own = true
				if int(x["target"]) == int(e["to"]): return 0.0
			if x["k"] == "dmg" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(from) and int(x["to"]) == int(e["to"]): return 0.0
		if own and when not in ["hitTaken", "selfDown"]: return 0.0 # A1 has drawn it
		drop = when == "selfDown"
	var key := "%s %s>%d" % [kind, from, int(e["to"])]
	var ahead: float = AFX.small_lead(kind, drop)
	if not _small_t.has(key) or absf(float(_small_t[key]) - t) > 1.0: afx.small("battle", from, int(e["to"]), kind, drop) # several of one moment = one
	_small_t[key] = t
	return ahead

# 411zzq (owner D1): target -> size of the slash'''),
])

patch("attack_fx.gd", [
    ('''func _set_out(f: Dictionary, v: Dictionary, b: Rect2) -> void:
''', '''# 415p (owner B1 C1): a small moment, weaker than any strike: half the ball, half the burst, nobody leans forward.
# drop = no ball on its way: lightning comes down from right above it, fire just flares up
const SMALL := 0.5
static func small_lead(kind: String, drop: bool) -> float: return (0.10 if kind == "bolt" else 0.0) if drop else 0.26
func small(group: String, from_id: Variant, to_id: Variant, kind: String, drop: bool) -> void:
	var had := live.size()
	hit(group, from_id, to_id, 1, false, kind, small_lead(kind, drop))
	if live.size() == had: return
	live[-1]["k"] = SMALL
	live[-1]["drop"] = drop
	if drop: live[-1]["src"] = null

func _set_out(f: Dictionary, v: Dictionary, b: Rect2) -> void:
'''),
    ('''		else: BOLT.shot(self, f, v, h) # 411zzb: the ball of form 1
''', '''		elif f.get("drop", false): BOLT.drop(self, f, v, h) # 415p
		else: BOLT.shot(self, f, v, h) # 411zzb: the ball of form 1
'''),
    ('''	for i in [14, 44, 84][lv - 1]:
''', '''	for i in int([14, 44, 84][lv - 1] * float(f.get("k", 1.0))):
'''),
    ('''			t[0] = maxf(t[0], 1.0 - smoothstep(0.05, 0.13 if big else 0.08, h))
''', '''			t[0] = maxf(t[0], (1.0 - smoothstep(0.05, 0.13 if big else 0.08, h)) * float(f.get("k", 1.0)))
'''),
    ('''t[1] = maxf(t[1], [0.5, 0.75, 1.0][f["lv"] - 1] * (1.0''', '''t[1] = maxf(t[1], float(f.get("k", 1.0)) * [0.5, 0.75, 1.0][f["lv"] - 1] * (1.0'''),
])

patch("afx_bolt.gd", [
    ('''	return clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.225, 0.30, 0.52)
''', '''	return clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.225, 0.30, 0.52) * float(f.get("k", 1.0)) # k (415p) = a small moment
'''),
    ('''		ball(fx, false, at, r * (0.25 + 0.75 * k), int(f["seed"]), h, minf(1.0, k * 1.6))
''', '''		if f.has("k"): _spark(fx, f, at, r, h)
		else: ball(fx, false, at, r * (0.25 + 0.75 * k), int(f["seed"]), h, minf(1.0, k * 1.6))
'''),
    ('''		if h < 0.0 and Vector2(to.x''', '''		if not f.has("k") and h < 0.0 and Vector2(to.x'''),
    ('''static func shot(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
''', '''# 415p: the head of a small shot. The ball of form 1 is dark in the middle: at half its size it reads as a hole. So: bright squares close together, they flicker
static func _spark(fx: Node3D, f: Dictionary, at: Vector3, r: float, h: float) -> void:
	var sp: Array = fx.LOOKS[fx.look]["spark"]
	var px := minf(float(f["px"]), 0.05)
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 900 + int((h + 2.0) / 0.034) * 131
	fx._disc(1, at, r * 2.2, Color(sp[1].r, sp[1].g, sp[1].b, 0.55))
	for i in 22:
		var q := sqrt(g.randf())
		var o := Vector2.from_angle(g.randf_range(0.0, TAU)) * q * r * 0.95
		_grain(fx, at + Vector3.RIGHT * o.x + fx._up() * o.y, [2, 3, 3, 4][g.randi_range(0, 3)], px, sp[0] if q < 0.62 else (sp[2] if i % 5 == 0 else sp[1]))

static func shot(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
'''),
    ('''	var many := clampi(int(a.distance_to(b) * 46.0), 130, 300)
''', '''	var many := int(clampi(int(a.distance_to(b) * 46.0), 130, 300) * float(f.get("k", 1.0)))
'''),
    ('''	var far := clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.85, 0.85, 1.9)
''', '''	var k: float = f.get("k", 1.0)
	var far := clampf(maxf(float(f["tall"]), float(f["wide"])) * 0.85, 0.85, 1.9) * k
'''),
    ('''	for i in 96:
		var d := Vector2.from_angle((float(i) + g.randf()) / 96.0 * TAU)
''', '''	var many := int(96 * k)
	for i in many:
		var d := Vector2.from_angle((float(i) + g.randf()) / many * TAU)
'''),
    ('''	fx._disc(1, o, 0.95 * (0.7 + 0.3 * fl), Color(c.r, c.g, c.b, minf(1.0, fl * 1.2)))
	fx._flat("b1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 1.4, Color(c.r, c.g, c.b, 0.55 * exp(-h * 9.0)))
''', '''	fx._disc(1, o, 0.95 * k * (0.7 + 0.3 * fl), Color(c.r, c.g, c.b, minf(1.0, fl * 1.2)))
	fx._flat("b1", (f["feet"] as Vector3) + Vector3(0, 0.05, 0), 1.4 * (0.4 + 0.6 * k), Color(c.r, c.g, c.b, 0.55 * k * exp(-h * 9.0)))

# 415p (owner C1): one short thin bolt from right above the creature to its middle, pixel twigs, gone in 0.2 s
static func drop(fx: Node3D, f: Dictionary, v: Dictionary, h: float) -> void:
	if h < -0.10 or h > 0.24: return
	var m := _mid(fx, f, v)
	var px := minf(float(f["px"]), 0.05)
	var g := RandomNumberGenerator.new()
	g.seed = int(f["seed"]) + 40
	var top: Vector3 = m + Vector3.RIGHT * g.randf_range(-0.30, 0.30) + fx._up() * (float(f["tall"]) * 0.5 + 0.9)
	var pts := _lay(fx, _rough(g, 0.10, 4), top, m)
	if h < 0.0:
		pts = _cut(pts, 0.0, pow(1.0 + h / 0.10, 0.8))
		if pts.size() < 2: return
	var w := 0.026 if h < 0.0 else (0.050 if h < 0.05 else lerpf(0.038, 0.018, minf(1.0, (h - 0.05) / 0.15)))
	var ws := []
	for i in pts.size(): ws.append(w * g.randf_range(0.85, 1.15) * (minf(1.0, float(pts.size() - 1 - i) / 3.0) if h < 0.0 else 1.0))
	if h < 0.0: _line(fx, false, pts, ws)
	else: _thin(fx, false, pts, ws, maxf(0.0, (h - 0.05) / 0.19), g, px)
'''),
])

patch("afx_swirl.gd", [
    ('''* 0.62, 0.72, 1.25) * BALL[int(f["lv"]) - 1]
static func _heart(f: Dictionary) -> float: return maxf(float(f["tall"]) * 0.52, _ball(f) * 0.88)
''', '''* 0.62, 0.72, 1.25) * BALL[int(f["lv"]) - 1] * float(f.get("k", 1.0)) # k (415p) = a small moment
static func _heart(f: Dictionary) -> float: return maxf(float(f["tall"]) * 0.52, _ball(f) * 0.88)
'''),
    ('''	fx._flat("u1", feet, 3.4 * BURST[lv - 1], Color(1.0, 0.42, 0.08, clampf((0.30 if lv == 1 else 0.34) * warm, 0.0, 1.0)))
	var at := Vector3.ZERO
''', '''	var kk: float = f.get("k", 1.0)
	fx._flat("u1", feet, 3.4 * BURST[lv - 1] * (0.4 + 0.6 * kk), Color(1.0, 0.42, 0.08, clampf((0.30 if lv == 1 else 0.34) * warm * kk, 0.0, 1.0)))
	var at := Vector3.ZERO
	if f.get("drop", false):
		if h >= 0.0: V8._part(fx, f, "fire9", [hw, foot], at, 1.0 - smoothstep(last - 0.05, last, h), h, _make.bind(fx, f, foot, hw))
		return
'''),
    ('''fx._flat("u1", feet + Vector3(at.x, 0.0, at.z), 1.5, Color(1.0, 0.42, 0.08, 0.16 * ''', '''fx._flat("u1", feet + Vector3(at.x, 0.0, at.z), 1.5, Color(1.0, 0.42, 0.08, 0.16 * kk * '''),
    ('''	var many := 90 if lv == 1 else 110
''', '''	var many := int((90 if lv == 1 else 110) * float(f.get("k", 1.0)))
'''),
    ('''	var bz: float = BURST[lv - 1]
''', '''	var k415: float = f.get("k", 1.0)
	var bz: float = BURST[lv - 1] * k415
'''),
    ('''	var rays: int = [7, 11, 14][lv - 1]
''', '''	var rays := int([7, 11, 14][lv - 1] * k415)
'''),
    ('''	for i in [80, 150, 220][lv - 1]:
''', '''	for i in int([80, 150, 220][lv - 1] * k415):
'''),
])

patch("dmg_num.gd", [
    ('''const SYMS := {"hit": "atk", "reflect": "atk",''', '''const SYMS := {"hit": "atk", "reflect": "atk", "skill": "atk", "execute": "atk", "counter": "atk", "armorBreak": "atk", "downSkill": "atk", "link": "atk", "storm": "atk",'''),
])
print("built")
