extends Node
# Set 339v (owner A1 + C1, 5 Dec): only the shop card under the pointer (PC) or under a held finger (phone, 339s B1) runs the
# 3D hover card (scripts/ui/card3d/card3d.gd: tilt + the tribe's live background); every other card stays the still
# scenes/shop_card.tscn. The 3D card sits in the same shop cell above the still one (the still one is hidden meanwhile) and
# ignores the mouse, so taps / drags / lock still reach the cell. A card that is left keeps easing back flat, then goes
# back to the spare pool. Claude's own code, no outside source.

const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
const GROUP := &"card3d"
const FADE := 0.27 # hover share of the cross-fade (leave ease 0.45 s → last ~0.12 s; enter 0.3 s → first ~0.08 s)

var force_sell := false # s342x test hook: act as if an own unit is being dragged
var row: Control # prep.shop_row (its children are the shop cells)
var plate: Control # s339u-detail r4r cont. 4 (owner A1): prep's Top/ShopPlate (nine_frame) — the shop cards' drop shadow stops at its gold line
const PLATE_LINE := 90.0 / 636.0 # 339zza: s339zm_panel.png (drawn WHOLE) = share of its height from the bottom up to the gold line's top (rows 546–550 gold, 551–554 dark rim, 555–635 baked shadow). New picture → test_ui.gd _shop_plate_edge_bad
var bench: Control # s342r ④ (owner C1): prep.bench_hand — its visible n_<i> cells get the same 3D card as the shop
var _pool: Array = [] # spare Card3D nodes (not in the tree)
var _on := {} # cell → Card3D
var force_at := Vector2(-1, -1) # shots only (tools/card3d_test/shop3d_shot.gd): a fixed pointer spot in canvas units
var _touch := false
var _down := false
var _deal_q := {} # s342m: cell → slot index, waiting for its Card3D
const DEAL_GAP := 0.03 # s342m R8f owner M1 (was 0.06, H1): seconds between slots, left → right

# 339zzl (owner C1 D1): the cell (tap box, merge aim) is at the new place at once, only the card's picture slides after it
var _fly := {} # cell → [canvas px of its top-left at the start, time, seconds, on top of the others, offset now]
var _in := {} # cell → [time, seconds]: fades in while its creature flies back
var _held_n := {} # cell → frames since its card was picked up
var _wait := 0.0 # > 0: the bench does not close up yet (merge copies still stand there); runs out by itself

func slide(cell: Control, from: Vector2, secs: float, top := false) -> void:
	_fly[cell] = [from, 0.0, secs, top, cell.get_global_transform_with_canvas().affine_inverse() * from]

func stop(cell: Control) -> void:
	_fly.erase(cell)

func fade_in(cell: Control, secs: float) -> void:
	_in[cell] = [0.0, secs]

func merge_line(cell: Control, k: float, lv: int) -> void: # 339zzm
	if _on.has(cell) and is_instance_valid(_on[cell]):
		_on[cell].merge_line(k, lv)

func bench_wait(on: bool) -> void:
	_wait = 1.0 if on else 0.0

func drawn_at(cell: Control) -> Vector2: # canvas px of the card's top-left as it is drawn now
	return cell.get_global_transform_with_canvas() * ((_fly[cell][4] as Vector2) if _fly.has(cell) else Vector2.ZERO)

func _offset(cell: Control, dt: float) -> Vector2:
	if not _fly.has(cell):
		return Vector2.ZERO
	var f: Array = _fly[cell]
	if _wait <= 0.0 or f[3] or cell.get_parent() != bench:
		f[1] += minf(dt, 1.0 / 30.0)
	var x := clampf(float(f[1]) / float(f[2]), 0.0, 1.0)
	if x >= 1.0:
		_fly.erase(cell)
		return Vector2.ZERO
	f[4] = (cell.get_global_transform_with_canvas().affine_inverse() * (f[0] as Vector2)) * pow(1.0 - x, 3.0) # fast start, soft end
	return f[4]

func _resort(cell: Control) -> void: # the cell is a container: a fresh 3D card makes it sort, which would drop the offset for a frame
	if _fly.has(cell):
		for nm in ["ShopCard", "Card3D"]:
			var c := cell.get_node_or_null(nm) as Control
			if c != null:
				c.position = _fly[cell][4]

func _seen(cell: Control, dt: float) -> float: # 0 = its card is in the hand · 0..1 = coming back · 1 = there
	if _in.has(cell):
		var f: Array = _in[cell]
		f[0] += minf(dt, 1.0 / 30.0)
		if f[0] < f[1]:
			return smoothstep(0.3, 1.0, float(f[0]) / float(f[1]))
		_in.erase(cell)
		return 1.0
	if not bool(cell.get("held")):
		_held_n.erase(cell)
		return 1.0
	_held_n[cell] = int(_held_n.get(cell, 0)) + 1
	return 1.0 if _held_n[cell] <= 2 else 0.0 # the card in the hand is a new 3D card too: it shows from the 3rd frame on (drag_card.gd _young)

func deal(cell: Control, slot: int) -> void:
	_deal_q[cell] = slot

# s342n (owner A1): build one of each tribe rig once, hidden, so their pictures land in the rigs' shared cache before the
# first reroll (a reroll then only reuses them; was up to ~350 ms in one frame)
func _ready() -> void:
	var hold := Control.new()
	hold.visible = false
	add_child(hold)
	for s in ["fire", "ore", "bolt", "wind", "spirit", "fiend"]:
		hold.add_child(load("res://scripts/ui/card3d/%s_rig.gd" % s).new())
	hold.free() # now: no _process frame with an empty body

func _input(e: InputEvent) -> void:
	if e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo and (e as InputEventKey).keycode == KEY_T: # s342i TEST toggle (F8 = editor stop)
		CARD3D.one_step = not CARD3D.one_step
		print("s342i one_step = ", CARD3D.one_step)
	if e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo and (e as InputEventKey).keycode == KEY_Y: # s342l TEST toggle: whole card from the 1x picture (M2) on / off (= J1 chips only)
		CARD3D.all_lo = not CARD3D.all_lo
		print("s342l all_lo (M2) = ", CARD3D.all_lo)
	if e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo and (e as InputEventKey).keycode == KEY_U: # s342m TEST: cycle the hover motion samples E1–E6
		CARD3D.shake_pick = (CARD3D.shake_pick + 1) % CARD3D.SHAKE_NAMES.size()
		get_window().title = "s342m hover motion: " + CARD3D.SHAKE_NAMES[CARD3D.shake_pick] + "  (U = next)"
		print(get_window().title)
	if e is InputEventScreenTouch:
		_touch = true
		_down = (e as InputEventScreenTouch).pressed
	elif e is InputEventScreenDrag:
		_touch = true
		_down = true
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION:
		if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_down = (e as InputEventMouseButton).pressed
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		_touch = false

static func _card(cell: Control) -> Control:
	var cn := cell.get_node_or_null("ShopCard") as Control
	return cn if cn != null and cn.visible and not (cn.get("last_fill") as Array).is_empty() else null

# s342r ④: shop cells + the bench hand's filled cells (bench only while the bench is on screen)
func _cells() -> Array:
	var out: Array = []
	if row != null and is_instance_valid(row) and row.is_visible_in_tree():
		out.append_array(row.get_children())
	if bench != null and is_instance_valid(bench) and bench.is_visible_in_tree():
		for c in bench.get_children():
			if c is Control and str(c.name).begins_with("n_"):
				out.append(c)
	return out

# s342r: one fill for the shop / bench 3D card and the drag card (drag_card.gd); a bench cell's meta "g3d" = [glow kind, sway]
static func fill_from(c3: Control, cell: Control, cn: Control) -> void:
	var a: Array = cn.get("last_fill")
	c3.fill_card(a[0], a[1], a[2], a[3], a[4], a[5] if a.size() > 5 else 2, a[6] if a.size() > 6 else false, a[7] if a.size() > 7 else false, a[8] if a.size() > 8 else false, a[9] if a.size() > 9 else false)
	if cell.has_meta("g3d"):
		var g: Array = cell.get_meta("g3d")
		c3.set("_glow_kind", int(g[0]))
		c3.set("_sway_on", bool(g[1]))
	c3.set_meta("n", int(cn.get("fill_n")))
	c3.match_card(cn)

var _hid := 0 # set 416b: pictures since shop and bench were hidden
func _rests(shown: bool) -> bool: # hidden and no card changed: the 3D cards stand still, their viewports too, until the shop comes back
	_hid = 0 if shown else _hid + 1
	if _hid < 10:
		return false
	for cell in _on:
		var c3: Variant = _on[cell]
		if not is_instance_valid(cell) or not is_instance_valid(c3) or int(c3.get_meta("n", -1)) != int(cell.get_node("ShopCard").get("fill_n") if cell.has_node("ShopCard") else -2):
			_hid = 0
			return false
	for cell in _on:
		if bool(_on[cell].get_meta("live", false)):
			_on[cell].set_meta("live", false)
			_on[cell].set_live(false)
	return true

func _process(dt: float) -> void:
	_wait = maxf(_wait - dt, 0.0)
	var want: Control = null
	var all := _cells()
	var shown := not all.is_empty()
	if _rests(shown):
		return
	if shown and (_down or not _touch):
		var hov: Control = row.get_viewport().gui_get_hovered_control() if force_at.x < 0.0 else null # a popup over the shop wins
		# s342x C1 (owner): while an own unit is dragged (= selling) the shop cards do not react at all (no lift/tilt/front)
		var vp := row.get_viewport()
		# s339u4r5 B1 (owner, 10 Dec): while ANY card / unit is held (drag of a shop card, bench card or board unit) no
		# shop or bench card reacts (no lift/tilt/front) — one card at a time; drop-target highlights stay (prep.gd hover, C1)
		var held: bool = vp.gui_is_dragging()
		for cell in all:
			var c := cell as Control
			if held or (force_sell and c != null and c.get_parent() == row):
				continue
			if c != null and c.visible and _card(c) != null and Rect2(Vector2.ZERO, c.size).has_point(_local(c)) 					and (force_at.x >= 0.0 or (hov != null and (hov == c or c.is_ancestor_of(hov)))):
				want = c # s342r: no break — overlapping bench cards: the last hit is the one drawn on top (bench_hand.gd)
	# s342j B1 (owner): every shop card is drawn by its own Card3D all the time (one picture: no swap with the still
	# card, so no look change and no double shadow when a hover ends); a card that is not moving has its viewports frozen
	if shown:
		for cell in all:
			var c := cell as Control
			if c != null and c.visible and _card(c) != null and not _on.has(c):
				_attach(c)
	var line := _line_row()
	for cell in _on.keys():
		var c3: Control = _on[cell]
		if not is_instance_valid(cell) or not is_instance_valid(c3):
			_on.erase(cell)
			continue
		var cn := _card(cell)
		if cn == null or not (cell as Control).visible:
			_release(cell)
			continue
		var wake := int(c3.get_meta("wake", 0))
		if int(c3.get_meta("n", -1)) != int(cn.get("fill_n")):
			fill_from(c3, cell, cn)
			wake = 3
		var r := str((cell as Control).get_global_rect(), row.get_viewport().get_final_transform().get_scale()) # a window resize changes the screen scale only
		if r != str(c3.get_meta("rect", "")):
			c3.set_meta("rect", r)
			wake = 3
		c3.match_card(cn)
		# 339zzl (owner A1 B1, was s342r ② faint): the picked-up card leaves its place empty (the tilt shader ignores the cell's
		# modulate, so the share goes in here) · bench cells keep their own dim (tribe highlight) as the still card had it
		var seen := _seen(cell, dt)
		var fa: float = ((cell as Control).modulate.a if (cell as Control).get_parent() == bench else 1.0) * seen
		var ov := cell.get_node_or_null("Over") as Control # the rune mark over a bench card
		if ov != null:
			ov.modulate.a = seen
		# a new 3D card (a card just put on the bench) draws nothing for 1–2 frames → the still card stands in meanwhile, one
		# frame longer than the 3D card stays off
		var fresh := int(c3.get_meta("fresh", 0))
		c3.set_meta("fresh", maxi(fresh - 1, 0))
		if fresh > 1:
			fa = 0.0
		# s353c B1 (owner A1): a frozen card (set_live false = no _process) never passed the new alpha to its shader
		# ("fade", card3d.gd) → after a refused / cancelled shop drag it stayed faint until hovered. A changed alpha wakes it.
		if not is_equal_approx(fa, c3.modulate.a):
			wake = 3
		if not is_equal_approx(fa, c3.modulate.a): # its shader gets the new alpha now, not one frame later (card3d.gd _process)
			((c3.get("view") as CanvasItem).material as ShaderMaterial).set_shader_parameter("fade", fa)
		c3.modulate.a = fa
		cn.modulate.a = seen if fresh > 0 else 0.0
		if _deal_q.has(cell):
			c3.deal(float(_deal_q[cell]) * DEAL_GAP)
			_deal_q.erase(cell)
		c3.allow = cell == want
		c3.drop_clip_y = line if (cell as Control).get_parent() == row else -1.0 # s339u4r4: the bench hand has no frame
		c3.pick_on = bool((cell as Control).get_meta("pick3d", false)) # r4m A3: the card whose detail panel is open pops up
		c3.z_index = 2 if cell == want or c3.pick_on else 1 # the hovered card's tilted corners draw over its neighbours
		var top: bool = _fly.has(cell) and bool(_fly[cell][3])
		var spot := _offset(cell, dt) # the cell has no inner margin: both cards rest at (0, 0)
		if not c3.position.is_equal_approx(spot):
			c3.position = spot
		if not cn.position.is_equal_approx(spot):
			cn.position = spot
		cn.z_index = (4 if top else 1) if fresh > 0 else 0
		if top: # the card that was in the hand: over the others, its shadow is not cut at the shop's line
			c3.z_index = 4
			c3.drop_clip_y = -1.0
		if force_at.x >= 0.0:
			c3.force_point = _local(cell) if cell == want else Vector2(99999, 99999) # s342i: shots ignore the real mouse
		var live: bool = cell == want or wake > 0 or not c3.settled()
		if live != bool(c3.get_meta("live", false)):
			c3.set_meta("live", live)
			c3.set_live(live)
		c3.set_meta("wake", maxi(wake - 1, 0))

func line_ui() -> float: ## plate-local y (UI units) of the gold line's top
	var fr: Rect2 = plate.call("frame_rect")
	return fr.end.y - PLATE_LINE * fr.size.y

# s339u4r4: first window-pixel row of the shop frame's gold line (1920×1061: 250 · 1600×900: 212, measured on the shots)
func _line_row() -> float:
	if plate == null or not is_instance_valid(plate) or not plate.is_visible_in_tree() or not plate.has_method("frame_rect"):
		return -1.0
	var y := (plate.get_viewport().get_final_transform() * plate.get_global_transform_with_canvas() * Vector2(0.0, line_ui())).y
	return floorf(y)

func _local(c: Control) -> Vector2:
	return c.get_local_mouse_position() if force_at.x < 0.0 else c.get_global_transform_with_canvas().affine_inverse() * force_at

# set 416e (speed, same look): the cards of the first shop are made while the game loads (app.gd boot), before: five in the picture in which the shop
# comes. They wait in the spare pool like a card that was sold.
func prepare(count: int) -> void:
	if not is_inside_tree() or not _pool.is_empty() or not _on.is_empty():
		return
	var box := Control.new()
	box.visible = false
	add_child(box)
	for i in count:
		var c3: Control = CARD3D.new()
		box.add_child(c3) # _ready builds it
		c3._unhint(c3.card)
		c3._unhint(c3.card_lo)
		c3.set_live(false)
		box.remove_child(c3)
		_pool.append(c3)
	box.queue_free()

func _attach(cell: Control) -> void:
	var c3: Control = _pool.pop_back() if not _pool.is_empty() else CARD3D.new()
	c3.name = "Card3D"
	c3.z_index = 1 # the tilted corners draw over the neighbour cards
	c3.add_to_group(GROUP)
	cell.add_child(c3) # the cell is a container: the 3D card gets the same rect as ShopCard
	c3.set_live(true)
	c3.set("_touch", _touch)
	c3.set("_down", _down)
	var cn := _card(cell)
	fill_from(c3, cell, cn)
	c3.set_meta("fresh", 4 if cell.get_parent() == bench else 0)
	var again := _resort.bind(cell)
	if not cell.is_connected("sort_children", again):
		cell.connect("sort_children", again)
	cn.modulate.a = 0.0
	c3.modulate.a = 1.0
	c3.set_meta("live", true)
	c3.set_meta("wake", 3)
	c3.set_meta("rect", "")
	_on[cell] = c3


func _release(cell: Control) -> void:
	var c3: Control = _on[cell]
	_on.erase(cell)
	_fly.erase(cell)
	_in.erase(cell)
	var cn := cell.get_node_or_null("ShopCard") as Control
	if cn != null:
		cn.modulate.a = 1.0
	c3.set_live(false)
	c3.merge_line(0.0, 1)
	c3.force_point = Vector2(-1, -1)
	cell.remove_child(c3)
	_pool.append(c3)

func _exit_tree() -> void:
	for c3 in _pool:
		(c3 as Node).free()
	_pool.clear()
