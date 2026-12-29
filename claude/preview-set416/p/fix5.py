# set 416b item 5: applied once to the sample (kept as the exact change list for the port)
exec(open(__file__.replace("fix5.py", "edit.py"), encoding="utf8").read())
edit("fight_log.gd", [
('''var _todo: Array = [] # creatures whose pictures are not made yet: one per frame, a row that needs one earlier makes it itself
''', '''var _todo: Array = [] # creatures whose pictures are not made yet: [id, 0 = the log's pictures | 1 = where its strikes start | 2 = where its chips stand], one per frame, a row that needs one earlier makes it itself
# set 416b (speed, same look): the px work runs beside the game (WorkerThreadPool); only reading the picture and handing it to the card stay here
var _jobs := {}       # uid -> {task, out}
var _old: Array = []  # tasks of a fight that is over: only waited for
static var _src := {} # path of a picture -> its px
'''),
('''	_todo = []
	_quiet = 0.0
''', '''	_todo = []
	_drop_jobs()
	_quiet = 0.0
'''),
('''	if not _todo.is_empty():
		var id: int = _todo.pop_front()
		if view.units.has(id):
			for kind in ["live", "dead"]: _pic(id, view.units[id]["side"] == 0, kind)
''', '''	_work()
'''),
('''# one row at its age: where every part''', '''func _work() -> void:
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

# one row at its age: where every part'''),
('''	_f = _now_f()
	_tex = {}
''', '''	_f = _now_f()
	_tex = {}
	_drop_jobs()
'''),
('''	for id in view.units: _todo.append(id)
''', '''	for i in 3:
		for id in view.units: _todo.append([id, i])
'''),
('''	if not _tex.has(k): _tex[k] = _t(_pic_image(id, left, kind))
''', '''	if not _tex.has(k) and _jobs.has(id): _take(id)
	if not _tex.has(k): _tex[k] = _t(_paint(_how(id, left), kind))
'''),
('''func _pic_image(id: int, left: bool, kind: String) -> Image:
	var box := Image.create_empty(_p(PW), _p(H), false, Image.FORMAT_RGBA8)
	var u: Dictionary = view.units[id]
''', '''func _how(id: int, left: bool) -> Dictionary: # all that a picture hangs on, read here; _paint may run beside the game
	var u: Dictionary = view.units[id]
	var how := {"f": _f, "w": _p(PW), "h": _p(H), "soft": _p(16.0), "left": left, "look": LOOK.get(str(u["id"]), Vector2i.ZERO), "im": null, "field": false}
'''),
('''	var im := _image(SC.unit_pic(str(u["id"]), form))
	if im == null: # no hub''', '''	var im := _px(SC.unit_pic(str(u["id"]), form))
	if im == null: # no hub'''),
('''		if im == null or not im.get_used_rect().has_area(): return box
		im = im.get_region(im.get_used_rect())
''', '''		how["field"] = true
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
'''),
('''	if SC.mirror_of(str(u["id"]), form) == left: im.flip_x() # same rule as the still pictures: mirrored in the hub = turned on the left, others on the right
''', '''	if how["flip"]: im.flip_x()
'''),
('''	var look: Vector2i = LOOK.get(str(u["id"]), Vector2i.ZERO) * s
''', '''	var look: Vector2i = how["look"] * s
'''),
('''box.get_height() - _p(16.0) - s)''', '''box.get_height() - int(how["soft"]) - s)'''),
])
edit("battle_view.gd", [("""	NUM.prepare()
""", """	NUM.prepare()
	if flog != null: flog._fit()
""")])
print("ok")
