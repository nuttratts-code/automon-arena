# set 415u: opening strikes by tribe step, small flare / bolt at every loss of life from burn / shock, the shadow goes with a shaking creature.
# usage: python -I u_build.py <game root>. On top of 415t; backup s339zzf/bak-415u-scripts
import sys
R = sys.argv[1] + "/scripts/ui/"
assert "s339zzf" in R, "only the sample"

def edit(name, pairs):
    s = open(R + name, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:90])
        s = s.replace(a, b)
    open(R + name, "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if crlf else s)

v = open(R + "battle_view.gd", encoding="utf-8", newline="").read().replace("\r\n", "\n")
a = v.index("# 415p (owner B1 C1): burn / shock put on without an attack of its own.")
b = v.index("# 411zzq (owner D1): target -> size of the slash")
OLD = v[a:b]
NEW = '''# 415p, 415u (owner F1 G2 H2): burn / shock put on without an attack of its own = the full strike of the form (the small one means "loses life" now).
# The tribe effect at the start: its step 2 / 4 / 6 = form 1 / 2 / 3, it comes up at every foe, nobody casts it. When hit, when it falls: the creature's own form.
# Starts when it happens, so it is seen after the hit that caused it. Returns s until it lands
var _small_t := {}
func _small_put(e: Dictionary) -> float:
	if fast or speed >= 8.0 or stage == null or afx == null or not is_instance_valid(afx) or units[int(e["to"])]["down"]: return 0.0
	var kind: String = "fire" if e["k"] == "burn" else "bolt"
	var from: Variant = e.get("from")
	var t := float(e["t"])
	var lv := 1
	var all := from == null # nobody's, or a fall: every foe gets the same picture, the limit of big ones does not count
	if from == null: lv = _tribe_form(1 - int(units[int(e["to"])]["side"]), kind)
	else:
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
		all = when == "selfDown"
		if units.has(int(from)): lv = clampi(int(units[int(from)]["level"]), 1, 3)
	var key := "%s %s>%d" % [kind, from, int(e["to"])]
	if not _small_t.has(key) or absf(float(_small_t[key]) - t) > 1.0: afx.put_on("battle", from, int(e["to"]), kind, lv, all) # several of one moment = one
	_small_t[key] = t
	return AFX.lead(lv, kind)

func _tribe_form(side: int, kind: String) -> int:
	for e in events:
		if e["k"] != "start": continue
		var g: Dictionary = (e["tribes"] as Array)[side]
		for name_ in g:
			if AFX_KIND.get(name_) == kind: return clampi(roundi(float(g[name_]) / 2.0), 1, 3)
	return 1

# 415u (owner C1): life lost to burn or shock = a small flare / a small bolt, on time with its number. All of one moment on one creature = one
var _hurt_t := {}
func _small_hurt(e: Dictionary) -> void:
	if e["k"] != "dmg" or str(e.get("why")) not in ["burn", "shock"] or float(e["amount"]) - float(e.get("absorbed", 0.0)) <= 0.0: return
	var id := int(e["to"])
	if not units.has(id) or units[id]["down"]: return
	var key := "%s %d" % [e["why"], id]
	if _hurt_t.has(key) and absf(float(_hurt_t[key]) - float(e["t"])) <= 1.0: return
	_hurt_t[key] = float(e["t"])
	afx.small("battle", id, "fire" if e["why"] == "burn" else "bolt")

'''
edit("battle_view.gd", [
    (OLD, NEW),
    ("	_small_t = {}\n", "	_small_t = {}\n	_hurt_t = {}\n"),
    ("		if _other_dmg(e): # 415p (owner D1)\n", "		_small_hurt(e)\n		if _other_dmg(e): # 415p (owner D1)\n"),
])

f = open(R + "attack_fx.gd", encoding="utf-8", newline="").read().replace("\r\n", "\n")
a = f.index("# 415p (owner B1 C1): a small moment, weaker than any strike")
b = f.index("func _set_out(f: Dictionary")
edit("attack_fx.gd", [
    (f[a:b], '''# 415p, 415u: a small moment, weaker than any strike = life lost to burn / shock: half the burst, no ball, nobody leans.
# Lightning comes down from right above it, fire just flares up; it hits LEAD s after this call, like a strike
const SMALL := 0.5
func small(group: String, to_id: Variant, kind: String) -> void:
	var had := live.size()
	hit(group, null, to_id, 1, false, kind, LEAD)
	if live.size() == had: return
	live[-1]["k"] = SMALL
	live[-1]["drop"] = true
	live[-1]["src"] = null

# 415u (owner H2 G2): burn / shock put on without an attack, the full strike of the form. from_id null = it comes up at the target
func put_on(group: String, from_id: Variant, to_id: Variant, kind: String, lv: int, all: bool) -> void:
	var had := live.size()
	hit(group, from_id, to_id, lv, false, kind, -1.0, all)
	if live.size() > had and from_id == null and int(live[-1]["lv"]) == 1: live[-1]["drop"] = true

'''),
    ('kind: String = "bolt", ahead: float = -1.0) -> void:', 'kind: String = "bolt", ahead: float = -1.0, all: bool = false) -> void:'),
    ("		if n >= MAX_BIG: lv = 1\n", "		if n >= MAX_BIG and not all: lv = 1 # all (415u): a whole team gets the same\n"),
    ("(v[\"spr\"] as Sprite3D).offset = _rest(v[\"spr\"])\n\nstatic func _jerk_at", "\n			(v[\"spr\"] as Sprite3D).offset = _rest(v[\"spr\"])\n			stage._follow(v)\n\nstatic func _jerk_at"),
    ("(v[\"spr\"] as Sprite3D).offset.x += roundf(float(j[\"px\"]) * _jerk_at(j))", "\n			(v[\"spr\"] as Sprite3D).offset.x += roundf(float(j[\"px\"]) * _jerk_at(j))\n			stage._follow(v) # 415u (owner): its shadow goes with it, in the same picture"),
])
edit("afx_fall.gd", [
    ("static func add(fx: Node3D,", """# 415u (owner): a fall shakes the shadow too. set_down hides the real one at once (bar and marks hang on its node), so a copy shakes with the body and fades out
static func _shade(fx: Node3D, v: Dictionary) -> Variant:
	var c: Variant = v.get("cast")
	if c == null or not is_instance_valid(c) or not (c.material_override is ShaderMaterial) or not (v["spr"] as Sprite3D).visible: return null
	var m := MeshInstance3D.new()
	m.mesh = c.mesh
	m.material_override = (c.material_override as ShaderMaterial).duplicate()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 8.0
	fx.stage.add_child(m)
	m.position = (v["shadow"] as Node3D).position + (c.get_meta("rest")[0] as Vector3)
	return m

static func add(fx: Node3D,"""),
    ("fx.falls.append({\"g\": group,", "fx.falls.append({\"shade\": _shade(fx, v), \"g\": group,"),
    ("static func _off(fx: Node3D, f: Dictionary) -> void:\n", "static func _off(fx: Node3D, f: Dictionary) -> void:\n	if f.get(\"shade\") != null and is_instance_valid(f[\"shade\"]): f[\"shade\"].queue_free()\n	f[\"shade\"] = null\n"),
    ("maxf(0.0, 1.0 - h / LAST)), 0.0)", """maxf(0.0, 1.0 - h / LAST)), 0.0)
		if f.get("shade") != null and is_instance_valid(f["shade"]):
			if not f.has("sh0"): f["sh0"] = [f["shade"].position, float(f["shade"].material_override.get_shader_parameter("strength"))]
			f["shade"].position = (f["sh0"][0] as Vector3) + Vector3.RIGHT * (s.offset - fx._rest(s)).x * s.pixel_size
			f["shade"].material_override.set_shader_parameter("strength", float(f["sh0"][1]) * (1.0 - smoothstep(TO, LAST, h)))"""),
])
edit("stage3d.gd", [
    ("	var d: Vector3 = s.position - v[\"home\"]\n	var feet_row", "	var d: Vector3 = s.position - v[\"home\"] + Vector3.RIGHT * (s.offset - (s.get_meta(\"off411\", s.offset) as Vector2)).x * s.pixel_size # 415u (owner): a shake moves the shadow too\n	var feet_row"),
])
print("ok")
