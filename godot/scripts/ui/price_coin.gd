@tool
extends Label
# set 333 (owner N1): price right edge stays put; the sibling Coin sits GAP card units left of the number's
# left edge, so 1- and 2-digit prices keep the same spacing. Live in the editor too.
const GAP := 1.5
var _last := ""

var _seen_text := ""

func _process(_d: float) -> void:
	if text == _seen_text and not is_visible_in_tree(): # set 416b: rests while the shop is hidden
		return
	_seen_text = text
	var coin := get_parent().get_node_or_null("Coin") as Control
	if coin == null:
		return
	var w: float = get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("font_size")).x
	var key := "%s|%s|%s|%s|%s" % [text, w, position, size, coin.size]
	if key == _last:
		return
	_last = key
	coin.position.x = position.x + size.x - w - GAP - coin.size.x
