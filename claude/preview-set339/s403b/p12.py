# set 403b: fixes B1 B3 B4 B5 B6 B7 B9 B12 of claude/review-2026-12-23-sample-code.md in the sample D:/GitHub/automon-scratch/s339zzf/g
#   python p12.py <game root>     each file is patched from its *.bak-s403b copy, so a second run gives the same result
import os, shutil, sys
ROOT = sys.argv[1].rstrip('/\\') + '/scripts/'
P = {}
def patch(f, *pairs): P[f] = pairs

IMG = 'ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(%s)))'
patch('ui/detail_panel.gd',  # B1: source PNGs are not in an exported game, the imported textures are
  (IMG % '"res://data/ui_shop/s339u4/px12s_cd_k3.png"' + '   # sample file, no import', 'load("res://data/ui_shop/s339u4/px12s_cd_k3.png")   # set 403b (B1): the imported picture, a source PNG is not in an export'),
  (IMG % '"res://data/ui_shop/s339u4q/badge_%s_%s.png" % [rar, key]', 'load("res://data/ui_shop/s339u4q/badge_%s_%s.png" % [rar, key])'),
  (IMG % '"res://data/ui_shop/s339u4/frame_noband_%s.png" % rk' + '   # sample file, no import', 'load("res://data/ui_shop/s339u4/frame_noband_%s.png" % rk)'))

patch('runrunes.gd',  # B3
  ('''	for u in st["bench"]:
		if u is Dictionary and R.js_seq(u.get("uid"), v):
			return u
	return null

static func rn_slot_of''', '''	for u in st["bench"]:
		if u is Dictionary and R.js_seq(u.get("uid"), v):
			return u
	var xs: Variant = st.get("xs") # set 403b (B3): a unit on the overflow slot keeps its runes (change both: src/core has no such slot yet)
	if xs is Dictionary and R.js_seq(xs.get("uid"), v):
		return xs
	return null

static func rn_slot_of'''))

patch('ui/app.gd',
  ('''		battle.tick.text = t # the prep message line is hidden during a fight: the ticker line carries it
		battle.tick_cur = t
''', '''		battle.tick_cur = t # set 403b (B4): no ticker on screen since set 325; the rune names have their own plate (battle.gd)
'''),
  ('''	rotate_box = _rotate_notice()
	add_child(rotate_box)
''', '''	rotate_box = _rotate_notice()
	var rl := CanvasLayer.new() # set 403b (B5): over every screen, popup and menu, drawn and tapped (they have z MAX - 1 / MAX)
	rl.name = "RotateLayer"
	rl.layer = 128 # over the sell burst too (120)
	rl.add_child(rotate_box)
	add_child(rl)
'''))

patch('ui/sys_menu.gd',  # B6
  ('''	var k: int = (e as InputEventKey).physical_keycode # the key's place: works with the Thai keyboard layout too
''', '''	var k: int = (e as InputEventKey).physical_keycode # the key's place: works with the Thai keyboard layout too
	if get_viewport().gui_is_dragging(): # set 403b (B6, owner A1): something is held → Esc calls the drag off, no other key does anything
		get_viewport().set_input_as_handled()
		if k == KEY_ESCAPE:
			app.prep.cancel_drag()
		return
'''),
  ('''	if app.popups.is_open() or app.name_scr.visible or''', '''	if app.popups.is_open() or app.offer.visible or app.name_scr.visible or'''))

patch('ui/prep.gd',
  ('''func drag_ended() -> void:
''', '''func cancel_drag() -> void: # set 403b (B6, owner A1): Esc while something is held (sys_menu.gd) = it goes back, nothing is sold
	_drag_sell = false # else a unit red over the shop is sold in drag_ended
	get_viewport().gui_cancel_drag()

func drag_ended() -> void:
'''),
  ('''	_back_done()
	_held_snap = []
	_held_id = _thing(ref)
''', '''	for k in cells: # set 403b (B12): the panel closes here → its raised card / lit tile and its merge lights go too
		var c0: Control = cells[k]
		if c0.picked or c0.mergeable or bool(c0.get_meta("pick3d", false)):
			c0.picked = false
			c0.mergeable = false
			c0.set_meta("pick3d", false)
			restyle(c0)
	_back_done()
	_held_snap = []
	_held_id = _thing(ref)
'''))

patch('ui/battle_view.gd',  # B7
  ('''	for ch in get_children():
		ch.queue_free()
	cm = charmap
''', '''	for ch in get_children():
		remove_child(ch) # set 403b (B7): queue_free alone keeps the name "Arena" taken → the new node got another name, place_cells found none
		ch.queue_free()
	cm = charmap
'''))

patch('ui/battle_team.gd',  # B9
  ('''func _sort_units() -> void:
''', '''func new_match() -> void: # set 403b (B9): unit ids start at 0 in every match → nothing of the last one may stay (max HP, card width, effects)
	_order.clear()
	_forder.clear()
	_cw.clear()
	_seen.clear()
	_mx0.clear()

func _sort_units() -> void:
'''))

patch('ui/battle.gd',
  ('''var rune_text := ["", ""]
''', '''var rune_text := ["", ""]
var rune_names := [[], []]
var rune_plate: RunePlate = null # set 403b (B4, owner A1): the names, under the tapped count button
var _rune_side := -1

# the small silver plate (tip_plate.gd) · a tap anywhere else closes it, and still does what it does there
class RunePlate extends "res://scripts/ui/tip_plate.gd":
	var keep: Array = [] # the two count buttons: they switch the plate themselves
	func _input(e: InputEvent) -> void:
		if visible and e is InputEventMouseButton and e.pressed and not keep.any(func(b: Button) -> bool: return b.is_visible_in_tree() and b.get_global_rect().has_point(e.global_position)):
			visible = false
	# names only (the button above already says what they are): one row = the one-line message plate, more = even rows
	func names(list: Array) -> void:
		var rows: Array = []
		for nm in list: # as many names on a row as fit in ROW_W
			var longer: String = str(nm) if rows.is_empty() else str(rows[-1]) + " · " + str(nm)
			if not rows.is_empty() and F_BODY.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, FS).x <= ROW_W:
				rows[-1] = longer
			else:
				rows.append(str(nm))
		_key = ""
		fill(null, rows[0], rows.slice(1))
		if rows.size() == 1:
			return
		var w := 0.0
		for i in rows.size():
			var l := _labels[i]
			l.add_theme_font_override("font", F_BODY)
			l.add_theme_font_size_override("font_size", FS)
			l.add_theme_color_override("font_color", INK)
			l.size = l.get_minimum_size()
			l.position = Vector2(PAD, PAD * 0.8 + ROW_H * (i + 0.5) - l.size.y / 2.0)
			w = maxf(w, l.size.x)
		size = Vector2(PAD * 2.0 + w, PAD * 1.6 + ROW_H * rows.size())
	const FS := 11
	const ROW_W := 250.0
	const ROW_H := 36.0 * PX
'''),
  ('''	result_box.visible = false

# set 205 arena move''', '''	result_box.visible = false
	rune_plate = RunePlate.new() # last child: its _input runs before the team cards take the tap
	rune_plate.name = "RunePlate"
	rune_plate.keep = [rn_l, rn_r]
	rune_plate.visible = false
	add_child(rune_plate)

# set 205 arena move'''),
  ('''	result_box.visible = false
	unpick()
''', '''	result_box.visible = false
	rune_plate.visible = false
	unpick()
	if _team != null:
		_team.new_match()
'''),
  ('''func show_result(d: Dictionary) -> void:
''', '''func show_result(d: Dictionary) -> void:
	rune_plate.visible = false
'''),
  ('''		var b: Button = rn_r if i == 1 else rn_l
		b.visible = not team.is_empty()
''', '''		rune_names[i] = team
		var b: Button = rn_r if i == 1 else rn_l
		b.visible = not team.is_empty()
'''),
  ('''	if rune_text[i] != "":
		app.say_info(rune_text[i])
''', '''	if rune_plate.visible and _rune_side == i:
		rune_plate.visible = false
		return
	if rune_names[i].is_empty():
		return
	_rune_side = i
	rune_plate.names(rune_names[i])
	var r: Rect2 = ([rn_l, rn_r][i] as Button).get_global_rect()
	rune_plate.place(Vector2(r.position.x if i == 0 else r.end.x - rune_plate.size.x, r.end.y + 4.0))
	rune_plate.visible = true
'''))

patch('../tests/test_runrunes.gd',
  ('''func test_golden_runrunes_exact() -> String:
''', '''# set 403b (B3): the overflow slot (samples only, not in the golden files): its unit keeps its runes, a unit that is gone loses them
func test_overflow_unit_keeps_runes() -> String:
	var st: Dictionary = load("res://scripts/shop.gd").new_run([], 1.0)
	st["xs"] = {"uid": 7.0, "id": "HL-1", "level": 1.0, "perm": {}, "paid": 3.0}
	st["rn"]["at"] = {"U5": 7.0, "S8": 9.0}
	st["rn"]["pt"] = {"U5": 7.0}
	RR.rn_sync(st)
	if st["rn"]["at"] != {"U5": 7.0} or st["rn"]["pt"] != {"U5": 7.0}:
		return "runes of the overflow unit: at %s pt %s" % [st["rn"]["at"], st["rn"]["pt"]]
	return "ok"

func test_golden_runrunes_exact() -> String:
'''))
patch('../tests/test_project.gd',
  ('''func test_empty() -> String:
''', '''# set 403b (B1): an exported game holds the imported pictures only, never the source PNGs → scripts load() them
func _source_pictures(dir: String) -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") and FileAccess.get_file_as_string(dir + "/" + f).contains("load_from_file("):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_source_pictures(dir + "/" + d))
	return out

func test_no_source_pictures() -> String:
	var bad := _source_pictures("res://scripts")
	return "ok" if bad.is_empty() else "Image.load_from_file is not possible in an exported game: %s" % [bad]

func test_empty() -> String:
'''))

for f, pairs in P.items():
    p = ROOT + f; bak = p + '.bak-s403b'
    if not os.path.exists(bak): shutil.copy2(p, bak)
    s = open(bak, encoding='utf-8', newline='').read()
    crlf = '\r\n' in s; s = s.replace('\r\n', '\n')
    for old, new in pairs:
        n = s.count(old)
        if n != 1: sys.exit('%s: found %d times: %r' % (f, n, old[:90]))
        s = s.replace(old, new)
    if crlf: s = s.replace('\n', '\r\n')
    open(p, 'w', encoding='utf-8', newline='').write(s)
    print('patched', f, len(pairs))
