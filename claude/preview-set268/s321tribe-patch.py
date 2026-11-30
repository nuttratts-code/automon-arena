# set 321 note 301: owner picks after the lock fix — A1 lock label stays "ล็อก" (ink) in both states (only the padlock
# changes) · B1 info box = socket A (S321INFO default a, already) · C2 tribe row = one column down the screen's left edge,
# from under the shop plate's odds line toward the info box (was the field's top-left = on the reroll button).
# Each chip: count to the RIGHT of the ring (count below = 6 tribes overflow on the phone).
# env S321TRIBE: left (default) = C2 column · 0 = old place (set 212 row / _fit_bench).
# usage: python s321tribe-patch.py <g286>   (after s321lockfix; backup prep.gd.s321tribe)
import shutil, sys
g = sys.argv[1]
def patch(p, pairs, bak):
    src = open(p, encoding='utf-8').read(); shutil.copy(p, p + bak)
    for old, new in pairs:
        assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
    open(p, 'w', encoding='utf-8', newline='\n').write(src)
patch(f'{g}/scripts/ui/prep.gd', [(
'''		var lt := _lbl("ล็อกอยู่" if on else "ล็อก", 15, "gold-ink" if on else "ink", "display")''',
'''		var lt := _lbl("ล็อก", 15, "ink", "display")   # set 321 A1: label unchanged, only the padlock shows the state'''), (
'''	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	tribe_btn.size = Vector2(maxf(want.x, 30.0), maxf(30.0, want.y))
	if tribe_btn.anchor_left == 1.0: # short window: keep the grid glued to the right edge
		tribe_btn.offset_left = -tribe_btn.size.x
		tribe_btn.offset_right = 0.0
''',
'''	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	tribe_btn.size = Vector2(maxf(want.x, 30.0), maxf(30.0, want.y))
	if tribe_btn.anchor_left == 1.0: # short window: keep the grid glued to the right edge
		tribe_btn.offset_left = -tribe_btn.size.x
		tribe_btn.offset_right = 0.0
	_tribe_left321()

func _tribe_left321() -> void:   # set 321 C2: one column down the screen's left edge, under the shop plate's odds line
	if OS.get_environment("S321TRIBE") == "0" or tribe_btn == null or odds_btn == null or not tribe_btn.is_inside_tree():
		return
	tribe_chips.columns = 1
	tribe_chips.add_theme_constant_override("v_separation", 4)
	for col in tribe_chips.get_children():   # count beside the chip (below it, 6 tribes would run under the info box on a phone)
		if col is VBoxContainer:   # a VBox can't change orientation -> move its parts into an HBox
			var hb := HBoxContainer.new()
			hb.name = col.name + "H"
			hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hb.add_theme_constant_override("separation", 5)
			for part in col.get_children():
				col.remove_child(part)
				hb.add_child(part)
				if part is Label:
					(part as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
					(part as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tribe_chips.add_child(hb)
			tribe_chips.move_child(hb, col.get_index())
			tribe_chips.remove_child(col)
			col.queue_free()
	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	tribe_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	tribe_btn.size = Vector2(maxf(want.x, 30.0), maxf(30.0, want.y))
	tribe_btn.global_position = Vector2(14.0, odds_btn.get_global_rect().end.y + 14.0)
'''), (
'''		tribe_btn.offset_bottom = tribe_btn.offset_top + maxf(30.0, tribe_chips.get_combined_minimum_size().y)
''',
'''		tribe_btn.offset_bottom = tribe_btn.offset_top + maxf(30.0, tribe_chips.get_combined_minimum_size().y)
	_tribe_left321()
''')], '.s321tribe')
print('s321tribe ok')
