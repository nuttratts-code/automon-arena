# set 416b item 3 (+ the rest of item 2: the tribe columns are made while the game loads): applied once to the sample
exec(open(__file__.replace("fix3.py", "edit.py"), encoding="utf8").read())
edit("attack_fx.gd", [
('''		m.mesh = ImmediateMesh.new()
''', '''		m.mesh = ArrayMesh.new()
'''),
('''		if not _q.has(k): _q[k] = [[Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0)]]
''', '''		if not _q.has(k): quads(k).add(Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0))
'''),
('''static func _up() -> Vector3:
	var p := deg_to_rad(PITCH)
	return Vector3(0.0, cos(p), -sin(p))
static func _to_cam() -> Vector3:
	var p := deg_to_rad(PITCH)
	return Vector3(0.0, sin(p), cos(p))

var _q := {} # material key → [[a, b, c, d, colour], …] quads collected for this picture
''', '''static var _up_v := Vector3(0.0, cos(deg_to_rad(PITCH)), -sin(deg_to_rad(PITCH)))
static var _cam_v := Vector3(0.0, sin(deg_to_rad(PITCH)), cos(deg_to_rad(PITCH)))
static func _up() -> Vector3: return _up_v
static func _to_cam() -> Vector3: return _cam_v

# set 416b (speed): the quads of a material as whole lists, sent in one go
class Quads extends RefCounted:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var u := PackedVector2Array() # UV2, the balls only
	func add(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, col: Color) -> void:
		v.push_back(p0); v.push_back(p1); v.push_back(p2); v.push_back(p3)
		c.push_back(col); c.push_back(col); c.push_back(col); c.push_back(col)
	func add2(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, col: Color, uv2: Vector2) -> void:
		add(p0, p1, p2, p3, col)
		u.push_back(uv2); u.push_back(uv2); u.push_back(uv2); u.push_back(uv2)

var _q := {} # material key → Quads collected for this picture

func quads(key: Variant) -> Quads:
	var l: Quads = _q.get(key)
	if l == null:
		l = Quads.new()
		_q[key] = l
	return l
'''),
('''	if not _q.has(key):
		_q[key] = []
	_q[key].append([a, b, c, d, col])
''', '''	quads(key).add(a, b, c, d, col)
'''),
('''		var f := func(p: Vector2) -> Vector3: return at + Vector3.RIGHT * p.x + up * p.y
		_quad(key, f.call(p0 - s0), f.call(p0 + s0), f.call(p1 + s1), f.call(p1 - s1), col)
''', '''		var a0 := p0 - s0
		var a1 := p0 + s0
		var b1 := p1 + s1
		var b0 := p1 - s1
		_quad(key, at + Vector3.RIGHT * a0.x + up * a0.y, at + Vector3.RIGHT * a1.x + up * a1.y, at + Vector3.RIGHT * b1.x + up * b1.y, at + Vector3.RIGHT * b0.x + up * b0.y, col)
'''),
('''	var im: ImmediateMesh = node.mesh
	im.clear_surfaces()
	for key in order:
		if not _q.has(key):
			continue
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _mats[key])
		for q in _q[key]:
			im.surface_set_color(q[4])
			for i in [0, 1, 2, 0, 2, 3]:
				im.surface_set_color(q[4])
				if q.size() > 5: im.surface_set_uv2(q[5])
				im.surface_set_uv([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)][i])
				im.surface_add_vertex(q[i])
		im.surface_end()
''', '''	var im: ArrayMesh = node.mesh
	if im.get_surface_count() > 0: im.clear_surfaces()
	for key in order:
		var q: Quads = _q.get(key)
		if q == null: continue
		var ar := []
		ar.resize(Mesh.ARRAY_MAX)
		ar[Mesh.ARRAY_VERTEX] = q.v
		ar[Mesh.ARRAY_COLOR] = q.c
		if q.u.size() == q.v.size(): ar[Mesh.ARRAY_TEX_UV2] = q.u
		FIRE.V8.corners(ar, q.v.size() / 4)
		im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
		im.surface_set_material(im.get_surface_count() - 1, _mats[key])
'''),
])
edit("afx_bolt.gd", [
('''	for k in under + over: fx._q[k] = [[Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0)]]
''', '''	for k in under + over: fx.quads(k).add(Vector3.ZERO, Vector3.RIGHT * 0.1, Vector3(0.1, 0.1, 0), Vector3.UP * 0.1, Color(0, 0, 0, 0))
'''),
('''	if not fx._q.has(key): fx._q[key] = []
	fx._q[key].append([at - x + y, at + x + y, at + x - y, at - x - y, Color(hot, 0, 0, clampf(al, 0.0, 1.0)), Vector2(sd, t)])
''', '''	fx.quads(key).add2(at - x + y, at + x + y, at + x - y, at - x - y, Color(hot, 0, 0, clampf(al, 0.0, 1.0)), Vector2(sd, t))
'''),
('''	for i in n - 1:
		if gaps > 0.0 and rng.randf() < gaps: continue
		var a: Vector3 = pts[i]
''', '''	var keys := ["y1", "y2", "y3"] if back else ["z1", "z2", "z3"]
	for i in n - 1:
		if gaps > 0.0 and rng.randf() < gaps: continue
		var a: Vector3 = pts[i]
'''),
('''			fx._quad(("y%d" if back else "z%d") % (k + 1), a1''', '''			fx._quad(keys[k], a1'''),
])
L = open(D + "afx_look8.gd", encoding="utf8", newline="").read().replace("\r\n", "\n")
i = L.index("static func _build("); j = L.index("# the burnt mark (fire forms 2 + 3")
edit("afx_look8.gd", [
(L[i:j], '''static func corners(ar: Array, n: int) -> void: # UV + order of n cards whose corners stand one after the other
	if _uv.size() < n * 4: _grow(maxi(n, 4096))
	ar[Mesh.ARRAY_TEX_UV] = _uv.slice(0, n * 4)
	ar[Mesh.ARRAY_INDEX] = _ix.slice(0, n * 6)

# set 416b (speed): the cards as five lists, one entry per card
class Cols extends RefCounted:
	var v := PackedVector3Array()
	var a := PackedColorArray()
	var b := PackedColorArray()
	var c := PackedColorArray()
	var d := PackedColorArray()
	func add(p: Vector3, x: Color, y: Color, z: Color, w: Color) -> void:
		v.push_back(p); a.push_back(x); b.push_back(y); c.push_back(z); d.push_back(w)
	func join(o: Cols) -> void:
		v.append_array(o.v); a.append_array(o.a); b.append_array(o.b); c.append_array(o.c); d.append_array(o.d)

# all first corners, then all second ones …: the lists are just put behind each other four times. The order of the cards stays
static var _four := {} # number of cards → [UV, index list]
static func _corners4(n: int) -> Array:
	if not _four.has(n):
		if _four.size() > 80: _four.clear()
		var uv := PackedVector2Array()
		for q in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			var one := PackedVector2Array()
			one.resize(n)
			one.fill(q)
			uv.append_array(one)
		var ix := PackedInt32Array()
		ix.resize(n * 6)
		var q := 0
		for i in n:
			ix[q] = i; ix[q + 1] = i + n; ix[q + 2] = i + 2 * n; ix[q + 3] = i; ix[q + 4] = i + 2 * n; ix[q + 5] = i + 3 * n
			q += 6
		_four[n] = [uv, ix]
	return _four[n]

static func _x4(l: PackedColorArray) -> PackedColorArray:
	var out := l.duplicate()
	for i in 3: out.append_array(l)
	return out

static func _build(fx: Node3D, mesh: ArrayMesh, key: String, list: Variant) -> void: # list = Cols, or an Array of [foot, CUSTOM0, CUSTOM1, CUSTOM2, colour]
	var l: Cols
	if list is Array:
		l = Cols.new()
		for q: Array in list: l.add(q[0], q[1], q[2], q[3], q[4])
	else: l = list
	var n := l.v.size()
	if n == 0: return
	var ve := l.v.duplicate()
	for i in 3: ve.append_array(l.v)
	var co: Array = _corners4(n)
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = ve
	ar[Mesh.ARRAY_COLOR] = _x4(l.d)
	ar[Mesh.ARRAY_TEX_UV] = co[0]
	ar[Mesh.ARRAY_INDEX] = co[1]
	var cu := [l.a, l.b, l.c]
	var fl := 0
	for j in 3:
		ar[Mesh.ARRAY_CUSTOM0 + j] = _x4(cu[j]).to_byte_array().to_float32_array()
		fl |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + Mesh.ARRAY_FORMAT_CUSTOM_BITS * j)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, fl)
	fx._mats[key].set_shader_parameter("up_v", fx._up())
	mesh.surface_set_material(mesh.get_surface_count() - 1, fx._mats[key])

'''),
])
edit("afx_swirl.gd", [
('''	var r := _ball(f) * 0.50
	var out := []
''', '''	var r := _ball(f) * 0.50
	var out := V8.Cols.new()
'''),
('''	var px := minf(float(f["px"]), 0.05)
	var sp := []
''', '''	var px := minf(float(f["px"]), 0.05)
	var sp := V8.Cols.new()
'''),
('static func _square(out: Array, foot', 'static func _square(out: V8.Cols, foot'),
('''	out.append([foot, Color(10.0, sd * 91.0, born, minf(life, 0.93 - born)), Color(o.x, o.y, px * n, ground), Color(v.x, v.y, drag, weight), Color(px * 5.0, 1, 1, 1)])

''', '''	out.add(foot, Color(10.0, sd * 91.0, born, minf(life, 0.93 - born)), Color(o.x, o.y, px * n, ground), Color(v.x, v.y, drag, weight), Color(px * 5.0, 1, 1, 1))

# set 416b (speed): the pieces of the flame ribbons. Only one column is really different from piece to piece, it is made once for each form
static var _rib_a := {}
static func _ribs(foot: Vector3, bits: float, many: int, cut: int, b: Color, lo: float, hi: float, px: float) -> V8.Cols:
	var key := [bits, many, cut]
	if not _rib_a.has(key):
		var l := PackedColorArray()
		for i in many:
			for k in cut:
				for r in ROWS: l.push_back(Color(20.0 + bits, i, float(k) / cut, float(k + 1) / cut))
		_rib_a[key] = l
	var out := V8.Cols.new()
	var n := many * cut * ROWS
	out.v.resize(n)
	out.v.fill(foot)
	out.a = (_rib_a[key] as PackedColorArray).duplicate()
	out.b.resize(n)
	out.b.fill(b)
	for r in ROWS: out.c.push_back(Color(lo, hi, px, r))
	while out.c.size() < n: out.c.append_array(out.c.slice(0, n - out.c.size()))
	out.d.resize(n)
	out.d.fill(Color(1, 1, 1, 1))
	return out

'''),
('''	var rib := []
	var ball''', '''	var ball'''),
('''	for i in many:
		for k in cut:
			for r in ROWS:
				rib.append([foot, Color(20.0 + bits, i, float(k) / cut, float(k + 1) / cut), Color(ball, tall, sd, many), Color(lo, hi, px, r), Color(1, 1, 1, 1)])
	var front := rib.duplicate()
	var heart''', '''	var rib := _ribs(foot, bits, many, cut, Color(ball, tall, sd, many), lo, hi, px)
	var front := V8.Cols.new()
	var heart'''),
('''	front.push_front([foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
	if lv == 2:
''', '''	if lv == 2:
'''),
('''		front.push_front([foot, Color(60, sd * 50.0, 0, 0), Color(d.x, d.dot(fx._up()), TAIL, ball), Color(heart.y, 0, 0, 0), Color(1, 1, 1, 1)])
''', '''		front.add(foot, Color(60, sd * 50.0, 0, 0), Color(d.x, d.dot(fx._up()), TAIL, ball), Color(heart.y, 0, 0, 0), Color(1, 1, 1, 1))
	front.add(foot, Color(40.0 + bits, 0, 0, 0), Color(ball, tall, sd, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1))
	front.join(rib)
'''),
('''		front.append([foot, Color(11, s.randf()''', '''		front.add(foot, Color(11, s.randf()'''),
('''Color(d.x, d.y, s.randf_range(9.0, 17.0) * bz, 0), Color(1, 1, 1, 1)])''', '''Color(d.x, d.y, s.randf_range(9.0, 17.0) * bz, 0), Color(1, 1, 1, 1))'''),
('''	front.append([foot, Color(12, 0, 0, 0), Color(heart.x, heart.y, 1.15 * hw * bz, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1)])
''', '''	front.add(foot, Color(12, 0, 0, 0), Color(heart.x, heart.y, 1.15 * hw * bz, 0), Color(0, 0, 0, 0), Color(1, 1, 1, 1))
'''),
])
# item 2, the rest: the tribe columns are made while the game loads, not at the first press
edit("battle.gd", [
('''func _tribe_cols() -> void:   # a new match
	if _cols.is_empty():
''', '''func make_cols() -> void: # set 416b: called while the game loads (app.gd), so that the first press does not wait for it
	if _cols.is_empty():
'''),
('''			_cols.append(c)
	var on: Array''', '''			c.visible = false
			_cols.append(c)

func _tribe_cols() -> void:   # a new match
	make_cols()
	var on: Array'''),
])
edit("app.gd", [('''	battle.view.fx_prepare() # 411zzn: once, before the first picture
''', '''	battle.view.fx_prepare() # 411zzn: once, before the first picture
	battle.make_cols() # 416b: this too
''')])
print("ok")
