# Set 197 (plan-set196 7b): one place on the prep screen = board cell · bench cell · shop slot (web [data-ref] elements).
# Drag = Godot's built-in drag and drop (mouse + touch): drag data {ref}; a press + release without a drag = tap (card).
# It never changes the run itself: it asks the prep screen (callables) and the prep screen asks the ported core.
extends PanelContainer

const TH := preload("res://scripts/ui/theme.gd")
const UV := preload("res://scripts/ui/unit_view.gd")

var ref: Dictionary = {}
var prep: Object = null # prep.gd: tapped(ref, node) · drop_on(from, to) · can_drop(from, to) · merge_mark(from, to) · drag_preview(ref)
var _dragged := false
var mergeable := false
var picked := false
var hi := 0 # 1 = tribe highlight on · -1 = dimmed
var drop_ok := false
var held := false # 339zzl (owner A1 B1): its card / unit is in the hand → this place is empty (cards: shop_card3d.gd hides the picture)
var owned := false # set 207 P9: shop card of a kind you already own
const DROP := Color("#5fd6ff")
const METAL := Color(0.52, 0.54, 0.58) # 339zzm: becomes 2 stars
const GLASS := 0.94 # = prep.gd GLASS (set 212 near-solid)
var stage_slot: Array = [] # set 206: [side, row, lane] = a board cell on the 3D arena (no box; states light the tile's rune rim)
var stage: Node3D = null

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL



func look(filled: bool, _shop: bool = false, locked: bool = false, _cant: bool = false) -> void:
	modulate = Color(1, 1, 1, 0.35) if hi < 0 else Color.WHITE # set 320 A1: an unaffordable card is not faded (red price only)
	if held and not stage_slot.is_empty():
		modulate.a = 0.0
	if stage_slot.is_empty():
		# 339zzj + 339zzk (owner B1 C2 D1 · A2 B2): a card (bench + shop) draws no ring in any state. Tapped = it pops up · can merge = its
		# gold glow · tribe look-up = the other tribes fade (modulate above) · letting go swaps = no mark
		add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 0, 0))
		return
	# set 207 P0: arena cells draw no 2D frame — every state lights the tile's rune rim only
	var line := TH.c("line") if filled else TH.c("arena-line")
	# 339zzm (owner B1): while a unit is held the line round the creature says "can merge", its tile keeps the plain ring · over it =
	# the ring in the same metal (grey = 2 stars, gold = 3)
	var drag: bool = prep != null and prep.get("_drag_from") is Dictionary
	var lit: bool = locked or (mergeable and not drag)
	if lit:
		line = TH.c("gold")
	if hi > 0:
		line = TH.c("accent")
	if picked:
		line = TH.c("sel")
	if drop_ok:
		line = (TH.c("gold") if not drag or int(prep.get("_ml_lv")) >= 2 else METAL) if mergeable else DROP # 339zzg: light blue of the arena rings, metal = this drop merges
	if stage != null:
		stage.tint(int(stage_slot[0]), int(stage_slot[1]), int(stage_slot[2]), line if lit or hi > 0 or picked or drop_ok else null)
	add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 3, 2))

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_dragged = false
		elif not _dragged and prep != null and get_global_rect().has_point(e.global_position):
			var lk := find_child("LockTap", true, false) as Control # set 212: shop padlock = lock / unlock straight from the shop
			if lk != null and lk.get_global_rect().has_point(e.global_position):
				prep.lock_tapped(ref)
			else:
				prep.tapped(ref, self)
			accept_event()
	elif e is InputEventKey and e.pressed and (e.keycode == KEY_ENTER or e.keycode == KEY_SPACE) and prep != null:
		prep.tapped(ref, self)
		accept_event()

func _get_drag_data(_at: Vector2) -> Variant:
	if prep == null or not prep.has_thing(ref):
		return null
	if ref["at"] == "shop" and bool(prep.get("lock_pick")): # s339s SAMPLE: no buying by drag in lock pick mode
		return null
	_dragged = true
	set_drag_preview(prep.drag_preview(ref, self, _at)) # s342r ②: the cell + grab spot (whole-card drag)
	prep.drag_started(ref)
	return {"ref": ref}

func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	var ok: bool = data is Dictionary and data.get("ref") is Dictionary and prep != null and prep.can_drop(data["ref"], ref)
	# set 339zze C1: "add" lights the whole bench, not this one card · 339zzk C1: no light where drop_on refuses
	var ring: bool = ok and prep.lands(data["ref"], ref) and not prep.bench_add(data["ref"], ref)
	if ring != drop_ok:
		drop_ok = ring
		prep.restyle(self)
	if ok: # set 207 P0: one hover cell at a time — the prep screen clears the cell the pointer left
		prep.hover(self)
	return ok

# 339zzk: the light goes out here — a refused drop draws nothing new, so the cell stayed lit until the next change
func _unlight() -> void:
	if drop_ok:
		drop_ok = false
		prep.restyle(self)

func _drop_data(_at: Vector2, data: Variant) -> void:
	_unlight()
	if prep != null and data is Dictionary and data.get("ref") is Dictionary:
		prep.drop_on(data["ref"], ref)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and prep != null:
		_unlight()
		prep.drag_ended()
