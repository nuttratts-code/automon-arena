# set 339zo port into r38port (one run; every old string must exist exactly n times)
import json, re
R = 'D:/GitHub/automon-scratch/r38port/godot/'
def ed(f, *reps):
    s = open(R + f, encoding='utf8', newline='').read()
    for r in reps:
        a, b, n = r if len(r) == 3 else (*r, 1)
        assert s.count(a) == n, (f, s.count(a), a[:90])
        s = s.replace(a, b)
    open(R + f, 'w', encoding='utf8', newline='').write(s)

ed('scripts/ui/theme.gd', ('static func font(key: String) -> Font:\n', '''# set 339zo (owner A1): popups stand on dark plates in both themes → their content is built in the dark-theme colours
static func as_dark(fn: Callable) -> Variant:
	var was := dark
	dark = true
	var r: Variant = fn.call()
	dark = was
	return r

static func font(key: String) -> Font:
'''))

ed('scripts/ui/nine_frame.gd',
   ('@export var disabled_tint :=', '''@export var pressed_gain := 1.0: ## < 1 darkens while the parent button is held down (popup buttons 0.9)
	set(v):
		pressed_gain = v
		queue_redraw()
@export var toggle_off := 1.0: ## < 1 darkens a toggle button that is not picked (popup tabs 0.55)
	set(v):
		toggle_off = v
		queue_redraw()
@export var disabled_tint :='''),
   ('		_btn.button_up.connect(queue_redraw)\n', '''		_btn.button_up.connect(queue_redraw)
		_btn.draw.connect(queue_redraw) # the button redraws when `disabled` / the picked tab changes → the frame follows (sample s339r A1)
'''),
   ('		_btn.button_up.disconnect(queue_redraw)\n', '''		_btn.button_up.disconnect(queue_redraw)
		if _btn.draw.is_connected(queue_redraw):
			_btn.draw.disconnect(queue_redraw)
'''),
   ('''			c *= disabled_tint
		elif _btn.is_hovered() and hover_gain != 1.0:
			c = Color(c.r * hover_gain, c.g * hover_gain, c.b * hover_gain, c.a)
''', '''			c *= disabled_tint
		else:
			var g := 1.0
			if _btn.toggle_mode and not _btn.button_pressed:
				g *= toggle_off
			if _btn.is_pressed() and not _btn.toggle_mode:
				g *= pressed_gain
			elif _btn.is_hovered():
				g *= hover_gain
			if g != 1.0:
				c = Color(c.r * g, c.g * g, c.b * g, c.a)
'''))

ed('scripts/ui/pop.gd',
   ('const TH := preload("res://scripts/ui/theme.gd")\n', 'const TH := preload("res://scripts/ui/theme.gd")\nconst SKIN := preload("res://scripts/ui/pop_skin.gd")\n'),
   ('var _panel: PanelContainer\n', 'var _panel: PanelContainer\nvar _frame: Control # set 339zo: painted plate (pop_skin.gd)\n'),
   ('	mouse_filter = Control.MOUSE_FILTER_STOP\n', '	mouse_filter = Control.MOUSE_FILTER_STOP\n	z_index = SKIN.Z # set 339zo: the 3D shop / bench cards (z 1–2) stayed bright over the dim layer\n	theme = TH.as_dark(TH.build) # dark plate in both themes (owner A1)\n'),
   ('''	var st := TH.box(TH.c("panel"), TH.c("line"), 14, 1, 14, 12)
	st.shadow_color = Color(0, 0, 0, 0.35)
	st.shadow_size = 16
	_panel.add_theme_stylebox_override("panel", st)
''', ''),
   ('	_scroll.add_child(_body)\n', '	_scroll.add_child(_body)\n	_frame = SKIN.frame(_panel, 14.0, 12.0)\n'),
   ('	wide = is_wide\n', '	wide = is_wide\n	_frame.texture = SKIN.POP_780 if wide else SKIN.POP_560\n'),
   ('	_body.add_child(acts)\n', '	_body.add_child(acts)\n	SKIN.buttons(_body)\n'))

ed('scripts/ui/shop_card.gd', ('static func mirror_of(id: String) -> bool:\n', '''# set 339zo (owner C1): the tribe icon of the cards, for every other place that names a tribe. h units high, cut to its ink;
# tight = as wide as the ink (rows that start at the text edge), else a square slot
static var _glyph := {}
static func tribe_icon(tribe: String, h: float, tight: bool = false) -> TextureRect:
	var k: String = TRIBE_FILE.get(tribe, "steel")
	if not _glyph.has(k):
		var src := tex("res://data/ui_shop/glyphol_%s.png" % k)
		var im := src.get_image() if src != null else null
		if im != null and im.is_compressed():
			im.decompress()
		var at := AtlasTexture.new()
		at.atlas = src
		if im != null and im.get_used_rect().has_area():
			at.region = Rect2(im.get_used_rect())
		_glyph[k] = at
	var t: AtlasTexture = _glyph[k]
	var g := TextureRect.new()
	g.name = "TribeIcon"
	g.texture = t
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.custom_minimum_size = Vector2(roundf(h * t.region.size.x / t.region.size.y) if tight and t.region.has_area() else h, h)
	return g

static func mirror_of(id: String) -> bool:
'''))

ed('scripts/ui/unit_view.gd', ('''			var b := SHAPE.make(sp[0], sp[1], maxf(10.0, px * 0.3))
			b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			b.offset_left = -b.custom_minimum_size.x
			b.offset_top = -b.custom_minimum_size.y
			b.offset_right = 0
			b.offset_bottom = 0
''', '''			var h := maxf(14.0, px * 0.375) # set 339zo C1: card icon, top left as on the shop card (bottom right lies under the stars)
			var b := SC.tribe_icon(str(c.get("tribe")), h)
			b.position = Vector2(1, 1)
			b.size = Vector2(h, h)
'''))

for f, px in (('scripts/ui/name_screen.gd', 32), ('scripts/ui/resume.gd', 28)):
    ed(f, ('const SHAPE := preload("res://scripts/ui/shape.gd")\n', 'const SC := preload("res://scripts/ui/shop_card.gd")\n'),
       (f'shapes.add_child(SHAPE.make(TH.TRIBE_SHAPE[t][0], TH.TRIBE_SHAPE[t][1], {px}))', f'shapes.add_child(SC.tribe_icon(t, {px}))'))

ed('scripts/ui/rune_offer.gd',
   ('const SHAPE := preload("res://scripts/ui/shape.gd")\n', 'const SC := preload("res://scripts/ui/shop_card.gd")\nconst SKIN := preload("res://scripts/ui/pop_skin.gd")\n'),
   ('	mouse_filter = Control.MOUSE_FILTER_STOP\n', '	mouse_filter = Control.MOUSE_FILTER_STOP\n	z_index = SKIN.Z # set 339zo: over the 3D shop / bench cards\n	theme = TH.as_dark(TH.build) # dark plate in both themes (owner A1)\n'),
   ('''	var st := TH.box(TH.c("panel"), TH.c("gold"), 14, 3, 14, 14)
	st.shadow_color = Color(0, 0, 0, 0.35)
	st.shadow_size = 16
	_panel.add_theme_stylebox_override("panel", st)
''', ''),
   ('	scroll.add_child(_body)\n', '	scroll.add_child(_body)\n	SKIN.frame(_panel, 14.0, 14.0)\n'),
   ('func show_offer(st: Dictionary, cm: Dictionary) -> void:\n', 'func show_offer(st: Dictionary, cm: Dictionary) -> void:\n	TH.as_dark(func() -> void: _show_offer(st, cm))\n\nfunc _show_offer(st: Dictionary, cm: Dictionary) -> void:\n'),
   ('	acts.add_child(sk)\n	_body.add_child(acts)\n', '	acts.add_child(sk)\n	_body.add_child(acts)\n	SKIN.buttons(_body)\n'),
   ('''		var sp: Array = TH.TRIBE_SHAPE.get(t, ["square", "mute"])
		var shp := SHAPE.make(sp[0], sp[1], 20)
''', '		var shp := SC.tribe_icon(str(t), 20)\n'))

ed('scripts/ui/popups.gd',
   ('const SHAPE := preload("res://scripts/ui/shape.gd")\n', 'const SC := preload("res://scripts/ui/shop_card.gd")\nconst CARD := preload("res://scenes/shop_card.tscn")\n'),
   ('func refresh() -> void:\n', 'func refresh() -> void:\n	TH.as_dark(_refresh) # set 339zo A1: dark plate in both themes\n\nfunc _refresh() -> void:\n'),
   ('''	var sp: Array = TH.TRIBE_SHAPE.get(t, ["square", "mute"])
	var s := SHAPE.make(sp[0], sp[1], px)
''', '	var s := SC.tribe_icon(t, px, tight)\n'),
   ('func _tribe_ico(t: String, px: float = 20.0) -> Control:', 'func _tribe_ico(t: String, px: float = 20.0, tight: bool = false) -> Control:'),
   ('''			var nm := TH.label("%s%s %s" % [r["name"], " ×%s" % _n(e[1]) if e[1] > 1.0 else "", _rar_th(str(r["rarity"]))], 14, "ink", "body_b")
			nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(nm)
''', '''			var nl := HBoxContainer.new() # set 402 spot 4 A1: the rarity word in its own colour, as on the rune card
			nl.name = "RuneName"
			nl.add_theme_constant_override("separation", 0)
			nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			nl.add_child(TH.label("%s%s " % [r["name"], " ×%s" % _n(e[1]) if e[1] > 1.0 else ""], 14, "ink", "body_b"))
			nl.add_child(TH.label(_rar_th(str(r["rarity"])), 14, _rar_tok(str(r["rarity"])), "body_b"))
			for x in nl.get_children():
				(x as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(nl)
'''),
   ('13, "r-legend" if r["rarity"] == "legend" else "r-rare" if r["rarity"] == "rare" else "mute", "body_b"))', '13, _rar_tok(str(r["rarity"])), "body_b"))'),
   ('func scope_label(r: Dictionary) -> String:\n', '''static func _rar_tok(r: String) -> String:
	return "r-legend" if r == "legend" else "r-rare" if r == "rare" else "mute"

func scope_label(r: Dictionary) -> String:
'''),
   ('		tribes.append([_tribe_ico(t, 22), t])\n', '		tribes.append([_tribe_ico(t, 22, true), t])\n'),
   ('''	var rars := []
	for r in UV.RING:
''', '''	var rars := HFlowContainer.new() # set 402 spot 5 A1: the real shop card per rarity (frame = rarity), rarity name under it
	rars.name = "LegendRarity"
	rars.add_theme_constant_override("h_separation", 10) # 5 cards × 98 + 4 × 10 = 530 of the popup's 532
	rars.add_theme_constant_override("v_separation", 6)
	for r in SC.RAR_FILE:
'''),
   ('		rars.append([UV.make(c, 1, 40), r])\n', '''		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 1)
		var cd := CARD.instantiate() as Control
		cd.custom_minimum_size = Vector2(98, 84) # the card's own size: frame 92 × 80
		cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(cd)
		cd.call("fill", c, {}, false, false, false)
		for h in ["Coin", "Price", "Name", "Chips"]:
			(cd.get_node("Card/" + h) as CanvasItem).visible = false
		var mc := MarginContainer.new() # the name starts at the frame's left edge, not at the card box
		mc.add_theme_constant_override("margin_left", 5)
		mc.add_child(TH.label(r, 13, "ink"))
		vb.add_child(mc)
		rars.add_child(vb)
	var rm := MarginContainer.new() # first frame's left edge = the text's left edge (the card box keeps 4 units around its frame)
	rm.add_theme_constant_override("margin_left", -4)
	rm.add_child(rars)
'''),
   ('''		_hint(TH.ui_text("lg_tribe")), grid.call("LegendTribes", tribes),
		_hint(TH.ui_text("lg_rar")), grid.call("LegendRarity", rars),
		_hint(TH.ui_text("lg_star")),
		_hint(TH.ui_text("lg_merge",''', '''		_hint(TH.ui_text("g_lg_tribe")), grid.call("LegendTribes", tribes),
		_hint(TH.ui_text("g_lg_rar")), rm,
		_hint(TH.ui_text("g_lg_star")),
		_hint(TH.ui_text("g_lg_merge",'''),
   ('# ---------- symbols (web POPS.legend): tribe shapes · rarity rings (a real character per rarity) · stars', '# ---------- symbols (web POPS.legend; set 402 spot 5): card tribe icons · rarity = card frames (a real card per rarity) · stars'))

ed('data/ui_th.json',
   ('"lg_tribe": "รูปทรง (มุมซ้ายบนของรูป) = เผ่า"', '"g_lg_tribe": "ไอคอนมุมซ้ายบนของการ์ด = เผ่า"'),
   ('"lg_rar": "ขอบรอบรูป = ความหายาก"', '"g_lg_rar": "สีกรอบการ์ด = ความหายาก"'),
   ('"lg_star": "ดาวใต้รูป = เลเวล (★ เลเวล 1 · ★★ เลเวล 2 · ★★★ เลเวล 3)"', '"g_lg_star": "ดาว = เลเวล (ไม่มีดาว = เลเวล 1 · ★★ เลเวล 2 · ★★★ เลเวล 3)"'),
   ('"lg_merge": "ซื้อตัวชนิดเดียวกัน {n} ตัว = รวมร่างเป็นเลเวลถัดไปอัตโนมัติ"', '"g_lg_merge": "ลากตัวชนิดเดียวกัน เลเวลเท่ากัน มาทับกัน (มีครบ {n} ตัว) = รวมร่างเป็นเลเวลถัดไป"'))
json.load(open(R + 'data/ui_th.json', encoding='utf8'))

# spot 3: same hue, darker, until the contrast on the plate (28,40,49) is 4.5 (set 402 s402e-3/mk.py)
lin = lambda v: v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4
lum = lambda c: sum(a * lin(b) for a, b in zip((.2126, .7152, .0722), c))
BG = lum([v / 255 for v in (28, 40, 49)])
def dim(c, t):
    k = 1.0
    while (lum([v * k for v in c]) + .05) / (BG + .05) > t: k -= .005
    return [round(v * k, 4) for v in c]
f = 'data/ui_shop/shop_theme.tres'
s = open(R + f, encoding='utf8', newline='').read()
zero = ''
for n in ('Epic', 'Legend', 'Mute', 'Rare', 'Unc'):
    c = [float(x) for x in re.search(rf'Odds{n}/colors/font_color = Color\(([^)]*)\)', s)[1].split(',')[:3]]
    zero += 'Odds%s0/base_type = &"Odds%s"\nOdds%s0/colors/font_color = Color(%s, %s, %s, 1)\n' % (n, n, n, *dim(c, 4.5))
nx = dim([.93, .88, .76], 5.5)
print(zero, 'next', [round(v * 255) for v in nx])
nl = '\r\n' if '\r\n' in s else '\n'
a = 'ShopNext/colors/font_color = Color(0.93, 0.88, 0.76, 1)'
assert s.count(a) == 1 and s.count('ShopNext/base_type') == 1
s = s.replace(a, 'ShopNext/colors/font_color = Color(%s, %s, %s, 1)' % tuple(nx))
s = s.replace('ShopNext/base_type', zero.replace('\n', nl) + 'ShopNext/base_type')
open(R + f, 'w', encoding='utf8', newline='').write(s)

ed('scripts/ui/prep.gd', ('		l.theme_type_variation = StringName(ODDS_VAR.get(tok, "OddsMute"))\n', '''		var none := float(odds[r]) <= 0.0 # set 402 spot 3 A1: 0 % is quiet (darker number + gem), back to full colour above 0
		l.theme_type_variation = StringName(ODDS_VAR.get(tok, "OddsMute") + ("0" if none else ""))
		(it.get_node("Gem") as TextureRect).self_modulate = Color(0.5, 0.5, 0.5) if none else Color.WHITE
'''))
