extends Control
# Set 339t (owner C1): one-card test scene for the 3D shop card. Open card3d_test.tscn in the editor and press F6, then move
# the mouse over the cards. Left: the card 2.6× big · middle: the card at its real shop size. Right: sliders (tilt, creature
# parallax, fire strength, lift), the phone check (effect only while the button is held) and "next card" (fire single tribe /
# fire two tribes / fire can't pay / other tribe). TEST ONLY — godot/tools/ is never exported; game values are only read.

const TH := preload("res://scripts/ui/theme.gd")
const R := preload("res://scripts/rules.gd")
const CH := preload("res://scripts/characters.gd")
const PREP := preload("res://scripts/ui/prep.gd")
const CARD3D := preload("res://scripts/ui/card3d/card3d.gd")
const CARD_SIZE := Vector2(100, 92) # about one card of the 5-slot shop row (prep.gd _fit_card, h 92)
const BIG := 2.6

var cards := [] # the two Card3D nodes
var samples := [] # [[label, char row, cant], …] — every creature of the chosen tribe (r14d)
const TRIBES := {"เพลิงเผา": "ไฟ", "เหล็กกล้า": "เหล็ก", "สายฟ้า": "สายฟ้า", "วายุ": "ลม", "ภูติ": "ภูติ", "อสูร": "อสูร"}
const FRAMES := [["ตามตัว", ""], ["ธรรมดา", "ธรรมดา"], ["ไม่ธรรมดา", "ไม่ธรรมดา"], ["หายาก", "หายาก"], ["หายากมาก", "หายากมาก"], ["ตำนาน", "ตำนาน"]]
var tribe := "สายฟ้า"
var frame := "" # "" = the creature's own rarity frame
var cant := false
var _tribe_group := ButtonGroup.new()
var _frame_group := ButtonGroup.new()
# r14e (owner A1 B1): live strength + frequency are set PER TRIBE and saved to this file (read later for the real shop)
const TRIBE_FILE := "res://tools/card3d_test/tribe_live.json"
const PER_TRIBE := {"live_strength": 1.5, "live_freq": 1.0}
var tribe_vals := {} # {tribe: {live_strength, live_freq}}
var _tribe_sliders := {} # prop → HSlider
var _loading := false
var at := 0
var info: Label

func _ready() -> void:
	TH.dark = true
	theme = TH.build()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.1, 0.13)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_load_tribe_vals()
	_samples()
	var big_holder := Control.new()
	big_holder.position = Vector2(40, 90)
	big_holder.scale = Vector2(BIG, BIG)
	big_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(big_holder)
	var small_holder := Control.new()
	small_holder.position = Vector2(370, 160)
	small_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(small_holder)
	for h in [big_holder, small_holder]:
		var c3 := CARD3D.new()
		c3.size = CARD_SIZE
		c3.tribe_consts = false # 339v: the sliders (tribe_live.json) win in the test window
		h.add_child(c3)
		cards.append(c3)
	var panel := VBoxContainer.new()
	panel.position = Vector2(480, 30)
	panel.custom_minimum_size = Vector2(350, 0)
	panel.size = Vector2(350, 0)
	panel.add_theme_constant_override("separation", 6)
	add_child(panel)
	var title := Label.new()
	title.text = "ทดสอบการ์ด 3D (339t) — ชี้เมาส์ที่การ์ด"
	panel.add_child(title)
	_slider(panel, "มุมเอียงสูงสุด (องศา)", 0.0, 25.0, 0.5, 15.0, "max_tilt_deg")
	_slider(panel, "ตัวละครนูน (px)", 0.0, 12.0, 0.5, 5.0, "parallax_px")
	_slider(panel, "พื้นหลังลึก (px)", 0.0, 12.0, 0.5, 4.0, "bg_px")
	_slider(panel, "พื้นหลังขยับ: แรง (เผ่านี้)", 0.0, 2.0, 0.05, 1.5, "live_strength")
	_slider(panel, "ความถี่ (เท่า, เผ่านี้)", 0.25, 3.0, 0.05, 1.0, "live_freq") # r14b: all tribes
	_slider(panel, "แสงเงากรอบ (%)", 0.0, 60.0, 1.0, 50.0, "shade", 0.01)
	_slider(panel, "ยกการ์ดขึ้น (%)", 0.0, 15.0, 0.5, 0.0, "lift", 0.01)
	# r14d (owner: tribe buttons + many creatures to try in the frame + the rarity frames)
	var trow := HBoxContainer.new()
	panel.add_child(trow)
	for t in TRIBES:
		var b := Button.new()
		b.text = TRIBES[t]
		_compact(b)
		b.toggle_mode = true
		b.button_group = _tribe_group
		b.button_pressed = t == tribe
		b.custom_minimum_size = Vector2(0, 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			tribe = t
			_apply_tribe_vals()
			at = 0
			_samples()
			_show())
		trow.add_child(b)
	var crow := HBoxContainer.new()
	panel.add_child(crow)
	var prev := Button.new()
	prev.text = "◀"
	prev.pressed.connect(func() -> void:
		at = (at - 1 + maxi(samples.size(), 1)) % maxi(samples.size(), 1)
		_show())
	_compact(prev)
	crow.add_child(prev)
	info = Label.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.clip_text = true
	crow.add_child(info)
	var nxt := Button.new()
	nxt.text = "▶"
	nxt.pressed.connect(func() -> void:
		at = (at + 1) % maxi(samples.size(), 1)
		_show())
	_compact(nxt)
	crow.add_child(nxt)
	var frow := HBoxContainer.new()
	panel.add_child(frow)
	for r in FRAMES:
		var b := Button.new()
		b.text = r[0]
		_compact(b)
		b.toggle_mode = true
		b.button_group = _frame_group
		b.button_pressed = r[1] == frame
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			frame = r[1]
			_show())
		frow.add_child(b)
	var krow := HBoxContainer.new()
	panel.add_child(krow)
	var touch := CheckBox.new()
	touch.text = "มือถือ: กดค้าง"
	touch.toggled.connect(func(on: bool) -> void:
		for c3 in cards:
			c3.touch_test = on)
	touch.add_theme_font_size_override("font_size", 10)
	krow.add_child(touch)
	var cant_box := CheckBox.new()
	cant_box.text = "เงินไม่พอ"
	cant_box.toggled.connect(func(on: bool) -> void:
		cant = on
		_show())
	cant_box.add_theme_font_size_override("font_size", 10)
	krow.add_child(cant_box)
	# set 339u fiend i (owner: number keys did nothing on the Thai layout → on-screen buttons): fiend smoke sample 1–8
	var srow := HBoxContainer.new()
	panel.add_child(srow)
	var sl := Label.new()
	sl.text = "ควันอสูร:"
	sl.add_theme_font_size_override("font_size", 10)
	srow.add_child(sl)
	var sgroup := ButtonGroup.new()
	var FR: GDScript = load("res://scripts/ui/card3d/fiend_rig.gd")
	for n in range(1, 11):
		var b := Button.new()
		b.text = str(n)
		_compact(b)
		b.toggle_mode = true
		b.button_group = sgroup
		b.button_pressed = n == int(FR.get("shared_mode"))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: FR.set("shared_mode", n))
		srow.add_child(b)
	# fiend k (owner: own slider for how strongly the streaks of 9/10 show)
	var grow := HBoxContainer.new()
	panel.add_child(grow)
	var gl := Label.new()
	gl.custom_minimum_size = Vector2(170, 0)
	gl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grow.add_child(gl)
	var gs := HSlider.new()
	gs.min_value = 0.2
	gs.max_value = 3.0
	gs.step = 0.05
	gs.custom_minimum_size = Vector2(110, 18)
	gs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grow.add_child(gs)
	var gupd := func(v: float) -> void:
		gl.text = "ความชัดควันอสูร (9, 10): %s" % str(v)
		FR.set("shared_gain", v)
	gs.value_changed.connect(gupd)
	gs.value = float(FR.get("shared_gain"))
	gupd.call(gs.value)
	_show.call_deferred()

func _samples() -> void:
	samples.clear()
	var base: Array = R.game()["derived"]["characters"]
	var chars: Array = CH.with_names(base, CH.hub_names())
	for c in chars:
		if c["tribe"] == tribe:
			samples.append([TRIBES[tribe] + (" 2 เผ่า" if not c["extraTribes"].is_empty() else ""), c, false])

func _show() -> void:
	if samples.is_empty():
		info.text = "ไม่พบข้อมูลตัวละคร"
		return
	at = clampi(at, 0, samples.size() - 1)
	var s: Array = samples[at]
	var c: Dictionary = (s[1] as Dictionary).duplicate()
	if frame != "":
		c["rarity"] = frame # frame test only: the card frame follows "rarity"; nothing else on the card reads it
	for c3 in cards:
		c3.fill_card(c, PREP.card_vals(s[1], 1), s[2] or cant)
	info.text = "%d/%d · %s · %s" % [at + 1, samples.size(), s[0], s[1]["name"]]

# r14d: small buttons so 6 fit on one row of the panel
static func _compact(b: Control) -> void:
	b.add_theme_font_size_override("font_size", 10)
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var sb: StyleBox = b.get_theme_stylebox(st)
		if sb != null:
			sb = sb.duplicate()
			sb.content_margin_left = 3
			sb.content_margin_right = 3
			sb.content_margin_top = 2
			sb.content_margin_bottom = 2
			b.add_theme_stylebox_override(st, sb)
	b.custom_minimum_size = Vector2(0, 22)

func _load_tribe_vals() -> void:
	var f := FileAccess.open(TRIBE_FILE, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	for t in TRIBES:
		var row := {}
		var src: Variant = (d as Dictionary).get(t) if d is Dictionary else null
		for k in PER_TRIBE:
			var v: Variant = (src as Dictionary).get(k) if src is Dictionary else null
			row[k] = clampf(float(v), 0.0, 3.0) if (v is float or v is int) else PER_TRIBE[k]
		tribe_vals[t] = row

func _save_tribe_vals() -> void:
	var f := FileAccess.open(TRIBE_FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(tribe_vals, "  ", false))

func _apply_tribe_vals() -> void: # move the per-tribe sliders to the chosen tribe's values
	_loading = true
	for k in _tribe_sliders:
		(_tribe_sliders[k] as HSlider).value = float(tribe_vals[tribe][k])
	_loading = false

func _slider(parent: Control, text: String, lo: float, hi: float, step: float, val: float, prop: String, mul := 1.0) -> void:
	# r14c (owner: buttons fell off the window after the 7th slider): label + slider on one row
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := Label.new()
	l.custom_minimum_size = Vector2(170, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = step
	sl.custom_minimum_size = Vector2(110, 18)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sl)
	var upd := func(v: float) -> void:
		l.text = "%s: %s" % [text, str(v)]
		for c3 in cards:
			c3.set(prop, v * mul)
		if PER_TRIBE.has(prop) and not _loading:
			tribe_vals[tribe][prop] = v
			_save_tribe_vals()
	sl.value_changed.connect(upd)
	if PER_TRIBE.has(prop):
		_tribe_sliders[prop] = sl
		val = float(tribe_vals[tribe][prop])
	sl.value = val
	upd.call(val)
