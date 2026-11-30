# set 321 note 303: owner "smaller, so all 6 tribes fit" -> every tribe-row size x K (env S321TK, default 0.78):
# row height 38 -> 30, coin 28 -> 22, count 18 -> 14, name 12 -> 10, tiers 12/11 -> 10/9, margins, tray trim sc 0.139 -> 0.108,
# row gap 4 -> 3, divider 10 -> 8. Harness: S321TEAMIDS="i1HL1/i1SF2/..." = the player's board ids instead of S259IDS
# (the board holds 6 units = at most 6 tribes, then all at 1 -> 6 grey rows, no divider = the tallest real case).
# usage: python s321tribe3-patch.py <g286>   (after s321tribe2; backups prep.gd.s321tribe3, tests/s239_prep.gd.s321tribe3)
import shutil, sys
g = sys.argv[1]
def patch(p, pairs, bak):
    src = open(p, encoding='utf-8').read(); shutil.copy(p, p + bak)
    for old, new in pairs:
        assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
    open(p, 'w', encoding='utf-8', newline='\n').write(src)
patch(f'{g}/scripts/ui/prep.gd', [
('''	var ts: Array = R.RULES()["tribeSteps"]
	var lists := [on_l, off_l]''',
'''	var ts: Array = R.RULES()["tribeSteps"]
	var K := float(OS.get_environment("S321TK")) if OS.get_environment("S321TK") != "" else 0.78   # set 321 note 303: smaller rows, 6 tribes fit
	var lists := [on_l, off_l]'''),
('''			dv.custom_minimum_size = Vector2(40, 10)''', '''			dv.custom_minimum_size = Vector2(40, roundf(10 * K))'''),
('''			row.custom_minimum_size = Vector2(0, 38)
			for m in [["margin_left", 7], ["margin_right", 12], ["margin_top", 4], ["margin_bottom", 4]]:
				row.add_theme_constant_override(m[0], m[1])
			row.draw.connect(func() -> void: R43._nine(row, tray, Rect2(Vector2.ZERO, row.size), 64.0, 0.139, Color.WHITE if on else Color(0.8, 0.8, 0.8)))''',
'''			row.custom_minimum_size = Vector2(0, roundf(38 * K))
			for m in [["margin_left", 7], ["margin_right", 12], ["margin_top", 4], ["margin_bottom", 4]]:
				row.add_theme_constant_override(m[0], int(roundf(m[1] * K)))
			row.draw.connect(func() -> void: R43._nine(row, tray, Rect2(Vector2.ZERO, row.size), 64.0, 0.139 * K, Color.WHITE if on else Color(0.8, 0.8, 0.8)))'''),
('''			hb.add_theme_constant_override("separation", 6)
			row.add_child(hb)''', '''			hb.add_theme_constant_override("separation", int(roundf(6 * K)))
			row.add_child(hb)'''),
('''			coin.custom_minimum_size = Vector2(28, 28)''', '''			coin.custom_minimum_size = Vector2(28, 28) * K'''),
('''				gr.offset_left = -28.0 * 0.37; gr.offset_right = 28.0 * 0.37; gr.offset_top = -28.0 * 0.37; gr.offset_bottom = 28.0 * 0.37''',
'''				var gh := 28.0 * K * 0.37
				gr.offset_left = -gh; gr.offset_right = gh; gr.offset_top = -gh; gr.offset_bottom = gh'''),
('''			var n := _lbl(_n(counts[t]), 18, "gold-ink" if on else "ink", "display")''', '''			var n := _lbl(_n(counts[t]), int(roundf(18 * K)), "gold-ink" if on else "ink", "display")'''),
('''			n.custom_minimum_size.x = 14''', '''			n.custom_minimum_size.x = roundf(14 * K)'''),
('''				vb.add_theme_constant_override("separation", 8)''', '''				vb.add_theme_constant_override("separation", int(roundf(8 * K)))'''),
('''				var nm := _lbl(str(t), 12, "ink", "body_b")''', '''				var nm := _lbl(str(t), int(roundf(12 * K)), "ink", "body_b")'''),
('''						var ar := _lbl("›", 11, "ink", "body")''', '''						var ar := _lbl("›", int(roundf(11 * K)), "ink", "body")'''),
('''					var sl := _lbl(_n(ts[k]), 12, "ink", "body_b")''', '''					var sl := _lbl(_n(ts[k]), int(roundf(12 * K)), "ink", "body_b")'''),
('''	tribe_chips.columns = 1
	tribe_chips.add_theme_constant_override("v_separation", 4)
	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	tribe_btn.size = Vector2(maxf(want.x, 30.0), maxf(30.0, want.y))
	_tribe_left321()

func _fill_tribe_row''', '''	tribe_chips.columns = 1
	tribe_chips.add_theme_constant_override("v_separation", int(roundf(4 * K)))
	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	tribe_btn.size = Vector2(maxf(want.x, 30.0), maxf(30.0, want.y))
	_tribe_left321()

func _fill_tribe_row'''),
('''	tribe_chips.add_theme_constant_override("v_separation", 4)
	for col in tribe_chips.get_children():''', '''	tribe_chips.add_theme_constant_override("v_separation", int(roundf(4 * (float(OS.get_environment("S321TK")) if OS.get_environment("S321TK") != "" else 0.78))))
	for col in tribe_chips.get_children():'''),
], '.s321tribe3')
patch(f'{g}/tests/s239_prep.gd', [(
'''			var ids321 := Array(OS.get_environment("S259IDS").split("/"))''',
'''			var ids321 := Array((OS.get_environment("S321TEAMIDS") if OS.get_environment("S321TEAMIDS") != "" else OS.get_environment("S259IDS")).split("/"))   # set 321 note 303: own team ids''')], '.s321tribe3')
print('s321tribe3 ok')
