# set 416g item 5 (a moment with 100 to 340 events in the fight): applied once to the sample, after fix10
exec(open(__file__.replace("fix11.py", "edit.py"), encoding="utf8").read())
edit("dmg_num.gd", [
('''func _foods(dt: float) -> void:
''', '''# set 416g (speed, same look): many numbers in one picture = their places are worked out once, after the last of them (battle_view.gd advance), before: after each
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
'''),
('''	_foods(0.0)

''', '''	if _due: # it looks where the numbers stand
		_due = false
		_step(0.0)
	_foods(0.0)

'''),
('''	live[-1]["age"] = -wait # it starts to climb when it is seen: the same place as without a wait
	_step(0.0)
''', '''	live[-1]["age"] = -wait # it starts to climb when it is seen: the same place as without a wait
	_placed()
'''),
('''	f["n"].text = steps[0]
	_step(0.0)
''', '''	f["n"].text = steps[0]
	_placed()
'''),
])
edit("battle_view.gd", [
('''	if _open_step(ms / 1000.0 / maxf(speed, 0.01)): # 415s: the clock stands at 0.0 until the beats are over
		time_changed.emit(clock)
''', '''	_many = true
	if _open_step(ms / 1000.0 / maxf(speed, 0.01)): # 415s: the clock stands at 0.0 until the beats are over
		_many_done()
		time_changed.emit(clock)
'''),
('''		apply(events[idx])
		idx += 1
	_soon_step()
''', '''		apply(events[idx])
		idx += 1
	_soon_step()
	_many_done()
'''),
('''func advance(ms: float) -> void:
''', '''# set 416g (speed, same look): the places of all new numbers of one picture are worked out once
var _many := false
func _many_done() -> void:
	_many = false
	if nums != null and is_instance_valid(nums): nums.flush()

# set 416g (speed): what happens within 1 ms of t, read once per moment, before: by every number and every small shot again
var _mom := {}
func _moment(t: float) -> Dictionary:
	var i := clampi(idx, 0, events.size() - 1)
	if not _mom.is_empty() and _mom["t"] == t and i >= int(_mom["a"]) and i < int(_mom["b"]) and is_same(_mom["ev"], events): return _mom
	var j := i
	while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
	var a := j
	var dmg := {} # why -> from, to -> amounts above 0
	var hit := {} # from, to of every hit
	var put := {} # from, to of every burn / shock
	var own := {} # who sets a target
	var aim := {} # who, target
	while j < events.size() and float(events[j]["t"]) <= t + 1.0:
		var x: Dictionary = events[j]
		j += 1
		match x["k"]:
			"dmg":
				if x.get("from") == null: continue
				var w := str(x.get("why"))
				var p := Vector2i(int(x["from"]), int(x["to"]))
				if w == "hit": hit[p] = true
				if float(x["amount"]) <= 0.0: continue
				if not dmg.has(w): dmg[w] = {}
				if not dmg[w].has(p):
					var l: Array[float] = []
					dmg[w][p] = l
				dmg[w][p].append(float(x["amount"]))
			"burn", "shock":
				if x.get("from") != null: put[Vector2i(int(x["from"]), int(x["to"]))] = true
			"set":
				if x.get("target") == null: continue
				own[int(x["who"])] = true
				aim[Vector2i(int(x["who"]), int(x["target"]))] = true
	var m := {"t": t, "a": a, "b": j, "ev": events, "dmg": dmg, "hit": hit, "put": put, "own": own, "aim": aim}
	_mom = m if a < j and float(events[a]["t"]) >= t - 1.0 else {}
	return m

func advance(ms: float) -> void:
'''),
('''	var all: Array[float] = []
	var wait := LATER
	var j := clampi(idx, 0, events.size() - 1)
	while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
	while j < events.size() and float(events[j]["t"]) <= t + 1.0:
		var x: Dictionary = events[j]
		if x["k"] == "dmg" and str(x.get("why")) == why and x.get("from") != null and int(x["from"]) == int(e["from"]) and int(x["to"]) == int(e["to"]) and float(x["amount"]) > 0.0: all.append(float(x["amount"]))
		if why == "hit" and (x["k"] == "burn" or x["k"] == "shock") and x.get("from") != null and int(x["from"]) == int(e["from"]) and int(x["to"]) == int(e["to"]): wait = 0.0 # a big strike: as before
		j += 1
''', '''	var wait := LATER
	var mo := _moment(t)
	var pair := Vector2i(int(e["from"]), int(e["to"]))
	var none: Array[float] = []
	var all: Array[float] = mo["dmg"][why].get(pair, none) if mo["dmg"].has(why) else none
	if why == "hit" and mo["put"].has(pair): wait = 0.0 # a big strike: as before
'''),
('''		var own := false
		var j := clampi(idx, 0, events.size() - 1)
		while j > 0 and float(events[j - 1]["t"]) >= t - 1.0: j -= 1
		while j < events.size() and float(events[j]["t"]) <= t + 1.0: # the same beat as _fx_beat
			var x: Dictionary = events[j]
			j += 1
			if x["k"] == "set" and x.get("target") != null and int(x["who"]) == int(from):
				own = true
				if int(x["target"]) == int(e["to"]): return 0.0
			if x["k"] == "dmg" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(from) and int(x["to"]) == int(e["to"]): return 0.0
		if own and when''', '''		var mo := _moment(t) # the same beat as _fx_beat
		var pair := Vector2i(int(from), int(e["to"]))
		if mo["aim"].has(pair) or mo["hit"].has(pair): return 0.0
		if mo["own"].has(int(from)) and when'''),
('''	nums.stage = stage
	nums.rate = _rate()
	var old''', '''	nums.stage = stage
	nums.rate = _rate()
	nums.later = _many
	var old'''),
])
edit("afx_bolt.gd", [
('''	fx._disc(2, at + Vector3.RIGHT * (roundf(at.x / px) * px - at.x) + up * (roundf(y / px) * px - y), px * n * 0.5, Color(c.r, c.g, c.b, al))
''', '''	if al <= 0.003: return
	var m := at + Vector3.RIGHT * (roundf(at.x / px) * px - at.x) + up * (roundf(y / px) * px - y)
	var r := px * n * 0.5
	var dx := Vector3.RIGHT * r
	var dy := up * r
	fx.quads(2).add(m - dx + dy, m + dx + dy, m + dx - dy, m - dx - dy, Color(c.r, c.g, c.b, al)) # 416g: = fx._disc, two calls less for each of a thousand grains
'''),
])
