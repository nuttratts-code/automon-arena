@tool
extends Control
# set 339q (owner A1, from gui327 s339o): the bench = a hand of shop-size cards, centred on the screen, flat (339o r3),
# shop pitch, overlap only when the cards do not fit between the round box and the Fight button (gap each side).
# No empty slots: only filled bench cells are visible; "ม้านั่ง n/m" sits under the hand. The card under the mouse comes
# to the top in place (339m r11b). In the game the cards are prep.gd slot cells "n_<i>" (drag / drop / tap as before);
# BenchDrop (made by prep.gd) is the drop area for "put on the bench" (first free slot).
# Numbers are layout units (base viewport 854×480 → scene units of the gui327 sample: 1 unit = 1061/480 px at 1920×1061).
@export var info_path: NodePath = ^"../RoundBox/Lives"
@export var fight_path: NodePath = ^"../Fight"
@export var gap := 10.86          # 24 px
@export var pitch := 102.7        # 227 px (shop pitch)
@export var curve := 0.0          # 339o r3 (owner): flat
@export var center_on_screen := true
@export var card_scale := 0.926   # r15 card 219 px (shop box 107 units)
@export var box := Vector2(107, 91.9)
@export var text_h := 18.1        # 40 px under the cards for "ม้านั่ง n/m"
@export var max_slots := 6        # game rule shop.bench (prep.gd sets it; 6 since set 339zzd)
@export var count_fmt := "ม้านั่ง {n}/{m}"

var takes := Callable() # 339zzg: prep.bench_takes — can the bench take the held card at all?
var adds_now := Callable() # set 339zze C1: prep.bench_adds_now — would letting go right now add the held card?
var held_at := Callable() # 339zzi: the pointer while a card is held (mouse or finger)
# 339zzm (owner A1 D1): while a card is held over the bench the others open a gap = where it lands. held_info = prep.bench_held:
# {} = nothing held / not for the bench · own = its cell (a bench card) · over = pointer on the bench · x = middle of the held card
# (canvas px) · merges = the cells it can merge with
var held_info := Callable()
var aim := {} # what letting go now does: {"k": other cards left of it} · {"merge": ref} · {} = the bench has no say
var _k := -1 # the gap's place among the other cards, -1 = the pointer is not on the bench
const MERGE_ZONE := 0.3 # the held card's middle this close to a card it can merge with (share of the pitch, each way) = merge
const SLIDE_S := 0.12 # 339zzl (owner C1): a card that changed its place slides there
var slider: Node = null # shop_card3d.gd (prep sets it)
var come := {} # uid → canvas px of the top-left of the card that was just let go (prep.gd)
var _had := {} # cell → [uid, position] as of the last frame
var _lay := [] # the room of the hand; changed (resize, hearts, screen shown again) = no slide
const FRAME := Rect2(7.5, 5.95, 92, 80) # the painted card frame inside the 107 x 91.9 card box
var _top_keep := -1 # s339u4r5: top card index kept while a drag is held
func cards() -> Array[Control]:
	var out: Array[Control] = []
	for c in get_children():
		if c is Control and c.visible and (c.name.begins_with("b_") or c.name.begins_with("n_")):
			out.append(c)
	return out

var _hid := 0 # set 416b: pictures since the shop was hidden
var _hid_n := -1

func _process(dt: float) -> void:
	_hid = 0 if is_visible_in_tree() or Engine.is_editor_hint() or _hid_n != get_child_count() else _hid + 1
	_hid_n = get_child_count()
	if _hid > 10: # it rests, everything is at its place
		return
	var info := get_node_or_null(info_path) as Control
	var fight := get_node_or_null(fight_path) as Control
	if info == null or fight == null:
		return
	var inv := get_global_transform().affine_inverse()
	var lo: float = (inv * info.get_global_rect().end).x + gap
	var hi: float = (inv * fight.get_global_rect().position).x - gap
	var list := cards()
	var hd: Dictionary = held_info.call() if held_info.is_valid() and not Engine.is_editor_hint() else {}
	var own: Control = hd.get("own")
	var others := list.filter(func(c: Control) -> bool: return c != own)
	var n := list.size()
	var cw := box.x * card_scale
	var ch := box.y * card_scale
	var hcx := (lo + hi) / 2.0
	var room := hi - lo
	if center_on_screen:   # middle of the hand = middle of the screen; width fits the nearer side
		hcx = size.x / 2.0
		room = 2.0 * minf(hcx - lo, hi - hcx)
	var row := func(m: int) -> Array: # [middle of the first card, step] of a row of m cards
		var s := pitch if m < 2 or (m - 1) * pitch + cw <= room else (room - cw) / (m - 1)
		return [hcx - (m - 1) / 2.0 * s, s]
	var gap_at := _aim(hd, others, list.find(own) if own != null else -1, (inv * Vector2(hd.get("x", 0.0), 0.0)).x, row)
	var places := others.size() + (1 if gap_at >= 0 else 0)
	var g: Array = row.call(places)
	var c := (places - 1) / 2.0
	var base := size.y - text_h - ch
	var m := get_global_mouse_position()
	var top_i := -1
	var lay := [size, lo, hi, is_visible_in_tree()]
	var was := {} # uid → where its card was drawn in the last frame
	if slider != null and lay == _lay and lay[3]:
		for cl in _had:
			was[_had[cl][0]] = slider.drawn_at(cl)
	for i in n:
		var at := gap_at if list[i] == own else others.find(list[i])
		if list[i] != own and gap_at >= 0 and at >= gap_at:
			at += 1
		var p := Vector2(g[0] + at * g[1] - cw / 2.0, base - curve * (c * c - (at - c) * (at - c)))
		if not list[i].position.is_equal_approx(p):
			list[i].position = p
		if not list[i].size.is_equal_approx(box):
			list[i].size = box
		if not list[i].scale.is_equal_approx(Vector2(card_scale, card_scale)):
			list[i].scale = Vector2(card_scale, card_scale)
		if not Engine.is_editor_hint() and not _menu_open() and list[i].get_global_rect().has_point(m):
			top_i = i   # later cards draw on top → the last hit is the one the player sees
	if slider != null:
		_slide_moved(list, was)
		_lay = lay
	# s339u4r5 B1 (owner): while something is held, the hand keeps the order it had at pick-up (no card jumps to the top)
	if not Engine.is_editor_hint() and is_inside_tree() and get_viewport().gui_is_dragging(): # set 398: no viewport outside a live tree
		top_i = _top_keep if _top_keep < n else -1
	else:
		_top_keep = top_i
	for i in n:   # 339m r11b (owner): hovered card on top, nothing moves
		var z := 1 if i == top_i else 0
		if list[i].z_index != z:
			list[i].z_index = z
	var drop := get_node_or_null("BenchDrop") as Control
	if drop:
		var dr := Rect2(Vector2(lo, base), Vector2(maxf(0.0, hi - lo), ch))
		if not drop.position.is_equal_approx(dr.position):
			drop.position = dr.position
		if not drop.size.is_equal_approx(dr.size):
			drop.size = dr.size
		var fs := get_node_or_null("BenchShadow") as Control # 339zzi: dark ground under the whole bench, same room left and right of the middle
		if fs:
			var fw := FRAME.size * card_scale
			var held: bool = not Engine.is_editor_hint() and is_inside_tree() and get_viewport().gui_is_dragging() and takes.is_valid() and bool(takes.call())
			fs.call("aim", Rect2(hcx - room / 2.0, base + FRAME.position.y * card_scale, room, fw.y), held, held and _adds_now(), n == 0, (inv * (held_at.call() as Vector2)).x if held and held_at.is_valid() else 0.0, dt)
	var cnt := get_node_or_null("BenchCount") as Label
	if cnt:
		var t := count_fmt.format({"n": n, "m": max_slots})
		if cnt.text != t:
			cnt.text = t
		var cp := Vector2(hcx - cnt.size.x / 2.0, minf(size.y - text_h / 2.0 - cnt.size.y / 2.0, size.y - cnt.size.y)) # centred in the strip, kept inside the screen
		if not cnt.position.is_equal_approx(cp):
			cnt.position = cp


# a card moves aside only when the held card's middle has passed its own middle (never in between = no jitter); one it can
# merge with moves only after the merge zone. Returns the gap's place, -1 = no gap
func _aim(held: Dictionary, others: Array, start: int, x: float, row: Callable) -> int:
	aim = {}
	if held.is_empty() or not bool(held["over"]):
		_k = -1
		return start # a bench card held somewhere else: its own place stays empty (339zzl A1)
	var m := others.size()
	var zone := func(i: int, s: float) -> float: return s * MERGE_ZONE if (held["merges"] as Array).has(others[i]) else 0.0
	if _k < 0 and start < 0: # it comes from the shop / the board: the row is still closed
		var cl: Array = row.call(m)
		var k := 0
		for i in m:
			var mid: float = cl[0] + i * cl[1]
			if absf(x - mid) < zone.call(i, cl[1]):
				aim = {"merge": others[i].ref}
				return -1
			if x > mid:
				k += 1
		_k = k
	elif _k < 0:
		_k = start
	var g: Array = row.call(m + 1)
	while _k < m and x > g[0] + (_k + 1) * g[1] + zone.call(_k, g[1]):
		_k += 1
	while _k > 0 and x < g[0] + (_k - 1) * g[1] - zone.call(_k - 1, g[1]):
		_k -= 1
	aim = {"k": _k}
	for i in [_k - 1, _k]: # its neighbours left and right of the gap
		if i >= 0 and i < m and absf(x - (g[0] + (i if i < _k else i + 1) * g[1])) < zone.call(i, g[1]):
			aim = {"merge": others[i].ref}
	return _k


func _slide_moved(list: Array[Control], was: Dictionary) -> void: # 339zzl C1
	var had := {}
	for c in list:
		var uid := float(c.get_meta("uid", -1.0))
		var old: Array = _had.get(c, [])
		had[c] = [uid, c.position]
		if come.has(uid):
			slider.slide(c, come[uid], SLIDE_S, true)
		elif not was.has(uid):
			slider.stop(c)
		elif old.is_empty() or old[0] != uid or not (old[1] as Vector2).is_equal_approx(c.position):
			slider.slide(c, was[uid], SLIDE_S)
	come = {}
	_had = had


func _adds_now() -> bool: # set 339zze C1
	return not Engine.is_editor_hint() and is_inside_tree() and get_viewport().gui_is_dragging() and adds_now.is_valid() and bool(adds_now.call())


func _menu_open() -> bool:   # s347 r5 D1 (owner): no hover lift under the open pause menu
	if not is_inside_tree(): # set 398: tests run outside a live tree
		return false
	var sm := get_tree().get_first_node_in_group("sys_menu") as CanvasItem
	return sm != null and sm.visible
