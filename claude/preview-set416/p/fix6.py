# set 416c (the stop at the result card): applied once to the sample (kept as the exact change list for the port, after fix5)
exec(open(__file__.replace("fix6.py", "edit.py"), encoding="utf8").read())
edit("plate_bake.gd", [
('''static var _cache := {}
''', '''static var _cache := {}
# set 416c (speed, same px): a plate can be painted beside the game (WorkerThreadPool) before it is needed; tex() then only hands it to the card
static var _src := {}   # part -> its picture, read once
static var _jobs := {}  # key -> [task, [the finished picture]]
static var unseen: Control = null # the plates under this node are only asked for, not drawn (battle.gd _card_ahead)
'''),
('''	var tw := maxi(roundi(w * D), 8)
	var th := maxi(roundi(h * D), 8)
	var key := "%s|%d|%d|%d|%.4f" % [",".join(PackedStringArray(parts)), tw, th, margin, cs]
	if _cache.has(key):
		return _cache[key]
	var md := mini(roundi(float(margin) * cs * D), mini(tw / 2 - 1, th / 2 - 1))
	var out := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for part in parts:
		var src := (load(UI + String(part) + ".png") as Texture2D).get_image()
		if src.is_compressed():
			src.decompress()
		src.clear_mipmaps()
		src.convert(Image.FORMAT_RGBA8)
		var m := margin
''', '''	var tw := maxi(roundi(w * D), 8)
	var th := maxi(roundi(h * D), 8)
	var key := _key(parts, tw, th, margin, cs)
	if _cache.has(key):
		return _cache[key]
	if _jobs.has(key):
		return _take(key)
	var r := []
	_paint(parts.map(source), tw, th, margin, cs, r)
	var t := ImageTexture.create_from_image(r[0])
	_cache[key] = t
	return t

static func _key(parts: Array, tw: int, th: int, margin: int, cs: float) -> String:
	return "%s|%d|%d|%d|%.4f" % [",".join(PackedStringArray(parts)), tw, th, margin, cs]

static func source(part: String) -> Image:
	if not _src.has(part):
		var src := (load(UI + part + ".png") as Texture2D).get_image()
		if src.is_compressed():
			src.decompress()
		src.clear_mipmaps()
		src.convert(Image.FORMAT_RGBA8)
		_src[part] = src
	return _src[part]

## the same plate as tex(), painted beside the game
static func ahead(parts: Array, w: float, h: float, margin := 40, cs := 0.222222) -> void:
	var tw := maxi(roundi(w * D), 8)
	var th := maxi(roundi(h * D), 8)
	var key := _key(parts, tw, th, margin, cs)
	if _cache.has(key) or _jobs.has(key):
		return
	var r := []
	_jobs[key] = [WorkerThreadPool.add_task(_paint.bind(parts.map(source), tw, th, margin, cs, r)), r]

## one finished plate goes to the card; called once per picture while a fight plays
static func take_one() -> void:
	for key in _jobs:
		if WorkerThreadPool.is_task_completed(_jobs[key][0]):
			_take(key)
			return

static func _take(key: String) -> Texture2D: # waits if it is not finished yet
	var j: Array = _jobs[key]
	WorkerThreadPool.wait_for_task_completion(j[0])
	_jobs.erase(key)
	var t := ImageTexture.create_from_image(j[1][0])
	_cache[key] = t
	return t

static func _paint(srcs: Array, tw: int, th: int, margin: int, cs: float, r: Array) -> void: # px work only, no node, no texture: also runs in a thread
	var md := mini(roundi(float(margin) * cs * D), mini(tw / 2 - 1, th / 2 - 1))
	var out := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for src: Image in srcs:
		var m := margin
'''),
('''	out.generate_mipmaps()
	var t := ImageTexture.create_from_image(out)
	_cache[key] = t
	return t
''', '''	out.generate_mipmaps()
	r.append(out)
'''),
('''		if c.size.x >= 2.0 and c.size.y >= 2.0:
			c.draw_texture_rect(''', '''		if c.size.x >= 2.0 and c.size.y >= 2.0:
			if unseen != null and is_instance_valid(unseen) and unseen.is_ancestor_of(c):
				ahead(parts, c.size.x, c.size.y, margin, cs)
				return
			c.draw_texture_rect('''),
])
edit("battle.gd", [
('''func make_cols() -> void: # set 416b: called while the game loads (app.gd), so that the first press does not wait for it
''', '''func make_cols() -> void: # set 416b: called while the game loads (app.gd), so that the first press does not wait for it
	for l in [PB.info_parts(), PB.still_parts(), PB.lock_parts(), ["fight_btn"]]: l.map(PB.source) # set 416c: the pictures the result card is made of
'''),
('''	if uid >= 0 and (result_box.visible or not view.units.has(uid)):
''', '''	if uid >= 0 and ((result_box.visible and not _card_unseen) or not view.units.has(uid)):
'''),
('''as_replay: bool) -> void:
	result_box.visible = false
''', '''as_replay: bool) -> void:
	result_box.visible = false
	_card_seen()
	_card_todo = true
'''),
('''func _on_time(ms: float) -> void:
''', '''# set 416c (speed, same look): the outcome is known when fight is pressed. The card is filled and laid out unseen as the fight opens and its plates
# are painted beside the game, else the picture in which the card comes stood still for half a second.
var _card_todo := false
var _card_unseen := false

func _card_ahead() -> void:
	_card_todo = false
	var d: Variant = app.result_card()
	if d == null:
		return
	_fill_result(d)
	_card_unseen = true
	PB.unseen = result_box
	result_box.modulate.a = 0.0
	result_box.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	result_box.visible = true
	for i in 2: # the containers settle
		await get_tree().process_frame
	if _card_unseen:
		_card_seen()

func _card_seen() -> void: # the card is as always again, hidden
	if not _card_unseen:
		return
	_card_unseen = false
	PB.unseen = null
	result_box.visible = false
	result_box.modulate.a = 1.0
	result_box.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED

func _on_time(ms: float) -> void:
	if view.playing and not view.is_ended:
		if _card_todo: _card_ahead()
		else: PB.take_one()
'''),
('''	unpick() # set 407: the panel closes, taps on the result card no longer reach the board
	rune_plate.visible = false
''', '''	unpick() # set 407: the panel closes, taps on the result card no longer reach the board
	rune_plate.visible = false
	_card_todo = false
	_card_seen()
	_fill_result(d)
	result_box.visible = true

func _fill_result(d: Dictionary) -> void:
'''),
('''	btn_details.visible = view.result != null
	result_box.visible = true
''', '''	btn_details.visible = view.result != null
'''),
])
edit("app.gd", [
('''func on_battle_finished() -> void:
	if replay_mode != null:
''', '''func on_battle_finished() -> void:
	var d: Variant = result_card()
	if d == null:
		return
	battle.show_result(d)
	if replay_mode == null:
		msgs = (d["msgs"] as Array).slice(0, 5) # web: the prep message list starts from this match's messages

# what the card says (null = nothing to show); battle.gd asks for it as the fight opens too (set 416c), so it changes nothing
func result_card() -> Variant:
	if replay_mode != null:
'''),
('''		battle.show_result({"title": TH.ui_text("r_replay_title"''', '''		return {"title": TH.ui_text("r_replay_title"'''),
('''"chips": null, "msgs": [], "next_text": TH.ui_text("n_back")})
		return
	if pending_end == null:
		return
''', '''"chips": null, "msgs": [], "next_text": TH.ui_text("n_back")}
	if pending_end == null:
		return null
'''),
('''	battle.show_result({"title": TH.ui_text("r_win" if''', '''	return {"title": TH.ui_text("r_win" if'''),
('''		"msgs": ml, "next_text": next_text})
	msgs = ml.slice(0, 5) # web: the prep message list starts from this match's messages
''', '''		"msgs": ml, "next_text": next_text}
'''),
])
