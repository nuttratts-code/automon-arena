# set 416e item 2 (the stop at the press on fight): applied once to the sample, after fix7
exec(open(__file__.replace("fix8.py", "edit.py"), encoding="utf8").read())
edit("app.gd", [
('''func _sim(ps: Dictionary, fo: Dictionary, extra: Dictionary) -> Dictionary:
''', '''# set 416e (speed, same fight): counted beside the game (the same function, the same seed), so the shop does not stand still meanwhile.
# Until it is there nothing can be pressed: gui input is off, sys_menu.gd and prep.gd _input ask "counting".
var counting := false
var count_beside := true # tests set it off: everything in one go
var _count_id := -1

func _count(ps: Dictionary, fo: Dictionary, extra: Dictionary) -> Dictionary:
	if not count_beside:
		return _sim(ps, fo, extra)
	counting = true
	get_viewport().gui_disable_input = true
	var got := []
	_count_id = WorkerThreadPool.add_task(func() -> void: got.append(_sim(ps, fo, extra)), true)
	while not WorkerThreadPool.is_task_completed(_count_id):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(_count_id)
	counting = false
	get_viewport().gui_disable_input = false
	return got[0]

func _exit_tree() -> void: # closed while a fight is counted: the thread ends first
	if counting:
		WorkerThreadPool.wait_for_task_completion(_count_id)

func _sim(ps: Dictionary, fo: Dictionary, extra: Dictionary) -> Dictionary:
'''),
('''func _on_fight() -> void:
	if bool(P.get("over", false)):
''', '''func _on_fight(beside := false) -> void: # beside = pressed by the player (set 416e): the fight is counted in a thread; else all in one go
	if counting or bool(P.get("over", false)):
'''),
('''	var result := _sim(ps, fo, {"detail": true, "live": true, "cdlog": true}) # set 416b''', '''	var how := {"detail": true, "live": true, "cdlog": true}
	var result: Dictionary = (await _count(ps, fo, how)) if beside else _sim(ps, fo, how) # set 416b'''),
('''	prep.fight.connect(_on_fight)
''', '''	prep.fight.connect(_on_fight.bind(true))
'''),
('''	run_end.watch.connect(watch_replay)
''', '''	run_end.watch.connect(watch_replay.bind(true))
'''),
('''func watch_replay(i: int) -> void:
	if i < 0 or i >= replays.size():
''', '''func watch_replay(i: int, beside := false) -> void: # beside: as _on_fight
	if counting or i < 0 or i >= replays.size():
'''),
('''		res = _sim(ps, fo, {})
''', '''		var how := {"detail": true, "live": true, "cdlog": true} # set 416e: counted once, as in _on_fight (before: plain, then again)
		res = (await _count(ps, fo, how)) if beside else _sim(ps, fo, how)
'''),
('''	var shown := show_result_of(x["a"], x["b"], res, n, x.get("g", 0.0), x.get("d"), x["r"], fn, x.get("fs", 0.0))
	_show_battle(shown, ''', '''	battle.tribe_n = _tribes_of(ps, fo)
	_show_battle(res, '''),
])
edit("sys_menu.gd", [
('''func _input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
''', '''func _input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if app.counting: # set 416e: no key while a fight is counted
		get_viewport().set_input_as_handled()
		return
'''),
])
edit("popups.gd", [('''func() -> void: app.watch_replay(i), "Watch%d" % i))''', '''func() -> void: app.watch_replay(i, true), "Watch%d" % i))''')])
edit("prep.gd", [
('''app.watch_replay(app.replays.size() - 1))''', '''app.watch_replay(app.replays.size() - 1, true))'''),
('''func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F2:''', '''func _input(e: InputEvent) -> void:
	if app != null and app.counting: # set 416e: the fight is being counted
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F2:'''),
])
# the tests look at the result in the same line as the press
T = "D:/GitHub/automon-scratch/s339zzf/g/tests/test_ui.gd"
t = open(T, encoding="utf8", newline="").read()
o = 'var app: Control = load("res://scenes/main.tscn").instantiate()'
assert t.count(o) == 1
nl = "\r\n" if "\r\n" in t else "\n"
open(T, "w", encoding="utf8", newline="").write(t.replace(o, o + nl + "\tapp.count_beside = false # set 416e: the fight is counted in one go here"))
