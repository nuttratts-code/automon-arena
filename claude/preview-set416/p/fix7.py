# set 416e item 1 (the stop at the run end): applied once to the sample (kept as the exact change list for the port, after fix6)
exec(open(__file__.replace("fix7.py", "edit.py"), encoding="utf8").read())
edit("plate_bake.gd", [
('''static var unseen: Control = null # the plates under this node are only asked for, not drawn (battle.gd _card_ahead)
''', '''static var unseen: Control = null # the plates under this node are only asked for, not drawn (battle.gd _card_ahead, app.gd end_ahead)
static var last_only := false # unseen: only the size after the layout has settled is asked for (ask_last), not the ones on the way (a sheet 10,431 px high)
static var _want := {} # plate node -> [parts, margin, cs]
static var _took := -1 # the picture in which the last finished plate went to the card
'''),
('''static func take_one() -> void:
	for key in _jobs:
''', '''static func take_one() -> void:
	if _took == Engine.get_process_frames(): # two callers (the fight, app.gd end_ahead): still one a picture
		return
	for key in _jobs:
'''),
('''		if WorkerThreadPool.is_task_completed(_jobs[key][0]):
			_take(key)
''', '''		if WorkerThreadPool.is_task_completed(_jobs[key][0]):
			_took = Engine.get_process_frames()
			_take(key)
'''),
])
edit("plate_bake.gd", [
('''				ahead(parts, c.size.x, c.size.y, margin, cs)
				return
''', '''				if last_only: _want[c] = [parts, margin, cs]
				else: ahead(parts, c.size.x, c.size.y, margin, cs)
				return
'''),
('''## one finished plate goes to the card;''', '''static func ask_last() -> void:
	last_only = false
	for c in _want:
		if is_instance_valid(c): ahead(_want[c][0], c.size.x, c.size.y, _want[c][1], _want[c][2])
	_want.clear()

## one finished plate goes to the card;'''),
])
edit("battle.gd", [
('''	if _card_unseen:
		_card_seen()

''', '''	if _card_unseen:
		_card_seen()
	if app.replay_mode == null and bool(app.P.get("over", false)): # set 416e: the run ends with this fight
		app.end_ahead()

'''),
])
edit("app.gd", [
('''func render() -> void:
	if P == null:
		return
''', '''# set 416e (speed, same look): as battle.gd _card_ahead, for the run end: laid out unseen while the last fight plays (or while "give up?" is asked),
# its plates are painted beside the game; else the picture in which it comes stood still for a second and a half.
var _end_unseen := false

func end_ahead() -> void:
	if _end_unseen or run_end.visible:
		return
	_end_unseen = true
	PlateBake.unseen = run_end
	PlateBake.last_only = true
	run_end.modulate.a = 0.0
	run_end.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	run_end.visible = true
	run_end.render()
	run_end.details.visible = true # the details sheet too
	run_end.details_plate.visible = true
	for i in 2: # the containers settle
		await get_tree().process_frame
	_end_seen()
	while not PlateBake._jobs.is_empty():
		await get_tree().process_frame
		PlateBake.take_one()

func _end_seen() -> void: # the run end is as always again, hidden
	if not _end_unseen:
		return
	PlateBake.unseen = null
	PlateBake.ask_last()
	run_end.visible = false
	run_end.show_details(false)
	run_end.modulate.a = 1.0
	run_end.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
	_end_unseen = false

func render() -> void:
	if P == null:
		return
'''),
('''		offer.visible = false
		run_end.visible = true
''', '''		offer.visible = false
		_end_seen()
		run_end.visible = true
'''),
('''	var end_only := run_end.visible and not prep.visible and not battle.visible
''', '''	var end_vis: bool = run_end.visible and not _end_unseen
	var end_only: bool = end_vis and not prep.visible and not battle.visible
'''),
('''battle.visible or run_end.visible or name_scr''', '''battle.visible or end_vis or name_scr'''),
('''	run_end.visibility_changed.connect(_sync_stage)''', '''	run_end.visibility_changed.connect(func() -> void: if not _end_unseen: _sync_stage())'''),
('''const RunEnd := preload("res://scripts/ui/run_end.gd")
''', '''const RunEnd := preload("res://scripts/ui/run_end.gd")
const PlateBake := preload("res://scripts/ui/plate_bake.gd")
'''),
])
edit("sys_menu.gd", [
('''	_place(boxes[k])

func open_pause()''', '''	_place(boxes[k])
	if k == "giveup":
		app.end_ahead() # set 416e: "yes" opens the run end

func open_pause()'''),
])
