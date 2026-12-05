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
@export var max_slots := 5        # game rule shop.bench (prep.gd sets it; 6 = ค่าเสนอ, needs balance-import)
@export var count_fmt := "ม้านั่ง {n}/{m}"

func cards() -> Array[Control]:
	var out: Array[Control] = []
	for c in get_children():
		if c is Control and c.visible and (c.name.begins_with("b_") or c.name.begins_with("n_")):
			out.append(c)
	return out

func _process(_d: float) -> void:
	var info := get_node_or_null(info_path) as Control
	var fight := get_node_or_null(fight_path) as Control
	if info == null or fight == null:
		return
	var inv := get_global_transform().affine_inverse()
	var lo: float = (inv * info.get_global_rect().end).x + gap
	var hi: float = (inv * fight.get_global_rect().position).x - gap
	var list := cards()
	var n := list.size()
	var cw := box.x * card_scale
	var ch := box.y * card_scale
	var hcx := (lo + hi) / 2.0
	var room := hi - lo
	if center_on_screen:   # middle of the hand = middle of the screen; width fits the nearer side
		hcx = size.x / 2.0
		room = 2.0 * minf(hcx - lo, hi - hcx)
	var step := pitch
	if n > 1 and (n - 1) * pitch + cw > room:
		step = (room - cw) / (n - 1)
	var c := (n - 1) / 2.0
	var base := size.y - text_h - ch
	var m := get_global_mouse_position()
	var top_i := -1
	for i in n:
		var p := Vector2(hcx + (i - c) * step - cw / 2.0, base - curve * (c * c - (i - c) * (i - c)))
		if not list[i].position.is_equal_approx(p):
			list[i].position = p
		if not list[i].size.is_equal_approx(box):
			list[i].size = box
		if not list[i].scale.is_equal_approx(Vector2(card_scale, card_scale)):
			list[i].scale = Vector2(card_scale, card_scale)
		if not Engine.is_editor_hint() and list[i].get_global_rect().has_point(m):
			top_i = i   # later cards draw on top → the last hit is the one the player sees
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
	var cnt := get_node_or_null("BenchCount") as Label
	if cnt:
		var t := count_fmt.format({"n": n, "m": max_slots})
		if cnt.text != t:
			cnt.text = t
		var cp := Vector2(hcx - cnt.size.x / 2.0, minf(size.y - text_h / 2.0 - cnt.size.y / 2.0, size.y - cnt.size.y)) # centred in the strip, kept inside the screen
		if not cnt.position.is_equal_approx(cp):
			cnt.position = cp
