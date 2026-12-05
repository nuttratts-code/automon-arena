extends Control
# Set 339t (owner C1): one-card test scene for the 3D shop card. Open card3d_test.tscn in the editor and press F6, then move
# the mouse over the cards. Left: the card 2.6× big · middle: the card at its real shop size. Right: sliders (tilt, creature
# parallax, fire strength, lift), the phone check (effect only while the button is held) and "next card" (fire single tribe /
# fire two tribes / fire can't pay / other tribe). TEST ONLY — godot/tools/ is never exported; game values are only read.

const TH := preload("res://scripts/ui/theme.gd")
const R := preload("res://scripts/rules.gd")
const CH := preload("res://scripts/characters.gd")
const PREP := preload("res://scripts/ui/prep.gd")
const CARD3D := preload("res://tools/card3d_test/card3d.gd")
const CARD_SIZE := Vector2(100, 92) # about one card of the 5-slot shop row (prep.gd _fit_card, h 92)
const BIG := 2.6

var cards := [] # the two Card3D nodes
var samples := [] # [[label, char row, cant], …]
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
		h.add_child(c3)
		cards.append(c3)
	var panel := VBoxContainer.new()
	panel.position = Vector2(520, 40)
	panel.custom_minimum_size = Vector2(300, 0)
	panel.add_theme_constant_override("separation", 6)
	add_child(panel)
	var title := Label.new()
	title.text = "ทดสอบการ์ด 3D (339t) — ชี้เมาส์ที่การ์ด"
	panel.add_child(title)
	_slider(panel, "มุมเอียงสูงสุด (องศา)", 0.0, 25.0, 0.5, 15.0, "max_tilt_deg")
	_slider(panel, "ตัวละครนูน (px)", 0.0, 12.0, 0.5, 5.0, "parallax_px")
	_slider(panel, "พื้นหลังลึก (px)", 0.0, 12.0, 0.5, 4.0, "bg_px")
	_slider(panel, "ไฟขยับ (ความแรง)", 0.0, 2.0, 0.05, 1.5, "live_strength")
	_slider(panel, "ความถี่ (เท่า)", 0.25, 3.0, 0.05, 1.0, "live_freq") # r14b: all tribes
	_slider(panel, "แสงเงากรอบ (%)", 0.0, 60.0, 1.0, 50.0, "shade", 0.01)
	_slider(panel, "ยกการ์ดขึ้น (%)", 0.0, 15.0, 0.5, 0.0, "lift", 0.01)
	var touch := CheckBox.new()
	touch.text = "จำลองมือถือ: ทำงานเฉพาะตอนกดค้าง"
	touch.toggled.connect(func(on: bool) -> void:
		for c3 in cards:
			c3.touch_test = on)
	panel.add_child(touch)
	var nxt := Button.new()
	nxt.text = "การ์ดถัดไป"
	nxt.pressed.connect(func() -> void:
		at = (at + 1) % maxi(samples.size(), 1)
		_show())
	panel.add_child(nxt)
	info = Label.new()
	panel.add_child(info)
	_show.call_deferred()

func _samples() -> void:
	var base: Array = R.game()["derived"]["characters"]
	var chars: Array = CH.with_names(base, CH.hub_names())
	var mono: Variant = null
	var dual: Variant = null
	var other: Variant = null
	var steel: Variant = null
	var bolt: Variant = null
	for c in chars:
		if c["tribe"] == "สายฟ้า" and c["extraTribes"].is_empty() and bolt == null:
			bolt = c # r14: bolt rig
		var fire: bool = c["tribe"] == "เพลิงเผา"
		if fire and c["extraTribes"].is_empty() and mono == null:
			mono = c
		elif fire and not c["extraTribes"].is_empty() and dual == null:
			dual = c
		elif c["tribe"] == "เหล็กกล้า" and c["extraTribes"].is_empty() and steel == null:
			steel = c # r11: steel gears
		elif not fire and not c["tribe"] in ["เหล็กกล้า", "สายฟ้า"] and other == null:
			other = c
	if bolt != null:
		samples.append(["สายฟ้า เผ่าเดียว (แสงไหลตามสาย)", bolt, false])
	if steel != null:
		samples.append(["เหล็ก เผ่าเดียว (หินแร่)", steel, false])
	if mono != null:
		samples.append(["ไฟ เผ่าเดียว", mono, false])
	if dual != null:
		samples.append(["ไฟ 2 เผ่า", dual, false])
	if mono != null:
		samples.append(["ไฟ เงินไม่พอ (ราคาแดง)", mono, true])
	if other != null:
		samples.append(["เผ่าอื่น (ยังไม่มีพื้นหลังเคลื่อนไหว)", other, false])

func _show() -> void:
	if samples.is_empty():
		info.text = "ไม่พบข้อมูลตัวละคร"
		return
	var s: Array = samples[at]
	for c3 in cards:
		c3.fill_card(s[1], PREP.card_vals(s[1], 1), s[2])
	info.text = "%d/%d · %s · %s" % [at + 1, samples.size(), s[0], s[1]["name"]]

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
	sl.value_changed.connect(upd)
	sl.value = val
	upd.call(val)
