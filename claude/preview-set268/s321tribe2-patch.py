# set 321 note 302: tribe column rows (owner, layout idea from another game's trait list — picture NOT stored, our own look):
# no new GPT art — each tribe = its own bench-tray frame (bench_tray.png 9-slice, m 64, sc 0.139 = bench tray trim size) (A1)
# with the card's tribe coin (badge_coin_<tribe>.png) · collapsed = coin + count; tap the column = expand every row to
# coin + count + tribe name + tiers on ONE line (2 › 4 › 6, reached tier gold, next tier white, rest grey); tap again = collapse (B)
# · reached tribes on top, a gold divider, not-reached tribes below with a grey coin (C1).
# Sample: the tap toggles instead of opening the tribe popup (set 212) while S321TRIBE != 0 — popup kept / dropped = owner, at ทำจริง.
# env S321TRIBEX=1 starts expanded (shots). usage: python s321tribe2-patch.py <g286>   (after s321tribe; backup prep.gd.s321tribe2)
import shutil, sys
g = sys.argv[1]
def patch(p, pairs, bak):
    src = open(p, encoding='utf-8').read(); shutil.copy(p, p + bak)
    for old, new in pairs:
        assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
    open(p, 'w', encoding='utf-8', newline='\n').write(src)
patch(f'{g}/scripts/ui/prep.gd', [(
'''	tribe_btn.pressed.connect(func() -> void: open_tribes.emit())''',
'''	tribe_btn.pressed.connect(func() -> void:
		if OS.get_environment("S321TRIBE") != "0":   # set 321 B: tap = expand / collapse the tribe column (sample)
			_tx321 = not _tx321
			render()
		else:
			open_tribes.emit())'''), (
'''func _fill_tribe_row(counts: Dictionary, steps: Dictionary, have: Array) -> void:
	for ch in tribe_chips.get_children():
		tribe_chips.remove_child(ch)
		ch.queue_free()
	tribe_btn.visible = not have.is_empty()
''',
'''var _tx321 := OS.get_environment("S321TRIBEX") == "1"   # set 321 B: tribe column expanded (name + tiers)
static var _grey321: Shader

func _rows321(counts: Dictionary, steps: Dictionary, have: Array) -> void:   # set 321: bench-tray rows, coin + count (+ name + tiers)
	var R43 := load("res://scripts/ui/r43.gd") as GDScript
	var tray: Texture2D = R43._tex("bench_tray")
	var on_l := have.filter(func(t): return float(steps.get(t, 0)) > 0.0)
	var off_l := have.filter(func(t): return float(steps.get(t, 0)) <= 0.0)
	if _grey321 == null:
		_grey321 = Shader.new()
		_grey321.code = "shader_type canvas_item; void fragment(){ vec4 c = texture(TEXTURE, UV); float g = dot(c.rgb, vec3(0.3, 0.59, 0.11)); COLOR = vec4(vec3(g * 0.75), c.a); }"
	var ts: Array = R.RULES()["tribeSteps"]
	var lists := [on_l, off_l]
	for li in 2:
		if li == 1 and not on_l.is_empty() and not off_l.is_empty():   # gold divider between reached / not reached
			var dv := Control.new()
			dv.custom_minimum_size = Vector2(40, 10)
			dv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dv.draw.connect(func() -> void:
				var y := dv.size.y * 0.5
				var gc := Color(Color("#c9a45c"), 0.85)
				dv.draw_line(Vector2(4, y), Vector2(dv.size.x - 4, y), Color(gc, 0.5), 1.0)
				dv.draw_colored_polygon(PackedVector2Array([Vector2(18, y - 4), Vector2(22, y), Vector2(18, y + 4), Vector2(14, y)]), gc))
			tribe_chips.add_child(dv)
		for t in lists[li]:
			var on := li == 0
			var row := MarginContainer.new()
			row.name = "R_" + str(t)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.custom_minimum_size = Vector2(0, 38)
			for m in [["margin_left", 7], ["margin_right", 12], ["margin_top", 4], ["margin_bottom", 4]]:
				row.add_theme_constant_override(m[0], m[1])
			row.draw.connect(func() -> void: R43._nine(row, tray, Rect2(Vector2.ZERO, row.size), 64.0, 0.139, Color.WHITE if on else Color(0.8, 0.8, 0.8)))
			var hb := HBoxContainer.new()
			hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hb.add_theme_constant_override("separation", 6)
			row.add_child(hb)
			var coin := TextureRect.new()
			coin.texture = R43._tex("badge_coin_" + str((load("res://scripts/ui/badge299.gd") as GDScript).FILE.get(t, "steel")))
			coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			coin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			coin.custom_minimum_size = Vector2(28, 28)
			coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not on:
				var mt := ShaderMaterial.new()
				mt.shader = _grey321
				coin.material = mt
			var gl: Texture2D = (load("res://scripts/ui/badge299.gd") as GDScript).glyph(str(t))   # owner glyph on the coin, 74 % (= card badge)
			if gl != null:
				var gr := TextureRect.new()
				gr.texture = gl
				gr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				gr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				gr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				gr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				gr.self_modulate = Color(0.98, 0.965, 0.945) if on else Color(0.72, 0.72, 0.74)
				coin.add_child(gr)
				gr.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				gr.offset_left = -28.0 * 0.37; gr.offset_right = 28.0 * 0.37; gr.offset_top = -28.0 * 0.37; gr.offset_bottom = 28.0 * 0.37
			hb.add_child(coin)
			var n := _lbl(_n(counts[t]), 18, "gold-ink" if on else "ink", "display")
			n.name = "Count"
			n.custom_minimum_size.x = 14
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if not on: n.add_theme_color_override("font_color", Color(0.78, 0.78, 0.8))
			hb.add_child(n)
			if _tx321:
				var vb := HBoxContainer.new()   # one line: name then tiers (two lines = 6 rows run under the info box on a phone)
				vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				vb.add_theme_constant_override("separation", 8)
				vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				var nm := _lbl(str(t), 12, "ink", "body_b")
				if not on: nm.add_theme_color_override("font_color", Color(0.78, 0.78, 0.8))
				vb.add_child(nm)
				var sr := HBoxContainer.new()
				sr.add_theme_constant_override("separation", 3)
				sr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var reached := float(steps.get(t, 0))   # T.tribe_steps = the tier VALUE reached (2/4/6), 0 = none
				var nxt := next_step(float(counts[t]))
				for k in ts.size():
					if k > 0:
						var ar := _lbl("›", 11, "ink", "body")
						ar.add_theme_color_override("font_color", Color(0.55, 0.55, 0.6))
						sr.add_child(ar)
					var sl := _lbl(_n(ts[k]), 12, "ink", "body_b")
					var kc := Color(0.55, 0.55, 0.6)
					if float(ts[k]) == reached: kc = STEP_ON
					elif float(ts[k]) == nxt and nxt > reached: kc = Color(0.95, 0.95, 0.95)
					sl.add_theme_color_override("font_color", kc)
					sr.add_child(sl)
				vb.add_child(sr)
				hb.add_child(vb)
			tribe_chips.add_child(row)
	tribe_chips.columns = 1
	tribe_chips.add_theme_constant_override("v_separation", 4)
	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	tribe_btn.size = Vector2(maxf(want.x, 30.0), maxf(30.0, want.y))
	_tribe_left321()

func _fill_tribe_row(counts: Dictionary, steps: Dictionary, have: Array) -> void:
	for ch in tribe_chips.get_children():
		tribe_chips.remove_child(ch)
		ch.queue_free()
	tribe_btn.visible = not have.is_empty()
	if OS.get_environment("S321TRIBE") != "0":
		_rows321(counts, steps, have)
		return
''')], '.s321tribe2')
print('s321tribe2 ok')
