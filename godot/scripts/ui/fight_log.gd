extends Control
# set 415h / 415i (owner 28 Dec, replaces the numbers and the small hits of K3): who made whom fall, 3 rows in the middle of the upper edge, newest on top.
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
const HIT := 0.17   # s from the start of a row to the blow: the striker rams the one who falls (owner 28 Dec)
const FLASH := 0.15
const GREY := 0.06   # the one who falls turns grey under the white

var view: Node = null # battle_view.gd
var rows: Array = []  # newest first: {n Control, p parts, us, solo, age, y, y0, y_age, a, a0, out}
var _new: Array = []  # falls that wait for their row: {from, to, us, burn}
var _last := {}       # uid -> its last damage event
var _next := 0.0
var _quiet := 0.0
var _f := 0.0         # screen height / 1061
var _tex := {}
var _pale := ShaderMaterial.new() # a picture as a plain white shape
var _icons := {}
var _todo: Array = [] # creatures whose pictures are not made yet: [id, 0 = the log's pictures | 1 = where its strikes start | 2 = where its chips stand], one per frame, a row that needs one earlier makes it itself
# set 416b (speed, same look): the px work runs beside the game (WorkerThreadPool); only reading the picture and handing it to the card stay here
var _jobs := {}       # uid -> {task, out}
var _old: Array = []  # tasks of a fight that is over: only waited for
static var _src := {} # path of a picture -> its px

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
	_drop_jobs()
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
	p["band"] = _part(n, _tex["half%s" % us] if solo else _tex["full"], 0) # no striker = only the half of the one who falls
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
	rows.push_front({"n": n, "p": p, "us": us, "solo": solo, "age": 0.0, "y": 0.0, "y0": 0.0, "y_age": T_PUSH, "a": FADE[0], "a0": FADE[0], "out": -1.0, "to": r["to"], "from": r["from"], "burn": r["burn"]})
	var i := 0
	for o in rows:
		if o["out"] >= 0.0: continue
		if i > 0:
			o["y0"] = _y(o)
			o["a0"] = _a(o)
			o["y"] = float(i)
			o["y_age"] = 0.0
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
	_work()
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

func _work() -> void:
	for i in range(_old.size() - 1, -1, -1):
		if WorkerThreadPool.is_task_completed(_old[i]):
			WorkerThreadPool.wait_for_task_completion(_old[i])
			_old.remove_at(i)
	for id in _jobs:
		if WorkerThreadPool.is_task_completed(_jobs[id]["task"]):
			_take(id)
			break # one creature per frame
	if _todo.is_empty(): return
	var next: Array = _todo.pop_front()
	var id: int = next[0]
	if not view.units.has(id): return
	if next[1] == 1:
		var on: Variant = view.stage.unit("battle", id) if view.stage != null else null
		if on != null and is_instance_valid(on["spr"]) and on["spr"].texture != null: view.AFX.body(on["spr"])
	elif next[1] == 2:
		var team: Variant = get_parent().get("_team") # battle_team.gd: the box round the creature, for its bars and chips
		if team != null and team.is_inside_tree(): team._body407(id)
	elif not _tex.has("u%d:live" % id) and not _jobs.has(id):
		var how := _how(id, view.units[id]["side"] == 0)
		var out := {}
		_jobs[id] = {"out": out, "task": WorkerThreadPool.add_task(func() -> void:
			for kind in ["live", "dead"]: out[kind] = _paint(how, kind))}

func _take(id: int) -> void: # a finished pair of pictures (waits if it is not finished yet)
	var j: Dictionary = _jobs[id]
	_jobs.erase(id)
	WorkerThreadPool.wait_for_task_completion(j["task"])
	for kind in j["out"]: _tex["u%d:%s" % [id, kind]] = _t(j["out"][kind])

func _drop_jobs() -> void:
	for id in _jobs: _old.append(_jobs[id]["task"])
	_jobs = {}

func _exit_tree() -> void:
	_drop_jobs()
	for t in _old: WorkerThreadPool.wait_for_task_completion(t)
	_old = []

# one row at its age: where every part is and how much of it is seen (offsets in px of a 1061 px high screen)
func _draw_row(o: Dictionary) -> void:
	var one := get_viewport().get_final_transform().get_scale().x # screen px per unit here
	var t: float = o["age"]
	var dir := 1.0 if o["us"] else -1.0 # from the striker to the one who falls
	var k := t - HIT                    # s since the blow
	var hit_now := k >= 0.0
	var white := clampf(1.0 - k / FLASH, 0.0, 1.0) if hit_now else 0.0
	var shake := dir * 11.0 * exp(-k * 13.0) * cos(k * 40.0) if hit_now else 0.0
	var by := 16.0 * (1.0 - _ease(k / 0.18)) if hit_now else lerpf(-64.0, 16.0, _rush(t / HIT))
	var arrow := _ease(k / 0.1) if hit_now else 0.0
	var p: Dictionary = o["p"]
	var n: Control = o["n"]
	n.size = Vector2(_w(), _p(H)) / one
	n.position = Vector2(roundf((size.x * one - _w()) * 0.5), roundf((TOP + _y(o) * (H + GAP)) * _f)) / one
	n.modulate.a = _ease(t / 0.08) * _a(o) * (1.0 if o["out"] < 0.0 else 1.0 - pow(o["out"] / T_OUT, 2.0))
	_at(p["band"], 0.0, 1.0, one)
	_at(p["flash"], 0.0, 0.62 * white * white, one)
	if not o["solo"]:
		_at(p["arrow"], -dir * 14.0 * (1.0 - arrow), arrow, one)
		_at(p["by"], dir * by, clampf(t / 0.07, 0.0, 1.0), one)
	_at(p["live"], shake, 0.0 if k >= GREY else 1.0, one)
	_at(p["dead"], shake, 1.0 if k >= GREY else 0.0, one)
	_at(p["pale"], shake, white, one)

func _at(r: TextureRect, dx: float, a: float, one: float) -> void:
	r.visible = a > 0.0
	if not r.visible: return
	r.modulate.a = a
	r.size = Vector2(r.texture.get_size()) / one
	r.position = (r.get_meta("at") + Vector2(roundf(dx * _f), 0.0)) / one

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
	_drop_jobs()
	_bands()

func prepare() -> void: # at the start of a fight, so that the first row does not stop it
	if not is_inside_tree() or view == null: return
	_fit()
	for i in 3:
		for id in view.units: _todo.append([id, i])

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
	if not _tex.has(k) and _jobs.has(id): _take(id)
	if not _tex.has(k): _tex[k] = _t(_paint(_how(id, left), kind))
	return _tex[k]

const LOOK := {"B5": Vector2i(7, 11)} # 415m: its wings are above its head: the row looks this many dots further towards its face and down
func _how(id: int, left: bool) -> Dictionary: # all that a picture hangs on, read here; _paint may run beside the game
	var u: Dictionary = view.units[id]
	var how := {"f": _f, "w": _p(PW), "h": _p(H), "soft": _p(16.0), "left": left, "look": LOOK.get(str(u["id"]), Vector2i.ZERO), "im": null, "field": false}
	var form := SC.form_of(str(u["id"]), int(u["level"]))
	var im := _px(SC.unit_pic(str(u["id"]), form))
	if im == null: # no hub picture in the game yet (bosses): what stands on the field, made small enough
		var on: Variant = view.stage.unit("battle", id) if view.stage != null else null
		im = _image(on["spr"].texture) if on != null and is_instance_valid(on["spr"]) else null
		how["field"] = true
	how["im"] = im
	how["flip"] = SC.mirror_of(str(u["id"]), form) == left # same rule as the still pictures: mirrored in the hub = turned on the left, others on the right
	return how

static func _px(t: Texture2D) -> Image: # the px of a picture, read from the card once; only read, never changed
	if t == null or t.resource_path == "": return _image(t)
	if not _src.has(t.resource_path): _src[t.resource_path] = _image(t)
	return _src[t.resource_path]

static func _paint(how: Dictionary, kind: String) -> Image:
	var _f: float = how["f"]
	var left: bool = how["left"]
	var box := Image.create_empty(how["w"], how["h"], false, Image.FORMAT_RGBA8)
	if how["im"] == null: return box
	var im: Image = how["im"].duplicate()
	if how["field"]:
		if not im.get_used_rect().has_area(): return box
		im = im.get_region(im.get_used_rect())
		var hh := maxi(1, roundi(box.get_height() * 0.44)) # half the row's height, drawn x2 below like the others
		im.resize(maxi(1, im.get_width() * hh / im.get_height()), hh, Image.INTERPOLATE_NEAREST)
	if how["flip"]: im.flip_x()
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
	var look: Vector2i = how["look"] * s
	if left: look.x = -look.x # the face is towards the middle
	box.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((box.get_width() - im.get_width()) / 2 + look.x, maxi(0, box.get_height() - im.get_height()) - look.y))
	if look.x != 0 and (im.get_width() - box.get_width()) / 2 + absi(look.x) > 0: # its back goes on past the room: the last dots melt away there too
		var soft := 10 * s
		for i in mini(soft, box.get_width()):
			var a := _sm((float(i / s) + 0.5) * s / soft)
			for y in box.get_height():
				var x := i if left else box.get_width() - 1 - i
				var c := box.get_pixel(x, y)
				c.a *= a
				box.set_pixel(x, y, c)
	if im.get_height() - look.y > box.get_height(): # a picture that goes on below the row: its last dots melt away, no hard cut
		for y in range(maxi(0, box.get_height() - int(how["soft"]) - s), box.get_height()):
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
