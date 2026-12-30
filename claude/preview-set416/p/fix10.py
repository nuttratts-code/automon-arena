# set 416g item 4 (shop: reroll, next, lock): applied once to the sample, after fix9
exec(open(__file__.replace("fix10.py", "edit.py"), encoding="utf8").read())
edit("shop_card.gd", [
('''static func tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
''', '''# set 416g (speed, same look): a card picture once read stays (all of them about 16 MB). Before, a picture no card showed any more was dropped and
# read from the disk again: 111 reads per reroll, three quarters of its time.
static var _kept := {} # path → Texture2D
static func tex(path: String) -> Texture2D:
	if _kept.has(path):
		return _kept[path]
	var t := load(path) as Texture2D if ResourceLoader.exists(path) else null
	if t != null:
		_kept[path] = t
	return t

static func keep_all(ids: Array) -> void: # while the game loads (app.gd boot)
	for k in TRIBE_FILE.values():
		tex("res://data/ui_shop/card_body_%s.png" % k)
		tex("res://data/ui_shop/glyphol_%s.png" % k)
	for k in RAR_FILE.values():
		tex("res://data/ui_shop/card_frame_%s.png" % k)
	for k in CHIP_ORDER:
		tex(CD_ICON if k == "cd" else "res://data/ui_icons/px12s_%s.png" % k)
	for id in ids:
		for f in ["", F3, F3_SIL]:
			tex(UNITS % (str(id) + f))
'''),
])
edit("app.gd", [
('''	prep.shop3d.prepare(5) # 416e: and the cards of the first shop
''', '''	prep.shop3d.prepare(5) # 416e: and the cards of the first shop
	SHOP_CARD_PICS.keep_all(cm.keys()) # 416g: and every card picture
'''),
('''const SV := preload("res://scripts/save.gd")
''', '''const SV := preload("res://scripts/save.gd")
const SHOP_CARD_PICS := preload("res://scripts/ui/shop_card.gd")
'''),
('''func do_heart_trade() -> Variant:
''', '''# set 416g (speed): several cards locked / unlocked by one press = one line each in the journal, as do_lock, but saved and drawn once
func do_locks(slots: Array) -> void:
	for slot in slots:
		push_msgs(J("lk", [slot], func() -> Variant: return SH.toggle_lock(P, float(slot))))
	_done(null)

func do_heart_trade() -> Variant:
'''),
])
edit("prep.gd", [
('''	lock_run = app.P if on else null
	for i in P()["shop"].size():
		var s: Dictionary = P()["shop"][i]
		if s.get("id") != null and bool(s.get("locked", false)) != on:
			app.do_lock(i)
	render()
''', '''	lock_run = app.P if on else null
	var turn := [] # 416g: all of them in one go (before: saved and drawn once per card)
	for i in P()["shop"].size():
		var s: Dictionary = P()["shop"][i]
		if s.get("id") != null and bool(s.get("locked", false)) != on:
			turn.append(i)
	if turn.is_empty():
		render()
	else:
		app.do_locks(turn)
'''),
])
