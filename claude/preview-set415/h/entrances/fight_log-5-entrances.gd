extends Control
# set 415h (owner 28 Dec, replaces the numbers and the small hits of K3): who made whom fall, 3 rows in the middle of the upper edge, newest on top.
# Ours always left + blue, the foe always right + red, the arrow points to the one who falls and turns grey. Every fall = one row, the same at every speed.
# Burn = a flame in the striker's place. No striker (storm …) = only the one who falls, the other half empty.
# Several at once come one after another (T_NEXT), none is dropped. A row stays until new ones push it out; QUIET s without a new row = all fade out
# (a pause of the fight stops that count). All sizes are px of a screen 1061 px high; every part is a picture in whole screen px, moved, never scaled.

const SC := preload("res://scripts/ui/shop_card.gd")
const PAD := 56.0   # the fade at both ends
const PW := 92.0    # room of a picture
const MID := 64.0   # room of the arrow
const H := 54.0
const GAP := 8.0
const TOP := 22.0
const CUT := 30.0   # slant of the fade at the two cut corners (top left, bottom right)
const REACH := 78.0 # PW / 2 + MID / 2: the side colours are gone where they meet
const OWN := Color8(77, 143, 242) # battle_team.gd OWN_COL / FOE_COL
const FOE := Color8(235, 77, 87)
const OWN_DEEP := Color8(16, 62, 190)
const FOE_DEEP := Color8(176, 22, 40)
const NIGHT := Color8(10, 14, 22)
const EDGE := Color8(12, 16, 22)
const ARROW := ["...W...", "...WW..", "WWWWWW.", "WWWWWWW", "WWWWWW.", "...WW..", "...W..."]
const FADE := [1.0, 0.88, 0.72]
const T_PUSH := 0.17
const T_OUT := 0.2
const T_NEXT := 0.25 # several falls at once
const QUIET := 3.0
const HIT := [0.0, 0.17, 0.15, 0.13, 0.08, 0.15] # s from the start of a row to the blow, per entrance
const FLASH := 0.15
const GREY := 0.06   # the one who falls turns grey under the white

var view: Node = null # battle_view.gd
var how := 1          # entrance: 0 plain fade (415g) · 1 the striker rams · 2 both halves clash · 3 drops from the edge · 4 the fallen first, then who did it · 5 a white line that opens
var rows: Array = []  # newest first: {n Control, p parts, us, solo, how, age, y, y0, y_age, a, a0, out}
var _new: Array = []  # falls that wait for their row: {from, to, us, burn}
var _last := {}       # uid -> its last damage event
var _next := 0.0
var _quiet := 0.0
var _f := 0.0         # screen height / 1061
var _tex := {}
var _pale := ShaderMaterial.new() # a picture as a plain white shape
var _icons := {}
var _todo: Array = [] # creatures whose pictures are not made yet: one per frame, a row that needs one earlier makes it itself

func _init() -> void:
	name = "FightLog"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pale.shader = Shader.new()
	_pale.shader.code = "shader_type canvas_item; void fragment() { COLOR = vec4(1.0, 1.0, 1.0, COLOR.a); }"

func clear() -> void:
	for r in rows: r["n"].queue_free()
	rows = []
	_new = []
	_last = {}
	_todo = []
	_quiet = 0.0
	_next = 0.0
	for k in _tex.keys():
		if k is String and k.begins_with("u"): _tex.erase(k) # the next fight has other creatures under the same uid

# ---------- what happens in the fight (battle_view.apply) ----------
func hit(e: Dictionary) -> void:
	if float(e["amount"]) > 0.0: _last[int(e["to"])] = e

func fall(e: Dictionary) -> void:
	var id := int(e["who"])
	var v: Variant = view.units.get(id)
	if v == null: return
	var b: Dictionary = _last.get(id, {})
	var a: Variant = view.units.get(int(b["from"])) if b.get("from") != null else null
	var by := int(b["from"]) if a != null and a["side"] != v["side"] else -1
	_new.append({"from": by, "to": id, "us": int(v["side"]) == 1, "burn": by < 0 and str(b.get("why", "")) == "burn"})

func flush() -> void: pass # battle_view calls it after the events of a frame; the rows come out of _step

# ---------- rows on the screen ----------
func _push(r: Dictionary) -> void:
	_fit()
	_quiet = 0.0
	var solo: bool = r["from"] < 0 and not r["burn"]
	var us: bool = r["us"]
	var n := Control.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.modulate.a = 0.0
	add_child(n)
	var w := _w()
	var kx := _p(PAD) if us else w - _p(PAD) - _p(PW)
	var vx := w - _p(PAD) - _p(PW) if us else _p(PAD)
	var p := {}
	p["one"] = _part(n, _tex["half%s" % us], 0) # the half of the one who falls
	if not solo:
		p["mine"] = _part(n, _tex["half%s" % (not us)], 0)
		p["full"] = _part(n, _tex["full"], 0)
	p["flash"] = _part(n, _tex["half%s" % us] if solo else _tex["full"], 0)
	p["flash"].material = _pale
	if not solo:
		var ar := _arrow_tex(us)
		p["arrow"] = _part(n, ar, (w - ar.get_width()) / 2, (_p(H) - ar.get_height()) / 2)
		p["by"] = _part(n, _flame_tex() if r["burn"] else _pic(r["from"], us, "live"), kx)
	p["live"] = _part(n, _pic(r["to"], not us, "live"), vx)
	p["dead"] = _part(n, _pic(r["to"], not us, "dead"), vx)
	p["pale"] = _part(n, _pic(r["to"], not us, "live"), vx)
	p["pale"].material = _pale
	rows.push_front({"n": n, "p": p, "us": us, "solo": solo, "how": how, "age": 0.0, "y": 0.0, "y0": 0.0, "y_age": T_PUSH, "a": FADE[0], "a0": FADE[0], "out": -1.0, "to": r["to"], "from": r["from"], "burn": r["burn"]})
	var i := 0
	for o in rows:
		if o["out"] >= 0.0: continue
		if i > 0:
			o["y0"] = _y(o)
			o["a0"] = _a(o)
			o["y"] = float(i)
			o["y_age"] = -0.08 if how == 3 else 0.0 # a row that drops pushes the others when it lands
			if i < FADE.size(): o["a"] = FADE[i]
			else: o["out"] = 0.0
		i += 1

func _part(n: Control, t: Texture2D, x: int, y := 0) -> TextureRect:
	var r := TextureRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture = t
	r.set_meta("at", Vector2(x, y))
	n.add_child(r)
	return r

func _y(o: Dictionary) -> float: return lerpf(o["y0"], o["y"], _ease(o["y_age"] / T_PUSH))
func _a(o: Dictionary) -> float: return lerpf(o["a0"], o["a"], _ease(o["y_age"] / T_PUSH))
static func _ease(x: float) -> float: return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), 3.0)
static func _rush(x: float) -> float: return pow(clampf(x, 0.0, 1.0), 2.2) # slow, then fast into the blow
static func _sm(v: float) -> float: return smoothstep(0.0, 1.0, v)

func _process(delta: float) -> void: _step(delta)

func _step(delta: float) -> void:
	if not _todo.is_empty():
		var id: int = _todo.pop_front()
		if view.units.has(id):
			for kind in ["live", "dead"]: _pic(id, view.units[id]["side"] == 0, kind)
	_next -= delta
	if not _new.is_empty() and _next <= 0.0 and is_inside_tree():
		_next = T_NEXT
		_push(_new.pop_front())
	if rows.is_empty(): return
	if view != null and (view.playing or view.is_ended): _quiet += delta
	if not is_equal_approx(_f, _now_f()): # the window changed: the pictures no longer fit
		for o in rows: o["n"].queue_free()
		rows = []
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
		_draw_row(o)
	rows = keep

# one row at its age: where every part is and how much of it is seen (offsets in px of a 1061 px high screen)
func _draw_row(o: Dictionary) -> void:
	var one := get_viewport().get_final_transform().get_scale().x # screen px per unit here
	var t: float = o["age"]
	var st: int = o["how"]
	var dir := 1.0 if o["us"] else -1.0 # from the striker to the one who falls
	var k := t - float(HIT[st])         # s since the blow
	var white := clampf(1.0 - k / FLASH, 0.0, 1.0) if k >= 0.0 and st > 0 else 0.0
	var shake := dir * 11.0 * exp(-k * 13.0) * cos(k * 40.0) if k >= 0.0 and st > 0 else 0.0
	var seen := _ease(t / 0.08)
	var row := Vector2.ZERO
	var by := 0.0
	var by_a := 1.0
	var half := 0.0   # both halves away from the middle
	var full := 1.0   # the whole band; the rest = the half of the one who falls
	var arrow := 0.0 if k < 0.0 else _ease(k / 0.1)
	var arrow_x := -dir * 14.0 * (1.0 - arrow)
	var open := 1.0
	var line := 0.0
	match st:
		0:
			seen = _ease(t / 0.15)
			row.x = -dir * 12.0 * (1.0 - seen)
			arrow = 1.0
			arrow_x = 0.0
		1:
			by = lerpf(-64.0, 16.0, _rush(t / HIT[1])) if k < 0.0 else 16.0 * (1.0 - _ease(k / 0.18))
			by_a = clampf(t / 0.07, 0.0, 1.0)
		2:
			half = 90.0 * (1.0 - _rush(t / HIT[2]))
			full = 0.0 if k < 0.0 else 1.0
			by = -9.0 * exp(-k * 13.0) * absf(sin(k * 24.0)) if k >= 0.0 else 0.0
		3:
			row.y = -(H + TOP) * (1.0 - _rush(t / HIT[3])) if k < 0.0 else 7.0 * exp(-k * 14.0) * sin(k * 36.0)
			seen = 1.0
			arrow = 1.0
			arrow_x = 0.0
		4:
			var q := t - 0.26
			full = _ease(q / 0.1)
			by = -46.0 * (1.0 - _ease(q / 0.16))
			by_a = clampf(q / 0.08, 0.0, 1.0)
			arrow = _ease((q - 0.05) / 0.1)
			arrow_x = -dir * 14.0 * (1.0 - arrow)
		5:
			open = lerpf(0.06, 1.0, _rush((t - 0.05) / (HIT[5] - 0.05)))
			seen = _ease(t / 0.04)
			line = 1.0 - _ease((t - 0.05) / (HIT[5] - 0.05))
			arrow = 1.0
			arrow_x = 0.0
	var p: Dictionary = o["p"]
	var solo: bool = o["solo"]
	var grey := st == 0 or k >= GREY
	var vx := shake
	var w := _w()
	var cut := roundi(_p(H) * (1.0 - open) * 0.5) # entrance 5: what is still closed above and below
	var n: Control = o["n"]
	n.clip_contents = cut > 0
	n.size = Vector2(w, _p(H) - 2 * cut) / one
	n.position = Vector2(roundf((size.x * one - w) * 0.5 + row.x * _f), roundf((TOP + _y(o) * (H + GAP) + row.y) * _f) + cut) / one
	n.modulate.a = seen * _a(o) * (1.0 if o["out"] < 0.0 else 1.0 - pow(o["out"] / T_OUT, 2.0))
	if solo: _at(p["one"], dir * half, 1.0, cut, one)
	else:
		_at(p["one"], dir * half, 1.0 - full, cut, one)
		_at(p["mine"], -dir * half, 1.0 - full if st == 2 else 0.0, cut, one)
		_at(p["full"], 0.0, full, cut, one)
		_at(p["arrow"], arrow_x, arrow, cut, one)
		_at(p["by"], dir * by - dir * half, by_a, cut, one)
	_at(p["flash"], 0.0, maxf(line, 0.62 * white * white), cut, one)
	_at(p["live"], vx + dir * half, 0.0 if grey else 1.0, cut, one)
	_at(p["dead"], vx + dir * half, 1.0 if grey else 0.0, cut, one)
	_at(p["pale"], vx + dir * half, white, cut, one)

func _at(r: TextureRect, dx: float, a: float, cut: int, one: float) -> void:
	r.visible = a > 0.0
	if not r.visible: return
	r.modulate.a = a
	r.size = Vector2(r.texture.get_size()) / one
	r.position = (r.get_meta("at") + Vector2(roundf(dx * _f), -cut)) / one

# SAMPLE ONLY (415h, goes when an entrance is picked): 1 to 5 in the fight = that entrance, shown at once
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or not is_visible_in_tree() or view == null: return
	var pk := (e as InputEventKey).physical_keycode
	if pk < KEY_1 or pk > KEY_5: return
	how = pk - KEY_0
	var ids := [-1, -1]
	for id in view.units: ids[view.units[id]["side"]] = id
	if ids.min() < 0: return
	_new.append({"from": rows[0]["from"], "to": rows[0]["to"], "us": rows[0]["us"], "burn": rows[0]["burn"]} if not rows.is_empty() else {"from": ids[0], "to": ids[1], "us": true, "burn": false})

# ---------- the pictures ----------
func _now_f() -> float:
	return float(get_viewport().get_visible_rect().size.y) * get_viewport().get_final_transform().get_scale().y / 1061.0

func _p(x: float) -> int: return roundi(x * _f)
func _d(k: int) -> int: return maxi(2, roundi(k * _f))
func _w() -> int: return 2 * (_p(PAD) + _p(PW)) + _p(MID)

func _fit() -> void:
	if _tex.has("full") and is_equal_approx(_f, _now_f()): return
	_f = _now_f()
	_tex = {}
	_bands()

func prepare() -> void: # at the start of a fight, so that the first row does not stop it
	if not is_inside_tree() or view == null: return
	_fit()
	for id in view.units: _todo.append(id)

func _bands() -> void: # side colour behind each picture, dark middle, nothing at the ends; the fade runs slanted at the two cut corners
	var w := _w()
	var h := _p(H)
	var full := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var pad := PAD * _f
	var core := pad + PW * _f * 0.5
	for x in w:
		var left := x < w / 2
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
			full.set_pixel(x, y, col)
	_tex["full"] = _t(full)
	for us in [true, false]: # only the half of the one who falls (right when we strike), it melts away towards the middle
		var im: Image = full.duplicate()
		for x in w:
			var far := float(x if us else w - 1 - x) - w * 0.5 # px from the middle into the kept half
			var a := _sm((far + 34.0 * _f) / (60.0 * _f))
			if a >= 1.0: continue
			for y in h:
				var c := im.get_pixel(x, y)
				var side := c if (x < w / 2) != us else NIGHT
				im.set_pixel(x, y, Color(side.r, side.g, side.b, c.a * a))
		_tex["half%s" % us] = _t(im)

static func _t(im: Image) -> ImageTexture: return ImageTexture.create_from_image(im)

func _pic(id: int, left: bool, kind: String) -> Texture2D: # hub picture of the form in use, facing the middle, whole px, cut at the row's bottom
	var k := "u%d:%s" % [id, kind]
	if not _tex.has(k): _tex[k] = _t(_pic_image(id, left, kind))
	return _tex[k]

func _pic_image(id: int, left: bool, kind: String) -> Image:
	var box := Image.create_empty(_p(PW), _p(H), false, Image.FORMAT_RGBA8)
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
	if kind == "dead":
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

func _arrow(right: bool, dot: int) -> Image:
	var c := OWN if right else FOE
	var on := {}
	for y in 7:
		for x in 7:
			if ARROW[y][x] == "W": on[Vector2i(x + 1, y + 1)] = c.lerp(Color.WHITE, 0.45) if y < 4 else c
	var im := _dots(on, 9, 9, dot, false)
	if not right: im.flip_x()
	return im

func _flame_tex() -> Texture2D: # the burn icon in the striker's room
	if not _tex.has("flame"):
		var box := Image.create_empty(_p(PW), _p(H), false, Image.FORMAT_RGBA8)
		var fl := _icon("burn", _d(4))
		box.blit_rect(fl, Rect2i(Vector2i.ZERO, fl.get_size()), Vector2i((box.get_width() - fl.get_width()) / 2, maxi(0, (box.get_height() - fl.get_height()) / 2)))
		_tex["flame"] = _t(box)
	return _tex["flame"]

func _arrow_tex(right: bool) -> Texture2D:
	var k := "arrow%s" % right
	if not _tex.has(k): _tex[k] = _t(_arrow(right, _d(3)))
	return _tex[k]
