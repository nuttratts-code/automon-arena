# Set 196 (7a): name screen = web #nameScr (src/game/run/body.html + js/80-runend-name.js askName / nameForm submit).
# Hero (6 tribe shapes · title · tagline) + card (label · input · เริ่มเล่น · error · note). Name rule = runlog.gd rl_name (same as JS rlName).
extends ScrollContainer

signal submitted(name: String)

const TH := preload("res://scripts/ui/theme.gd")
const SKIN := preload("res://scripts/ui/pop_skin.gd")
const RL := preload("res://scripts/runlog.gd")

var input: LineEdit
var go: Button
var err: Label

func _init() -> void:
	TH.as_dark(_build) # 339zzg: dark plate in both themes

func _build() -> void:
	name = "NameScreen"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	theme = TH.build()
	z_index = SKIN.Z # over the 3D shop / bench cards (rename from the pause menu)
	var back := Control.new() # not a direct child: a scroll box lays out its own children
	back.name = "Back"
	back.top_level = true
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE # 339zzh: a top_level node gets the mouse before its parent's children = it covered every button; the page itself stops the mouse
	back.show_behind_parent = true
	SKIN.fade(back).mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back, false, Node.INTERNAL_MODE_FRONT)
	var fit := func() -> void:
		back.global_position = global_position
		back.size = size
	resized.connect(fit)
	visibility_changed.connect(func() -> void: back.visible = visible)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(center)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 20)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(col)
	col.add_child(SKIN.hero())
	# card
	var card := SKIN.PB.panel(SKIN.PB.info_parts(), Vector4(24, 20, 24, 20), 46)
	card.name = "Card"
	card.custom_minimum_size.x = 420
	var form := VBoxContainer.new()
	form.add_theme_constant_override("separation", 10)
	card.add_child(form)
	form.add_child(TH.label(TH.ui_text("name_label"), 16, "ink", "body_b"))
	input = LineEdit.new()
	input.name = "NameIn"
	input.placeholder_text = TH.ui_text("name_ph")
	input.max_length = 40
	input.custom_minimum_size.y = 46
	input.add_theme_font_size_override("font_size", 17)
	input.text_submitted.connect(func(_t: String) -> void: _submit())
	SKIN.field(input)
	form.add_child(input)
	go = Button.new()
	go.name = "NameGo"
	go.text = TH.ui_text("name_go")
	SKIN.main_btn(go)
	go.pressed.connect(_submit)
	form.add_child(go)
	err = TH.label(TH.ui_text("name_err"), TH.SIZE["hint"], "bad")
	err.visible = false
	form.add_child(err)
	var note := TH.label(TH.ui_text("name_note"), TH.SIZE["hint"], "mute")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 370
	form.add_child(note)
	col.add_child(card)

func open(current: String) -> void:
	input.text = current
	err.visible = false
	visible = true
	if is_inside_tree():
		input.grab_focus()

func _submit() -> void:
	var nm := RL.rl_name(input.text)
	if nm == "":
		err.visible = true
		return
	submitted.emit(nm)
