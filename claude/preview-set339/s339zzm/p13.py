# set 339zzm: bench opens a gap + insert where it points · light line round every copy that will merge. Sample D:/GitHub/automon-scratch/s339zzf/g
#   python p13.py <game root>     each file is patched from its *.bak-s339zzm copy, so a second run gives the same result
import os, shutil, sys
ROOT = sys.argv[1].rstrip('/\\') + '/'
P = {}
def patch(f, *pairs): P[f] = pairs
NEW = {}

# ---------- the rule: insert ----------
patch('scripts/shop.gd', ('''static func merge(st: Dictionary, src_refs: Array,''', '''# set 339zzm SAMPLE (owner A1 D1, 24 Dec): the held card goes BETWEEN the bench cards. k = how many other cards stay left of it.
# From the bench = only the order changes · from the board / overflow slot = it leaves there · from the shop = buy().
# The bench has no gaps after it (the free slots are at the end; the hand never shows them). change both: src/core has no insert yet
static func insert(st: Dictionary, from: Variant, k: Variant, chars: Array, rules: Dictionary = {}) -> Dictionary:
	if not ok_ref(st, from) or not R.is_int(k) or float(k) < 0.0:
		return fail("ตำแหน่งไม่ถูกต้อง")
	var u: Variant = null
	if from["at"] != "shop":
		u = get_at(st, from)
		if u == null:
			return fail("ไม่มีตัวละครที่ช่องต้นทาง")
	var bench: Array = st["bench"]
	var was := bench.duplicate()
	var line := was.filter(func(x: Variant) -> bool: return x != null and not is_same(x, u))
	if line.size() >= was.size():
		return fail("ม้านั่งเต็ม ขายก่อนซื้อ" if u == null else "ม้านั่งเต็ม")
	var i := mini(int(k), line.size())
	line.insert(i, u)
	line.resize(was.size())
	var to := {"at": "bench", "i": float(i)}
	if u == null:
		bench.assign(line)
		var r := buy(st, from["i"], to, chars, rules)
		if not bool(r["ok"]):
			bench.assign(was)
		return r
	if from["at"] != "bench":
		put(st, from, null)
	bench.assign(line)
	var out := done()
	out["ref"] = to
	return out

static func merge(st: Dictionary, src_refs: Array,'''))

patch('scripts/runlog.gd',
  ('"mv": 2, "en": 3', '"mv": 2, "in": 2, "en": 3'),
  ('"mv": "ย้าย/รวมร่าง",', '"mv": "ย้าย/รวมร่าง", "in": "แทรกบนม้านั่ง",'),
  ('''static func _ref(x: Variant) -> bool:
''', '''# 339zzm "in" = [from, k]: from = "B2" / "F10" / "X" as in "mv", or "S0" = shop slot
static func _in_from(x: Variant) -> Variant:
	var m := _rx("^S(\\\\d{1,2})\\\\z").search(x) if x is String else null
	return {"at": "shop", "i": float(m.get_string(1).to_int())} if m != null else rl_unref(x)

static func _ref(x: Variant) -> bool:
'''),
  ('''			return _ref(a[0]) and _ref(a[1]) and a[0] != "-" and a[1] != "-"
''', '''			return _ref(a[0]) and _ref(a[1]) and a[0] != "-" and a[1] != "-"
		"in":
			return a[0] is String and _in_from(a[0]) is Dictionary and _slot(a[1])
'''),
  ('''			return SH.move(st, rl_unref(_at(a, 0)), rl_unref(_at(a, 1)), chars, rules)
''', '''			return SH.move(st, rl_unref(_at(a, 0)), rl_unref(_at(a, 1)), chars, rules)
		"in":
			return SH.insert(st, _in_from(_at(a, 0)), _at(a, 1), chars, rules)
'''))

patch('scripts/ui/app.gd', ('''func do_move(from: Dictionary, to: Dictionary) -> Variant:
''', '''func do_insert(from: Dictionary, k: int) -> Variant: # 339zzm
	var f: String = "S%d" % int(from["i"]) if from["at"] == "shop" else rf(from)
	return _done(J("in", [f, float(k)], func() -> Variant: return SH.insert(P, from, float(k), chars)))

func do_move(from: Dictionary, to: Dictionary) -> Variant:
'''))

# ---------- the gap ----------
patch('scripts/ui/bench_hand.gd',
  ('''const SLIDE_S := 0.12''', '''# 339zzm (owner A1 D1): while a card is held over the bench the others open a gap = where it lands. held_info = prep.bench_held:
# {} = nothing held / not for the bench · own = its cell (a bench card) · over = pointer on the bench · x = middle of the held card
# (canvas px) · merges = the cells it can merge with
var held_info := Callable()
var aim := {} # what letting go now does: {"k": other cards left of it} · {"merge": ref} · {} = the bench has no say
var _k := -1 # the gap's place among the other cards, -1 = the pointer is not on the bench
const MERGE_ZONE := 0.3 # the held card's middle this close to a card it can merge with (share of the pitch, each way) = merge
const SLIDE_S := 0.12'''),
  ('''	var list := cards()
	var n := list.size()
''', '''	var list := cards()
	var hd: Dictionary = held_info.call() if held_info.is_valid() and not Engine.is_editor_hint() else {}
	var own: Control = hd.get("own")
	var others := list.filter(func(c: Control) -> bool: return c != own)
	var n := list.size()
'''),
  ('''	var step := pitch
	if n > 1 and (n - 1) * pitch + cw > room:
		step = (room - cw) / (n - 1)
	var c := (n - 1) / 2.0
''', '''	var row := func(m: int) -> Array: # [middle of the first card, step] of a row of m cards
		var s := pitch if m < 2 or (m - 1) * pitch + cw <= room else (room - cw) / (m - 1)
		return [hcx - (m - 1) / 2.0 * s, s]
	var gap_at := _aim(hd, others, list.find(own) if own != null else -1, (inv * Vector2(hd.get("x", 0.0), 0.0)).x, row)
	var places := others.size() + (1 if gap_at >= 0 else 0)
	var g: Array = row.call(places)
	var c := (places - 1) / 2.0
'''),
  ('''	for i in n:
		var p := Vector2(hcx + (i - c) * step - cw / 2.0, base - curve * (c * c - (i - c) * (i - c)))
''', '''	for i in n:
		var at := gap_at if list[i] == own else others.find(list[i])
		if list[i] != own and gap_at >= 0 and at >= gap_at:
			at += 1
		var p := Vector2(g[0] + at * g[1] - cw / 2.0, base - curve * (c * c - (at - c) * (at - c)))
'''),
  ('''func _slide_moved(list: Array[Control],''', '''# a card moves aside only when the held card's middle has passed its own middle (never in between = no jitter); one it can
# merge with moves only after the merge zone. Returns the gap's place, -1 = no gap
func _aim(held: Dictionary, others: Array, start: int, x: float, row: Callable) -> int:
	aim = {}
	if held.is_empty() or not bool(held["over"]):
		_k = -1
		return start # a bench card held somewhere else: its own place stays empty (339zzl A1)
	var m := others.size()
	var zone := func(i: int, s: float) -> float: return s * MERGE_ZONE if (held["merges"] as Array).has(others[i]) else 0.0
	if _k < 0 and start < 0: # it comes from the shop / the board: the row is still closed
		var cl: Array = row.call(m)
		var k := 0
		for i in m:
			var mid: float = cl[0] + i * cl[1]
			if absf(x - mid) < zone.call(i, cl[1]):
				aim = {"merge": others[i].ref}
				return -1
			if x > mid:
				k += 1
		_k = k
	elif _k < 0:
		_k = start
	var g: Array = row.call(m + 1)
	while _k < m and x > g[0] + (_k + 1) * g[1] + zone.call(_k, g[1]):
		_k += 1
	while _k > 0 and x < g[0] + (_k - 1) * g[1] - zone.call(_k - 1, g[1]):
		_k -= 1
	aim = {"k": _k}
	for i in [_k - 1, _k]: # its neighbours left and right of the gap
		if i >= 0 and i < m and absf(x - (g[0] + (i if i < _k else i + 1) * g[1])) < zone.call(i, g[1]):
			aim = {"merge": others[i].ref}
	return _k


func _slide_moved(list: Array[Control],'''))

# ---------- prep: aim, drop, light ----------
patch('scripts/ui/prep.gd',
  ('''		bench_hand.set("held_at", func() -> Vector2: return _drag_at)
''', '''		bench_hand.set("held_at", func() -> Vector2: return _drag_at)
		bench_hand.set("held_info", bench_held) # 339zzm
'''),
  ('''	_held_id = _thing(ref)
	_held_bench = _bench_uid_list()
''', '''	_held_id = _thing(ref)
	_held_bench = _bench_uid_list()
	_ml_start(ref)
	if bench_hand != null:
		bench_hand.aim = {}
'''),
  ('''	_drag_from = null
	_hover = null
	for k in cells:
''', '''	_drag_from = null
	_hover = null
	_ml_end()
	for k in cells:
'''),
  ('''		_empty_place(from, false)
		shop3d.slide(cell, _held_snap[1], BACK_S, true)
		return
''', '''		_empty_place(from, false)
		if from["at"] == "bench" and bench_hand != null: # 339zzm: the gap closes in the same frame → the hand slides it home
			bench_hand.come[float(unit_at(from)["uid"])] = _held_snap[1]
		else:
			shop3d.slide(cell, _held_snap[1], BACK_S, true)
		return
'''),
  ('''	_drop_shop = int(from["i"]) if from["at"] == "shop" else -1
	if from["at"] == to["at"] and _key(from) == _key(to):
		return
	if bench_add(from, to): # set 339zze (owner A1): the card under the pointer stays, the held one takes the free slot
		to = {"at": "bench", "i": float(_free_bench())}
''', '''	_drop_shop = int(from["i"]) if from["at"] == "shop" else -1
	var goal := bench_goal(from, to) # 339zzm (owner A1 D1): where the gap is, not the cell under the pointer
	if goal.has("merge"):
		_bench_moved()
		to = goal["merge"]
	elif goal.has("k"):
		if from["at"] != "bench" or int(goal["k"]) != _bench_line(null).find(du):
			app.do_insert(from, int(goal["k"]))
		return
	if from["at"] == to["at"] and _key(from) == _key(to):
		return
'''),
  ('''# 339zzg: the held card can go on the bench as a new card''', '''# 339zzm (owner A1 D1, 24 Dec) — replaces the bench ↔ bench swap (339zze) and "always at the end": a card let go on the bench goes into
# the gap · over the middle of a card it can merge with = merge · a full bench + a board unit / shop card = as before (swap / merge)
func _bench_line(without: Variant) -> Array: # the bench cards from the left
	return P()["bench"].filter(func(x: Variant) -> bool: return x != null and not is_same(x, without))

func _merge_refs(from: Dictionary) -> Array: # the places it can be dropped on to merge
	var u: Variant = unit_at(from)
	var l: Array = shop_merge_targets(shop_id(from)) if from["at"] == "shop" else (merge_targets(u) if u != null else [])
	return l.filter(func(r: Dictionary) -> bool: return _key(r) != _key(from) and r["at"] != "xslot")

func bench_held() -> Dictionary: # → bench_hand.gd, every frame
	if not (_drag_from is Dictionary) or _thing(_drag_from) != _held_id:
		return {}
	var own: bool = _drag_from["at"] == "bench"
	var c3: Variant = _dc.get("c3") if is_instance_valid(_dc) else null
	return {"own": cells[_key(_drag_from)] if own else null,
		"over": not _drag_sell and (own or _free_bench() >= 0) and bench_drop.get_global_rect().has_point(_drag_at),
		"x": (c3.get_global_transform_with_canvas() * (c3.size * 0.5)).x if c3 is Control else _drag_at.x,
		"merges": _merge_refs(_drag_from).filter(func(r: Dictionary) -> bool: return r["at"] == "bench").map(func(r: Dictionary) -> Control: return cells[_key(r)])}

func bench_goal(from: Dictionary, to: Dictionary) -> Dictionary:
	if to["at"] != "bench" or _drag_sell or (from["at"] != "bench" and _free_bench() < 0):
		return {}
	if bench_hand != null and not bench_hand.aim.is_empty():
		return bench_hand.aim
	if _merge_refs(from).any(func(r: Dictionary) -> bool: return _key(r) == _key(to)): # no frame aimed yet (tests): the card under the pointer
		return {"merge": to}
	var t: Variant = unit_at(to)
	var line := _bench_line(null if from["at"] == "bench" else unit_at(from))
	return {"k": line.find(t) if t != null else P()["bench"].slice(0, int(to["i"])).filter(func(x: Variant) -> bool: return x != null).size()}

func _bench_moved() -> void: # the cards moved aside since the last render: a merge copy flies off from where it stands now
	if not is_inside_tree():
		return
	for i in P()["bench"].size():
		var u: Variant = P()["bench"][i]
		if u != null and _pos_uid.has(float(u["uid"])):
			_pos_uid[float(u["uid"])]["r"] = _pic_rect({"at": "bench", "i": float(i)})

# 339zzm (owner B1 C1 E1 + "a line as round a picked unit, not hazy"): while a unit is held, a line runs round every copy that would
# merge with it — grey = it will be 2 stars, gold = 3 stars. From the pick-up: all copies, weak · over one of them: only the ones this
# drop uses, full. The held one is lit too.
const ML_WEAK := 0.45
const ML_S := 0.12 # s, in and out
var _ml_refs: Array = [] # every copy but the held one (all_units order, as the merge picks its third copy)
var _ml_need := 3
var _ml_lv := 1 # level of the copies
var _ml_now := {} # key ("held" = in the hand) → strength now

func _ml_start(ref: Dictionary) -> void:
	_ml_end()
	var id: Variant = null
	var u: Variant = unit_at(ref)
	id = u["id"] if u != null else shop_id(ref)
	_ml_lv = int(u["level"]) if u != null else 1
	_ml_need = int(merge_need(id))
	_ml_refs = []
	if not _merge_refs(ref).is_empty():
		for x in SH.all_units(P()):
			if not is_same(x["u"], u) and x["u"]["id"] == id and int(x["u"]["level"]) == _ml_lv:
				_ml_refs.append(x["ref"])

func merge_aim() -> Variant: # the copy that letting go now would merge with
	if _drag_sell or _ml_refs.is_empty():
		return null
	if bench_drop.get_global_rect().has_point(_drag_at) and (_drag_from["at"] == "bench" or _free_bench() >= 0):
		return bench_hand.aim.get("merge")
	return _hover.ref if is_instance_valid(_hover) and _hover.mergeable and _hover.get_global_rect().has_point(_drag_at) else null

func _ml_want() -> Dictionary: # key → strength
	var out := {}
	if _drag_sell or _ml_refs.is_empty():
		return out
	var aim: Variant = merge_aim()
	out["held"] = ML_WEAK if aim == null else 1.0
	var left := _ml_need - 2 # copies used besides the held one and the one under it
	for r in _ml_refs:
		if aim == null:
			out[_key(r)] = ML_WEAK
		elif _key(r) == _key(aim):
			out[_key(r)] = 1.0
		elif left > 0:
			left -= 1
			out[_key(r)] = 1.0
	return out

func _ml_step(dt: float) -> void:
	var want := _ml_want()
	for k in want:
		if not _ml_now.has(k):
			_ml_now[k] = 0.0
	for k in _ml_now.keys():
		_ml_now[k] = move_toward(_ml_now[k], want.get(k, 0.0), dt / ML_S)
		_ml_draw(k, _ml_now[k])
		if _ml_now[k] <= 0.0:
			_ml_now.erase(k)

func _ml_draw(k: String, v: float) -> void:
	if k == "held":
		if is_instance_valid(_dc) and _dc.has_method("merge_line"):
			_dc.merge_line(v, _ml_lv)
	elif k.begins_with("n_"):
		shop3d.merge_line(cells[k], v, _ml_lv)
	elif app.stage != null:
		var s: Variant = app.stage.unit("prep", k)
		app.stage.merge_line("prep", k, v, _ml_lv, _drawn_rect(s["spr"]) if s is Dictionary and s.get("spr") is Sprite3D else Rect2(0, 0, 1, 1))

func _ml_end() -> void:
	for k in _ml_now:
		_ml_draw(k, 0.0)
	_ml_now = {}
	_ml_refs = []

func _process(dt: float) -> void:
	if _drag_from is Dictionary and not _ml_refs.is_empty():
		_ml_step(dt)

# 339zzg: the held card can go on the bench as a new card'''),
  ('''	var from: Dictionary = data["ref"]
	return from["at"] != "bench" and _free_bench() >= 0 and not _drag_sell
''', '''	var from: Dictionary = data["ref"]
	return (from["at"] == "bench" or _free_bench() >= 0) and not _drag_sell # 339zzm: a bench card too (the gap)
'''),
  ('''		drop_on(data["ref"], {"at": "bench", "i": float(_free_bench())})
''', '''		drop_on(data["ref"], {"at": "bench", "i": float(_free_bench())} if _free_bench() >= 0 else data["ref"])
'''))

patch('scripts/ui/slot_cell.gd',
  ('''	if locked or mergeable:
		line = TH.c("gold")
''', '''	# 339zzm (owner B1): while a unit is held the line round the creature says "can merge", its tile keeps the plain ring · over it =
	# the ring in the same metal (grey = 2 stars, gold = 3)
	var drag: bool = prep != null and prep.get("_drag_from") is Dictionary
	var lit: bool = locked or (mergeable and not drag)
	if lit:
		line = TH.c("gold")
'''),
  ('''		line = TH.c("gold") if mergeable else DROP # 339zzg: light blue of the arena rings, gold = this drop merges
''', '''		line = (TH.c("gold") if not drag or int(prep.get("_ml_lv")) >= 2 else METAL) if mergeable else DROP # 339zzg: light blue of the arena rings, metal = this drop merges
'''),
  ('''line if locked or mergeable or hi > 0''', '''line if lit or hi > 0'''),
  ('''const DROP := Color("#5fd6ff")
''', '''const DROP := Color("#5fd6ff")
const METAL := Color(0.52, 0.54, 0.58) # 339zzm: becomes 2 stars
'''))

# ---------- the line ----------
RUN = '''uniform float k = 1.0; // 0..1 strength: the light's head gets darker, the line stays sharp
uniform vec4 hi : source_color = vec4(1.0);
uniform vec4 lo : source_color = vec4(0.3, 0.3, 0.3, 1.0);
const float LAP = 4.0; // s per round
vec3 run(vec2 d) { // d = from the middle, 1 = the edge, y down · bright head, soft front, long tail, clockwise
	float t = fract(TIME / LAP - atan(d.y, d.x) / 6.2831853);
	float b = clamp(exp(-pow(t / 0.30, 2.0)) + exp(-pow((1.0 - t) / 0.045, 2.0)), 0.0, 1.0);
	return mix(lo.rgb, hi.rgb, b * k);
}
'''
NEW['scripts/ui/merge_line.gd'] = '''extends RefCounted
# set 339zzm (owner, 24 Dec): the two metals of the "these will merge" line. Level of the copies → [head, tail].
const METAL := {1: [Color8(232, 238, 246), Color8(118, 124, 136)], 2: [Color8(255, 214, 70), Color8(168, 104, 14)]} # 2 stars grey · 3 stars gold

static func dress(m: ShaderMaterial, k: float, lv: int, pre := "") -> void:
	var c: Array = METAL[clampi(lv, 1, 2)]
	m.set_shader_parameter(pre + "k", k)
	m.set_shader_parameter(pre + "hi", c[0])
	m.set_shader_parameter(pre + "lo", c[1])
'''
NEW['scripts/ui/merge_line_3d.gdshader'] = '''// set 339zzm (owner B1): the white 1-picture-pixel line of unit_outline.gdshader with a light that runs round it (board unit that will
// merge). No halo. Replaces the Sprite3D's own material meanwhile, same look.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D tex : source_color, filter_nearest;
uniform int hframes = 1;
uniform vec4 body = vec4(0.0, 0.0, 1.0, 1.0); // the creature inside its frame (x, y, w, h), 0..1
uniform bool flip = false;
''' + RUN + '''
float a_at(vec2 uv, float f0, float f1) {
	if (uv.x < f0 || uv.x >= f1 || uv.y < 0.0 || uv.y >= 1.0) return 0.0;
	return texture(tex, uv).a;
}

void fragment() {
	vec2 px = 1.0 / vec2(textureSize(tex, 0));
	float fw = 1.0 / float(hframes);
	float f0 = floor(UV.x / fw) * fw;
	float f1 = f0 + fw;
	vec4 c = texture(tex, UV);
	if (c.a >= 0.5) {
		ALBEDO = c.rgb * COLOR.rgb;
	} else {
		float n = max(max(a_at(UV + vec2(px.x, 0.0), f0, f1), a_at(UV - vec2(px.x, 0.0), f0, f1)),
			max(a_at(UV + vec2(0.0, px.y), f0, f1), a_at(UV - vec2(0.0, px.y), f0, f1)));
		if (n < 0.5) discard;
		vec2 d = (vec2((UV.x - f0) / fw, UV.y) - body.xy - body.zw * 0.5) / (body.zw * 0.5);
		ALBEDO = run(flip ? vec2(-d.x, d.y) : d);
	}
}
'''
NEW['scripts/ui/merge_line_2d.gdshader'] = '''// set 339zzm: the same line round the creature in the hand (drag_card.gd): a node MG px bigger than the picture box on every side
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform vec2 box = vec2(96.0); // the picture box, px (picture whole + centred in it)
uniform float mg = 4.0;
uniform vec4 body = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip = false;
''' + RUN + '''
float a_at(vec2 t, vec2 ts) {
	if (t.x < 0.0 || t.y < 0.0 || t.x >= ts.x || t.y >= ts.y) return 0.0;
	return texelFetch(tex, ivec2(t), 0).a;
}

void fragment() {
	vec2 ts = vec2(textureSize(tex, 0));
	float s = min(box.x / ts.x, box.y / ts.y);
	vec2 t = (UV * (box + 2.0 * mg) - mg - (box - ts * s) * 0.5) / s; // picture pixels
	vec2 d = (t / ts - body.xy - body.zw * 0.5) / (body.zw * 0.5);
	if (flip) {
		d.x = (1.0 - t.x / ts.x - body.x - body.z * 0.5) / (body.z * 0.5);
		t.x = ts.x - t.x;
	}
	float n = max(max(a_at(t + vec2(1.0, 0.0), ts), a_at(t - vec2(1.0, 0.0), ts)), max(a_at(t + vec2(0.0, 1.0), ts), a_at(t - vec2(0.0, 1.0), ts)));
	if (k <= 0.0 || a_at(t, ts) >= 0.5 || n < 0.5) discard;
	COLOR = vec4(run(flip ? vec2(-d.x, d.y) : d), 1.0);
}
'''
patch('scripts/ui/stage3d.gd', ('''func shade(group: String, id: Variant, dim: bool) -> void:''', '''const MERGE_LINE := preload("res://scripts/ui/merge_line_3d.gdshader")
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
			s.material_override = null
		return
	if not on:
		m = ShaderMaterial.new()
		m.shader = MERGE_LINE
		m.set_shader_parameter("tex", s.texture)
		m.set_shader_parameter("hframes", s.hframes)
		m.set_shader_parameter("body", Vector4(body.position.x, body.position.y, body.size.x, body.size.y))
		m.set_shader_parameter("flip", s.flip_h)
		s.material_override = m
	ML.dress(m, k, lv)

func shade(group: String, id: Variant, dim: bool) -> void:'''))

patch('scripts/ui/shop_card3d.gd',
  ('''func bench_wait(on: bool) -> void:
''', '''func merge_line(cell: Control, k: float, lv: int) -> void: # 339zzm
	if _on.has(cell) and is_instance_valid(_on[cell]):
		_on[cell].merge_line(k, lv)

func bench_wait(on: bool) -> void:
'''),
  ('''	c3.set_live(false)
	c3.force_point = Vector2(-1, -1)
''', '''	c3.set_live(false)
	c3.merge_line(0.0, 1)
	c3.force_point = Vector2(-1, -1)
'''))
patch('scripts/ui/card3d/card3d.gd', ('''func set_live(on: bool) -> void:
''', '''func merge_line(k: float, lv: int) -> void: # 339zzm: the running line round the card (card_tilt.gdshader, tilts with it); 0 = off
	if view != null and not (k <= 0.0 and _ml <= 0.0):
		_ml = k
		MLINE.dress(view.material, k, lv, "ml_")

func set_live(on: bool) -> void:
'''), ('''var _glow_kind := 0 ''', '''const MLINE := preload("res://scripts/ui/merge_line.gd")
var _ml := 0.0
var _glow_kind := 0 '''))
patch('scripts/ui/card3d/card_tilt.gdshader',
  ('''void fragment() {
	vec2 p = (UV - 0.5) * rect_size + snap_shift;
''', '''// set 339zzm (owner): a line with a light that runs round it, just outside the painted frame = this card will merge
uniform float ml_k = 0.0; // 0 = off · strength: the head gets darker, the line stays sharp
uniform vec4 ml_hi = vec4(1.0);
uniform vec4 ml_lo = vec4(0.3, 0.3, 0.3, 1.0);
const float ML_W = 1.7; // width, UI units
const float ML_LAP = 4.0; // s per round

void fragment() {
	vec2 p = (UV - 0.5) * rect_size + snap_shift;
'''),
  ('''		COLOR = c * fade;
''', '''		if (ml_k > 0.0) {
			float near_card = 0.0;
			for (int i = 0; i < 16; i++) {
				float a = float(i) * 0.39269908;
				vec2 q = cuv + vec2(cos(a), sin(a)) * ML_W / card_size;
				near_card = max(near_card, max(texture(mask_tex, q).a, texture(frame_tex, q).a));
			}
			vec2 d = (cuv - 0.5) * 2.0 * card_size / (card_size - vec2(20.0)); // 1 = the card's edge (PAD 10)
			float tt = fract(TIME / ML_LAP - atan(d.y, d.x) / 6.2831853);
			float b = clamp(exp(-pow(tt / 0.30, 2.0)) + exp(-pow((1.0 - tt) / 0.045, 2.0)), 0.0, 1.0);
			c = mix(c, vec4(mix(ml_lo.rgb, ml_hi.rgb, b * ml_k), 1.0), smoothstep(0.3, 0.7, near_card) * (1.0 - max(m, f)));
		}
		COLOR = c * fade;
'''))
patch('scripts/ui/drag_card.gd', ('''func _in_zone() -> bool:
''', '''const ML := preload("res://scripts/ui/merge_line.gd")
const ML_PX := 4.0 # room round the picture box for the line
var _ln: ColorRect
func merge_line(k: float, lv: int) -> void: # 339zzm: the held one is lit too, as a card and as a creature
	if c3 != null:
		c3.merge_line(k, lv)
	if _pic == null or _pic.texture == null:
		return
	if _ln == null:
		_ln = ColorRect.new()
		_ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ln.position = -Vector2(ML_PX, ML_PX)
		_ln.size = _pic.size + Vector2(ML_PX, ML_PX) * 2.0
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/ui/merge_line_2d.gdshader")
		m.set_shader_parameter("tex", _pic.texture)
		m.set_shader_parameter("box", _pic.size)
		m.set_shader_parameter("mg", ML_PX)
		m.set_shader_parameter("flip", _pic.flip_h)
		var im := _pic.texture.get_image()
		if im != null:
			if im.is_compressed():
				im.decompress()
			var r := im.get_used_rect()
			var s := Vector2(im.get_size())
			m.set_shader_parameter("body", Vector4(r.position.x / s.x, r.position.y / s.y, r.size.x / s.x, r.size.y / s.y))
		_ln.material = m
		_pic.add_child(_ln)
	ML.dress(_ln.material, k, lv)

func _in_zone() -> bool:
'''))

for f, t in NEW.items():
    open(ROOT + f, 'w', encoding='utf-8', newline='\n').write(t)
for f, pairs in P.items():
    b = ROOT + f + '.bak-s339zzm'
    if not os.path.exists(b): shutil.copy2(ROOT + f, b)
    s = open(b, encoding='utf-8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    for old, new in pairs:
        assert s.count(old) == 1, (f, s.count(old), old[:90])
        s = s.replace(old, new)
    open(ROOT + f, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
    print('patched', f, len(pairs))

# ---------- tests (old rule: at the end / into that slot / swap → the gap) ----------
def tests(f, *pairs):
    b = ROOT + f + '.bak-s339zzm'
    if not os.path.exists(b): shutil.copy2(ROOT + f, b)
    s = open(b, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    for old, new in pairs:
        assert s.count(old) == 1, (f, s.count(old), old[:90])
        s = s.replace(old, new)
    open(ROOT + f, 'w', encoding='utf-8', newline='\n').write(s)
    print('patched', f, len(pairs))
shutil.copy2(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'click339zzm.gd'), ROOT + 'tests/click339zzm.gd')
tests('tests/test_ui.gd',
  ('_can_drop_data(Vector2.ZERO, {"ref": {"at": "bench", "i": 2.0}}):', '_can_drop_data(Vector2.ZERO, {"ref": {"at": "bench", "i": 0.0}}):'),
  ('prep.tapped({"at": "bench", "i": 2.0}, prep.cells["n_2"])\n\t\t\tprep._place_card(prep.cells["n_2"], false)', 'prep.tapped({"at": "bench", "i": 0.0}, prep.cells["n_0"])\n\t\t\tprep._place_card(prep.cells["n_0"], false)'),
  ('prep._dock_drop(Vector2.ZERO, {"ref": {"at": "bench", "i": 2.0}})\n\t\t\tif app.P["bench"][2] != null', 'prep._dock_drop(Vector2.ZERO, {"ref": {"at": "bench", "i": 0.0}})\n\t\t\tif app.P["bench"][0] != null'),
  ('app.P["bench"][2] == null or app.P["bench"][2]["id"] != sid', 'app.P["bench"][0] == null or app.P["bench"][0]["id"] != sid'),
  ('bad = "drop shop → bench must buy into that slot"', 'bad = "drop shop → empty bench must buy into the first slot"'),
  ('if _bench_add_ids(app) != l5 + ["PL-5:1"] or P["board"][1][0] != null:\n\t\treturn "board unit over a card, slot 6 free: bench %s, board %s (want it added in slot 6)"',
   'if _bench_add_ids(app) != ["WN-2:1", "WN-7:1", "PL-5:1", "PT-1:1", "SF-6:1", "HL-1:1"] or P["board"][1][0] != null: # 339zzm\n\t\treturn "board unit over a card, slot 6 free: bench %s, board %s (want it in that place)"'),
  ('if _bench_add_ids(app) != ["WN-2:1", "PL-5:1", "PT-1:1", "SF-6:1", "HL-1:1", "WN-7:1"]:', 'if _bench_add_ids(app) != ["WN-2:1", "PT-1:1", "SF-6:1", "HL-1:1", "PL-5:1", "WN-7:1"]:'),
  ('if _bench_add_ids(app) != l5 + ["PT-1:1"]:\n\t\treturn "2 copies: bench %s (want it added)"', 'if _bench_add_ids(app) != ["WN-2:1", "WN-7:1", "PT-1:1", "PT-1:1", "SF-6:1", "HL-1:1"]:\n\t\treturn "2 copies: bench %s (want it added)"'),
  ('if _bench_add_ids(app) != l5 + ["PT-1:1"]:\n\t\treturn "3 copies on another card', 'if _bench_add_ids(app) != ["WN-2:1", "WN-7:1", "PT-1:1", "PT-1:1", "SF-6:1", "HL-1:1"]:\n\t\treturn "3 copies on another card'),
  ('if P["bench"][5] == null or P["bench"][5]["id"] != "PL-5" or P["gold"] >= 99.0 or P["bench"][1] == null or P["bench"][1]["id"] != "WN-7":\n\t\treturn "shop card over a card: bench %s, gold %s (want PL-5 bought into slot 6)"',
   'if P["bench"][1]["id"] != "PL-5" or P["gold"] >= 99.0 or P["bench"][2]["id"] != "WN-7":\n\t\treturn "shop card over a card: bench %s, gold %s (want PL-5 bought into that place)"'),
  ('if P["bench"][0]["id"] != "HL-1" or P["bench"][4]["id"] != "WN-2":\n\t\treturn "bench card onto a bench card: no swap (bench %s)"',
   'if _bench_add_ids(app) != ["WN-7:1", "PT-1:1", "SF-6:1", "HL-1:1", "WN-2:1", ""]:\n\t\treturn "bench card onto the last bench card: not put there (bench %s)"'),
  ('	# from the bench: onto a board unit and onto another card = swap as before', '	# from the bench: onto a board unit = swap as before · onto another card = insert (339zzm)'),
  ('	# red = sale: never an add\n', '''	# 339zzm: bench card over a bench card = insert, both ways · the run log plays the same moves again
	_bench_add_set(app, five, ["PL-5", ""])
	P["shop"][0] = {"id": "WY-8", "locked": false}
	var start: Dictionary = P.duplicate(true)
	var n0: int = app.RLOG["ev"].size() if app.RLOG != null else -1
	_bench_add_drag(app, {"at": "bench", "i": 0.0}, "n_3")
	if _bench_add_ids(app) != ["WN-7:1", "PT-1:1", "SF-6:1", "WN-2:1", "HL-1:1", ""]:
		return "first card dragged onto the 4th: bench %s" % [_bench_add_ids(app)]
	_bench_add_drag(app, {"at": "bench", "i": 4.0}, "n_1")
	if _bench_add_ids(app) != ["WN-7:1", "HL-1:1", "PT-1:1", "SF-6:1", "WN-2:1", ""]:
		return "5th card dragged onto the 2nd: bench %s" % [_bench_add_ids(app)]
	_bench_add_drag(app, {"at": "shop", "i": 0.0}, "n_0")
	var RL := preload("res://scripts/runlog.gd")
	if n0 < 0 or app.RLOG["ev"].size() != n0 + 3:
		return "3 inserts made %s log lines" % (app.RLOG["ev"].size() - n0 if n0 >= 0 else "no log, 0")
	if RL.rl_check(app.RLOG) is String:
		return "the run log refuses an insert: %s" % RL.rl_check(app.RLOG)
	for e in app.RLOG["ev"].slice(n0):
		RL.rl_apply(start, e, app.chars)
	if JSON.stringify(start["bench"]) != JSON.stringify(P["bench"]) or start["gold"] != P["gold"]:
		return "the run log plays the inserts differently: %s, want %s" % [start["bench"], P["bench"]]
	# red = sale: never an add
'''))
tests('tests/click.gd',
  ('check(_tile("b_1_0") == TH.c("gold"), "shop card = the 3rd copy over a board unit: the tile lights gold")', 'check(_tile("b_1_0") == pr.cells["b_1_0"].METAL, "shop card = the 3rd copy over a board unit: the tile lights grey (2 stars)")'),
  ('''		await _hold(mid.call("n_3"), mid.call("n_1"))
		await _press(mid.call("n_1"), false)
		await _fr(2)
		check(off.call("n_3") > 5.0, "swap: the other card slides to its new place (offset %.1f)" % off.call("n_3"))
''', '''		var spot: Vector2 = mid.call("n_1") - Vector2(12, 0) # 339zzm: insert (was: swap)
		await _hold(mid.call("n_3"), spot)
		await _press(spot, false)
'''),
  ('ids.call() == ["HL-1", "PL-5", "SF-6", "WY-8", "PT-1", "HL-7"], "swap: %s"', 'ids.call() == ["HL-1", "PL-5", "WY-8", "SF-6", "PT-1", "HL-7"], "insert: %s"'),
  ('''		await _hold(mid.call("s_0"), mid.call("n_0"))
		await _press(mid.call("n_0"), false)
		await _fr(1)
		check(app.P["bench"][3] != null and off.call("n_3") > 5.0 and off.call("n_1") > 5.0, "bought onto the bench: new card %.1f and the others %.1f slide" % [off.call("n_3"), off.call("n_1")])
''', '''		var left: Vector2 = mid.call("n_0") - Vector2(20, 0)
		await _hold(mid.call("s_0"), left)
		await _press(left, false)
		await _fr(1)
		check(app.P["bench"][3] != null and app.P["bench"][0]["id"] == "HL-7" and off.call("n_0") > 5.0 and off.call("n_1") < 1.0, "bought onto the bench: new card %.1f slides, the others %.1f stand already" % [off.call("n_0"), off.call("n_1")])
'''))
