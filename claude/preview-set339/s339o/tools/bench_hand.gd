@tool
extends Control
# set 339o A1 (owner): bench card hand lays itself out BETWEEN the round text (E4) and the Fight button,
# centred, `gap` on each side, every screen width / text length. Round 15 look: curve 3.5, shop pitch, 5+ cards
# squeeze (overlap). Visible b_N children = cards on the bench (hide one in the editor to test 1..6).
# Numbers are scene units (1 unit = 1061/480 px at 1920x1061; r15 px value in the comment).
@export var info_path: NodePath = ^"../p6_info_fight/Layout/Tray/Info/Row/ChipHearts/Value"
@export var fight_path: NodePath = ^"../p6_info_fight/Layout/Tray/Fight"
@export var gap := 10.86          # 24 px
@export var pitch := 102.7        # 227 px (shop pitch)
@export var curve := 0.0          # 339o r3 (owner): flat, all cards at the end-card level (r15 was 1.583 = 3.5 px)
@export var center_on_screen := true
@export var card_scale := 0.926   # r15 card 219 px (shop box 107 units)
@export var box := Vector2(107, 91.9)
@export var text_h := 18.1        # 40 px under the cards for "ม้านั่ง n/6"
@export var max_slots := 6

func _process(_d: float) -> void:
	var info := get_node_or_null(info_path) as Control
	var fight := get_node_or_null(fight_path) as Control
	if info == null or fight == null:
		return
	var inv := get_global_transform().affine_inverse()
	var lo: float = (inv * info.get_global_rect().end).x + gap
	var hi: float = (inv * fight.get_global_rect().position).x - gap
	var cards: Array[Control] = []
	for c in get_children():
		if c is Control and c.name.begins_with("b_") and c.visible:
			cards.append(c)
	var n := cards.size()
	var cw := box.x * card_scale
	var ch := box.y * card_scale
	var hcx := (lo + hi) / 2.0
	var room := hi - lo
	if center_on_screen:   # 339o r3 (owner): middle of the hand = middle of the screen; width fits the nearer side
		hcx = size.x / 2.0
		room = 2.0 * minf(hcx - lo, hi - hcx)
	var step := pitch
	if n > 1 and (n - 1) * pitch + cw > room:
		step = (room - cw) / (n - 1)
	var c := (n - 1) / 2.0
	var base := size.y - text_h - ch
	for i in n:
		var p := Vector2(hcx + (i - c) * step - cw / 2.0, base - curve * (c * c - (i - c) * (i - c)))
		if not cards[i].position.is_equal_approx(p):
			cards[i].position = p
		if not cards[i].scale.is_equal_approx(Vector2(card_scale, card_scale)):
			cards[i].scale = Vector2(card_scale, card_scale)
	var cnt := get_node_or_null("BenchCount") as Label
	if cnt:
		var t := "ม้านั่ง %d/%d" % [n, max_slots]
		if cnt.text != t:
			cnt.text = t
		var cp := Vector2(hcx - cnt.size.x / 2.0, size.y - text_h)
		if not cnt.position.is_equal_approx(cp):
			cnt.position = cp
