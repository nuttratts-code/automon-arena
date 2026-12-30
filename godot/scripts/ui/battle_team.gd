# SAMPLE set 286 (set 268 rounds 35/35b) — bottom team cards + bars under every unit + white outline on the picked unit.
# r35 owner picks: A1 · B3 · C1 (notes 52). r35b owner (notes 53): HP bar + cooldown gauge UNDER every unit (both sides, A1),
# HP bar = blocks of 100 HP, no number · cards: no bars; inside = what we HAVE (icon + total, e.g. attack 10 +5 shows 15),
# above = what HITS us (icon + number: burn, shock, stun) · tap a foe = white outline too (D1, no foe cards).
# Full-rect overlay on the battle screen (layout unchanged → 3D camera fit unchanged); only cards/units take taps.
extends Control
const TH := preload("res://scripts/ui/theme.gd")
const ST := preload("res://scripts/ui/stage3d.gd")
const BAR := preload("res://scripts/ui/afx_bar.gd") # 415z-7: colours and sums of a boss's life bars
const SC := preload("res://scripts/ui/shop_card.gd") # s347 r8k part 5: the board's make_chip chips above the HP bars
const PB := preload("res://scripts/ui/plate_bake.gd") # s347 r8k parts 3 + 4: the shop's painted plates
var _cd_layer: Control = null   # s347 r8k: team-card plates, drawn behind this control's own drawing (smooth filter)
var _cd_q: Array = []           # [Rect2, picked?]
var _chip_layer: Control = null # s347 r8k: chip nodes above the bars
var _chip_rows := {}            # uid -> [key, chips]
# set 416b (speed, same look): what stands under a creature is drawn again only when something about it changed. One set of nodes per creature, in the
# order of view.units, each with the list of all that its picture hangs on: [bars, cooldown bar, marks]. A new value in a picture = into its list too.
var _bar_layer: Control = null
var _bar_n: Array = []         # [node, last list]
var _cd_n: Array = []          # [node, last list]
var _mk_n: Array = []          # [node, last list, what _marks_of takes]
var _mk_ci: Control = null     # where the marks are drawn right now
var _ic_last: Array = []
var _chip_last: Array = []     # [bars, keys] of the last _place_chips
var _chip_new := 0             # pictures in which new tags are still placed each time
var _have_k := {}              # uid -> what its tags were worked out from
var _eff_c := {}               # uid -> [what they hang on, _effects]
var _icons := {} # "id:side" -> Texture2D (null = none)

# set 325: head icon = the starred form-1 hub icon (data/units_icon, tools/asset-hub/export_pics.py); a character without
# one shows its shop picture padded to a square. Facing = the stage sprite (hub flip; the enemy faces the other way).
func _icon(uid: int) -> Texture2D:
	if view == null or not view.units.has(uid):
		return null
	var cid := str(view.units[uid].get("id", ""))
	var ck := "%s:%d" % [cid, int(view.units[uid]["side"])]
	if _icons.has(ck):
		return _icons[ck]
	var tex: Texture2D = null
	var img: Image = null
	var p := "res://data/units_icon/%s.png" % cid
	var q := "res://data/units/%s.png" % cid
	if ResourceLoader.exists(p):
		img = (load(p) as Texture2D).get_image()
	elif ResourceLoader.exists(q):
		var src: Image = (load(q) as Texture2D).get_image()
		var n := maxi(src.get_width(), src.get_height())
		img = Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
		src.convert(Image.FORMAT_RGBA8)
		img.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i((n - src.get_width()) / 2, n - src.get_height()))
	if img != null:
		if img.is_compressed():
			img.decompress()
		if (int(view.units[uid]["side"]) == 1) != bool(ST.unit_shadow(cid)["mirror"]):
			img.flip_x()
		tex = ImageTexture.create_from_image(img)
	_icons[ck] = tex
	return tex

var view: Node = null      # battle_view.gd
var stage: Node = null     # stage3d.gd
var picked := -1           # uid of the picked unit (either side)
var _order: Array = []     # own uids, left -> right as they stand on screen
var _rects := {}           # uid -> Rect2 of its card (this control's space)
var _outl: Array = []
var _outl_src: Sprite3D = null
var _sil := {}
var _pre := false
# r35d: crisp icons drawn on a child layer with linear+mipmap filtering (this node stays NEAREST for the hub pixel icons)
const ICON_DIR := "res://data/ui_icons/r35d/"
const ISZ := 9.0
static var _itex := {}
var _ic_layer: Control = null
var _ic_q: Array = []
var _xn415: Array = []   # 415z-7: [right end, middle, text, colour] of a boss's "x4"
var _arm299: Array = []   # s299 r35z18: [rect, text] per unit
var ARM299 := true
var _seen := {}   # r35l: uid -> {effect key: [running number of when it came or was put on again, how much]}
var _seen_n := 0
var _mx0 := {}    # r35l: uid -> highest max HP seen (max HP cut = black part of the bar)
var _tips: Array = []   # r35l: [Rect2, text] hover / tap targets, rebuilt every draw
var _pin_tip := ""
var _pin_r := Rect2()
var _pin_t := 0.0
var _cw := {}   # r35e2: card width per uid (only grows during a match)

const LINE := Color(0.82, 0.88, 0.94, 0.28)
const INK := Color("#e8eef2")
const MUTE := Color("#c9d3da", 0.98)
const OUT := Color("#16202a", 0.8)
const OWN_COL := Color(0.30, 0.56, 0.95)
const FOE_COL := Color(0.92, 0.30, 0.34)
const BAR_W := 46.0
const HP_H := 3.0   # r35g: thin bar, no number
var _tw287 := 0.0
var _forder: Array = []
const SLOT_KEYS := ["atk", "multi", "burn", "shock", "armhit", "heal"]   # s287e (owner D1): 6 fixed slots, 3 rows x 2
var _hov287 := -1
var _panel_q := []
var _pn_layer: Control = null
var _cv287: CanvasItem = null   # s287d: when set, _chip draws there (icons too, no queue)
var _bar287 := {}
var _c1w287 := 0.0
var _c2w287 := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cd_layer = Control.new()
	_cd_layer.name = "CardPlates"
	_cd_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cd_layer.show_behind_parent = true
	_cd_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cd_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_cd_layer)
	_cd_layer.draw.connect(_draw_cards)
	_bar_layer = Control.new()
	_bar_layer.name = "Bars"
	_bar_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bar_layer)
	_chip_layer = Control.new()
	_chip_layer.name = "BarChips"
	_chip_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_chip_layer)
	_mk_layer = Control.new()   # set 407: burn / shock / buff marks at the creatures
	_mk_layer.name = "Marks"
	_mk_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mk_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_mk_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_mk_layer)
	_mk_ci = _mk_layer
	_ic_layer = Control.new()
	_ic_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ic_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ic_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_ic_layer)
	_ic_layer.draw.connect(_draw_icons)
	_pn_layer = Control.new()   # s287d: tap / hover panels sit above every chip and icon
	_pn_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pn_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_pn_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_pn_layer)
	_pn_layer.draw.connect(_draw_panels)
	_mat407 = ShaderMaterial.new()
	_mat407.shader = load("res://scripts/ui/hole407.gdshader")
	material = _mat407
	for ch in get_children(): _own_mat(ch)

func _process(_d: float) -> void:
	if view == null or not is_visible_in_tree():
		return
	if _order.is_empty() or _order.size() != _own_count() or _forder.size() != view.units.size() - _own_count():
		_sort_units()
	if not _pre and not _order.is_empty() and false: # stills: pick card N (or f<N> = foe N)
		_pre = true
		var pk := ""
		if pk.begins_with("f"):
			var foes := []
			for v in view.units.values():
				if int(v["side"]) == 1: foes.append(int(v["uid"]))
			foes.sort()
			if not foes.is_empty(): picked = int(foes[clampi(int(pk.substr(1)), 0, foes.size() - 1)])
		else:
			picked = int(_order[clampi(int(pk), 0, _order.size() - 1)])
	_hov287 = -1
	if CARDS407 and get_viewport() != null: # only the cards ask for it
		var hu := _unit_at(get_viewport().get_mouse_position())
		if hu >= 0 and view.units.has(hu) and int(view.units[hu]["side"]) == 0: _hov287 = hu
	_sync_outline()
	_place_chips()
	_run_jumps(_d)
	_run_chips(_d)
	_run_trail(_d)
	queue_redraw()

# s347 r8k part 5 (owner B1, r8b mock): the board's own chips (shop_card.make_chip) in one row centred above each HP bar:
# atk · armour per hit · multi · burn · shock · heal (the bar-end shield = current armour stays as drawn). Rebuilt only
# when a unit's values change; placed every frame from the same bar spot _feet_bars draws.
func _place_chips() -> void:
	var seen := {}   # uid -> its HP bar
	for v in view.units.values():
		var br: Variant = _bar_rect(v)
		if br == null: continue
		var uid := int(v["uid"])
		seen[uid] = br
		var st: Variant = v.get("stat")
		var from := [st.hash() if st is Dictionary else 0, v.get("multi")]
		if _have_k.get(uid) == from and _chip_rows.has(uid): continue
		_have_k[uid] = from
		var list := []
		for it in _haves(v):
			var kd := String(it[0])
			if kd == "armhit": kd = "armor"
			list.append([kd, String(it[1]).replace("×", "x")])
		var key := str(list)
		var row: Array = _chip_rows.get(uid, ["", []])
		if String(row[0]) != key or not _chip_rows.has(uid):
			_chip_new = 3
			for c in row[1]: (c as Node).queue_free()
			var made := []
			for it in list:
				var c: Control = SC.make_chip(String(it[0]), String(it[1]))
				_own_mat(c)
				_chip_layer.add_child(c)
				made.append(c)
			row = [key, made]
			_chip_rows[uid] = row
	if _chip_new <= 0 and _chip_last.size() == 1 and _chip_last[0] == seen: return # nobody moved, no tag is new
	_chip_new -= 1
	_chip_last = [seen]
	var tight := _tight407z(seen)
	for uid in seen:
		var r: Rect2 = seen[uid]
		var y := r.position.y - SC.CHIP_H - 1.5
		var made: Array = _chip_rows[uid][1]
		_tagtop[uid] = r.position.y if made.is_empty() else y
		for part in _rows407z(made, 3 if tight.has(uid) else SC.ROW_N):   # the first row at the bar, the rest above it
			var x := r.get_center().x - _row_w(part) * 0.5
			for c in part:
				(c as Control).position = Vector2(x, y)
				x += (c as Control).size.x + 1.0
			_tagtop[uid] = y
			y -= SC.CHIP_H + 1.0
	for k in _chip_rows.keys():
		if not seen.has(k):
			for c in _chip_rows[k][1]: (c as Node).queue_free()
			_chip_rows.erase(k)

func _cd_now(v: Dictionary) -> float:   # s347 r8l: the unit's current cooldown in seconds (stat "cd" ms, changes with buffs) · used by the detail panel (407z: no tag on the creature)
	var st: Variant = v.get("stat")
	return float(st.get("cd", 0.0)) / 1000.0 if st is Dictionary else 0.0

func _rows407z(chips: Array, n: int) -> Array:   # n tags per row, bottom row first
	var rows := []
	for i in chips.size():
		if i % n == 0: rows.append([])
		rows[-1].append(chips[i])
	return rows

func _row_w(part: Array) -> float:   # one row of tags with its 1 px gaps
	var w := -1.0
	for c in part: w += (c as Control).size.x + 1.0
	return w

# set 407z (owner): 4 tags per row; only when two creatures' tags would really run into each other, BOTH go to 3 per row.
# Always tested with the 4-per-row places, so the answer does not hang on its own result (no flicker).
func _tight407z(bars: Dictionary) -> Dictionary:
	var out := {}
	var at := {}
	for uid in bars:
		var r: Rect2 = bars[uid]
		var y := r.position.y - SC.CHIP_H - 1.5
		at[uid] = []
		for part in _rows407z(_chip_rows[uid][1], SC.ROW_N):
			var w := _row_w(part)
			at[uid].append(Rect2(r.get_center().x - w * 0.5, y, w, SC.CHIP_H))
			y -= SC.CHIP_H + 1.0
	var ids := bars.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			for a in at[ids[i]]:
				for b in at[ids[j]]:
					if (a as Rect2).intersects(b):
						out[ids[i]] = true
						out[ids[j]] = true
	return out

func _bar_y(v: Dictionary, low: float) -> float:   # top of the HP bar (low = front edge of the shadow) · a boss on several cells stands between the rows: not moved
	var cl: Variant = v.get("cells")
	var back := int(v["lane"]) == 0 and not (cl is Array and (cl as Array).size() > 1)
	return roundf(low - HP_H + (BACK_DN / D407 if back else 0.0))

func _bar_rect(v: Dictionary) -> Variant: # = the Rect2 _feet_bars keeps in _bar287 (null = no bar drawn)
	if v.get("down") == true or float(v["hp"]) <= 0.0: return null
	var g: Variant = _grp(int(v["uid"]))
	if g == null: return null
	var sh: Variant = g.get("shadow")
	if not (sh is Node3D) or not (sh as Node3D).is_visible_in_tree(): return null
	var cam := get_viewport().get_camera_3d()
	if cam == null: return null
	var gp := (sh as Node3D).global_position
	if cam.is_position_behind(gp): return null
	var inv := get_global_transform_with_canvas().affine_inverse()
	var c: Vector2 = inv * cam.unproject_position(gp)
	var low: Vector2 = inv * cam.unproject_position(gp + Vector3(0, 0, 0.40))
	return Rect2(roundf(c.x - BAR_W * 0.5), _bar_y(v, low.y), BAR_W, HP_H + 3.0)   # set 407: was low.y + 4 (battle_view.gd R8J_BAR)

func _draw_cards() -> void:
	for q in _cd_q:
		var r: Rect2 = q[0]
		_cd_layer.draw_texture_rect(PB.tex(PB.lock_parts(), r.size.x, r.size.y), r, false, Color(1.3, 1.3, 1.3) if q[1] else Color(1, 1, 1))

# ---------- set 407 (owner rounds 5-12): burn / shock, buff chips and the shield number stand at the creature, no team cards ----------
const CARDS407 := false        # the bottom team cards + console (owner: off, do not propose again); their functions stay in this file
const D407 := 2.2104           # the owner's pictures are 1920x1061, there 1 UI = 2.2104 px; sizes below are px of those pictures
const MK_COL := {"burn": Color8(255, 128, 96), "shock": Color8(255, 216, 74)}
const MK_DARK := Color8(5, 8, 10)
const MK_CHIPS := 4            # more states = 4 chips + "+N" (owner Y1)
const DIG_MID := 0.349         # middle of a digit above its baseline / font size (IBM Plex Mono); the font's ascent - descent holds the Thai fallback's
const BACK_DN := 16.0          # set 407n (owner A3): tags + bars of the upper row stand this much lower, they covered the faces
const EDGE8 := [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2(-0.7, 0.7), Vector2(0.7, 0.7)]   # 1 px edge of symbols and numbers
const SHIELD_DOT := 5.0        # the dot's own cell in "1.2K"
var _mk_layer: Control = null
var block := Rect2()          # the open detail panel (canvas px): taps there are not for the board
var _k407 := 1.0               # screen px of 1 UI in this window
var _tagtop := {}              # uid -> top of the upper row of stat tags
var _mat407: ShaderMaterial = null
static var _used407 := {}      # texture:flip -> [used part of all idle pictures together, frame w, frame h]

var keep_out: Array = []   # set 407m: more places with their own taps
func set_hole(r: Rect2) -> void:   # T1: nothing of this layer inside the open panel (canvas px; an empty rect = no hole)
	if _mat407 == null: return
	var vs := get_viewport().get_visible_rect().size
	_mat407.set_shader_parameter("hole", Vector4(r.position.x / vs.x, r.position.y / vs.y, r.end.x / vs.x, r.end.y / vs.y) if r.has_area() else Vector4(-1, -1, -1, -1))

# set 416g (speed, same look): the symbols are read and cut to size while the game loads (app.gd boot), the cutting beside the game. k = screen px of 1 UI now;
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

static var _baked407 := {}   # "icon:px" -> the 128 px icon made once in the exact size it is drawn (a mipmap would blur it)
func _ic407(key: String, side: float) -> Texture2D:
	var n := maxi(4, roundi(side * _k407))
	var id := "%s:%d" % [key, n]
	if not _baked407.has(id):
		var im := _cut_ready(id)
		if im == null:
			var tx := icon_tex(key)
			im = tx.get_image() if tx != null else null
			if im != null: im = _cut(im, n)
		_baked407[id] = ImageTexture.create_from_image(im) if im != null else null
	return _baked407[id]

func _own_mat(n: CanvasItem) -> void:   # every node of this layer draws with the layer's material (T1)
	n.use_parent_material = true
	for ch in n.get_children():
		if ch is CanvasItem: _own_mat(ch)

func _scale407() -> float:
	return maxf(0.1, (get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().x)

func _px407(n: float) -> float:   # n px of the pictures -> UI, whole screen pixels of this window
	return maxf(1.0, roundf(n / D407 * _k407)) / _k407

func _sn407(x: float) -> float:   # on a screen pixel
	return roundf(x * _k407) / _k407

func _body407(uid: int) -> Variant:   # box round the creature's own pixels, all its idle pictures together (it must not shake)
	var s := _spr(uid)
	var cam := get_viewport().get_camera_3d()
	if s == null or s.texture == null or cam == null: return null
	var key := "%d:%d" % [s.texture.get_instance_id(), int(s.flip_h)]
	if not _used407.has(key):
		var im := s.texture.get_image()
		if im == null: return null
		if im.is_compressed(): im.decompress()
		var fw := im.get_width() / s.hframes
		var fh := im.get_height() / s.vframes
		var all := Rect2i()
		for i in s.hframes * s.vframes:
			var q := im.get_region(Rect2i((i % s.hframes) * fw, (i / s.hframes) * fh, fw, fh)).get_used_rect()
			if not q.has_area(): continue
			if s.flip_h: q.position.x = fw - q.end.x
			all = all.merge(q) if all.has_area() else q
		if not all.has_area(): all = Rect2i(0, 0, fw, fh)
		_used407[key] = [all, fw, fh]
	var u: Rect2i = _used407[key][0]
	var o := Vector2(-float(_used407[key][1]) * 0.5, -float(_used407[key][2]) * 0.5) if s.centered else Vector2(0.0, -float(_used407[key][2]))
	var inv := get_global_transform_with_canvas().affine_inverse()
	var off: Vector2 = s.get_meta("off411", s.offset)   # set 415t (owner): where its picture stands at rest, a shake (attack_fx.gd jerk, afx_fall.gd) moves the creature alone
	var xf := s.global_transform
	xf.origin = s.get_parent_node_3d().global_transform * (stage.get_script().stand_at(_grp(uid)) as Vector3)   # 415z-8 (owner B1): marks stay in a lean
	var r: Variant = null
	for c in [u.position, u.end]:
		var l := Vector3((o.x + float(c.x) + off.x) * s.pixel_size, (-(o.y + float(c.y)) + off.y) * s.pixel_size, 0.0)
		var p: Vector2 = inv * cam.unproject_position(xf * l)
		r = Rect2(p, Vector2.ZERO) if r == null else (r as Rect2).expand(p)
	return r

func _draw_marks() -> void: # set 416b: works the marks out; _paint_marks draws them when they changed
	if view == null or stage == null: return
	var at := 0
	var win: Rect2 = get_global_transform_with_canvas().affine_inverse() * get_viewport().get_visible_rect()
	_k407 = _scale407()
	var inv := get_global_transform_with_canvas().affine_inverse()
	var ST3D: Script = stage.get_script()
	var red: float = _sn407((inv * (stage.on_screen(ST3D.slot_pos(0, 0, 0) + Vector3(0, ST3D._shadow_lift, 0.40)) as Vector2)).y + (19.0 + BACK_DN) / D407)   # the owner's red line (407n: goes down with the upper row's bars): marks of the near line never start above it
	for v in view.units.values():
		if _bar_rect(v) == null: continue
		var num := _shown(v)
		var ef := _effects(v)
		if num.is_empty() and ef.is_empty(): continue
		var bx: Variant = _body407(int(v["uid"]))
		if bx == null: continue
		var on := _signs(v)
		var sig := [v["side"], v["lane"], bx, num, red, _k407, win, _tagtop.get(int(v["uid"])), on, ef.size()]
		for q in num: sig.append(_stage_of(v.get("mk_" + String(q[0]))))
		for i in mini(ef.size(), MK_CHIPS):
			var e: Array = ef[i]
			var cj: Variant = v.get("cj")
			var q: Variant = cj.get(e[0]) if cj is Dictionary else null
			sig.append_array([e[1], e[2], e[3], e[5], -9 if q == null else -2 if float(q[1]) < 0.0 and q[2] else -3 if float(q[1]) < 0.0 else _jump_n(float(q[1]))])
		if at == _mk_n.size(): _mk_n.append([_sub(_mk_layer, _paint_marks.bind(at)), [], []])
		var m: Array = _mk_n[at]
		at += 1
		if m[1] == sig: continue
		m[1] = sig
		m[2] = [v, bx, num, ef, red, on]
		m[0].queue_redraw()
	_rest_off(_mk_n, at)

func _paint_marks(i: int) -> void:
	var a: Array = _mk_n[i][2]
	if a.is_empty(): return
	_mk_ci = _mk_n[i][0]
	_marks_of(a[0], a[1], a[2], a[3], a[4], a[5])
	_mk_ci = _mk_layer

func _jump_n(hold: float) -> int: # 9 = at rest, else the step of the jump
	return 9 if hold >= JUMP_HOLD + 2.0 * JUMP_STEP - 0.001 else clampi(int(floorf((hold - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)

func _stage_of(q: Variant) -> int: # burn / shock: -1 = at rest
	return -1 if q == null or float(q["hold"]) < 0.0 else clampi(int(floorf((float(q["hold"]) - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)

func _sub(layer: Control, paint: Callable) -> Control: # one creature's own node on a layer
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.use_parent_material = true
	layer.add_child(c)
	c.draw.connect(paint)
	return c

func _rest_off(list: Array, from: int) -> void: # nodes no creature uses now draw nothing
	for i in range(from, list.size()):
		if (list[i][1] as Array).is_empty(): continue
		list[i][1] = []
		if list[i].size() > 2: list[i][2] = []
		list[i][0].queue_redraw()

# 415n (owner A1): a mark that was put on is twice its own size for JUMP_HOLD, then goes back in two steps. From x2 on everything takes half the time.
# Baked symbols and real font sizes, no scaling.
const JUMP_HOLD := 0.40
const JUMP_STEP := 0.05
const JUMP_PX := [40.0, 30.0, 25.0]
const JUMP_FS := [18, 14, 11]

func _run_jumps(d: float) -> void:
	var dt := d * clampf(float(view.speed), 0.0, 2.0)
	for v in view.units.values():
		for kd in MK_COL:
			var q: Variant = v.get("mk_" + String(kd))
			if q == null: continue
			var now := float(v.get(kd, 0.0))
			if v.get("down") == true:   # it fell during the wait: no jump
				v.erase("mk_" + String(kd))
				continue
			if float(q["hold"]) >= 0.0:
				q["hold"] = float(q["hold"]) + dt
				if float(q["hold"]) >= JUMP_HOLD + 2.0 * JUMP_STEP - 0.001: q["hold"] = -1.0
			if float(q["wait"]) >= 0.0:
				q["wait"] = float(q["wait"]) - dt
				if float(q["wait"]) <= 0.001:
					q["wait"] = -1.0
					if now > 0.0: q["hold"] = 0.0
			q["shown"] = minf(float(q["shown"]), now) if float(q["wait"]) >= 0.0 else now
			if float(q["wait"]) < 0.0 and float(q["hold"]) < 0.0: v.erase("mk_" + String(kd))

func _shown(v: Dictionary) -> Array:   # burn / shock as the field shows them now: the old total while a put waits
	var out := []
	for kd in ["shock", "burn"]:
		var q: Variant = v.get("mk_" + kd)
		var n := float(v.get(kd, 0.0)) if q == null else float(q["shown"])
		if n > 0.0: out.append([kd, R_num(n)])
	return out

# 415n (owner B1 C1): the part of the HP just lost stays cream for TRAIL_HOLD (every new loss holds it again, TRAIL_MAX at most), then runs out.
const TRAIL_COL := Color("#f6e7c3", 0.97)
const TRAIL_HOLD := 0.35
const TRAIL_MAX := 0.90
const TRAIL_RUN := 0.30   # s for what is left to run out
func _run_trail(d: float) -> void:
	var dt := d * clampf(float(view.speed), 0.0, 4.0)
	for v in view.units.values():
		var hp := maxf(0.0, float(v["hp"]))
		var q: Dictionary = v.get_or_add("trail", {"at": hp, "hp": hp, "wait": 0.0, "age": 0.0, "run": 0.0})
		if float(q["at"]) <= hp:   # nothing lost, or healed over it
			q["at"] = hp
			q["hp"] = hp
			q["age"] = 0.0
			continue
		if hp < float(q["hp"]) and float(q["age"]) < TRAIL_MAX:
			q["wait"] = TRAIL_HOLD
		if hp < float(q["hp"]): q["run"] = 0.0
		q["hp"] = hp
		q["age"] = float(q["age"]) + dt
		q["wait"] = float(q["wait"]) - dt
		if float(q["wait"]) > 0.0: continue
		if float(q["run"]) <= 0.0: q["run"] = (float(q["at"]) - hp) / TRAIL_RUN
		q["at"] = maxf(hp, float(q["at"]) - float(q["run"]) * dt)

func _trail_of(v: Dictionary) -> float:
	return float(v["trail"]["at"]) if v.has("trail") else 0.0

func _mark411(kd: String, t: String, x: float, cy: float, own: bool, px: float, fs: int) -> void:   # symbol outside the edge x, digits inside
	var f: Font = TH.font("mono")
	var cell := _px407(px)
	_outlined(kd, Rect2(x - _px407(px + 2.0) if own else x + _px407(2.0), cy - _px407(px * 0.5), cell, cell), MK_COL[kd])
	_mktext(f, Vector2(x if own else x - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, cy), t, fs, MK_COL[kd])

func _marks_of(v: Dictionary, box: Rect2, num: Array, ef: Array, red: float, on: Array) -> void:
	var own := int(v["side"]) == 0
	var line := _px407(24.0)
	var cell := _px407(20.0)
	var top := 0 if ef.is_empty() else 1   # set 407m (owner): buffs / debuffs = the first line, burn and shock under them
	var end := box.position.y + line * (num.size() + top) - _px407(2.0)
	var y0 := box.position.y - maxf(0.0, end + _px407(1.0) - float(_tagtop.get(int(v["uid"]), 1.0e9)))   # a short body: the last line ends above its own tags
	if int(v["lane"]) == 1: y0 = maxf(red, y0)
	y0 = _sn407(y0)
	var x := _sn407(box.position.x if own else box.end.x)   # the creature's back edge: digits inside, symbols outside
	# set 407y A1: the block (23 px outside that edge, with the dark edge) never leaves the window: moved inwards as a whole
	var win: Rect2 = get_global_transform_with_canvas().affine_inverse() * get_viewport().get_visible_rect()
	x = _sn407(maxf(x, win.position.x + _px407(23.0)) if own else minf(x, win.end.x - _px407(23.0)))
	var f: Font = TH.font("mono")
	var big := []   # 411zzp: marks that jump right now, drawn last = in front of their neighbours
	for i in num.size():
		var kd := String(num[i][0])
		var cy := y0 + _px407(11.0) + line * (i + top)
		var q: Variant = v.get("mk_" + kd)
		if q == null or float(q["hold"]) < 0.0: _mark411(kd, String(num[i][1]), x, cy, own, 20.0, 9)
		else:
			var n := clampi(int(floorf((float(q["hold"]) - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)
			var up := -1.0 if i == 0 and top == 0 else 1.0 if i == num.size() - 1 else 0.0   # it grows away from its neighbour
			big.append([kd, String(num[i][1]), cy + (_px407((float(JUMP_PX[n]) - 20.0) * 0.5) * up if num.size() + top > 1 else 0.0), n])
	var cx := x - _px407(18.0) if own else x + _px407(18.0) - cell   # the chip's outer edge = the flame's own edge
	var cy0 := y0 + _px407(1.0)
	var step := (cell + _px407(1.0)) * (1.0 if own else -1.0)
	var late := []   # 415w: chips that jump right now, in front of their neighbours
	for i in mini(ef.size(), MK_CHIPS):
		var cr := Rect2(cx + step * i, cy0, cell, cell)
		var at: Variant = _chip_now(v, ef[i], cr, own, win)
		if at == null: continue
		if at == cr: _mkchip(cr, ef[i])
		else: late.append([at, ef[i]])
	# on = _signs(v): 415w (owner N3), 415y-2: the sign on the body as long as it lasts, two at once side by side
	var a := _px407(64.0 if on.size() < 2 else 48.0)
	for i in on.size():
		_outlined("n_" + String(on[i]), Rect2(_sn407(box.get_center().x + a * (float(i) - 0.5 * on.size())), _sn407(box.get_center().y - a * 0.5), a, a), Color("#e8eef2"))
	for q in late: _mkchip(q[0], q[1])
	if ef.size() > MK_CHIPS:
		var t := "+%d" % (ef.size() - MK_CHIPS)
		var ex := cx + step * MK_CHIPS + _px407(1.0) if own else cx + step * (MK_CHIPS - 1) - _px407(3.0) - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		_mktext(f, Vector2(ex, cy0 + cell * 0.5), t, 9, Color.WHITE)
	for m in big:
		var n := int(m[3])
		var room := _px407(float(JUMP_PX[n]) + 3.0)   # the bigger symbol stays inside the window too
		var more := f.get_string_size(String(m[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, JUMP_FS[n]).x - f.get_string_size(String(m[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x   # 415o (owner A1): it grows away from the body, the damage number stands there
		var xb := _sn407(maxf(x - more, win.position.x + room) if own else minf(x + more, win.end.x - room))
		_mark411(String(m[0]), String(m[1]), xb, float(m[2]), own, JUMP_PX[n], JUMP_FS[n])

func _outlined(key: String, r: Rect2, col: Color, ci: Control = _mk_ci) -> void:   # symbol with the same 1 px edge as everything here (E1)
	var tx := _ic407(key, r.size.x)
	if tx == null: return
	var w := _px407(1.0)
	for dv in EDGE8: ci.draw_texture_rect(tx, Rect2(r.position + dv * w, r.size), false, MK_DARK)
	ci.draw_texture_rect(tx, r, false, col)

func _mktext(f: Font, at: Vector2, t: String, fs: int, col: Color, ci: Control = _mk_ci) -> void:   # at = left end, middle of the line
	var p := Vector2(_sn407(at.x), _sn407(at.y + DIG_MID * fs))
	var w := _px407(1.0)
	for dv in EDGE8: ci.draw_string(f, p + dv * w, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MK_DARK)   # set 407m: the edge of the symbols (the font's own outline was half hidden under the digit)
	for twice in 2: ci.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)   # twice: thin strokes keep their full colour

func _mkchip(r: Rect2, e: Array, ci: Control = _mk_ci, edge := true) -> void:   # e = one entry of _effects (also drawn by the panel, without the edge)
	var w := _px407(1.0)
	if edge: ci.draw_colored_polygon(_cutpts299(r.grow(w), _px407(3.0) + w * 0.5), MK_DARK)
	ci.draw_colored_polygon(_cutpts299(r, _px407(3.0)), Color8(47, 109, 181, 245) if e[2] else Color8(184, 52, 58, 245))
	var tx := _ic407("n_" + String(e[1]), r.size.x)
	if tx == null: tx = _ic407(String(e[1]), r.size.x)   # n_h2a.png does not exist
	if tx != null: ci.draw_texture_rect(tx, r, false, Color(1, 1, 1, 0.97))
	var mk := _ic407("n_plus", r.size.x) if String(e[5]) == "+" else _ic407("n_minus", r.size.x) if String(e[5]) == "-" else null
	if mk != null: ci.draw_texture_rect(mk, r, false)
	if float(e[3]) >= 0.0:   # time left (stun): the used part = dim veil from the top
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, roundf(r.size.y * (1.0 - float(e[3])) * _k407) / _k407)), Color(0.06, 0.07, 0.08, 0.62))

func _shield407(sr: Rect2, t: String) -> void:   # characters 1-3 centred on the shield as one group, the 4th goes on to the right (owner round 12)
	_k407 = _scale407()
	var box := Rect2(_sn407(sr.position.x), _sn407(sr.position.y), _px407(27.0), _px407(27.0))   # the drawn shield: the number is centred on it
	_outlined("armor", box, Color("#a9c8ee"), _ic_layer)
	var w1 := _px407(1.0)
	var f: Font = TH.font("mono")
	var adv := f.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var w := []
	for c in t: w.append(SHIELD_DOT / D407 if c == "." else adv)
	var head := 0.0
	for i in mini(3, w.size()): head += float(w[i])
	for pass_ in 3:   # all edges first, then all digits (twice: thin strokes keep their full colour)
		var x := box.get_center().x - head * 0.5
		for i in t.length():
			var p := Vector2(_sn407(x - (adv - float(w[i])) * 0.5), _sn407(box.get_center().y + DIG_MID * 8.0))
			if pass_ == 0:
				for dv in EDGE8: _ic_layer.draw_string(f, p + dv * w1, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, MK_DARK)
			else: _ic_layer.draw_string(f, p, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
			x += float(w[i])

func _xnum415(right: float, cy: float, t: String, col: Color) -> void:   # 415z-7 (owner N1 C2): bars left, before a boss's bar; digits as on the shield
	_k407 = _scale407()
	var f: Font = TH.font("mono")
	var adv := f.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var xw := adv * 0.86   # the x stands a little closer
	var at := Vector2(_sn407(right - xw - adv * (t.length() - 1)), _sn407(cy + DIG_MID * 8.0))
	for pass_ in 3:
		for i in t.length():
			var p := Vector2(at.x if i == 0 else _sn407(at.x + xw + adv * (i - 1)), at.y)
			if pass_ == 0:
				for dv in EDGE8: _ic_layer.draw_string(f, p + dv * _px407(2.0), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, MK_DARK)
			else: _ic_layer.draw_string(f, p, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)

func _own_count() -> int:
	var n := 0
	for v in view.units.values():
		if int(v["side"]) == 0: n += 1
	return n

func _grp(uid: int) -> Variant:
	if stage == null: return null
	var gb: Dictionary = stage.groups.get("battle", {})
	var key: Variant = uid if gb.has(uid) else float(uid)
	return gb.get(key)

func _spr(uid: int) -> Sprite3D:
	var g: Variant = _grp(uid)
	if g == null: return null
	var s: Variant = g.get("spr")
	return s as Sprite3D if s is Sprite3D else null

func new_match() -> void: # set 403b (B9): unit ids start at 0 in every match → nothing of the last one may stay (max HP, card width, effects)
	_order.clear()
	_forder.clear()
	_cw.clear()
	_seen.clear()
	_mx0.clear()

func _sort_units() -> void:
	_cw.clear()
	_seen.clear()
	_mx0.clear()
	_order = _side_order(0)
	_forder = _side_order(1)   # s287e: foe cards, same order rule

func _side_order(side: int) -> Array:
	var cam := get_viewport().get_camera_3d()
	var rows := []
	for v in view.units.values():
		if int(v["side"]) != side: continue
		var x := float(int(v["lane"]))
		var yy := float(int(v["row"]))
		var s := _spr(int(v["uid"]))
		if cam != null and s != null:
			var sp2 := cam.unproject_position(s.global_position)
			x = sp2.x; yy = sp2.y
		rows.append([x, int(v["uid"]), yy])
	# s287b: card order follows the board slots and never changes: top row left -> right, then the bottom row
	var ys := rows.map(func(r): return r[2]); ys.sort()
	var mid := (float(ys[0]) + float(ys[ys.size() - 1])) * 0.5 if not ys.is_empty() else 0.0
	rows.sort_custom(func(a, b):
		var ra := 0 if float(a[2]) < mid - 1.0 else 1
		var rb := 0 if float(b[2]) < mid - 1.0 else 1
		return ra < rb if ra != rb else a[0] < b[0])
	return rows.map(func(r): return r[1])

# ---------- drawing ----------
func _draw() -> void:
	_rects.clear()
	_ic_q.clear()
	_cd_q.clear()
	if CARDS407 and _cd_layer != null: _cd_layer.queue_redraw()
	_arm299.clear()
	_xn415.clear()
	_tips.clear()
	if view == null: return
	_bar287.clear()
	_panel_q.clear()
	_k407 = _scale407()
	var at := 0
	for v in view.units.values():
		if at == _bar_n.size():
			_bar_n.append([_sub(_bar_layer, _paint_bar.bind(at)), []])
			_cd_n.append([_sub(_bar_n[at][0], _paint_cd.bind(at)), []])
		_feet_bars(v, at)
		at += 1
	_rest_off(_bar_n, at)
	_rest_off(_cd_n, at)
	_draw_marks()
	var ic := [_k407, _arm299.duplicate(), _xn415.duplicate()]
	if CARDS407 or ic != _ic_last:
		_ic_last = ic
		_ic_layer.queue_redraw()
	_con_r = Rect2()
	if not CARDS407 or _order.is_empty(): return
	# r35j: one size for every card: fixed width, height = rows the busiest card needs (min 2), cards packed from the left
	# s287: one width for the whole team = the narrowest card where the busiest card still fits in 2 rows (no "+N");
	# grows when a card gains values, never shrinks during the fight
	# s287b: values in a 2-column grid, 3 rows, filled left then right, row by row; column 2 starts after the widest
	# left value of the team (grows only), so every card lines up
	for uid0 in _order + _forder:
		if not view.units.has(uid0): continue
		var sl0 := _slots(view.units[uid0])
		for k0 in sl0.size():
			var cw0 := _chip_w(sl0[k0][0], sl0[k0][1])
			if k0 % 2 == 0: _c1w287 = maxf(_c1w287, cw0)
			else: _c2w287 = maxf(_c2w287, cw0)
	_tw287 = 27.0 + _c1w287 + (VG + _c2w287 if _c2w287 > 0.0 else 0.0) + 5.0
	# s347 r8k part 5: the old code tags (_on_grid) gave way to the board chips (_place_chips)
	_layout4()
	if _pn_layer != null: _pn_layer.queue_redraw()

func _draw_panels() -> void:
	if not CARDS407: return
	_cv287 = _pn_layer
	for pq in _panel_q: _panel(pq[0], pq[1])
	_det_r = Rect2()
	_console4(_con_r)
	_cv287 = null

# ---------- s293 (owner pick 2 / Gemini G3): unit-detail panel, opened by tapping a card or the unit ----------
var _det_r := Rect2()

func _dtxt(p: Vector2, t: String, fs: int, col: Color, bold := false, right := -1.0) -> void:
	var f: Font = TH.font("body_b" if bold else "body")
	var x := p.x
	if right > 0.0: x = right - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_pn_layer.draw_string_outline(f, Vector2(x, p.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(Color(OUT, OUT.a * col.a)))
	_pn_layer.draw_string(f, Vector2(x, p.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(col))

func _dnum(p: Vector2, t: String, fs: int, col: Color, right: float) -> void:
	var f: Font = TH.font("mono")
	var xr := right - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_pn_layer.draw_string_outline(f, Vector2(xr, p.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(Color(OUT, OUT.a * col.a)))
	_pn_layer.draw_string(f, Vector2(xr, p.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(col))

func _dicon(c: Vector2, key: String, sz: float, a := 1.0, col: Variant = null) -> void:
	var r := Rect2(c - Vector2(sz, sz) * 0.5, Vector2(sz, sz))
	var o := icon_tex(key + "_o")
	var f := icon_tex(key)
	if o != null: _pn_layer.draw_texture_rect(o, r, false, Color(OUT, OUT.a * a))
	if f != null: _pn_layer.draw_texture_rect(f, r, false, Color(col if col != null else ICON_COL.get(key, INK), a))


var _det_t0 := -10.0




func _panel(v: Dictionary, br: Rect2) -> void:   # s287d (owner C1): small stats panel beside the HP bar, tap / hover only
	var hv := _haves(v)
	var mx := maxf(1.0, float(v["maxHp"]))
	var arm := maxf(0.0, float(v.get("armor", 0.0)))
	var c1 := 0.0
	var c2 := 0.0
	for k in hv.size():
		if k % 2 == 0: c1 = maxf(c1, _chip_w(hv[k][0], hv[k][1]))
		else: c2 = maxf(c2, _chip_w(hv[k][0], hv[k][1]))
	var mf: Font = TH.font("mono")
	var hpt := "%s/%s" % [R_num(float(v["hp"])), R_num(mx)]
	var top_w := mf.get_string_size(hpt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 10.0 + (_chip_w("armor", R_num(arm)) + VG if arm > 0.0 else 0.0)
	var w := maxf(top_w, c1 + (VG + c2 if c2 > 0.0 else 0.0)) + 8.0
	var rows := (hv.size() + 1) / 2
	var h := 4.0 + 11.5 + float(rows) * 11.5 + 2.0
	var p := Vector2(br.end.x + 5.0, br.end.y - h)
	if p.x + w > size.x - 4.0: p.x = br.position.x - 5.0 - w
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.09, 0.95)   # solid: chips behind must not show through
	sb.set_corner_radius_all(3)
	sb.border_color = LINE
	sb.set_border_width_all(1)
	_cv287.draw_style_box(sb, Rect2(p, Vector2(w, h)))
	var hy := p.y + 3.5
	_cv287.draw_rect(Rect2(p.x + 4.0, hy + 3.0, 5.0, 4.0), Color("#5e9a45"))   # HP mark (green block = the bar colour)
	_cv287.draw_string(mf, Vector2(p.x + 11.0, hy + 8.0), hpt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, _vc299(INK))
	if arm > 0.0: _chip(Vector2(p.x + 4.0 + top_w - _chip_w("armor", R_num(arm)), hy), "armor", R_num(arm), 1.0, false)
	for k in hv.size():
		var gx := p.x + 4.0 + (0.0 if k % 2 == 0 else c1 + VG)
		_chip(Vector2(gx, hy + 11.5 + float(k / 2) * 11.5), hv[k][0], hv[k][1], 1.0, false)


const TAG_COL := {"atk": Color("#b8493a"), "multi": Color("#7a5fb8"), "burn": Color("#d9742a"), "shock": Color("#c7a21f"),
	"armhit": Color("#5d7f99"), "heal": Color("#43904c")}   # s294 r35s8b: one colour per kind (own palette, no icons)
const TAG_COL2 := {"atk": Color("#c8384f"), "multi": Color("#8a63d2"), "burn": Color("#e58a1f"), "shock": Color("#d8b81c"),
	"armhit": Color("#4f86b0"), "heal": Color("#3f9e58")}   # s295 r35s9: wider hue gaps (atk rose-red vs burn orange)
const TAG_COL3 := {"atk": Color("#ff6b6b"), "multi": Color("#b99cff"), "burn": Color("#ffa04a"), "shock": Color("#ffe066"),
	"armhit": Color("#8cc4ef"), "heal": Color("#7ee08f")}   # s295 r35s9: light tints for coloured text / stripes on a dark plate

func _on_grid(v: Dictionary, br: Rect2) -> void:   # s294 r35s8b (owner): only present values, colour = kind, 3 rows x 2
	var have := []
	for q in _slots(v):
		if q[2]: have.append(q)
	if have.is_empty(): return
	var mf: Font = TH.font("mono")
	var fs := 8
	var nc := 2 if false else 3   # s294 r35s8c: 3 per row
	var cw := [0.0, 0.0, 0.0]
	for k in have.size(): cw[k % nc] = maxf(cw[k % nc], mf.get_string_size(String(have[k][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 6.0)
	var rows := (have.size() + nc - 1) / nc
	var th := 10.0
	var w := 0.0
	for c in mini(nc, have.size()): w += float(cw[c]) + (1.0 if c > 0 else 0.0)
	var h := float(rows) * th + float(rows - 1)
	var x0 := roundf(br.get_center().x - w * 0.5)
	var y0 := br.position.y - 2.0 - h
	var on := int(v["uid"]) == picked
	for k in have.size():
		var tx0 := x0
		for c in k % nc: tx0 += float(cw[c]) + 1.0
		var tr := Rect2(tx0, y0 + float(k / nc) * (th + 1.0), cw[k % nc], th)
		var t := String(have[k][1])
		var tx := tr.position.x + (tr.size.x - mf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) * 0.5
		var kd: String = have[k][0]
		var tcol := Color(1, 1, 1, 0.98)
		var ocol := Color(0.05, 0.06, 0.08, 0.75)
		var V := ""
		if V == "": V = "e"   # s297: owner picked E (note 74b)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(1)
		match V:
			"b":   # new hues + white frame
				sb.bg_color = Color(TAG_COL2.get(kd, INK), 0.92)
				sb.border_color = Color(1, 1, 1, 0.95); sb.set_border_width_all(2 if on else 1)
			"c":   # new hues, no frame (picked = white frame)
				sb.bg_color = Color(TAG_COL2.get(kd, INK), 0.92)
				if on: sb.border_color = Color(1, 1, 1, 0.95); sb.set_border_width_all(1)
			"d":   # new hues + dark frame (picked = white)
				sb.bg_color = Color(TAG_COL2.get(kd, INK), 0.92)
				sb.border_color = Color(1, 1, 1, 0.95) if on else Color(0.06, 0.07, 0.09, 0.9); sb.set_border_width_all(1)
			"e":   # new hues + lighter same-hue frame (picked = white)
				sb.bg_color = Color(TAG_COL2.get(kd, INK), 0.92)
				sb.border_color = Color(1, 1, 1, 0.95) if on else Color(TAG_COL3.get(kd, INK), 0.95); sb.set_border_width_all(1)
			"f":   # muted hues, no frame, darker bottom edge (picked = white frame)
				var base: Color = TAG_COL2.get(kd, INK)
				sb.bg_color = Color(base.darkened(0.25), 0.90)
				sb.border_color = Color(1, 1, 1, 0.95) if on else Color(base.darkened(0.6), 0.9)
				if on: sb.set_border_width_all(1)
				else: sb.border_width_bottom = 1
			"g":   # dark slate plate, coloured number (picked = white frame)
				sb.bg_color = Color(TH.R23_INK, 0.82)
				tcol = Color(TAG_COL3.get(kd, INK), 1.0); ocol = Color(0.03, 0.04, 0.05, 0.6)
				if on: sb.border_color = Color(1, 1, 1, 0.95); sb.set_border_width_all(1)
			"h":   # dark slate plate + coloured left stripe, white number (picked = white frame)
				sb.bg_color = Color(TH.R23_INK, 0.82)
				sb.border_color = Color(TAG_COL2.get(kd, INK), 1.0); sb.border_width_left = 3
				if on:
					sb.border_color = Color(1, 1, 1, 0.95); sb.set_border_width_all(1); sb.border_width_left = 3
				tx += 1.0
			_:   # a = round 35s8c
				sb.bg_color = Color(TAG_COL.get(kd, INK), 0.92)
				if on or nc == 3:   # s294 r35s8c (owner): white frame on every tag, picked = 2 px
					sb.border_color = Color(1, 1, 1, 0.95); sb.set_border_width_all(2 if on and nc == 3 else 1)
		var cq := _cutpts299(tr, 3.5)
		draw_colored_polygon(cq, sb.bg_color)
		if sb.border_width_top > 0:
			var iq := _cutpts299(tr.grow(-0.5), 3.0)
			draw_polyline(iq + PackedVector2Array([iq[0]]), sb.border_color, float(sb.border_width_top))
		draw_string_outline(mf, Vector2(tx, tr.position.y + 7.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(ocol))
		draw_string(mf, Vector2(tx, tr.position.y + 7.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(tcol))


func _feet_bars(v: Dictionary, at: int) -> void: # set 416b: works the bars out; _paint_bar and _paint_cd draw them when they changed
	var sig := _bar_sig(v, at)
	if sig.is_empty():
		if not (_bar_n[at][1] as Array).is_empty():
			_bar_n[at][1] = []
			_bar_n[at][0].queue_redraw()
	elif sig != _bar_n[at][1]:
		_bar_n[at][1] = sig
		_bar_n[at][0].queue_redraw()
	var cd := []
	if not sig.is_empty() and not sig[8]:
		var cf := _cd_frac(v)
		var held := _stun_left(v) > 0.0
		cd = [sig[0], sig[1], cf, held, not held and cf >= 0.0 and _cd_rem(v) < 0.4, int(v["side"]) == 0]
	if cd != _cd_n[at][1]:
		_cd_n[at][1] = cd
		_cd_n[at][0].queue_redraw()

func _bar_sig(v: Dictionary, _at: int) -> Array: # all a life bar's picture hangs on, [] = none
	var dead: bool = v.get("down") == true or float(v["hp"]) <= 0.0
	var was := _trail_of(v)
	if dead and was <= 0.0: return []   # 415n: the bar goes when the last part has run out
	var g: Variant = _grp(int(v["uid"]))
	if g == null: return []
	var sh: Variant = g.get("shadow")
	if not (sh is Node3D) or not ((sh as Node3D).is_visible_in_tree() or dead and stage.shown == "battle"): return []
	var cam := get_viewport().get_camera_3d()
	if cam == null: return []
	var gp := (sh as Node3D).global_position
	if cam.is_position_behind(gp): return []
	var inv := get_global_transform_with_canvas().affine_inverse()
	var c: Vector2 = inv * cam.unproject_position(gp)
	var low: Vector2 = inv * cam.unproject_position(gp + Vector3(0, 0, 0.40))   # front edge of the shadow
	var x0 := roundf(c.x - BAR_W * 0.5)
	var y0 := _bar_y(v, low.y)
	var mx := maxf(1.0, float(v["maxHp"]))
	var uidb := int(v["uid"])
	_mx0[uidb] = maxf(float(_mx0.get(uidb, 0.0)), mx)
	var full := HP_H + 3.0
	if not dead: _bar287[uidb] = Rect2(x0, y0, BAR_W, full)   # s287c: HP + cooldown bar = the divider line
	var boss := BAR.life(v)   # 415z-7: a boss with several life bars shows the present one only, the next one's colour behind it
	var arm287 := maxf(0.0, float(v.get("armor", 0.0)))
	if not dead:
		if not boss.is_empty(): _xn415.append([x0 - 1.0 - _px407(4.0), y0 + full * 0.5, "x%d" % boss["left"], BAR.life_col(boss["left"]).lerp(Color.WHITE, 0.35)])
		if ARM299 and arm287 > 0.0:   # s299 r35z18: shield symbol + armour number at the bar end
			var ss := 12.0
			_arm299.append([Rect2(x0 + BAR_W - ss * 0.35, y0 - 5.0 / D407, ss, ss), R_num(arm287)])   # set 407n (owner S1): starts under the stat tags (the picture has 4 empty px on top)
	return [x0, y0, mx, float(_mx0[uidb]), clampf(float(v["hp"]), 0.0, mx), was, 0.0 if ARM299 else arm287, boss, dead]

func _paint_bar(at: int) -> void:
	var q: Array = _bar_n[at][1]
	if q.is_empty(): return
	var ci: Control = _bar_n[at][0]
	var x0: float = q[0]
	var y0: float = q[1]
	var mx: float = q[2]
	var hp: float = q[4]
	var was: float = q[5]
	var arm287: float = q[6]
	var boss: Dictionary = q[7]
	var dead: bool = q[8]
	var cut := 1.0 - mx / float(q[3])
	var fr := hp / mx
	# r35h: soft bar — see-through edge, muted colours, 1 px rounded ends (owner: blend with the background)
	var full := HP_H + 3.0
	ci.draw_colored_polygon(_cutpts299(Rect2(x0 - 1.0, y0 - 1.0, BAR_W + 2.0, full + 2.0), 2.5), Color(0.07, 0.06, 0.05, 0.62))   # s299 r35z22: cut-corner HP bar
	if not boss.is_empty():
		var one: float = boss["one"]
		var top: float = boss["under"] + one
		cut = clampf((top - mx) / one, 0.0, 1.0) if mx < float(q[3]) else 0.0   # a max HP cut: only what it takes of this bar
		hp = one * float(boss["share"])
		mx = maxf(1.0, one * (1.0 - cut))
		if was > top and hp >= one * 0.999 and not dead: was = -minf(was - top, one)   # the end of the bar that just broke
		else: was = clampf(was - float(boss["under"]), 0.0, one)
	_soft_rect(Rect2(x0, y0, BAR_W, HP_H), Color(0.09, 0.08, 0.06, 0.65), ci)
	if not boss.is_empty() and boss["left"] > 1: _cutbar415(x0, y0, BAR_W, Color(BAR.life_col(boss["left"] - 1), 0.97), ci)
	var sc287 := BAR_W * (1.0 - cut) / (mx if ARM299 else maxf(mx, hp + arm287))   # s287d: armour = white part right after the HP (owner C1)
	var hw := roundf(hp * sc287)
	if hw > 0.0:
		var hc := Color(BAR.life_col(boss["left"]), 0.97) if not boss.is_empty() else Color("#5e9a45", 0.97) if fr > 0.3 else Color("#bf8530", 0.97)
		if hw >= 3.0: ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 + 1.5, y0), Vector2(x0 + hw, y0), Vector2(x0 + hw, y0 + HP_H), Vector2(x0, y0 + HP_H), Vector2(x0, y0 + 1.5)]), hc)
		else: _soft_rect(Rect2(x0, y0, hw, HP_H), hc, ci)
	if was < 0.0: _cutbar415(x0, y0, roundf(-was * sc287), TRAIL_COL, ci)   # 415z-7: lost with the bar that broke, on the new full one
	var tw := roundf(minf(was, mx) * sc287) - hw   # 415n: what was just lost
	if tw > 0.0:
		if hw < 1.0 and tw >= 3.0: ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 + 1.5, y0), Vector2(x0 + tw, y0), Vector2(x0 + tw, y0 + HP_H), Vector2(x0, y0 + HP_H), Vector2(x0, y0 + 1.5)]), TRAIL_COL)
		else: ci.draw_rect(Rect2(x0 + hw, y0, tw, HP_H), TRAIL_COL)
	if dead: return
	var aw287 := roundf((hp + arm287) * sc287) - hw
	if aw287 > 0.0 and not ARM299: ci.draw_rect(Rect2(x0 + hw, y0, aw287, HP_H), Color(0.93, 0.93, 0.9, 0.95))   # s299 r35z19: no white part
	if hw > 2.0: ci.draw_rect(Rect2(x0 + 1.0, y0, hw - 2.0, 1.0), Color(1.0, 0.98, 0.85, 0.14))   # sun-lit top edge
	if cut > 0.001:   # r35l: max HP cut = black part eating the bar from the right
		var cw := roundf(BAR_W * cut)
		ci.draw_rect(Rect2(x0 + BAR_W - cw, y0, cw, HP_H), Color(0.02, 0.02, 0.02, 0.95))

func _paint_cd(at: int) -> void: # [left, top, share, stunned, nearly ready, own]
	var q: Array = _cd_n[at][1]
	if q.is_empty(): return
	var ci: Control = _cd_n[at][0]
	ci.draw_rect(Rect2(q[0], q[1] + HP_H + 1.0, BAR_W, 2.0), Color(STOP_COL.darkened(0.55), 0.97) if q[3] else Color(0.09, 0.08, 0.06, 0.6))   # an empty bar shows it too
	if q[2] >= 0.0: ci.draw_rect(Rect2(q[0], q[1] + HP_H + 1.0, BAR_W * q[2], 2.0), STOP_COL if q[3] else Color(1, 0.98, 0.9, 0.85) if q[4] else Color(Color("#4f7fc4") if q[5] else Color("#c0564f"), 0.97))

func _cutbar415(x: float, y: float, w: float, c: Color, ci: CanvasItem = self) -> void:   # 415z-7: a part of the life bar from its left end, that corner cut
	if w >= 3.0: ci.draw_colored_polygon(PackedVector2Array([Vector2(x + 1.5, y), Vector2(x + w, y), Vector2(x + w, y + HP_H), Vector2(x, y + HP_H), Vector2(x, y + 1.5)]), c)
	elif w > 0.0: ci.draw_rect(Rect2(x, y, w, HP_H), c)

func _soft_rect(r: Rect2, c: Color, ci: CanvasItem = self) -> void:   # r35h: rectangle with the 4 corner pixels left out
	if r.size.x < 3.0 or r.size.y < 3.0:
		ci.draw_rect(r, c); return
	ci.draw_rect(Rect2(r.position.x + 1.0, r.position.y, r.size.x - 2.0, r.size.y), c)
	ci.draw_rect(Rect2(r.position.x, r.position.y + 1.0, 1.0, r.size.y - 2.0), c)
	ci.draw_rect(Rect2(r.end.x - 1.0, r.position.y + 1.0, 1.0, r.size.y - 2.0), c)




# s293 r35s6: one plate, many fade shapes. top_dark = the dark edge is the top (foe cards, detail band)


const CH := 11.0     # r35m: every chip 11 tall
const VG := 6.0      # r35m: gap between values inside the card

func _effect_chip(r: Rect2, e: Array, a: float) -> void:   # [key, icon, buff?, time left 0..1 (-1 = none), tip, mark "+" / "-" / ""]
	var buff: bool = e[2]
	var bg := Color("#2f6db5", 0.92 * a) if buff else Color("#b8343a", 0.92 * a)
	var mks := "s"
	var mk: String = e[5]
	if mks == "s":   # s299 r35w15: picked look
		var pp := _cutpts299(r, r.size.x * 0.15)
		draw_colored_polygon(pp, bg)
		draw_polyline(pp + PackedVector2Array([pp[0]]), Color(OUT, 0.7 * a), 1.0)
		_ic_q.append([r, "n_" + String(e[1]), Color(1, 1, 1, 0.97), a])
		if mk != "": _ic_q.append(["ntex", r, "n_plus" if mk == "+" else "n_minus", a])
	elif mks != "" and mks != "0":   # s299 r35w10: cut-corner chip + bigger icon + mark style
		var k := roundf(r.size.x * 0.28)
		var pp := _cutpts299(r, k)
		draw_colored_polygon(pp, bg)
		draw_polyline(pp + PackedVector2Array([pp[0]]), Color(OUT, 0.7 * a), 1.0)
		_ic_q.append([r.grow(-0.4), e[1], Color(1, 1, 1, 0.97), a])
		if mk != "" and r.size.x >= 9.0:
			_ic_q.append(["mk" + mks, r, mk == "+", k, a])
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(2)
		sb.border_color = Color(OUT, 0.7 * a)
		draw_style_box(sb, r)
		_ic_q.append([r.grow(-1.5), e[1], Color(1, 1, 1, 0.97), a])
		if mk != "" and r.size.x >= 9.0:   # s299 r35w8b: no mark on small chips · white "+" / "−" at the top-right corner = which way the stat goes
			_ic_q.append([mk, r.position + Vector2(r.size.x - 1.5, 1.5), a])
	var fr: float = e[3]
	if fr >= 0.0:   # r35m: time left = the chip fades from the top down (used part = dim veil on top)
		_ic_q.append(["veil", Rect2(r.position, Vector2(r.size.x, roundf(r.size.y * (1.0 - fr)))), a])

func _row1(v: Dictionary) -> Array:   # burn / shock on the unit (numbers)
	var out := []
	if float(v.get("armor", 0.0)) > 0.0: out.append(["armor", R_num(float(v["armor"]))])   # s287e: armour number row (35o)
	if float(v.get("shock", 0.0)) > 0.0: out.append(["shock", R_num(float(v["shock"]))])   # set 407n (owner B1): shock before burn
	if float(v.get("burn", 0.0)) > 0.0: out.append(["burn", R_num(float(v["burn"]))])
	return out

const BUFF_KEYS := [["hitAmp", "atk", "พลังโจมตีแรงขึ้น %s%%"], ["burnAmp", "burn", "ไฟแรงขึ้น %s%%"], ["shockAmp", "shock", "สายฟ้าแรงขึ้น %s%%"],
	["armorAmp", "armor", "เกราะที่ได้รับเพิ่ม %s%%"], ["healAmp", "heal", "ฮีลที่ได้รับเพิ่ม %s%%"], ["cdAmp", "cd", "ผลลดคูลดาวน์เพิ่ม %s%%"],
	["healToAtk", "h2a", "ฮีลแปลงเป็นพลังโจมตี %s%%"]]
const DEBUFF_KEYS := [["dmgTaken", "vuln", "โดนดาเมจตีแรงขึ้น %s%%", false], ["burnTaken", "burn", "โดนไฟแรงขึ้น %s%%", true],
	["shockTaken", "shock", "โดนสายฟ้าแรงขึ้น %s%%", true]]

var _tbres: Variant = null
var _tbamp := {}   # uid -> {stat key: the part a tribe gives}
func _tribe_part(v: Dictionary, key: String) -> float:   # set 407m (owner): the tribe column shows the tribe's buffs, the creatures only their other ones
	if not is_same(_tbres, view.result):
		_tbres = view.result
		_tbamp = {}
		var RL: Dictionary = (load("res://scripts/rules.gd") as GDScript).RULES()
		for e in view.events:
			if e["k"] != "start": continue
			for u in e["units"]:   # whoever comes in later gets no tribe buff (battle.gd)
				var on: Dictionary = e["tribes"][int(u["side"])]
				var amp := {}
				for q in [["วายุ", "dmgPct", "hitAmp"], ["สายฟ้า", "shockDmgPct", "shockAmp"]]:
					var at: int = RL["tribeSteps"].map(func(n): return float(n)).find(float(on.get(q[0], 0.0)))
					var li: Variant = RL["tribeBonus"].get(q[0], {}).get(q[1])
					if at >= 0 and li is Array and at < li.size(): amp[q[2]] = float(li[at])
				_tbamp[int(u["uid"])] = amp
			break
	return float(_tbamp.get(int(v["uid"]), {}).get(key, 0.0))

func _effects(v: Dictionary) -> Array:   # set 416b: worked out again only when something in it changed (the list is shared: never change it)
	var st: Variant = v.get("stat")
	var uid := int(v["uid"])
	var from := [st.hash() if st is Dictionary else 0, _stun_left(v), v.get("stunL"), v.get("stunT"), _time_left(v, "sil"), v.get("silL"), v.get("silT"), _time_left(v, "halt") > 0.0, v.get("haltN"), v.get("slowM"), TH.lang]
	var c: Variant = _eff_c.get(uid)
	if c != null and c[0] == from and _seen.has(uid) and is_same(_tbres, view.result): return c[1]
	var out := _effects_now(v)
	_eff_c[uid] = [from, out]
	return out

func _effects_now(v: Dictionary) -> Array:   # buffs + debuffs, the newest first: [key, icon, buff?, ring, tip, plus?, how much (415w: time = when it ends)]
	var uid := int(v["uid"])
	var now: Array = []
	var sl := _stun_left(v)
	if sl > 0.0:
		var tot := maxf(0.001, float(v.get("stunL", 1.0)) / 1000.0)
		now.append(["stun", "stun", false, clampf(sl / tot, 0.0, 1.0), TH.ui_text("st_stun", {"t": "%.1f" % sl}), "", float(v["stunT"]) + float(v["stunL"])])
	var left := _time_left(v, "sil") # 415w: no skills
	if left > 0.0: now.append(["nosk", "nosk", false, clampf(left * 1000.0 / maxf(1.0, float(v["silL"])), 0.0, 1.0), TH.ui_text("st_nosk", {"t": "%.1f" % left}), "", float(v["silT"]) + float(v["silL"])])
	if _time_left(v, "halt") > 0.0: now.append(["halt", "cd", false, -1.0, TH.ui_text("st_halt", {"n": R_num(float(v["haltN"]))}), "+", float(v["haltN"])]) # 415y (owner): as a slower cooldown
	var slow := snappedf((float(v.get("slowM", 1.0)) - 1.0) * 100.0, 0.1)
	if slow > 0.0: now.append(["cdSlow", "cd", false, -1.0, TH.ui_text("st_cdSlow", {"n": R_num(slow)}), "+", slow])
	var st: Variant = v.get("stat")
	if st is Dictionary:
		for bk in BUFF_KEYS:
			var val := float(st.get(bk[0], 0.0)) if st.get(bk[0]) is float or st.get(bk[0]) is int else 0.0
			val -= _tribe_part(v, bk[0])
			if val > 0.001: now.append([bk[0], bk[1], true, -1.0, TH.ui_text("st_%s" % bk[0], {"n": R_num(val)}), "+", val])
		for dk in DEBUFF_KEYS:
			var val := float(st.get(dk[0], 0.0)) if st.get(dk[0]) is float or st.get(dk[0]) is int else 0.0
			if val > 0.0: now.append([dk[0], dk[1], false, -1.0, TH.ui_text("st_%s" % dk[0], {"n": R_num(val)}), "+", val])
	var seen: Dictionary = _seen.get(uid, {})
	var keep := {}
	for e in now:
		var was: Variant = seen.get(e[0])
		if was == null or float(e[6]) > float(was[1]) + 0.05: _seen_n += 1 # new, or put on again (more, or longer): to the front
		keep[e[0]] = [_seen_n if was == null or float(e[6]) > float(was[1]) + 0.05 else was[0], float(e[6])]
	_seen[uid] = keep   # an effect that ends and comes back later is new again
	now.sort_custom(func(p, q): return int(keep[p[0]][0]) > int(keep[q[0]][0]))   # 415y (owner): the newest in front
	return now




func _slots(v: Dictionary) -> Array:   # s287e: [kind, text, present] for the 6 fixed slots
	var have := {}
	for it in _haves(v): have[it[0]] = it[1]
	var out := []
	for kd in SLOT_KEYS: out.append([kd, have.get(kd, "–"), have.has(kd)])
	return out

func _haves(v: Dictionary) -> Array: # r35l: flat values only (every % boost moved outside the card as a buff chip)
	var out := []
	var st: Variant = v.get("stat")
	var sd: Dictionary = st if st is Dictionary else {}
	if sd.has("atk") and float(sd["atk"]) != 0.0: out.append(["atk", R_num(float(sd["atk"]))])
	var m := float(sd.get("multi", v.get("multi", 1.0)))
	if m > 1.0: out.append(["multi", "×" + R_num(m)])   # s299 r35y
	for hk in [["burnHit", "burn"], ["shockHit", "shock"], ["armorHit", "armhit"], ["healHit", "heal"]]:
		var val := float(sd.get(hk[0], 0.0)) if sd.get(hk[0]) is float or sd.get(hk[0]) is int else 0.0
		if val != 0.0: out.append([hk[1], R_num(val)])
	return out


static func short_num(x: float) -> String:
	var ax := absf(x)
	var sg := "-" if x < 0.0 else ""
	if ax < 1000.0: return sg + R_raw(ax)
	for u in [[1e9, "B"], [1e6, "M"], [1e3, "K"]]:
		if ax >= float(u[0]):
			var q := ax / float(u[0])
			if q < 9.95:
				var t := "%.1f" % (floorf(q * 10.0) / 10.0)
				if t.ends_with(".0"): t = t.substr(0, t.length() - 2)
				return sg + t + String(u[1])
			return sg + str(int(floorf(q))) + String(u[1])
	return sg + R_raw(ax)

static func R_num(x: float) -> String:
	return short_num(x)

static func R_raw(x: float) -> String:
	return str(int(x)) if absf(x - roundf(x)) < 0.001 else "%.1f" % x

func _chip_w(kind: String, t: String) -> float:
	return ISZ + 1.0 + TH.font("mono").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x

func _chip(p: Vector2, kind: String, t: String, a: float, plate: bool) -> float: # returns the right end x
	var mf: Font = TH.font("mono")
	var fs := 8
	var px := 1.5
	var gw := ISZ - 1.0
	var tw := mf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var w := gw + 2.0 + tw
	if plate:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#16202a", 0.80 * a)
		sb.border_color = Color(ICON_COL[kind], 0.55 * a)
		sb.set_corner_radius_all(2)
		draw_style_box(sb, Rect2(p.x - 2.0, p.y - 1.5, w + 4.0, CH))
	if _cv287 != null:
		var ir := Rect2(p.x - 1.0, p.y - 0.5, ISZ, ISZ)
		var o := icon_tex(kind + "_o")
		var f := icon_tex(kind)
		if o != null: _cv287.draw_texture_rect(o, ir, false, Color(OUT, OUT.a * a))
		if f != null: _cv287.draw_texture_rect(f, ir, false, Color(ICON_COL[kind], a))
		_cv287.draw_string_outline(mf, Vector2(p.x + gw + 2.0, p.y + 7.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(Color(OUT, OUT.a * a)))
		_cv287.draw_string(mf, Vector2(p.x + gw + 2.0, p.y + 7.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(Color(MUTE, a)))
		return p.x + w
	_ic_q.append([Rect2(p.x - 1.0, p.y - 0.5, ISZ, ISZ), kind, ICON_COL[kind], a])
	draw_string_outline(mf, Vector2(p.x + gw + 2.0, p.y + 7.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(Color(OUT, OUT.a * a)))
	draw_string(mf, Vector2(p.x + gw + 2.0, p.y + 7.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(Color(MUTE, a)))
	return p.x + w

static func icon_tex(key: String) -> Texture2D:
	if not _itex.has(key):
		var path := ICON_DIR + key + ".png" # imported with mipmaps (crisp at small sizes on the linear layer)
		_itex[key] = load(path) if ResourceLoader.exists(path) else null
	return _itex[key]

func _draw_icons() -> void:
	for q in _ic_q:
		if q[0] is String and (q[0] == "+" or q[0] == "-"):
			var p: Vector2 = q[1]
			var a0: float = q[2]
			_ic_layer.draw_rect(Rect2(p.x - 3.0, p.y - 1.5, 5.0, 3.0), Color(OUT, 0.9 * a0))
			_ic_layer.draw_rect(Rect2(p.x - 2.5, p.y - 0.5, 4.0, 1.0), Color(1, 1, 1, a0))
			if q[0] == "+":
				_ic_layer.draw_rect(Rect2(p.x - 2.0, p.y - 2.5, 3.0, 5.0), Color(OUT, 0.9 * a0))
				_ic_layer.draw_rect(Rect2(p.x - 2.5, p.y - 0.5, 4.0, 1.0), Color(1, 1, 1, a0))
				_ic_layer.draw_rect(Rect2(p.x - 1.0, p.y - 2.0, 1.0, 4.0), Color(1, 1, 1, a0))
			continue
		if q[0] is String and String(q[0]).begins_with("mk"):   # s299 r35w10 mark styles
			_mark299(String(q[0]).substr(2), q[1], q[2], q[3], q[4])
			continue
		if q[0] is String and q[0] == "ntex":   # s299 r35w15: baked + / − mark
			var tx := icon_tex(String(q[2]))
			if tx != null: _ic_layer.draw_texture_rect(tx, q[1], false, Color(1, 1, 1, float(q[3])))
			continue
		if q[0] is String and q[0] == "veil":
			var vr: Rect2 = q[1]
			if vr.size.y > 0.0: _ic_layer.draw_rect(vr, Color(0.06, 0.07, 0.08, 0.62 * float(q[2])))
			continue
		if q[0] is String and q[0] == "ring":
			var cc: Vector2 = q[1]
			var rr: float = q[2]
			var f0: float = q[3]
			_ic_layer.draw_arc(cc, rr, 0.0, TAU, 32, Color(OUT, 0.55 * float(q[4])), 1.5, true)
			_ic_layer.draw_arc(cc, rr, -PI * 0.5, -PI * 0.5 + TAU * f0, 32, Color(1, 1, 1, 0.95 * float(q[4])), 1.5, true)
			continue
		var r: Rect2 = q[0]
		var a: float = q[3]
		var o := icon_tex(String(q[1]) + "_o")
		var f := icon_tex(String(q[1]))
		var kq := String(q[1])
		var fc: Color = NUM299[kq] if NUM299.has(kq) else Color(q[2]).lightened(0.15)
		if o != null:   # s299 r35z15: outline variants
			var iv := "6"
			var oc := Color(0.03, 0.04, 0.05, a)
			if iv == "2": oc.a = 0.55 * a
			elif iv == "4": oc = Color("#0e1a26", a)
			elif iv == "5": oc = Color(fc.darkened(0.65), a)
			if iv in ["7", "8"]: pass   # s299 r35z17: no outline
			elif iv in ["6", "9", "10"] and f != null:   # s299 r35z16: same ring as the number outline (1 px, opaque)
				var nc := Color(0.02, 0.03, 0.04, a)
				var ow := 0.0 if false else 0.5   # s299 r35z20
				for dv in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2(-0.7, 0.7), Vector2(0.7, 0.7)]:
					_ic_layer.draw_texture_rect(f, Rect2(r.position + dv * ow, r.size), false, nc)
			elif iv in ["3", "4", "5"]:
				_ic_layer.draw_texture_rect(o, r, false, oc)
			else:
				for dv in [Vector2(-0.7, 0), Vector2(0.7, 0), Vector2(0, -0.7), Vector2(0, 0.7)]:
					_ic_layer.draw_texture_rect(o, Rect2(r.position + dv, r.size), false, oc)
		if "6" in ["9", "10"]: fc = fc.darkened(0.3)   # s299 r35z17: dimmer fill
		if f != null: _ic_layer.draw_texture_rect(f, r, false, Color(fc, a))
	if ARM299:   # s299 r35z18: HP-bar shields, number drawn over the symbol
		for e in _arm299: _shield407(e[0], String(e[1]))
	for e in _xn415: _xnum415(e[0], e[1], e[2], e[3])
	_draw_tip()

func _draw_tip() -> void:   # r35l: hover (PC) or a tapped chip (touch, 2.5 s)
	return   # s293: replaced by the unit-detail panel
	var txt := ""
	var at := Rect2()
	var m := get_local_mouse_position()
	for i in range(_tips.size() - 1, -1, -1):
		if (_tips[i][0] as Rect2).has_point(m):
			txt = _tips[i][1]; at = _tips[i][0]; break
	var hov := ""   # stills: show the tooltip of card N's first effect chip
	if txt == "" and hov != "" and _tips.size() > 0:
		for t in _tips:
			if String(t[1]).find(hov) >= 0: txt = t[1]; at = t[0]; break
	if txt == "" and _pin_tip != "" and Time.get_ticks_msec() / 1000.0 < _pin_t:
		txt = _pin_tip; at = _pin_r
	if txt == "": return
	var f: Font = TH.font("body")
	var fs := 10
	var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var box := Rect2(clampf(at.position.x, 4.0, size.x - tw - 14.0), at.position.y - 20.0, tw + 10.0, 16.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#16202a", 0.94)
	sb.border_color = Color(1, 1, 1, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	var cp := _cutpts299(box, 4.0)
	_ic_layer.draw_colored_polygon(cp, sb.bg_color)
	var ip := _cutpts299(box.grow(-0.5), 3.5)
	_ic_layer.draw_polyline(ip + PackedVector2Array([ip[0]]), sb.border_color, 1.0)
	_ic_layer.draw_string(f, box.position + Vector2(5.0, 12.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(INK))



const STOP_COL := Color("#9aa2ad", 0.97)   # 415y: the cooldown bar while a stun holds it
func _cd_rem(v: Dictionary) -> float:   # without the time it stands: the bar keeps its place until it goes on
	if not v.has("cdl"): return -1.0
	return maxf(0.0, (float(v["cdl"]) - maxf(0.0, float(view.clock) - float(v["cdlT"]))) / 1000.0 - _stun_left(v))

func _cd_frac(v: Dictionary) -> float:
	var rem := _cd_rem(v)
	if rem < 0.0: return -1.0
	var st: Variant = v.get("stat")
	var cd := float(st.get("cd", 0.0)) / 1000.0 if st is Dictionary else 0.0
	cd = maxf(cd, rem)
	if _time_left(v, "halt") > 0.0: cd = maxf(cd * float(v.get("haltX", 1.0)), rem) # 415y: a longer cooldown: the bar does not jump back, it fills slower
	if cd <= 0.0: return 1.0
	return clampf(1.0 - rem / cd, 0.0, 1.0)

func _time_left(v: Dictionary, k: String) -> float: # s; k = sil (no skills), halt (cooldown stop)
	if float(v.get(k + "L", 0.0)) <= 0.0 or v.get("down") == true: return 0.0
	return maxf(0.0, float(v[k + "L"]) - maxf(0.0, float(view.clock) - float(v[k + "T"]))) / 1000.0

# 415w (owner J1): a chip that is new, or whose value went up, is twice its size at its place for JUMP_HOLD, then goes back in two steps, like the burn / shock marks.
# Several at once: one after the other. v["cj"] = key → [value, s since then]; null = just show them (after a skip)
const CHIP_GAP := 0.16
func _held(v: Dictionary) -> Array:   # what holds it now: no skills, stun
	var out := []
	if _time_left(v, "sil") > 0.0: out.append("nosk")
	if v.get("down") != true and _stun_left(v) > 0.0: out.append("stun")
	return out

func _signs(v: Dictionary) -> Array:   # 415y (owner): the sign comes when the debuff picture on the body is over
	var out := _held(v)
	if out.is_empty() or view.afx == null or not is_instance_valid(view.afx): return out
	for f in view.afx.bufs:
		if f["to"] == int(v["uid"]) and f["g"] == "battle" and f["kind"] in ["slow", "hpcut"] and not f.has("cut"): return []
	return out

func _run_chips(d: float) -> void:
	var dt := d * clampf(float(view.speed), 0.0, 2.0)
	var fx: Variant = view.afx
	for v in view.units.values():
		if fx != null and is_instance_valid(fx):
			if _held(v).is_empty(): fx.dull.erase(int(v["uid"]))
			else: fx.dull[int(v["uid"])] = true
		var g: Variant = _grp(int(v["uid"]))
		if g != null: g["still"] = v.get("down") != true and _stun_left(v) > 0.0   # 415y-2 (owner): a stunned one stands still
		var still: bool = v.has("cj") and v["cj"] == null
		if still: v["cj"] = {}
		var q: Dictionary = v.get_or_add("cj", {})
		var on := {}
		var wait := 0.0
		for e in _effects(v):
			var k: String = e[0]
			var val: float = e[6]
			on[k] = true
			if not q.has(k) or val > float(q[k][0]) + 0.05:
				q[k] = [val, 9.0 if still else -wait, q.has(k)]
				wait += CHIP_GAP
			else:
				q[k][0] = val
				q[k][1] = float(q[k][1]) + dt
		for k in q.keys():
			if not on.has(k): q.erase(k)

func _chip_now(v: Dictionary, e: Array, r: Rect2, own: bool, win: Rect2) -> Variant: # where the chip stands now, null = its turn has not come
	var cj: Variant = v.get("cj")
	var q: Variant = cj.get(e[0]) if cj is Dictionary else null
	if q == null or float(q[1]) >= JUMP_HOLD + 2.0 * JUMP_STEP - 0.001: return r
	if float(q[1]) < 0.0: return r if q[2] else null
	var n := clampi(int(floorf((float(q[1]) - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)
	var a := _px407(float(JUMP_PX[n]) * 1.1)
	var x := clampf(r.get_center().x - a * (0.75 if own else 0.25), win.position.x + _px407(1.0), win.end.x - a - _px407(1.0))
	return Rect2(_sn407(x), _sn407(maxf(r.end.y - a, win.position.y + _px407(1.0))), a, a)

func _stun_left(v: Dictionary) -> float:
	if float(v.get("stunL", 0.0)) <= 0.0: return 0.0
	return maxf(0.0, float(v["stunL"]) - maxf(0.0, float(view.clock) - float(v.get("stunT", 0.0)))) / 1000.0

const ICON_COL := {"stun": Color("#e8eef2"), "burn": Color("#ef8a3c"), "shock": Color("#f2d64b"),
	"atk": Color("#e0d2b4"), "armor": Color("#a9c3d3"), "multi": Color("#e0d2b4"), "armhit": Color("#a9c3d3"),
	"heal": Color("#7fd18a"), "cd": Color("#9fc4ea"), "h2a": Color("#e88fa0"), "vuln": Color("#e07a7a")}

# ---------- picking: tap a card, or tap a unit (either side) on the arena ----------
# s353 B2 (owner A1): _input runs before the GUI, so a tap on a popup button over the team band (match details "ปิด"
# at the bottom right) was eaten here and never reached the button → while the popup (app.pop) or the pause menu
# (app.sysm) is open over the battle, the team board takes no taps.
func _over_layer() -> bool:
	var n: Node = get_parent()
	while n != null and not ("popups" in n):
		n = n.get_parent()
	if n == null:
		return false
	var p: Variant = n.get("pop")
	var m: Variant = n.get("sysm")
	return (p is Control and (p as Control).visible) or (m is Control and (m as Control).visible)

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or view == null: return
	if _over_layer(): return   # s353 B2
	var mb := ev as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT: return
	var p := get_global_transform_with_canvas().affine_inverse() * mb.position
	if block.has_point(p): return   # set 407: the open detail panel takes its own taps
	for r in keep_out:   # set 407m: the tribe columns too
		if (r as Rect2).has_point(p): return
	if picked >= 0 and _pgbtn.has_point(p):   # s299 r35z: page flip
		_pg299 = (_pg299 + 1) % maxi(1, _pgn299)
		get_viewport().set_input_as_handled()
		return
	if _con_r.has_point(p):   # s297: the console stays, tap = nothing
		get_viewport().set_input_as_handled()
		return
	if picked >= 0 and _det_r.has_point(p):   # s293: tap the detail panel = close it
		_pick(picked)
		get_viewport().set_input_as_handled()
		return
	for i in range(_tips.size() - 1, -1, -1):   # r35l: a chip / a \"+N\" card tap shows its detail
		var tr: Rect2 = _tips[i][0]
	for uid in _rects:
		var gy := 0.0 if true else 26.0   # s297: slots touch, no grow
		if (_rects[uid] as Rect2).grow_individual(0, gy, 0, gy).has_point(p):   # s293: card + its chip rows
			_pgj299 = 1   # s299 r35z11: from a card -> status page
			_pick(uid)
			get_viewport().set_input_as_handled()
			return
	var hit := _unit_at(mb.position)
	if hit >= 0:
		_pgj299 = 0   # s299 r35z11: from the arena -> page 1
		_pick(hit)
	elif picked >= 0 and not (get_viewport().gui_get_hovered_control() is BaseButton):   # r35z12: empty ground = close
		picked = -1

func _pick(uid: int) -> void:
	picked = uid   # r35z12: same unit / card again = stays open
	_det_t0 = Time.get_ticks_msec() / 1000.0   # s293 r35s3: open animation restarts on every pick

func _unit_at(screen_p: Vector2) -> int:
	var cam := get_viewport().get_camera_3d()
	if cam == null: return -1
	var canvas_p := get_viewport().get_canvas_transform().affine_inverse() * screen_p
	var best := -1
	var bestd := 1.0e9
	for v in view.units.values():
		var dead299: bool = v.get("down") == true or float(v["hp"]) <= 0.0   # r35z12: dead can be picked too
		var uid := int(v["uid"])
		var s := _spr(uid)
		if s == null: continue
		var aabb := s.get_aabb()
		var rr := Rect2(cam.unproject_position(s.global_transform * aabb.get_endpoint(0)), Vector2.ZERO)
		for i in 8:
			rr = rr.expand(cam.unproject_position(s.global_transform * aabb.get_endpoint(i)))
		if rr.grow(-rr.size.x * 0.15).has_point(canvas_p):
			var d := canvas_p.distance_to(rr.get_center()) + (100000.0 if dead299 else 0.0)   # alive first
			if d < bestd:
				bestd = d; best = uid
	return best

# ---------- white outline on the picked unit's sprite: 4 white silhouettes 1 art pixel out, just behind it ----------
func _silhouette(t: Texture2D) -> Texture2D:
	if _sil.has(t): return _sil[t]
	var img := t.get_image()
	if img == null: return null
	img = img.duplicate()
	img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for yy in img.get_height():
		for xx in img.get_width():
			img.set_pixel(xx, yy, Color(1, 1, 1, 1) if img.get_pixel(xx, yy).a > 0.5 else Color(1, 1, 1, 0))
	var out := ImageTexture.create_from_image(img)
	_sil[t] = out
	return out

func _clear_outline() -> void:
	for o in _outl:
		if is_instance_valid(o): o.queue_free()
	_outl.clear()
	_outl_src = null

func _sync_outline() -> void:
	var s := _spr(picked) if picked >= 0 else null
	if s != null and view.units.has(picked) and (view.units[picked].get("down") == true or float(view.units[picked]["hp"]) <= 0.0):
		s = null
	if s == null:
		if _outl_src != null: _clear_outline()
		return
	if s != _outl_src or (not _outl.is_empty() and _outl[0].get_meta("src") != s.texture):
		_clear_outline()
		var sil := _silhouette(s.texture)
		if sil == null: return
		_outl_src = s
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var o := Sprite3D.new()
			o.texture = sil
			o.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			o.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			o.shaded = false
			o.double_sided = true
			o.material_override = ST.unit_mat(sil) # set 406: no shadow on the picked unit's line
			ST.near_mat(o.material_override, ST.near_now(s)) # set 407r
			o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			o.set_meta("d", d)
			o.set_meta("src", s.texture)
			s.add_child(o)
			_outl.append(o)
	for o in _outl:
		var d: Vector2 = o.get_meta("d")
		o.hframes = s.hframes; o.vframes = s.vframes; o.frame = s.frame
		o.flip_h = s.flip_h; o.flip_v = s.flip_v
		o.centered = s.centered; o.offset = s.offset
		o.pixel_size = s.pixel_size
		o.region_enabled = s.region_enabled; o.region_rect = s.region_rect
		o.render_priority = s.render_priority - 1
		o.position = Vector3(d.x * s.pixel_size, d.y * s.pixel_size, -0.004)


# ---------- s297 r35u: layout 4 (notes 75-77) ----------
const L4_SW := 76.0	 # slot width (base px)
const L4_SH := 26.0	 # slot height
const L4_G := 2.0	   # gap between slots
const L4_PAD := 16.0	# screen side margin
const L4_PB := 8.0	  # bottom margin
const L4_CG := 7.0	  # board <-> console gap
const L4_EFW := {"hitAmp": "ตี", "burnAmp": "ไฟ", "shockAmp": "ฟ้า", "armorAmp": "รับเกราะ", "healAmp": "รับฮีล",
	"cdAmp": "ลดคูล", "healToAtk": "ฮีล→ตี", "dmgTaken": "โดนตี", "burnTaken": "โดนไฟ", "shockTaken": "โดนฟ้า",
	"armorCut": "รับเกราะ", "cdSlow": "คูลช้า", "stun": "มึนงง"}   # s297: short console words (blue = buff, red = debuff)
const L4_VAL := {"atk": "ตี", "multi": "ครั้ง", "burn": "ไฟ", "shock": "ฟ้า", "armhit": "เกราะ", "heal": "ฮีล"}
static var _vtex := {} # kept: a texture only a local variable holds is freed before the frame is drawn
const V_ICON := {"armhit": "armor"} # value key -> icon name of the shop panel
const L4_NUM := {"armor": "เกราะ", "burn": "ติดไฟ", "shock": "ติดฟ้า"}
var PN299 := true   # s299 r35x: detail panel clean-up
const PN299_W := {"atk": "พลังโจมตี", "multi": "มัลติฮิต", "burn": "ไฟ/ฮิต", "shock": "ช็อต/ฮิต", "armhit": "เกราะ/ฮิต", "heal": "ฟื้น/ฮิต"}   # game's own words (shop/stat line)

func _star299(c: Vector2, r: float) -> void:   # s299 r35x: level star
	var p := PackedVector2Array()
	for i in 10:
		var ang := -PI * 0.5 + float(i) * PI / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		p.append(c + Vector2(cos(ang), sin(ang)) * rr)
	_pn_layer.draw_polyline(p + PackedVector2Array([p[0]]), Color(OUT, 0.9), 1.6, true)
	_pn_layer.draw_colored_polygon(p, Color("#ffd34d"))
var _con_r := Rect2()
var IN299 := true   # s299 r35w5: new card + console inside
var SYM299 := "b"   # s299 r35w7: symbol + number variants a-d
var E297 := "4"   # s297 r35v: bottom-board look 1 / 2 / 3

func _l4_col(kd: String) -> String:   # armour number uses the armour-per-hit hue
	return "armhit" if kd == "armor" else kd

# s347 r8j SAMPLE: top of the bottom team cards (_layout4), canvas px like slot_rect — battle_view's near tap zones end here (owner B1)
func cards_top() -> float:
	return get_global_rect().position.y + size.y - (L4_PB + L4_SH * 2.0 + L4_G if CARDS407 else 0.0)

func _layout4() -> void:
	var bw := L4_SW * 3.0 + L4_G * 2.0
	var bh := L4_SH * 2.0 + L4_G
	var y0 := size.y - L4_PB - bh
	var ox := L4_PAD
	if E297 == "1":   # s297 r35v E1: one dark band fading up from the screen edge
		var top := y0 - 18.0
		var pts := PackedVector2Array([Vector2(0, top), Vector2(size.x, top), Vector2(size.x, size.y), Vector2(0, size.y)])
		var cols := PackedColorArray([Color(TH.R23_INK, 0.0), Color(TH.R23_INK, 0.0), Color(TH.R23_INK, 0.78), Color(TH.R23_INK, 0.78)])
		draw_polygon(pts, cols)
		draw_rect(Rect2(L4_PAD, y0 + L4_SH + L4_G * 0.5, size.x - L4_PAD * 2.0, 1.0), Color(1, 1, 1, 0.14))   # one thin rule between the rows
	var fx := size.x - L4_PAD - bw
	_con_r = Rect2(ox + bw + L4_CG, y0, fx - L4_CG - (ox + bw + L4_CG), bh)
	for side in 2:
		var x0 := ox if side == 0 else fx
		var used := {}
		for v in view.units.values():
			if int(v["side"]) != side: continue
			var row := int(v["row"])	 # 0 front .. 2 back
			var lane := int(v["lane"])   # 0 far (top) .. 1 near (bottom)
			var col := (2 - row) if side == 0 else row   # same order as the arena: own back row at the left edge
			used["%d:%d" % [col, lane]] = true
			var r := Rect2(x0 + float(col) * (L4_SW + L4_G), y0 + float(lane) * (L4_SH + L4_G), L4_SW, L4_SH)
			_rects[int(v["uid"])] = r
			_slot4(r, v, int(v["uid"]) == picked)
		for c in 3:   # empty board places stay faint, so the board keeps its shape
			for l in 2:
				if used.has("%d:%d" % [c, l]): continue
				if E297 in ["1", "3", "4"]: continue
				if E297 == "2":
					_stone297(Rect2(x0 + float(c) * (L4_SW + L4_G), y0 + float(l) * (L4_SH + L4_G), L4_SW, L4_SH), 0.30, self)
					continue
				draw_rect(Rect2(x0 + float(c) * (L4_SW + L4_G), y0 + float(l) * (L4_SH + L4_G), L4_SW, L4_SH), Color(TH.R23_INK, 0.18))

func _tag4(tr: Rect2, kd: String, t: String, a: float) -> void:   # variant E tag (note 74b)
	var mf: Font = TH.font("mono")
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(1)
	sb.bg_color = Color(TAG_COL2.get(_l4_col(kd), INK), 0.92 * a)
	sb.border_color = Color(TAG_COL3.get(_l4_col(kd), INK), 0.95 * a); sb.set_border_width_all(1)
	var cp := _cutpts299(tr, 3.5)
	draw_colored_polygon(cp, sb.bg_color)
	var ip := _cutpts299(tr.grow(-0.5), 3.0)
	draw_polyline(ip + PackedVector2Array([ip[0]]), sb.border_color, 1.0)
	var tx := tr.position.x + (tr.size.x - mf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x) * 0.5
	draw_string_outline(mf, Vector2(tx, tr.position.y + 7.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, _vs299(3), _vo299(Color(0.05, 0.06, 0.08, 0.75 * a)))
	draw_string(mf, Vector2(tx, tr.position.y + 7.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, _vc299(Color(1, 1, 1, 0.98 * a)))

func _slot4(r: Rect2, v: Dictionary, on: bool) -> void:
	var uid := int(v["uid"])
	var foe := int(v["side"]) == 1
	var dead: bool = v.get("down") == true or float(v["hp"]) <= 0.0
	var a := 0.45 if dead else 1.0
	var side_col: Color = FOE_COL if foe else OWN_COL
	if E297 == "":
		draw_rect(r, Color(Color("#1d6079"), 0.55) if on else Color(TH.R23_INK, 0.42))   # r35u2: more see-through
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1.0), Color(side_col, 0.85 * a))
	elif E297 == "2":
		_stone297(r, 1.0, self)
		if on: draw_rect(r, Color(Color("#1d6079"), 0.35))
	elif E297 == "4":   # s299 r35w F1: slim cool card, cut corners, 1 px light edge; picked = lifted 3 px + side mark
		_card299(r, on, side_col, a, self)
	elif on:   # E1 / E3: picked = soft teal wash only
		draw_rect(r, Color(Color("#1d6079"), 0.45))
	if on and E297 != "4": draw_rect(r, Color(1, 1, 1, 0.95), false, 2.0)
	if E297 == "4" and IN299:
		_slot299(r, v, a, dead)
		return
	var c := Vector2(r.position.x + 12.0, r.position.y + 14.0)
	var dr := 9.0
	var ic: Texture2D = _icon(uid)
	if E297 == "4":   # head in a cut-corner square (no diamond)
		c = Vector2(r.position.x + r.size.y * 0.5, r.position.y + r.size.y * 0.5)   # r35w7: centred (same margin all round)
		var hr := Rect2(c - Vector2(dr, dr), Vector2(dr, dr) * 2.0)
		var hq := _cutpts299(hr, 3.0)
		draw_colored_polygon(hq, Color(0.05, 0.08, 0.10, 0.9 * a))
		if ic != null: draw_texture_rect(ic, Rect2(c - Vector2(dr, dr) * 1.05, Vector2(dr, dr) * 2.1), false, Color(1, 1, 1, a) if not dead else Color(0.6, 0.6, 0.6, a))
		draw_polyline(hq + PackedVector2Array([hq[0]]), Color(side_col.lightened(0.15), 0.9 * a), 1.0)
	else:
		# head icon in a diamond
		var dia := PackedVector2Array([c + Vector2(0, -dr), c + Vector2(dr, 0), c + Vector2(0, dr), c + Vector2(-dr, 0)])
		draw_colored_polygon(dia, Color(0.08, 0.12, 0.16, 0.9 * a))
		if ic != null: draw_texture_rect(ic, Rect2(c - Vector2(dr, dr) * 1.15, Vector2(dr, dr) * 2.3), false, Color(1, 1, 1, a) if not dead else Color(0.6, 0.6, 0.6, a))
		draw_polyline(dia + PackedVector2Array([dia[0]]), Color(side_col, 0.95 * a), 1.0)
	var L := r.position.x + 25.0
	var RT := r.end.x - 3.0
	if E297 == "4" and SYM299 != "":
		_sym299(r, v, a, L, RT)
		return
	# row 1: armour / burn / shock numbers as E-tags (present only)
	var mf: Font = TH.font("mono")
	var x := L
	for q in _row1(v):
		var t := String(q[1])
		var tw := mf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 6.0
		if x + tw > RT: break
		_tag4(Rect2(x, r.position.y + 3.0, tw, 10.0), String(q[0]), t, a)
		x += tw + 1.0
	# row 2: buff / debuff chips; when they do not fit, the last place = "+N"
	var ef := _effects(v)
	var cs := 10.0
	var fit := int(floorf((RT - L + 1.0) / (cs + 1.0)))
	var nshow := ef.size()
	var more := 0
	if ef.size() > fit:
		var pw := mf.get_string_size("+%d" % ef.size(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 5.0
		nshow = int(floorf((RT - L - pw) / (cs + 1.0)))
		more = ef.size() - nshow
	x = L
	for i in nshow:
		_effect_chip(Rect2(x, r.position.y + 14.5, cs, cs), ef[i], a)
		x += cs + 1.0
	if more > 0:
		var t2 := "+%d" % more
		var pr := Rect2(x, r.position.y + 14.5, mf.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 5.0, cs)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(TH.R23_INK, 0.9 * a)
		sb.border_color = Color(1, 1, 1, 0.9 * a); sb.set_border_width_all(1)
		sb.set_corner_radius_all(1)
		draw_style_box(sb, pr)
		draw_string(mf, Vector2(pr.position.x + 2.5, pr.position.y + 7.5), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, _vc299(Color(1, 1, 1, 0.98 * a)))

func _fit_txt(t: String, fs: int, maxw: float, bold := false) -> String:
	var f: Font = TH.font("body_b" if bold else "body")
	if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= maxw: return t
	var s2 := t
	while s2.length() > 1 and f.get_string_size(s2 + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > maxw:
		s2 = s2.substr(0, s2.length() - 1)
	return s2 + "…"

func _short4(e: Array) -> String:   # "ตี +20%" · "โดนไฟ +25% 4วิ" · "มึนงง 0.9วิ"
	var tip := String(e[4])
	var rx := RegEx.new()
	rx.compile("[0-9]+([.][0-9]+)?%?")
	var nums := rx.search_all(tip)
	var w := String(L4_EFW.get(String(e[0]), tip))
	if String(e[0]) == "stun": return w + (" " + nums[0].get_string() + "วิ" if nums.size() > 0 else "")
	var mk := String(e[5]).replace("-", "−")
	var o := w + (" " + mk + nums[0].get_string() if nums.size() > 0 else "")
	if tip.find("เหลือ") >= 0 and nums.size() > 1: o += " " + nums[1].get_string() + "วิ"
	return o

func _console4(R: Rect2) -> void:
	_pgbtn = Rect2()
	if R.size.x <= 0.0: return
	var has: bool = picked >= 0 and view != null and view.units.has(picked)
	if E297 == "":
		_pn_layer.draw_rect(R, Color(TH.R23_INK, 0.42))   # r35u2: more see-through
	elif E297 == "2":
		_stone297(R, 1.0 if has else 0.30, _pn_layer)
	elif E297 == "3" and has:
		_pn_layer.draw_rect(R, Color(TH.R23_INK, 0.62))
	elif E297 == "4" and has:
		var sc4: Color = FOE_COL if int(view.units[picked]["side"]) == 1 else OWN_COL
		_card299(R, false, sc4, 1.0, _pn_layer, true, int(view.units[picked]["side"]) == 1)
	if not has: return   # r35u2 (owner): no hint, empty plate
	var v: Dictionary = view.units[picked]
	if E297 == "4" and IN299:
		_console299(R, v)
		return
	var foe := int(v["side"]) == 1
	var dead: bool = v.get("down") == true or float(v["hp"]) <= 0.0
	var side_col: Color = FOE_COL if foe else OWN_COL
	if E297 != "4": _pn_layer.draw_rect(Rect2(R.position.x, R.position.y, R.size.x, 1.0), Color(side_col, 0.85))
	var ink := INK
	var mute := Color(MUTE, 0.8)
	var y := R.position.y
	# column 1: who + HP + cooldown
	var L := R.position.x + 8.0
	var W1 := 96.0 if PN299 else 84.0   # s299 r35z: room for "name | tribe"
	var RT := L + W1
	var who := str(v.get("name", v.get("id", ""))) + " · เลเวล %d" % int(v.get("level", 1))
	if PN299: who = str(v.get("name", v.get("id", "")))   # s299 r35x: level = stars
	var nm299 := _fit_txt(str(v.get("name", v.get("id", ""))), 9, W1 * 0.62, true)   # s299 r35z: name | tribe (tribe replaces the stars)
	_dtxt(Vector2(L, y + 12.0), nm299, 9, ink, true)
	var trb299 := String(view._char_of(v).get("tribe", ""))
	if trb299 != "":
		var nx299 := L + TH.font("body_b").get_string_size(nm299, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		_dtxt(Vector2(nx299 + 4.0, y + 12.0), "|", 9, Color(MUTE, 0.7))
		_dtxt(Vector2(nx299 + 10.0, y + 12.0), _fit_txt(trb299, 8, W1 - (nx299 - L) - 10.0), 8, Color("#9fc7d6"))
	var mx := maxf(1.0, float(v["maxHp"]))
	var hp := clampf(float(v["hp"]), 0.0, mx)
	var arm := maxf(0.0, float(v.get("armor", 0.0)))
	_pn_layer.draw_rect(Rect2(L, y + 16.0, W1, 3.0), Color(0.09, 0.08, 0.06, 0.65))
	var sc := W1 / maxf(mx, hp + arm)
	_pn_layer.draw_rect(Rect2(L, y + 16.0, roundf(hp * sc), 3.0), Color("#5e9a45") if hp / mx > 0.3 else Color("#bf8530"))
	if arm > 0.0: _pn_layer.draw_rect(Rect2(L + roundf(hp * sc), y + 16.0, roundf(arm * sc), 3.0), Color(0.93, 0.93, 0.9, 0.95))
	if PN299 and not dead:   # s299 r35x: "HP" letters green
		_dtxt(Vector2(L, y + 30.0), "HP", 9, Color("#7ee08f"))
		var hw := TH.font("body").get_string_size("HP ", HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		var hpt299 := "%s/%s" % [R_num(hp), R_num(mx)]
		_dtxt(Vector2(L + hw, y + 30.0), hpt299, 9, ink)
		if arm > 0.0:   # s299 r35z: shield symbol instead of the word เกราะ
			var ax299 := L + hw + TH.font("body").get_string_size(hpt299, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 8.0
			_dicon(Vector2(ax299, y + 27.0), "armor", 10.0, 1.0, TAG_COL3.get("armhit", INK))
			_dtxt(Vector2(ax299 + 7.0, y + 30.0), R_num(arm), 9, TAG_COL3.get("armhit", INK))
	else:
		_dtxt(Vector2(L, y + 30.0), ("ล้มแล้ว" if dead else "HP %s/%s" % [R_num(hp), R_num(mx)] + (("  เกราะ " + R_num(arm)) if arm > 0.0 else "")), 9, ink)
	var sd: Variant = v.get("stat")
	var cdv := float(sd.get("cd", 0.0)) / 1000.0 if sd is Dictionary else 0.0
	var rem := _cd_rem(v)
	if PN299: _dtxt(Vector2(L, y + 42.0), "คูลดาวน์ %.2f วิ" % cdv, 9, ink)   # s299 r35x: game's own wording
	else: _dtxt(Vector2(L, y + 42.0), _fit_txt(("ตีทุก %.1f วิ" % cdv) + ((" · อีก %.1f" % rem) if rem >= 0.0 and not dead else ""), 9, W1), 9, ink)
	var cf := _cd_frac(v)
	_pn_layer.draw_rect(Rect2(L, y + 46.0, W1, 2.0), Color(0.09, 0.08, 0.06, 0.6))
	if cf >= 0.0 and not dead: _pn_layer.draw_rect(Rect2(L, y + 46.0, W1 * cf, 2.0), Color("#4f7fc4") if not foe else Color("#c0564f"))
	_area299(R, v, RT + 10.0, ink, mute)   # s299 r35z: middle + right merged


# ---------- s299 r35z: merged middle + right box, 2 pages ----------
var _pg299 := 0
var _pgn299 := 1
var _pgj299 := -1   # s299 r35z11: page to jump to on the next draw (-1 none · 0 first page · 1 first status page)
var _pginit := false   # env S299PAGE: s = first status page, or a page number (stills)
var _pgbtn := Rect2()
const WORDS299 := ["คูลดาวน์", "ดาเมจ", "มัลติฮิต", "ฮิต", "เกราะ", "ชนิด", "เดียวกัน"]   # game words ICU may split

func _wrap299(t: String, fs: int, maxw: float) -> Array:   # s299 r35z8: word wrap (ICU word breaks know Thai words)
	var f: Font = TH.font("body")
	var ts := TextServerManager.get_primary_interface()
	var br: PackedInt32Array = ts.string_get_word_breaks(t, "th")
	var nob := {}   # break positions not allowed
	for w in WORDS299:
		var at := t.find(w)
		while at >= 0:
			for q in range(at + 1, at + w.length()): nob[q] = true
			at = t.find(w, at + 1)
	for q in range(1, t.length()):
		if "+−-(/".contains(t.substr(q - 1, 1)) or ")/%,".contains(t.substr(q, 1)) or t.substr(q - 1, 1).is_valid_int() and t.substr(q, 1).is_valid_int(): nob[q] = true
	var toks := []   # each token = the gap before a word + the word
	var prev := 0
	for k in range(0, br.size(), 2):
		var e := br[k + 1]
		if nob.has(e) or e == prev: continue
		var nx := t.substr(e).strip_edges(true, false)
		if nx.begins_with("·") or nx.begins_with(")"): continue
		toks.append(t.substr(prev, e - prev))
		prev = e
	if prev < t.length(): toks.append(t.substr(prev))
	var out := []
	var cur := ""
	for tk in toks:
		var cand: String = cur + tk
		if cur == "" or f.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= maxw:
			cur = cand
		else:
			out.append(cur.strip_edges(false, true))
			cur = String(tk).strip_edges(true, false)
		if f.get_string_size(cur, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > maxw:   # one word longer than the line
			var parts := _wrapch299(cur, fs, maxw)
			for q in parts.size() - 1: out.append(parts[q])
			cur = parts[parts.size() - 1]
	if cur.strip_edges() != "": out.append(cur.strip_edges(false, true))
	return out

func _wrapch299(t: String, fs: int, maxw: float) -> Array:   # Thai has no spaces: break by measured width, never before a vowel / tone mark, never after a leading vowel
	var f: Font = TH.font("body")
	var out := []
	var cur := ""
	for i in t.length():
		var ch := t.substr(i, 1)
		var cp := ch.unicode_at(0)
		var follow := cp == 0x0E30 or cp == 0x0E31 or cp == 0x0E32 or cp == 0x0E33 or (cp >= 0x0E34 and cp <= 0x0E3A) or (cp >= 0x0E47 and cp <= 0x0E4E)
		if not follow and cur != "" and f.get_string_size(cur + ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > maxw:
			var lc := cur.unicode_at(cur.length() - 1)
			if lc >= 0x0E40 and lc <= 0x0E44:   # leading vowel stays with its consonant
				out.append(cur.substr(0, cur.length() - 1))
				cur = cur.substr(cur.length() - 1) + ch
			else:
				out.append(cur)
				cur = ch
		else:
			cur += ch
	if cur != "": out.append(cur)
	return out

func _area299(R: Rect2, v: Dictionary, L2: float, ink: Color, mute: Color) -> void:
	var y := R.position.y
	var RT := R.end.x - 8.0
	_pn_layer.draw_rect(Rect2(L2 - 5.0, y + 5.0, 1.0, R.size.y - 10.0), Color(1, 1, 1, 0.08))
	var br := Rect2(R.end.x - 8.0 - 10.0, R.end.y - 5.0 - 10.0, 10.0, 10.0)   # page flip box, bottom-right (r35z12: 13 -> 10)
	_pgbtn = br
	var bp := _cutpts299(br, 2.0)
	_pn_layer.draw_colored_polygon(bp, Color(_pl299()[1], 0.92))
	_pn_layer.draw_polyline(bp + PackedVector2Array([bp[0]]), Color(_pl299()[4], 0.8), 1.0)
	var top := y + 14.0   # skill text starts under the stars
	var vtop := y + 4.0   # the values do not wait for the stars
	var cw2 := 58.0
	var L3 := L2 + cw2 * 2.0 + 4.0 + 10.0
	# pages: skill chunks (4 lines each) first, then status pages (fixed top row burn | shock, bottom row = 2 buff / debuff chips per page)
	var sid := "" if false else str(v.get("id"))   # S299SKID / S299LV = test a long skill
	var lv := maxi(1, "".to_int() if false else int(v.get("level", 1)))
	var groups: Variant = TH.labels().get("skills", {}).get(sid)
	var sktx := []
	if groups is Array:
		for g in groups:
			var on: bool = g.get("lv") == null or (g["lv"] is Array and g["lv"].has(float(lv)))
			if not on: continue
			var txts: Array = g["text"]
			var tx299 := String(txts[clampi(lv - 1, 0, txts.size() - 1)])
			sktx.append(tx299)
	var skfs := 8   # s299 r35z7: dynamic font — shrink until the whole skill fits 4 normal lines (36 px)
	var lines := []
	var skper := 4
	for fs in [8, 7, 6, 5]:
		lines = []
		for t in sktx:
			for ln in _wrap299(String(t), fs, RT - L3 - 16.0): lines.append(ln)
		skfs = fs
		skper = int(floor(36.0 / float(fs + 1)))
		if lines.size() <= skper: break
	if lines.size() > skper:   # still too long at 5 px → page at the normal size
		skfs = 8
		skper = 4
		lines = []
		for t in sktx:
			for ln in _wrap299(String(t), 8, RT - L3 - 16.0): lines.append(ln)
	var chunks := maxi(1, int(ceil(float(lines.size()) / float(skper))))
	var effs: Array = _effects(v)
	var stp := maxi(1, int(ceil(float(effs.size()) / 4.0)))   # s299 r35z6: 2 x 2 chips per page
	_pgn299 = chunks + stp
	if not _pginit:
		_pginit = true
		var pe := ""
		if pe == "s": _pg299 = chunks
		elif pe != "": _pg299 = pe.to_int()
	if _pgj299 >= 0:
		_pg299 = chunks if _pgj299 == 1 else 0
		_pgj299 = -1
	var pg := clampi(_pg299, 0, _pgn299 - 1)
	var bc := br.get_center()   # flip box mark: "+" while more pages follow, "−" on the last one (back to the first)
	_pn_layer.draw_rect(Rect2(bc.x - 2.0, bc.y - 0.5, 4.0, 1.0), Color(1, 1, 1, 1))   # r35z12: mark 6 -> 4
	if pg < _pgn299 - 1: _pn_layer.draw_rect(Rect2(bc.x - 0.5, bc.y - 2.0, 1.0, 4.0), Color(1, 1, 1, 1))
	if pg < chunks:   # skill page: middle = the 6 values (3 rows x 2) · right = the unit's skill chunk, stars on top
		var sl := _slots(v)
		for i in sl.size():
			var gx := L2 + (0.0 if i % 2 == 0 else cw2 + 4.0)
			var gy := vtop + float(i / 2) * 16.0
			var kd := String(sl[i][0])
			_dtxt(Vector2(gx, gy + 11.0), String(PN299_W.get(kd, kd)), 8, TAG_COL3.get(kd, INK))
			_dnum(Vector2(0, gy + 11.0), String(sl[i][1]) if sl[i][2] else "-", 8, ink, gx + cw2)
		_pn_layer.draw_rect(Rect2(L3 - 5.0, y + 5.0, 1.0, R.size.y - 10.0), Color(1, 1, 1, 0.08))
		var nlv := clampi(int(v.get("level", 1)), 1, 5)   # owner: stars belong to the skill box
		for i in nlv: _star299(Vector2(L3 + 3.5 + float(i) * 8.0, y + 8.0), 3.4)
		if lines.is_empty(): _dtxt(Vector2(L3, top + 10.0), "ไม่มีสกิล", 9, mute)
		for i in range(pg * skper, mini(lines.size(), pg * skper + skper)):
			_dtxt(Vector2(L3, top + float(skfs + 1) + float(i - pg * skper) * float(skfs + 1)), String(lines[i]), skfs, Color(1, 1, 1, 1))   # s299 r35z8: skill text full white
		return
	# status page: middle + right merged, 3 rows x 2 (left | right): burn | shock, then 4 chips
	var sp := pg - chunks
	var cwc := (RT - 18.0 - L2 - 8.0) * 0.5
	var bn := "0"
	var sk := "0"
	for q in _row1(v):
		if String(q[0]) == "burn": bn = String(q[1])
		if String(q[0]) == "shock": sk = String(q[1])
	_stline299(L2, y + 6.0, cwc, "burn", "โดนดาเมจ", bn, "/ วิ", TAG_COL3.get("burn", INK), bn != "0")   # s299 r35z6: row 1 of 3 (pitch 16, like the values)
	_stline299(L2 + cwc + 8.0, y + 6.0, cwc, "shock", "โดนดาเมจไม่สนเกราะ", sk, "", TAG_COL3.get("shock", INK), sk != "0")
	_pn_layer.draw_rect(Rect2(L2, y + 20.0, RT - 18.0 - L2, 1.0), Color(1, 1, 1, 0.08))
	if effs.is_empty(): _dtxt(Vector2(L2, y + 31.0), "ไม่มีบัฟ / ดีบัฟ", 8, mute)
	for k in 4:   # rows 2-3, left | right
		var ei := sp * 4 + k
		if ei >= effs.size(): break
		var e: Array = effs[ei]
		var gx := L2 + float(k % 2) * (cwc + 8.0)
		var gy := y + 4.0 + float(1 + k / 2) * 16.0 + 2.5
		var cr := Rect2(gx, gy, 11.0, 11.0)   # same chip as on the cards: cut 15 %, baked icon, small + / −
		var cpp := _cutpts299(cr, 11.0 * 0.15)
		_pn_layer.draw_colored_polygon(cpp, Color("#2f6db5", 0.92) if bool(e[2]) else Color("#b8343a", 0.92))
		_pn_layer.draw_polyline(cpp + PackedVector2Array([cpp[0]]), Color(OUT, 0.7), 1.0)
		var cio := icon_tex("n_" + String(e[1]) + "_o")
		var cif := icon_tex("n_" + String(e[1]))
		if cio != null: _pn_layer.draw_texture_rect(cio, cr, false, Color(OUT, OUT.a))
		if cif != null: _pn_layer.draw_texture_rect(cif, cr, false, Color(1, 1, 1, 0.97))
		if String(e[5]) != "":
			var cmk := icon_tex("n_plus" if String(e[5]) == "+" else "n_minus")
			if cmk != null: _pn_layer.draw_texture_rect(cmk, cr, false, Color(1, 1, 1, 1))
		_dtxt(Vector2(gx + 14.0, gy + 9.5), _fit_txt(_short4(e), 8, cwc - 14.0 - (18.0 if k % 2 == 1 and k / 2 == 1 else 0.0)), 8, ink)

func _stline299(gx: float, gy: float, w: float, key: String, label: String, num: String, suffix: String, kc: Color, on: bool) -> void:   # fire / bolt symbol + "โดนดาเมจ X / วิ"
	var a := 1.0 if on else 0.45
	_dicon(Vector2(gx + 5.5, gy + 6.0), key, 11.0, a, kc)
	var nw := TH.font("mono").get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	var sw := TH.font("body").get_string_size(suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + (3.0 if suffix != "" else 0.0)
	var lab := _fit_txt(label, 8, w - 14.0 - nw - sw - 4.0)
	var lw := TH.font("body").get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	_dtxt(Vector2(gx + 14.0, gy + 10.0), lab, 8, Color(INK, a))
	_dnum(Vector2(0, gy + 10.0), num, 9, Color(kc, a), gx + 14.0 + lw + 4.0 + nw)
	if suffix != "": _dtxt(Vector2(gx + 14.0 + lw + 4.0 + nw + 3.0, gy + 10.0), suffix, 8, Color(INK, a))


func _stone297(r: Rect2, a: float, ci: CanvasItem) -> void:   # s297 r35v E2: pixel rune-stone plaque, sun from the top-left
	ci.draw_rect(r, Color(Color("#5b5850"), 0.92 * a))
	ci.draw_rect(Rect2(r.position.x + 2.0, r.position.y + 2.0, r.size.x - 4.0, r.size.y - 4.0), Color(Color("#666258"), 0.92 * a))
	ci.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1.0), Color(Color("#9a9586"), a))
	ci.draw_rect(Rect2(r.position.x, r.position.y, 1.0, r.size.y), Color(Color("#8a8577"), a))
	ci.draw_rect(Rect2(r.position.x, r.end.y - 1.0, r.size.x, 1.0), Color(Color("#26241f"), a))
	ci.draw_rect(Rect2(r.end.x - 1.0, r.position.y, 1.0, r.size.y), Color(Color("#2f2d27"), a))


static func _cutpts299(r: Rect2, k: float) -> PackedVector2Array:   # s299 r35w: cut top-left + bottom-right corners (our motif)
	return PackedVector2Array([Vector2(r.position.x + k, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - k),
		Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y), Vector2(r.position.x, r.position.y + k)])

func _card299(r: Rect2, on: bool, side_col: Color, a: float, ci: CanvasItem, mark := false, flip := false) -> void:   # s299 r35w F1 card
	# s347 r8k parts 3 + 4 (owner B1, r8b mock): team card = m338_lock plate, tap console = m338_info plate (no old frame,
	# no see-through fill, no side lines); picked card = the same plate lit up
	if ci == self:
		_cd_q.append([r, on])
		return
	if mark:
		ci.draw_texture_rect(PB.tex(PB.info_parts(), r.size.x, r.size.y, 46), r, false)
		return
	var p := _cutpts299(r, 5.0)
	var pl := _pl299()
	var fill: Color = Color(pl[1], pl[3] * a) if on else Color(pl[0], pl[2] * a)
	if pl[6]:   # lit from the top: top edge lighter, bottom darker
		var cols := PackedColorArray()
		for q in p:
			var t := clampf((q.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)
			cols.append(Color(fill.lightened(0.16 * (1.0 - t)).darkened(0.18 * t), fill.a))
		ci.draw_polygon(p, cols)
	else:
		ci.draw_colored_polygon(p, fill)
	if pl[7]:   # dark outer line 1 px outside the light edge (pixel-style double border)
		var po := _cutpts299(r.grow(1.0), 6.0)
		ci.draw_polyline(po + PackedVector2Array([po[0]]), Color(0.05, 0.05, 0.06, 0.85 * a), 1.0)
	ci.draw_polyline(p + PackedVector2Array([p[0]]), Color(pl[4], (pl[5] + 0.38 if on else pl[5]) * a), 1.0)
	if mark:   # r35w2 console gimmick: side line down the left edge, along the bottom, up the cut to the right corner
		var k := 5.0
		# r35w6: own = upside-down L at the top-left (left edge + top edge)
		var m := PackedVector2Array([Vector2(r.position.x + 1.0, r.end.y - 1.0), Vector2(r.position.x + 1.0, r.position.y + k + 0.5),
			Vector2(r.position.x + k + 0.5, r.position.y + 1.0), Vector2(r.end.x - 1.0, r.position.y + 1.0)])
		if flip:   # r35w6: foe = L at the bottom-right (right edge + bottom edge)
			m = PackedVector2Array([Vector2(r.end.x - 1.0, r.position.y + 1.0), Vector2(r.end.x - 1.0, r.end.y - k - 0.5),
				Vector2(r.end.x - k - 0.5, r.end.y - 1.0), Vector2(r.position.x + 1.0, r.end.y - 1.0)])
		ci.draw_polyline(m, Color(side_col.lightened(0.1), 0.95 * a), 2.0)


# ---------- s299 r35w5: new inside for the E4 cards + console ----------
const W5_BUFF := Color("#9cc8ff")
const W5_DEBUFF := Color("#ff9b9b")

func _w5num(ci: CanvasItem, p: Vector2, t: String, fs: int, col: Color, bold := true) -> float:   # outlined text, returns width
	var f: Font = TH.font("body_b" if bold else "body")
	ci.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(Color(0.04, 0.05, 0.07, 0.8 * col.a)))
	ci.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(col))
	return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

func _slot299(r: Rect2, v: Dictionary, a: float, dead: bool) -> void:
	var uid := int(v["uid"])
	# head breaks out of the card top: no frame, bottom 5 px inside the card
	var ic: Texture2D = _icon(uid)
	if ic != null: draw_texture_rect(ic, Rect2(r.position.x + 2.0, r.position.y - 6.0, 26.0, 26.0), false, Color(1, 1, 1, a) if not dead else Color(0.55, 0.55, 0.55, a))
	var L := r.position.x + 31.0
	var RT := r.end.x - 4.0
	# row 1: bare numbers in their kind hue, "·" between
	var x := L
	var first := true
	for q in _row1(v):
		var t := String(q[1])
		if not first: x += _w5num(self, Vector2(x, r.position.y + 11.0), "·", 9, Color(1, 1, 1, 0.45 * a), false) + 1.0
		var w := TH.font("body_b").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		if x + w > RT: break
		x += _w5num(self, Vector2(x, r.position.y + 11.0), t, 10, Color(TAG_COL3.get(_l4_col(String(q[0])), INK), a)) + 1.0
		first = false
	# row 2: chips, right-aligned (the side away from the head), "+N" at the far left when they do not fit
	var ef := _effects(v)
	var cs := 9.0
	var fit := int(floorf((RT - L + 1.0) / (cs + 1.0)))
	var nshow := mini(ef.size(), fit)
	var more := ef.size() - nshow
	if more > 0:
		nshow = maxi(0, fit - 2)
		more = ef.size() - nshow
	var cx := RT - cs
	for i in nshow:
		_effect_chip(Rect2(cx, r.position.y + 14.0, cs, cs), ef[ef.size() - 1 - i], a)
		cx -= cs + 1.0
	if more > 0: _w5num(self, Vector2(L, r.position.y + 22.0), "+%d" % more, 8, Color(1, 1, 1, 0.9 * a))

func _console299(R: Rect2, v: Dictionary) -> void:
	var foe := int(v["side"]) == 1
	var dead: bool = v.get("down") == true or float(v["hp"]) <= 0.0
	var ci := _pn_layer
	var y := R.position.y
	var dim := Color(MUTE, 0.62)
	# col A: who + HP + cooldown
	var L := R.position.x + 10.0
	var WA := 100.0
	var nm := _fit_txt(str(v.get("name", v.get("id", ""))), 11, WA - 22.0, true)
	var nw := _w5num(ci, Vector2(L, y + 13.0), nm, 11, INK)
	_w5num(ci, Vector2(L + nw + 4.0, y + 13.0), "Lv%d" % int(v.get("level", 1)), 8, dim, false)
	var mx := maxf(1.0, float(v["maxHp"]))
	var hp := clampf(float(v["hp"]), 0.0, mx)
	var arm := maxf(0.0, float(v.get("armor", 0.0)))
	if dead:
		_w5num(ci, Vector2(L, y + 30.0), "ล้มแล้ว", 12, Color(MUTE, 0.8))
	else:
		var hw := _w5num(ci, Vector2(L, y + 30.0), R_num(hp), 14, Color("#b5e08f") if hp / mx > 0.3 else Color("#f0b260"))
		var mw := _w5num(ci, Vector2(L + hw + 2.0, y + 30.0), "/" + R_num(mx), 8, dim, false)
		if arm > 0.0: _w5num(ci, Vector2(L + hw + mw + 6.0, y + 30.0), "+" + R_num(arm), 9, Color(TAG_COL3.get("armhit", INK), 1.0))
	ci.draw_rect(Rect2(L, y + 34.0, WA, 2.0), Color(0.05, 0.06, 0.08, 0.6))
	var sc := WA / maxf(mx, hp + arm)
	ci.draw_rect(Rect2(L, y + 34.0, roundf(hp * sc), 2.0), Color("#7cc455") if hp / mx > 0.3 else Color("#e0973a"))
	if arm > 0.0: ci.draw_rect(Rect2(L + roundf(hp * sc), y + 34.0, roundf(arm * sc), 2.0), Color(0.93, 0.93, 0.9, 0.95))
	var sd: Variant = v.get("stat")
	var cdv := float(sd.get("cd", 0.0)) / 1000.0 if sd is Dictionary else 0.0
	var rem := _cd_rem(v)
	var cw := _w5num(ci, Vector2(L, y + 47.0), TH.ui_text("g_b_every"), 8, dim, false)
	_w5num(ci, Vector2(L + cw + 3.0, y + 47.0), TH.ui_text("t_sec", {"t": "%.1f" % cdv}), 9, INK)
	if rem >= 0.0 and not dead:
		var rt := TH.ui_text("g_b_left", {"t": "%.1f" % rem})
		var rw := TH.font("body").get_string_size(rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		_w5num(ci, Vector2(L + WA - rw, y + 47.0), rt, 8, dim, false)
	var cf := _cd_frac(v)
	ci.draw_rect(Rect2(L, y + 50.0, WA, 1.0), Color(0.05, 0.06, 0.08, 0.6))
	if cf >= 0.0 and not dead: ci.draw_rect(Rect2(L, y + 50.0, WA * cf, 1.0), Color("#8fb8ff") if not foe else Color("#ff8f8f"))
	# col B: the 6 values, word (dim) + number (kind hue); zero = faint "–"
	var L2 := L + WA + 22.0
	var sl := _slots(v)
	for i in sl.size():
		var gx := L2 + float(i % 3) * 40.0
		var gy := y + 18.0 + float(i / 3) * 20.0
		var q: Array = sl[i]
		var kd := String(q[0])
		if not _vtex.has(kd):
			_vtex[kd] = load("res://data/ui_icons/px12s_%s.png" % String(V_ICON.get(kd, kd)))
		var it: Texture2D = _vtex[kd] # 339zzg (audit #13): same icons as the shop panel
		var vk := maxf(ci.get_viewport().get_final_transform().get_scale().x, 0.01)
		var ww := maxf(1.0, roundf(11.8 * vk / 13.0)) * 13.0 / vk # whole screen pixels per icon pixel
		ci.draw_texture_rect(it, Rect2((Vector2(gx, gy - 3.5 - ww / 2.0) * vk).round() / vk, Vector2(ww, ww)), false, Color(1, 1, 1, 1.0 if bool(q[2]) else 0.35))
		if bool(q[2]): _w5num(ci, Vector2(gx + ww + 3.0, gy), String(q[1]), 10, Color(TAG_COL3.get(kd, INK), 1.0))
		else: _w5num(ci, Vector2(gx + ww + 3.0, gy), "–", 9, Color(MUTE, 0.28), false)
	# col C: status words that flow and wrap
	var L3 := L2 + 120.0 + 22.0
	var RT3 := R.end.x - 10.0
	var items := []
	for q in _row1(v): items.append([String(L4_NUM.get(q[0], q[0])) + " " + String(q[1]), Color(TAG_COL3.get(_l4_col(String(q[0])), INK), 1.0), 0])
	for e in _effects(v): items.append([_short4(e), W5_BUFF if bool(e[2]) else W5_DEBUFF, 1 if bool(e[2]) else -1])
	if items.is_empty():
		_w5num(ci, Vector2(L3, y + 18.0), TH.ui_text("g_b_none"), 8, Color(MUTE, 0.4), false)
		return
	var fb: Font = TH.font("body")
	var x := L3
	var line := 0
	for i in items.size():
		var it: Array = items[i]
		var t := String(it[0])
		var w := fb.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + (6.0 if int(it[2]) != 0 else 0.0)
		if x + w > RT3 and x > L3:
			line += 1
			x = L3
		if line > 2:
			_w5num(ci, Vector2(RT3 - 34.0, y + 18.0 + 2.0 * 16.0), "+%d อย่าง" % (items.size() - i), 8, dim, false)
			break
		var by := y + 18.0 + float(line) * 16.0
		var c: Color = it[1]
		if int(it[2]) != 0:   # tiny pixel arrow: up = buff, down = debuff
			var tip := Vector2(x + 2.0, by - 7.0) if int(it[2]) > 0 else Vector2(x + 2.0, by - 2.0)
			var d := 1.0 if int(it[2]) > 0 else -1.0
			ci.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(2.5, 3.5 * d), tip + Vector2(-2.5, 3.5 * d)]), c)
			x += 6.0
		_w5num(ci, Vector2(x, by), t, 9, c, false)
		x += w - (6.0 if int(it[2]) != 0 else 0.0) + 12.0


# ---------- s299 r35w7: symbol + number on the E4 cards ----------
static func _k299(t: String) -> String:   # 1.2k · 12k · 123k · 1.2M
	var n := t.to_float()
	if n < 1000.0: return t
	if n < 10000.0: return ("%.1fk" % (n / 1000.0)).replace(".0k", "k")
	if n < 1000000.0: return "%dk" % int(n / 1000.0)
	return ("%.1fM" % (n / 1000000.0)).replace(".0M", "M")

const NUM299 := {"burn": Color("#ff7a66"), "shock": Color("#ffd84a"), "armor": Color("#8fd3ff")}   # s299 r35z11

func _symnum299(x: float, y: float, kd: String, t: String, fs: int, isz: float, a: float) -> float:   # icon + number, returns width
	var mf: Font = TH.font("mono")
	if not ARM299 and "6" in ["6", "7", "8", "9", "10"]:   # s299 r35z16: symbol ink height = digit height
		var cap := float(fs) * 0.698 * (0.8 if "6" in ["8", "10"] else 1.0)
		var rs := cap / 0.78
		var cy := y + isz * 0.5 + float(fs) * 0.36 - cap * 0.5
		_ic_q.append([Rect2(x + (isz - rs) * 0.5, cy - rs * 0.5, rs, rs), kd, ICON_COL.get(kd, INK), a])
	else:
		_ic_q.append([Rect2(x, y, isz, isz), kd, ICON_COL.get(kd, INK), a])
	var col := Color(1, 1, 1, 0.98 * a) if SYM299 in ["a", "b"] else Color(TAG_COL3.get(_l4_col(kd), INK), a)
	if NUM299.has(kd): col = Color(NUM299[kd], 0.98 * a)   # s299 r35z11: status hue
	var tx := x + isz + 1.0
	var by := y + isz * 0.5 + float(fs) * 0.36
	draw_string_outline(mf, Vector2(tx, by), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vs299(3), _vo299(Color(0.04, 0.05, 0.07, 0.85 * a)))
	draw_string(mf, Vector2(tx, by), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _vc299(col))
	return isz + 1.0 + mf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

func _chips299(ef: Array, x: float, y: float, RT: float, cs: float, a: float) -> void:   # one line of chips from x, "+N" at the end
	var mf: Font = TH.font("mono")
	var fit := int(floorf((RT - x + 1.0) / (cs + 1.0)))
	var nshow := mini(ef.size(), fit)
	if ef.size() > fit: nshow = maxi(0, fit - 1)
	for i in nshow:
		_effect_chip(Rect2(x, y, cs, cs), ef[i], a)
		x += cs + 1.0
	if ef.size() > nshow:
		var t2 := "+%d" % (ef.size() - nshow)
		draw_string_outline(mf, Vector2(x, y + cs - 2.0), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, _vs299(3), _vo299(Color(0.04, 0.05, 0.07, 0.85 * a)))
		draw_string(mf, Vector2(x, y + cs - 2.0), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, _vc299(Color(1, 1, 1, 0.95 * a)))

func _sym299(r: Rect2, v: Dictionary, a: float, L: float, RT: float) -> void:
	var mf: Font = TH.font("mono")
	var nums := []
	for q in _row1(v): nums.append([String(q[0]), _k299(String(q[1]))])
	var ef := _effects(v)
	if SYM299 in ["a", "c"]:   # flowing rows
		var fs := 8
		var isz := 8.0
		var gap := 3.0
		for tryi in 2:   # r35w7b: shrink before anything is dropped
			fs = 8 - tryi
			isz = 8.0 - float(tryi)
			gap = 3.0 - float(tryi)
			var lx := L
			var ln := 0
			for n in nums:
				var w0 := isz + 1.0 + mf.get_string_size(String(n[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				if lx + w0 > RT and lx > L:
					ln += 1
					lx = L
				lx += w0 + gap
			if ln <= 1: break
		var ys := [r.position.y + 3.0, r.position.y + 14.5]
		var line := 0
		var x := L
		for n in nums:
			var w := isz + 1.0 + mf.get_string_size(String(n[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if x + w > RT and x > L:
				line += 1
				x = L
			if line > 1: break
			x += _symnum299(x, ys[line], String(n[0]), String(n[1]), fs, isz, a) + gap
		if line == 0: x = L   # chips own row 2
		else: x += 1.0
		if line <= 1: _chips299(ef, x, ys[1], RT, 9.0, a)
	else:   # b / d: column right of the head, chips grid on the right
		var fs := 7
		var isz := 7.0
		if ARM299:   # s299 r35z18: armour moved to the HP bar; burn / shock bigger
			nums = nums.filter(func(n): return String(n[0]) != "armor")
			fs = 0 if false else 8
			isz = 0.0 if false else 10.0
		var cw := 0.0
		for n in nums: cw = maxf(cw, isz + 1.0 + mf.get_string_size(String(n[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		if SYM299 == "d" and nums.size() > 0:
			draw_rect(Rect2(L - 2.0, r.position.y + 2.0, cw + 4.0, r.size.y - 4.0), Color(0.03, 0.05, 0.07, 0.35 * a))
		var pitch := 7.5   # r35w8: 3 lines fill the card evenly
		if ARM299: pitch = isz + 1.5
		var top := r.position.y + (r.size.y - (pitch * 2.0 + isz)) * 0.5
		if ARM299: top = r.position.y + (r.size.y - (pitch + isz)) * 0.5
		var y := top + ((2.0 if ARM299 else 3.0) - float(nums.size())) * pitch * 0.5
		for n in nums:
			_symnum299(L, y, String(n[0]), String(n[1]), fs, isz, a)
			y += pitch
		var cx := L + cw + 4.0 if nums.size() > 0 else L
		var cs2 := 9.0
		var per := maxi(1, int(floorf((RT - cx + 2.0) / (cs2 + 2.0))))
		var c0 := L + (7.0 if ARM299 else isz) + 1.0 + mf.get_string_size("8.8M", HORIZONTAL_ALIGNMENT_LEFT, -1, 7 if ARM299 else fs).x   # s299 r35z19: old chip grid
		var room := (r.end.x - 1.0) - c0
		per = maxi(1, int(floorf((room - 4.0 + 2.0) / (cs2 + 2.0))))
		var gp := (room - (float(per) * (cs2 + 2.0) - 2.0)) * 0.5
		cx = roundf(c0 + gp)
		var cap := per * 2
		var ns2 := mini(ef.size(), cap)
		if ef.size() > cap: ns2 = cap - 1
		for i in ns2:
			_effect_chip(Rect2(cx + float(i % per) * (cs2 + 2.0), r.position.y + 3.0 + float(i / per) * (cs2 + 2.0), cs2, cs2), ef[i], a)
		if ef.size() > ns2:
			var p2 := Vector2(cx + float(ns2 % per) * (cs2 + 2.0), r.position.y + 3.0 + float(ns2 / per) * (cs2 + 2.0) + cs2 - 2.0)
			var t3 := "+%d" % (ef.size() - ns2)
			draw_string_outline(mf, p2, t3, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, _vs299(3), _vo299(Color(0.04, 0.05, 0.07, 0.85 * a)))
			draw_string(mf, p2, t3, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, _vc299(Color(1, 1, 1, 0.95 * a)))
		return
		var cs := 7.0   # r35w8: chips 3 rows x 2, right-aligned
		var nshow := mini(ef.size(), 6)
		if ef.size() > 6: nshow = 5
		for i in nshow:
			_effect_chip(Rect2(RT - cs - float(1 - i % 2) * (cs + 1.0), top + float(i / 2) * pitch, cs, cs), ef[i], a)
		if ef.size() > nshow:
			var t2 := "+%d" % (ef.size() - nshow)
			var tw := mf.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
			var pp := Vector2(RT - tw, top + 2.0 * pitch + cs - 1.0)
			draw_string_outline(mf, pp, t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, _vs299(3), _vo299(Color(0.04, 0.05, 0.07, 0.85 * a)))
			draw_string(mf, pp, t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, _vc299(Color(1, 1, 1, 0.95 * a)))


func _mark299(st: String, r: Rect2, up: bool, k: float, a: float) -> void:   # s299 r35w10: up / down mark on a cut-corner chip
	var L := _ic_layer
	var W := Color(1, 1, 1, a)
	var D := Color(OUT, 0.85 * a)
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	var t := roundf(r.size.x * 0.42)
	match st:
		"1":   # folded corner on the uncut corners
			var tri := PackedVector2Array([Vector2(x1 - t, y0), Vector2(x1, y0), Vector2(x1, y0 + t)]) if up else PackedVector2Array([Vector2(x0, y1 - t), Vector2(x0, y1), Vector2(x0 + t, y1)])
			L.draw_colored_polygon(tri, W)
			var ed := [Vector2(x1 - t, y0), Vector2(x1, y0 + t)] if up else [Vector2(x0, y1 - t), Vector2(x0 + t, y1)]
			L.draw_line(ed[0], ed[1], D, 0.8, true)
		"2":   # small chevron top-right (^ up, v down)
			var cx := x1 - 2.0
			var cy := y0 + 2.2
			var pts := PackedVector2Array([Vector2(cx - 1.6, cy + 0.8), Vector2(cx, cy - 0.8), Vector2(cx + 1.6, cy + 0.8)]) if up else PackedVector2Array([Vector2(cx - 1.6, cy - 0.8), Vector2(cx, cy + 0.8), Vector2(cx + 1.6, cy - 0.8)])
			L.draw_polyline(pts, D, 2.4, true)
			L.draw_polyline(pts, W, 1.1, true)
		"3":   # edge bar, inset past the cut
			var br := Rect2(x0 + k, y0 - 1.0, r.size.x - k, 1.6) if up else Rect2(x0, y1 - 0.6, r.size.x - k, 1.6)
			L.draw_rect(br.grow(0.5), D)
			L.draw_rect(br, W)
		"4":   # solid triangle top-right
			var cx := x1 - 2.0
			var cy := y0 + 2.0
			var tri := PackedVector2Array([Vector2(cx - 1.8, cy + 1.2), Vector2(cx, cy - 1.4), Vector2(cx + 1.8, cy + 1.2)]) if up else PackedVector2Array([Vector2(cx - 1.8, cy - 1.2), Vector2(cx, cy + 1.4), Vector2(cx + 1.8, cy - 1.2)])
			L.draw_polyline(tri + PackedVector2Array([tri[0]]), D, 1.4, true)
			L.draw_colored_polygon(tri, W)
		"5":   # lit cut edge (our motif)
			var ed := [Vector2(x0, y0 + k), Vector2(x0 + k, y0)] if up else [Vector2(x1 - k, y1), Vector2(x1, y1 - k)]
			var n := Vector2(-0.7, -0.7) if up else Vector2(0.7, 0.7)
			L.draw_line(ed[0] - n * 0.3, ed[1] - n * 0.3, D, 2.6, true)
			L.draw_line(ed[0] + n * 0.2 - (ed[1] - ed[0]).normalized() * 0.8, ed[1] + n * 0.2 + (ed[1] - ed[0]).normalized() * 0.8, W, 1.5, true)
		"6":   # corner dot on the uncut corners
			var c := Vector2(x1 - 1.0, y0 + 1.0) if up else Vector2(x0 + 1.0, y1 - 1.0)
			L.draw_circle(c, 1.9, D, true, -1.0, true)
			L.draw_circle(c, 1.2, W, true, -1.0, true)
		"7":   # side bar on the right edge (upper half up, lower half down)
			var br := Rect2(x1 - 0.6, y0 + 0.5, 1.4, r.size.y * 0.5) if up else Rect2(x1 - 0.6, y1 - k - r.size.y * 0.5, 1.4, r.size.y * 0.5)
			L.draw_rect(br.grow(0.5), D)
			L.draw_rect(br, W)


# ---------- s299 r35z9: S299CLR = clear bottom text ----------
static var _clr299 := -1
static func _clrm299() -> int:
	if _clr299 < 0: _clr299 = 0 if false else 3
	return _clr299
static func _vc299(c: Color) -> Color:
	if _clrm299() == 0 or c.a <= 0.01: return c
	var o := Color(c.r, c.g, c.b, 1.0 if c.a >= 0.6 else c.a)
	if o.s < 0.18: return o.lerp(Color.WHITE, 0.7)
	o.v = minf(1.0, o.v * 1.15 + 0.05)
	return o
static func _vo299(c: Color) -> Color:
	if _clrm299() == 0 or c.a <= 0.01: return c
	return Color(0.02, 0.03, 0.04, 1.0)
static func _vs299(sz: int) -> int:
	return maxi(1, sz - 1) if _clrm299() >= 2 else sz

# ---------- s299 r35z10: S299PL plate colour variants ----------
# [fill, fill picked, alpha, alpha picked, edge colour, edge alpha, top-lit gradient, dark outer line]
static func _pl299() -> Array:
	match "":
		"0": return [Color("#18262f"), Color("#1f5266"), 0.60, 0.72, Color("#d6e8ee"), 0.34, false, false]
		"1": return [Color("#2a241c"), Color("#4a3b26"), 0.82, 0.88, Color("#e6dcc0"), 0.40, false, false]
		"2": return [Color("#18262f"), Color("#1f5266"), 0.86, 0.90, Color("#d6e8ee"), 0.34, false, false]
		"3": return [Color("#16283a"), Color("#24425a"), 0.82, 0.88, Color("#e6dcc0"), 0.40, false, false]
		"4": return [Color("#1f2a22"), Color("#2f4636"), 0.82, 0.88, Color("#dfe6c8"), 0.40, false, false]
		"5": return [Color("#2e2b25"), Color("#4d473a"), 0.86, 0.90, Color("#f0e6cc"), 0.45, false, true]
		"6": return [Color("#16283a"), Color("#24425a"), 0.84, 0.90, Color("#e6dcc0"), 0.45, true, true]
	return [Color("#16283a"), Color("#24425a"), 0.84, 0.90, Color("#e6dcc0"), 0.45, true, true]   # P6 default (owner pick)
