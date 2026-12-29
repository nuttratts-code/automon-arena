extends Control
# set 415g (owner: K3, claude/preview-set415/K3.jpg): who hits whom, 3 rows in the middle of the upper edge, newest on top.
# Ours always left + blue, the foe always right + red, the arrow points to the one who is hit. One row = one attacker at one moment
# (plain hit + shock together, several targets = the sum and ×n). Burn = a row only when it makes one fall: a flame in the striker's place.
# x1 = every attack · x2 to x4 = an attack that takes 15 % and more of the target's full life (= the biggest slash), and falls · x8 up = falls.
# A row stays until new ones push it out; QUIET s without a new row = all fade out (a pause of the fight stops that count).
# All sizes are px of a screen 1061 px high; a row is ONE baked picture in whole screen px (no scaling, so the dots stay sharp).

const SC := preload("res://scripts/ui/shop_card.gd")
const PX := preload("res://scripts/ui/px_num.gd")
const PAD := 56.0   # the fade at both ends
const PW := 92.0    # room of a picture
const MID := 208.0  # room of the arrow + numbers
const H := 54.0
const GAP := 8.0
const TOP := 22.0
const CUT := 30.0   # slant of the fade at the two cut corners (top left, bottom right)
const REACH := 150.0
const OWN := Color8(77, 143, 242) # battle_team.gd OWN_COL / FOE_COL
const FOE := Color8(235, 77, 87)
const OWN_DEEP := Color8(16, 62, 190)
const FOE_DEEP := Color8(176, 22, 40)
const NIGHT := Color8(10, 14, 22)
const EDGE := Color8(12, 16, 22)
const ARROW := ["...W...", "...WW..", "WWWWWW.", "WWWWWWW", "WWWWWW.", "...WW..", "...W..."]
const FADE := [1.0, 0.88, 0.72]
const T_IN := 0.15
const T_PUSH := 0.17
const T_OUT := 0.2
const T_NEXT := 0.055 # several rows at once
const FROM := 12.0
const QUIET := 3.0

var view: Node = null # battle_view.gd
var rows: Array = []  # newest first: {n TextureRect, t, from, us, age, y, y0, y_age, a, out}
var _new := {}        # attacks of this frame: "t:from" -> {…}
var _last := {}       # uid -> its last damage event
var _quiet := 0.0
var _f := 0.0         # screen height / 1061
var _bar: Image = null
var _pics := {}
var _icons := {}
var _todo: Array = [] # creatures whose pictures are not made yet: one per frame, a row that needs one earlier makes it itself

func _init() -> void:
	name = "FightLog"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func clear() -> void:
	for r in rows: r["n"].queue_free()
	rows = []
	_new = {}
	_last = {}
	_pics = {}
	_todo = []
	_quiet = 0.0

# ---------- what happens in the fight (battle_view.apply) ----------
func hit(e: Dictionary) -> void:
	_last[int(e["to"])] = e
	if e.get("from") == null or float(e["amount"]) <= 0.0: return
	var a: Variant = view.units.get(int(e["from"]))
	var b: Variant = view.units.get(int(e["to"]))
	if a == null or b == null or a["side"] == b["side"]: return # a hit on the own side has no drawing
	var k := "%d:%d" % [roundi(float(e["t"])), int(e["from"])]
	if not _new.has(k): _new[k] = {"from": int(e["from"]), "side": int(a["side"]), "hit": {}, "dead": -1}
	var h: Dictionary = _new[k]["hit"].get_or_add(int(e["to"]), {})
	var why := "shock" if str(e.get("why", "")) == "shock" else "atk"
	h[why] = float(h.get(why, 0.0)) + float(e["amount"])

func fall(e: Dictionary) -> void:
	var id := int(e["who"])
	var b: Variant = _last.get(id)
	var v: Variant = view.units.get(id)
	if b == null or v == null: return
	if b.get("from") == null:
		if str(b.get("why", "")) == "burn":
			_new["burn:%d" % id] = {"from": -1, "side": 1 - int(v["side"]), "hit": {id: {"burn": float(b["amount"])}}, "dead": id}
		return
	var k := "%d:%d" % [roundi(float(b["t"])), int(b["from"])]
	if _new.has(k): _new[k]["dead"] = id

func flush() -> void: # after the events of one frame
	if _new.is_empty(): return
	var add: Array = []
	for k in _new:
		if _wanted(_new[k]): add.append(_new[k])
	_new = {}
	if add.is_empty() or not is_inside_tree(): return
	_fit()
	_quiet = 0.0
	if add.size() > FADE.size(): # more at once would be pushed out before they are seen: falls stay first, then what takes the biggest share of a life
		var by := range(add.size())
		by.sort_custom(func(x, y): return _weight(add[x]) > _weight(add[y]))
		by = by.slice(0, FADE.size())
		by.sort()
		add = by.map(func(x): return add[x])
	for i in add.size(): _push(add[i], i * T_NEXT)

func _wanted(r: Dictionary) -> bool:
	if r["dead"] >= 0 or view.speed < 2.0: return true
	if view.speed >= 8.0: return false
	for id in r["hit"]:
		if view._num_size(id, _sum(r["hit"][id]), "hit") >= 5: return true
	return false

func _weight(r: Dictionary) -> float:
	var top := 0.0
	for id in r["hit"]:
		var v: Dictionary = view.units[id]
		top = maxf(top, _sum(r["hit"][id]) / maxf(1.0, v["barHp"] if v["bars"] > 1 and v["barHp"] > 0.0 else v["maxHp"]))
	return top + (1000.0 if r["dead"] >= 0 else 0.0)

static func _sum(h: Dictionary) -> float:
	var s := 0.0
	for k in h: s += float(h[k])
	return s

# ---------- rows on the screen ----------
func _push(r: Dictionary, wait: float) -> void:
	var n := TextureRect.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode = TextureRect.STRETCH_SCALE
	n.texture = ImageTexture.create_from_image(_bake(r))
	n.modulate.a = 0.0
	add_child(n)
	rows.push_front({"n": n, "us": r["side"] == 0, "age": -wait, "y": 0.0, "y0": 0.0, "y_age": T_PUSH, "a": FADE[0], "a0": FADE[0], "out": -1.0})
	var i := 0
	for o in rows:
		if o["out"] >= 0.0: continue
		if i > 0:
			o["y0"] = _y(o)
			o["a0"] = _a(o)
			o["y"] = float(i)
			o["y_age"] = -wait
			if i < FADE.size(): o["a"] = FADE[i]
			else: o["out"] = 0.0
		i += 1

func _y(o: Dictionary) -> float: return lerpf(o["y0"], o["y"], _ease(o["y_age"] / T_PUSH))
func _a(o: Dictionary) -> float: return lerpf(o["a0"], o["a"], _ease(o["y_age"] / T_PUSH))
static func _ease(x: float) -> float: return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), 3.0)

func _process(delta: float) -> void:
	if not _todo.is_empty():
		var id: int = _todo.pop_front()
		if view.units.has(id):
			for dead in [false, true]: _pic(id, view.units[id]["side"] == 0, dead)
	if rows.is_empty(): return
	if view != null and (view.playing or view.is_ended): _quiet += delta
	var one := get_viewport().get_final_transform().get_scale().x # screen px per unit here
	if not is_equal_approx(_f, _now_f()): # the window changed: the baked pictures no longer fit
		var l := _last
		clear()
		_last = l
		return
	var keep := []
	for o in rows:
		o["age"] += delta
		o["y_age"] += delta
		if _quiet >= QUIET and o["out"] < 0.0: o["out"] = 0.0
		if o["out"] >= 0.0:
			o["out"] += delta
			if o["out"] >= T_OUT:
				o["n"].queue_free()
				continue
		keep.append(o)
		var p := _ease(o["age"] / T_IN)
		var n: TextureRect = o["n"]
		var px := Vector2(n.texture.get_size())
		var x := roundf((size.x * one - px.x) * 0.5 + (1.0 - p) * FROM * _f * (-1.0 if o["us"] else 1.0))
		n.size = px / one
		n.position = Vector2(x, roundf((TOP + _y(o) * (H + GAP)) * _f)) / one
		n.modulate.a = p * _a(o) * (1.0 if o["out"] < 0.0 else 1.0 - pow(o["out"] / T_OUT, 2.0))
	rows = keep

# ---------- one row as a picture ----------
func _now_f() -> float:
	return float(get_viewport().get_visible_rect().size.y) * get_viewport().get_final_transform().get_scale().y / 1061.0

func _p(x: float) -> int: return roundi(x * _f)
func _d(k: int) -> int: return maxi(2, roundi(k * _f))

func _fit() -> void:
	if _bar != null and is_equal_approx(_f, _now_f()): return
	_f = _now_f()
	_pics = {}
	_bar = _band(2 * (_p(PAD) + _p(PW)) + _p(MID), _p(H))

func prepare() -> void: # at the start of a fight, so that the first row does not stop it
	if not is_inside_tree() or view == null: return
	_fit()
	for id in view.units: _todo.append(id)

static func _sm(v: float) -> float: return smoothstep(0.0, 1.0, v)

func _band(w: int, h: int) -> Image: # side colour behind each picture, dark middle, nothing at the ends; the fade runs slanted at the two cut corners
	var im := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var pad := PAD * _f
	var core := pad + PW * _f * 0.5
	for x in w:
		var left := x < w * 0.5
		var d := float(mini(x, w - 1 - x))
		var t := 1.0 - _sm((d - core) / (REACH * _f)) if d > core else 1.0
		var c := OWN if left else FOE
		var deep := OWN_DEEP if left else FOE_DEEP
		var q := (d - core) / (74.0 * _f)
		for y in h:
			var cut := maxf(0.0, CUT * _f - float(y if left else h - 1 - y))
			var v := (y - h * 0.5) / (h * 0.62)
			var col := NIGHT.lerp(deep.lerp(c, 0.62 * _sm(maxf(0.0, 1.0 - q * q - v * v))), t)
			col.a = 208.0 / 255.0 * _sm((d - cut) / pad)
			im.set_pixel(x, y, col)
	return im

func _pic(id: int, left: bool, dead: bool) -> Image: # hub picture of the form in use, facing the middle, whole px, cut at the row's bottom
	var k := "%d:%s" % [id, dead]
	if _pics.has(k): return _pics[k]
	var box := Image.create_empty(_p(PW), _p(H), false, Image.FORMAT_RGBA8)
	_pics[k] = box
	var u: Dictionary = view.units[id]
	var form := SC.form_of(str(u["id"]), int(u["level"]))
	var im := _image(SC.unit_pic(str(u["id"]), form))
	if im == null: # no hub picture in the game yet (bosses): what stands on the field, made small enough
		var on: Variant = view.stage.unit("battle", id) if view.stage != null else null
		im = _image(on["spr"].texture) if on != null and is_instance_valid(on["spr"]) else null
		if im == null or not im.get_used_rect().has_area(): return box
		im = im.get_region(im.get_used_rect())
		var hh := maxi(1, roundi(box.get_height() * 0.44)) # half the row's height, drawn x2 below like the others
		im.resize(maxi(1, im.get_width() * hh / im.get_height()), hh, Image.INTERPOLATE_NEAREST)
	if SC.mirror_of(str(u["id"]), form) == left: im.flip_x() # same rule as the still pictures: mirrored in the hub = turned on the left, others on the right
	im = im.get_region(im.get_used_rect())
	if dead:
		for y in im.get_height():
			for x in im.get_width():
				var c := im.get_pixel(x, y)
				if c.a > 0.0:
					var g := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
					im.set_pixel(x, y, Color(lerpf(g, 52.0 / 255.0, 0.45), lerpf(g, 58.0 / 255.0, 0.45), lerpf(g, 70.0 / 255.0, 0.45), c.a))
	var s := maxi(1, roundi(2.0 * _f))
	im.resize(im.get_width() * s, im.get_height() * s, Image.INTERPOLATE_NEAREST)
	box.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((box.get_width() - im.get_width()) / 2, maxi(0, box.get_height() - im.get_height())))
	if im.get_height() > box.get_height(): # a picture that goes on below the row: its last dots melt away, no hard cut
		for y in range(maxi(0, box.get_height() - _p(16.0) - s), box.get_height()):
			var a := _sm(float(box.get_height() - y / s * s) / (16.0 * _f))
			for x in box.get_width():
				var c := box.get_pixel(x, y)
				c.a *= a
				box.set_pixel(x, y, c)
	return box

static func _image(t: Texture2D) -> Image: # a copy of the picture's px
	var im: Image = t.get_image() if t != null else null
	if im == null: return null
	im = im.duplicate()
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	return im

func _icon(kind: String, dot: int) -> Image:
	var k := "%s:%d" % [kind, dot]
	if not _icons.has(k):
		var im := _image(load("res://data/ui_icons/px12s_%s.png" % kind))
		im.resize(im.get_width() * dot, im.get_height() * dot, Image.INTERPOLATE_NEAREST)
		_icons[k] = im
	return _icons[k]

static func _dots(on: Dictionary, w: int, h: int, dot: int, shadow: bool) -> Image: # on = {dot: colour}; dark edge of 1 dot round it
	var im := Image.create_empty(w * dot, h * dot, false, Image.FORMAT_RGBA8)
	var edge := {}
	for p in on:
		for a in [-1, 0, 1]:
			for b in [-1, 0, 1]: edge[p + Vector2i(a, b)] = true
	if shadow:
		for p in edge: im.fill_rect(Rect2i((p + Vector2i.ONE) * dot, Vector2i(dot, dot)), Color8(0, 0, 0, 110))
	for p in edge: im.fill_rect(Rect2i(p * dot, Vector2i(dot, dot)), EDGE)
	for p in on: im.fill_rect(Rect2i(p * dot, Vector2i(dot, dot)), on[p])
	return im

static func _digits(t: String, dot: int) -> Image:
	var on := {}
	var x0 := 1
	for ch in t:
		if not PX.G.has(ch): continue
		var g: Array = PX.G[ch]
		for y in 8:
			for x in g[y].length():
				if g[y][x] == "W": on[Vector2i(x0 + x, y + 1)] = Color8(222, 226, 232) if y < 6 else Color8(174, 178, 184)
		x0 += g[0].length() + 1
	return _dots(on, x0 + 1, 11, dot, true)

func _num(kind: String, v: float, dot: int) -> Image:
	var d := _digits(view.nfmt(v), dot)
	if kind == "": return d
	var ic := _icon(kind, dot)
	var im := Image.create_empty(ic.get_width() + dot + d.get_width(), maxi(ic.get_height(), d.get_height()), false, Image.FORMAT_RGBA8)
	_put(im, ic, 0, (im.get_height() - ic.get_height()) / 2)
	_put(im, d, ic.get_width() + dot, (im.get_height() - d.get_height()) / 2 + dot / 2)
	return im

func _arrow(right: bool, dot: int) -> Image:
	var c := OWN if right else FOE
	var on := {}
	for y in 7:
		for x in 7:
			if ARROW[y][x] == "W": on[Vector2i(x + 1, y + 1)] = c.lerp(Color.WHITE, 0.45) if y < 4 else c
	var im := _dots(on, 9, 9, dot, false)
	if not right: im.flip_x()
	return im

static func _put(to: Image, im: Image, x: int, y: int) -> void:
	to.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x, y))

func _bake(r: Dictionary) -> Image:
	var us: bool = r["side"] == 0
	var hits: Dictionary = r["hit"]
	var to: int = -1
	if hits.has(r["dead"]): to = r["dead"]
	else:
		for id in hits:
			if to < 0 or _sum(hits[id]) > _sum(hits[to]): to = id
	var dead: bool = to == r["dead"]
	var n := {}
	for id in (hits if hits.size() > 1 and not dead else {to: 1}): # several targets = the sum; one falls = its own number
		for k in hits[id]: n[k] = float(n.get(k, 0.0)) + float(hits[id][k])
	var o: Image = _bar.duplicate()
	var w := o.get_width()
	var h := o.get_height()
	var pad := _p(PAD)
	var pw := _p(PW)
	var mid := w - 2 * (pad + pw)
	var burn: bool = r["from"] < 0
	var a_x := pad if us else w - pad - pw
	if burn:
		var fl := _icon("burn", _d(4))
		_put(o, fl, a_x + (pw - fl.get_width()) / 2, maxi(0, (h - fl.get_height()) / 2))
	else: _put(o, _pic(r["from"], us, false), a_x, 0)
	_put(o, _pic(to, not us, dead), w - pad - pw if us else pad, 0)
	var g4 := _p(4.0)
	var g8 := _p(8.0)
	var ar := _arrow(us, _d(3))
	_put(o, ar, w - pad - pw - ar.get_width() - g4 if us else pad + pw + g4, (h - ar.get_height()) / 2)
	var side := ar.get_width() + g4
	var ps: Array = []
	var x := 0
	for dot in ([_d(3), _d(2)] if n.size() == 1 else [_d(2)]): # two numbers stay small
		ps = []
		var tw := g8 * (n.size() - 1)
		for k in ["atk", "shock", "burn"]:
			if n.has(k):
				ps.append(_num("" if burn else k, n[k], dot))
				tw += ps[-1].get_width()
		if tw <= mid - 2 * (side + g4):
			x = (w - tw) / 2
			break
		x = pad + pw + (0 if us else side) + (mid - side - tw) / 2 # the middle of the room the arrow leaves
	for p in ps:
		_put(o, p, x, (h - p.get_height()) / 2)
		x += p.get_width() + g8
	if hits.size() > 1:
		var c := _digits("×%d" % hits.size(), _d(2))
		_put(o, c, w - pad - c.get_width() if us else pad, h - c.get_height())
	return o
