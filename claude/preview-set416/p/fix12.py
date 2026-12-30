# set 416g item 6 (opening of the fight: the icons of the marks): applied once to the sample, after fix11
exec(open(__file__.replace("fix12.py", "edit.py"), encoding="utf8").read())
edit("battle_team.gd", [
('''static var _baked407 := {}''', '''# set 416g (speed, same look): the symbols are read and cut to size while the game loads (app.gd boot), the cutting beside the game. k = screen px of 1 UI now;
# another window size later = cut when first drawn, as before
const CUT_PX := [20.0, 25.0, 30.0, 40.0, 22.0, 27.5, 33.0, 44.0, 48.0, 64.0] # marks, chips (1.1 x the marks' jumps), signs on the body
static var _cut407 := {} # "icon:px" -> Image, filled by the task
static var _cut_job := -1
static func icons_ahead(k: float) -> void:
	if _cut_job != -1 or k <= 0.0: return
	var ims := {}
	for f in ResourceLoader.list_directory(ICON_DIR):
		if not f.ends_with(".png"): continue
		var key := f.trim_suffix(".png")
		var tx := icon_tex(key)
		if tx != null and not key.ends_with("_o") and (key.begins_with("n_") or key in ["burn", "shock", "armor", "h2a", "armhit", "multi"]): ims[key] = tx.get_image()
	var ns := {}
	for n in CUT_PX: ns[maxi(4, roundi(maxf(1.0, roundf(n / D407 * k)) / k * k))] = true
	var out := {}
	_cut407 = out
	_cut_job = WorkerThreadPool.add_task(func() -> void:
		for key in ims:
			for n in ns: out["%s:%d" % [key, n]] = _cut(ims[key], n))

static func _cut(src: Image, n: int) -> Image:
	var im: Image = src.duplicate()
	if im.is_compressed(): im.decompress()
	im.clear_mipmaps()
	im.convert(Image.FORMAT_RGBA8)
	im.resize(n, n, Image.INTERPOLATE_LANCZOS)
	return im

static func _cut_ready(id: String) -> Image:
	cut_take(true) # long done when the first fight starts
	return _cut407.get(id)

static func cut_take(now: bool) -> bool: # a task nobody takes back crashes the game when it is closed (app.gd boot, _exit_tree)
	if _cut_job >= 0 and (now or WorkerThreadPool.is_task_completed(_cut_job)):
		WorkerThreadPool.wait_for_task_completion(_cut_job)
		_cut_job = -2 # done, never again
	return _cut_job < 0

static var _baked407 := {}'''),
('''		var tx := icon_tex(key)
		var im: Image = tx.get_image() if tx != null else null
		if im != null:
			im = im.duplicate()
			if im.is_compressed(): im.decompress()
			im.clear_mipmaps()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(n, n, Image.INTERPOLATE_LANCZOS)
''', '''		var im := _cut_ready(id)
		if im == null:
			var tx := icon_tex(key)
			im = tx.get_image() if tx != null else null
			if im != null: im = _cut(im, n)
'''),
])
edit("app.gd", [
('''	SHOP_CARD_PICS.keep_all(cm.keys()) # 416g: and every card picture
''', '''	SHOP_CARD_PICS.keep_all(cm.keys()) # 416g: and every card picture
	if not _icons_cut and DisplayServer.get_name() != "headless":
		_icons_cut = true
		SIGNS.icons_ahead(get_viewport().get_final_transform().get_scale().x) # 416g: and the symbols of the fight
		_icons_take()
'''),
('''func boot() -> void:
''', '''const SIGNS := preload("res://scripts/ui/battle_team.gd")
var _icons_cut := false
func _icons_take() -> void:
	while is_inside_tree() and not SIGNS.cut_take(false):
		await get_tree().process_frame

func boot() -> void:
'''),
('''func _exit_tree() -> void: # closed while a fight is counted: the thread ends first
''', '''func _exit_tree() -> void: # closed while a fight is counted: the thread ends first
	SIGNS.cut_take(true) # 416g: and the cutting of the symbols
'''),
])
