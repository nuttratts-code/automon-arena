# Set 197 (plan-set196 7b): the prep / shop screen = web #app (non-fighting): top bar · message line · board 3×2 · bench · shop dock.
# Every change goes through app.gd (journal + core call + save); this file only draws P and turns drags / taps into those calls.
# User picks (set 197): A1 drag only (+ tap = card) · B1 drag an own unit onto the shop dock = sell · C1 one message line under the top bar.
extends Control

const TH := preload("res://scripts/ui/theme.gd")
const SH := preload("res://scripts/shop.gd")
const BT := preload("res://scripts/botteams.gd")
const RR := preload("res://scripts/runrunes.gd")
const T := preload("res://scripts/team.gd")
const R := preload("res://scripts/rules.gd")
const UV := preload("res://scripts/ui/unit_view.gd")
const SHAPE := preload("res://scripts/ui/shape.gd")
const Cell := preload("res://scripts/ui/slot_cell.gd")
const Card := preload("res://scripts/ui/unit_card.gd")
const ARENA := preload("res://scripts/ui/arena.gd")
const ST3D := preload("res://scripts/ui/stage3d.gd")
const SHOP_CARD_GD := preload("res://scripts/ui/shop_card.gd") # set 339h: make_chip / chip_list for the board unit chips
const SHOP3D := preload("res://scripts/ui/shop_card3d.gd") # set 339v: 3D hover card on the pointed / held shop card only (owner C1)
const SHOP_CARD := preload("res://scenes/shop_card.tscn") # set 323: shop card (frames, picture, coins, pills) — layout lives in the scene
const SOCKET := preload("res://scenes/bench_socket.tscn") # set 323: bench socket
const TRIBE_ROW := preload("res://scenes/tribe_row.tscn") # set 323: one row of the tribe column
const TRIBE_DIV := preload("res://scenes/tribe_divider.tscn") # set 323: line between reached / not reached tribes
const ODDS_ITEM := preload("res://scenes/odds_item.tscn") # set 323: gem + % of one rarity on the Lv tag

signal fight
signal open_runes
signal open_tribe(t: String) # set 339f (owner C1): tap a row of the OPEN tribe column = that tribe's popup
signal clear_highlight
signal open_diff
signal open_replays
signal open_legend # 7e: ? = symbols (web #legendBtn)
signal menu_pick(k: String) # 7e: ⋯ menu (web #menu) · new | log | rename | credits

var app: Control # app.gd: P · cm · chars · do_*() commands
var hi_tribe: Variant = null
var tribes_open := false # set 339f (r5 K1): tribe column closed = emblems only · open = rows with count, name, steps
var sel: Variant = null # {uid} (owned) | {at:'shop', i, id} while the card is open
var cells := {} # ref key → cell
var _msg_token := 0
var _drag_from: Variant = null
var _hover: Control = null # set 207 P0: the one cell showing "drop ok"
var _sel_mt := {} # 7f2: merge targets of the unit / shop card whose card is open → gold frame (the card hint "กรอบสีทอง")

var hud_title: Label
var chip_hearts: Label
var chip_gold: Label
var chip_wins: Label # set 323: trophy + wins in the round box
var next_gold: Label # set 213 (C)
var btn_runes: Button
var btn_hi: Button
var btn_diff: Button
var btn_replay: Button
var msg_bar: PanelContainer
var msg_label: Label
var board_grid: Control # set 206: plain holder, cells placed by place_cells()
var unit_chips: Control # set 339h (owner D1): stat chips under the feet of the board units (sample p3 UnitChips, set 335)
var col_labels: Array = []
var tribe_btn: Button # set 212 (notes 2/11): row of round tribe chips (shape + count/next step) at the field's top-left; tap = tribe popup
var tribe_chips: GridContainer # set 323: one column of tribe rows (scenes/tribe_row.tscn)
var bench_row: BoxContainer # set 212 (notes 1/10/19): a vertical list of 5 rows · set 339q: hidden (old socket row), kept as fallback
var bench_hand: Control # set 339q (owner A1, gui327 s339o): bench = hand of shop-size cards (bench_hand.gd lays it out)
var bench_drop: Control # set 339q: drop area of the hand = "put on the bench" (first free slot)
var round_box: Control # set 339q (339p r7c): round number + water-filled trophy (wins) / heart (lives), round_box.gd
var dock: PanelContainer
var shop_row: HBoxContainer
var sell_hint: PanelContainer # set 213 (C)
var sell_text: Label
var _lay: Control # the layout root (safe-area insets go on it)
var btn_reroll: Button
var reroll_coin: Control # set 323: coin before the reroll price (hidden while rerolls are free)
var btn_lock: Button # set 323 (sample r36h B1): lock / unlock the whole shop
var lock_icon: TextureRect
var odds_lv: Label
var reroll_t: Label
var odds_btn: Button # set 207 P4: shop odds line (rarity dot + %), tap = shop popup (user C1)
var odds_row: HBoxContainer
var odds_tag: Control # set 325 step 8 (owner B1): the Lv tag's plate, widened once to fit the longest line
var odds_fill: Control # set 339: the tag's fill layer (2-layer recipe, set 337) — sized with odds_tag
var btn_fight: Button
var fight_t: Label
var card: Card
var btn_legend: Button
var btn_menu: Button
var menu: PanelContainer # ⋯ menu panel under the button (web .menu)
var menu_new: Button
var field: Control # set 205: the arena move fades it while the world draws the board
var top_hold: Control # set 207: the "Top" block of the layout scene (slides out during the arena move)
var tray_hold: Control # the "Tray" block
var _new_confirm := 0 # web #newRun two-step: a second press within 3 s starts the new run (no confirm once the run is over)

const LAYOUT := "res://scenes/prep_layout.tscn" # set 207 (user B2): the owner moves / resizes / deletes parts here in the Godot editor

func setup(a: Control) -> void:
	app = a
	name = "Prep"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lay: Control = null
	if ResourceLoader.exists(LAYOUT):
		var ps: Variant = load(LAYOUT)
		if ps is PackedScene:
			lay = (ps as PackedScene).instantiate() as Control
	if lay == null: # set 323 (owner A1): the scene is the only layout; a missing scene = empty screen with stand-ins (tests catch it)
		push_error("prep: " + LAYOUT + " missing")
		lay = Control.new()
		lay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(lay)
	_lay = lay
	_style_tree(lay)
	_bind(lay)
	_apply_safe()
	card = Card.new()
	card.act.connect(_on_card_act)
	card.lv_changed.connect(func(_l: int) -> void: _refresh_card())
	add_child(card)
	_build_menu()

# set 205 arena move: p = 0 in place … 1 gone (top up, tray down, past the screen edge) · set 207: Top / Tray are free nodes
# set 208: the distance counts the block's parts too (the owner may drag a part outside its block's box), from the block's resting spot
func slide(p: float) -> void:
	if top_hold != null and top_hold.get_parent() != null:
		var r := _reach(top_hold)
		_slide_node(top_hold, -p * (r.end.y + 16.0))
	if tray_hold != null and tray_hold.get_parent() != null:
		var r := _reach(tray_hold)
		_slide_node(tray_hold, p * (size.y - r.position.y + 16.0))

# the block + its visible direct parts, at the block's resting spot (parent coordinates)
static func _reach(n: Control) -> Rect2:
	var at := n.position
	if n.has_meta("base"):
		at.y -= n.offset_top - (n.get_meta("base") as Vector2).x
	var r := Rect2(at, n.size)
	for ch in n.get_children():
		if ch is Control and (ch as Control).visible:
			r = r.merge(Rect2(at + (ch as Control).position, (ch as Control).size))
	return r

static func _slide_node(n: Control, dy: float) -> void:
	if n == null or n.get_parent() == null:
		return
	if not n.has_meta("base"):
		n.set_meta("base", Vector2(n.offset_top, n.offset_bottom))
	var b: Vector2 = n.get_meta("base")
	n.offset_top = b.x + dy
	n.offset_bottom = b.y + dy
	if dy == 0.0:
		n.remove_meta("base")

# ---------- look (set 207) ----------
# The layout scene stores no colours, fonts or icons (light / dark themes and the embedded art differ): parts carry metas
#   ink = colour token of a label · font = font key · sty = how its box is drawn · art = "group/key" icon
# and get them here — unless the owner set an override on that part in the editor (then the editor value wins).
const GLASS := 0.94 # P2 → set 212: near-solid panels (see-through glass was an "AI-made" tell; owner saw it R5–R9) · slot_cell.gd GLASS = same

static func glass(col: Color) -> Color:
	return Color(col, col.a * GLASS)

static func glass_btn(b: Button) -> void:
	for st in ["normal", "hover", "pressed", "disabled"]:
		var s := TH.box(glass(TH.c("soft") if st == "hover" or st == "pressed" else TH.c("panel")), TH.c("line").darkened(0.22))
		TH.ledge(s, st == "pressed") # set 213 (H1): a plate on the table like the Fight button (hard ledge, never a soft shadow)
		b.add_theme_stylebox_override(st, s)

func _style_tree(n: Node) -> void:
	if n is Control:
		var c := n as Control
		if c.has_meta("ink") and not c.has_theme_color_override("font_color"):
			c.add_theme_color_override("font_color", TH.c(str(c.get_meta("ink"))))
		if c.has_meta("font") and not c.has_theme_font_override("font"):
			c.add_theme_font_override("font", TH.font(str(c.get_meta("font"))))
		if c is TextureRect and c.has_meta("art") and (c as TextureRect).texture == null:
			var parts := str(c.get_meta("art")).split("/")
			if parts.size() == 2:
				(c as TextureRect).texture = TH.art(parts[0], parts[1])
		if c.has_meta("sty"):
			_apply_sty(c, str(c.get_meta("sty")))
	for ch in n.get_children():
		_style_tree(ch)

func _apply_sty(c: Control, sty: String) -> void:
	if sty == "glass_btn" and c is Button and not c.has_theme_stylebox_override("normal"):
		glass_btn(c as Button)
	elif sty == "primary" and c is Button and not c.has_theme_stylebox_override("normal"):
		TH.primary(c as Button, false)
	elif sty.begins_with("chip:") and not c.has_theme_stylebox_override("panel"):
		var bg := sty.substr(5)
		var cs := TH.box(glass(TH.c(bg)), TH.c(bg).darkened(0.28), 20, 0, 12, 3)
		TH.ledge(cs, false) # set 213 (H1)
		c.add_theme_stylebox_override("panel", cs)
	elif sty == "sell_hint" and not c.has_theme_stylebox_override("panel"):
		c.add_theme_stylebox_override("panel", TH.box(Color(TH.c("panel"), 0.86), TH.c("bad"), 10, 2, 2, 2))
	elif sty == "floor_label" and not c.has_theme_stylebox_override("normal"):
		c.add_theme_stylebox_override("normal", TH.box(glass(TH.c("panel")), Color(0, 0, 0, 0), 6, 0, 6, 0))

# ---------- bind: find each part by name; a part the owner deleted gets a stand-in that is never shown ----------
var _spare: Array = [] # stand-ins (not in the tree; freed with the screen)

func _part(root: Node, nm: String, cls: String) -> Node:
	var n := root.find_child(nm, true, false)
	if n != null and n.is_class(cls):
		return n
	var s: Node = ClassDB.instantiate(cls)
	s.name = nm
	_spare.append(s)
	return s

func _bind(lay: Control) -> void:
	top_hold = _part(lay, "Top", "Control")
	tray_hold = _part(lay, "Tray", "Control")
	field = _part(lay, "Field", "Control")
	board_grid = _part(lay, "Board", "Control")
	unit_chips = Control.new()
	unit_chips.name = "UnitChips"
	unit_chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(unit_chips)
	hud_title = _part(lay, "HudTitle", "Label")
	chip_hearts = _part(_part(lay, "ChipHearts", "Control"), "Value", "Label")
	chip_wins = _part(_part(lay, "ChipWins", "Control"), "Value", "Label")
	chip_gold = _part(_part(lay, "ChipGold", "Control"), "Value", "Label")
	next_gold = _part(_part(lay, "ChipGold", "Control"), "NextGold", "Label")
	btn_hi = _part(lay, "HiBar", "Button")
	btn_runes = _part(lay, "RuneBtn", "Button")
	btn_replay = _part(lay, "ReplayBtn", "Button")
	btn_diff = _part(lay, "DiffBtn", "Button")
	btn_legend = _part(lay, "LegendBtn", "Button")
	btn_menu = _part(lay, "MenuBtn", "Button")
	msg_bar = _part(lay, "MsgBar", "PanelContainer")
	msg_label = _part(lay, "Msg", "Label")
	tribe_btn = _part(lay, "TribeRow", "Button")
	tribe_chips = _part(lay, "TribeChips", "GridContainer")
	bench_row = _part(lay, "Bench", "BoxContainer")
	var bh := lay.find_child("BenchHand", true, false)
	bench_hand = bh as Control if bh != null and bh.has_method("cards") else null
	var rbx := lay.find_child("RoundBox", true, false)
	round_box = rbx as Control if rbx != null and "wins_max" in rbx else null
	odds_btn = _part(lay, "ShopOdds", "Button")
	odds_row = _part(lay, "OddsRow", "HBoxContainer")
	odds_tag = _part(lay, "OddsTag", "Control")
	odds_fill = _part(lay, "OddsTagFill", "Control")
	btn_reroll = _part(lay, "Reroll", "Button")
	reroll_t = _part(lay, "RerollCost", "Label")
	reroll_coin = _part(btn_reroll, "Coin", "TextureRect")
	btn_lock = _part(lay, "Lock", "Button")
	lock_icon = _part(btn_lock, "LockIcon", "TextureRect")
	odds_lv = _part(lay, "OddsLv", "Label")
	dock = _part(lay, "Dock", "PanelContainer")
	shop_row = _part(lay, "Shop", "HBoxContainer")
	var s3 := SHOP3D.new()
	s3.name = "ShopCard3D"
	s3.row = shop_row
	add_child(s3)
	sell_hint = _part(lay, "SellHint", "PanelContainer")
	sell_text = _part(lay, "SellText", "Label")
	btn_fight = _part(lay, "Fight", "Button")
	fight_t = _part(lay, "FightTitle", "Label")
	col_labels = [_part(lay, "ColBack", "Label"), _part(lay, "ColMid", "Label"), _part(lay, "ColFront", "Label")]
	btn_hi.pressed.connect(func() -> void: clear_highlight.emit())
	btn_runes.pressed.connect(func() -> void: open_runes.emit())
	btn_replay.pressed.connect(func() -> void: open_replays.emit())
	btn_diff.pressed.connect(func() -> void: open_diff.emit())
	btn_legend.tooltip_text = TH.ui_text("lg_t")
	btn_runes.tooltip_text = TH.ui_text("rune") # set 213 (R2 note 8): the words left the buttons → tooltips keep them
	btn_diff.tooltip_text = TH.ui_text("foe_lbl").strip_edges()
	for pr in [[btn_runes, "rune"], [btn_diff, "enemy"], [btn_legend, "legend"]]: # Kenney Board Game Icons (CC0) as pixel icons
		var bb: Button = pr[0]
		if bb.icon == null:
			bb.icon = TH.uicon(str(pr[1]))
		bb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color"]:
			bb.add_theme_color_override(k, TH.c("ink"))
		bb.add_theme_constant_override("h_separation", 4)
	if btn_legend.text == "?" and btn_legend.icon != null:
		btn_legend.text = ""
	btn_legend.pressed.connect(func() -> void: open_legend.emit())
	btn_menu.pressed.connect(func() -> void: show_menu(not menu.visible))
	tribe_btn.pressed.connect(func() -> void: # closed → open · open (tap on the strip, not a row) → closed
		tribes_open = not tribes_open
		render())
	odds_btn.pressed.connect(func() -> void: app.open_shop_pop())
	btn_reroll.pressed.connect(func() -> void: app.do_reroll())
	btn_lock.pressed.connect(_lock_all)
	btn_fight.pressed.connect(func() -> void: fight.emit())
	_msg_style(false)
	msg_label.visible = false
	_dock_style(false)
	# dropping an own unit anywhere on the dock sells it (web dropAt → {sell})
	dock.set_drag_forwarding(Callable(), _dock_can_drop, _dock_drop)
	# the cells are made here (they hold the run's units, not layout): board on projected slots · bench · shop
	for lane in 2: # the far line first: the near line draws (and takes taps) on top where they overlap
		for row in [2, 1, 0]:
			var c := _new_cell({"at": "board", "row": float(row), "lane": float(lane)})
			c.stage_slot = [0, row, lane]
			c.custom_minimum_size = Vector2.ZERO
			board_grid.add_child(c)
	for l in col_labels: # labels draw above the cells
		if l.get_parent() == board_grid:
			board_grid.move_child(l, -1)
	if bench_hand != null: # set 339q: drop area first (behind the cards)
		bench_hand.set("max_slots", int(R.RULES()["shop"]["bench"]))
		bench_hand.set("count_fmt", TH.ui_text("g_bench_n"))
		bench_drop = Control.new()
		bench_drop.name = "BenchDrop"
		bench_drop.mouse_filter = Control.MOUSE_FILTER_STOP
		bench_drop.set_drag_forwarding(Callable(), _bench_can_drop, _bench_drop)
		bench_hand.add_child(bench_drop)
		bench_hand.move_child(bench_drop, 0)
	for i in int(R.RULES()["shop"]["bench"]):
		var c := _new_cell({"at": "bench", "i": float(i)})
		if bench_hand != null:
			c.size = bench_hand.get("box")
			bench_hand.add_child(c)
			bench_hand.move_child(c, bench_hand.get_child_count() - 2 if bench_hand.has_node("BenchCount") else -1)
		else:
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c.size_flags_vertical = Control.SIZE_EXPAND_FILL
			bench_row.add_child(c)
	for i in int(R.RULES()["shop"]["slots"]):
		var c := _new_cell({"at": "shop", "i": float(i)})
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL # set 323: card width = Dock width / slots (the scene decides)
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.resized.connect(_fit_card.bind(c)) # set 339: cards shrink evenly above 5 slots
		shop_row.add_child(c)

# set 213 (A1): phone notch / rounded corners → the whole layout moves in by the safe-area inset (0 on desktop / plain web)
func _apply_safe() -> void:
	if _lay == null or not is_inside_tree():
		return
	var e: Array = TH.safe_insets(get_viewport())
	_lay.offset_left = e[0]
	_lay.offset_top = e[1]
	_lay.offset_right = -e[2]
	_lay.offset_bottom = -e[3]

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and bench_row != null:
		_apply_safe()
	if what == NOTIFICATION_PREDELETE:
		for s in _spare:
			if is_instance_valid(s) and s.get_parent() == null:
				s.free()

# room the board leaves on BOTH sides (app.board_targets; set 212 note 6: the board stays centred) = clear of the bench when the
# bench reaches up beside the field at its left edge · by position, not content: the board must not jump when a unit is bought
func board_side_room() -> float:
	if bench_row == null or not bench_row.is_visible_in_tree() or field == null: # set 339q: hidden socket row = no room
		return 6.0
	var f := field.get_global_rect()
	var r := bench_row.get_global_rect()
	if r.position.x - f.position.x < f.size.x * 0.25 and r.end.x > f.position.x and r.position.y < f.end.y:
		return maxf(6.0, r.end.x - f.position.x + 6.0)
	return 6.0

const STEP_ON := Color(1.0, 0.85, 0.3) # count text on the arena floor (outlined, both modes): yellow = a tribe step reached
const STEP_OFF := Color(0.92, 0.92, 0.92)

# next tribe step above n (RULES.tribeSteps 2/4/6); at the top step it stays the top step ("6/6")
static func next_step(n: float) -> float:
	var ts: Array = R.RULES()["tribeSteps"]
	for x in ts:
		if n < float(x):
			return float(x)
	return float(ts[-1])

# set 339f (gui327 r13 + plan-set339 step 6, owner r5–r13 · C1): one column flush with the screen's left edge — a dark strip
# (plate_d1_odds fill + border, TL cut pushed off-screen, BR cut kept) whose right edge runs through the emblem centres.
# Reached tribes first (by count), the divider (Gut line), then the rest; tribes with 0 units are not listed (E1).
# Closed = emblems only (tier = frame colour: 0 dark · 1 bronze · 2 silver · 3 gold). Tap the strip → open: each row gets its
# see-through plate, count box (reached only), Thai name and steps line ("2 / 4 / 6" reached step bright · "n / 2" not reached).
# Open: tap a row = that tribe's popup (bonus table + highlight) · tap anywhere else = close (_input). Sizes = bake spec.json units.
const TRIBE_STEP_COL := ["#fafaf0", "#80848a", "#60646a"] # step now · other steps · " / " (spec step_now / step_dim / step_sep)
func _fill_tribe_row(counts: Dictionary, steps: Dictionary, have: Array) -> void:
	for ch in tribe_chips.get_children():
		tribe_chips.remove_child(ch)
		ch.queue_free()
	tribe_btn.visible = not have.is_empty()
	if have.is_empty():
		tribes_open = false
	tribe_chips.columns = 1
	var ts: Array = R.RULES()["tribeSteps"]
	var on_l := have.filter(func(t): return float(steps.get(t, 0)) > 0.0)
	var off_l := have.filter(func(t): return float(steps.get(t, 0)) <= 0.0)
	for li in 2:
		if li == 1 and not on_l.is_empty() and not off_l.is_empty():
			tribe_chips.add_child(TRIBE_DIV.instantiate())
		for t in (on_l if li == 0 else off_l):
			var row: Control = TRIBE_ROW.instantiate()
			row.name = "R_" + str(t)
			tribe_chips.add_child(row)
			var k: String = (load("res://scripts/ui/shop_card.gd") as GDScript).TRIBE_FILE.get(t, "steel")
			var lvl := ts.find(steps.get(t, 0.0)) + 1 if li == 0 else 0
			(row.get_node("Emblem") as TextureRect).texture = load("res://data/ui_shop/tribe_emb_%s_%d.png" % [k, lvl])
			var n := float(counts[t])
			(row.get_node("Box/Count") as Label).text = _n(n)
			var nm := row.get_node("Name") as Label
			nm.text = str(t)
			var st := row.get_node("Steps") as RichTextLabel
			if lvl > 0:
				var parts := PackedStringArray()
				for i in ts.size():
					parts.append("[color=%s]%s[/color]" % [TRIBE_STEP_COL[0] if i == lvl - 1 else TRIBE_STEP_COL[1], _n(float(ts[i]))])
				st.text = ("[color=%s] / [/color]" % TRIBE_STEP_COL[2]).join(parts)
			else:
				(row.get_node("Plate") as TextureRect).texture = load("res://data/ui_shop/tribe_row_off.png")
				nm.add_theme_color_override("font_color", Color8(150, 154, 160))
				st.text = "[color=#969aa0]%s / %s[/color]" % [_n(n), _n(float(ts[0]))]
				nm.offset_left = 25.5
				st.offset_left = 25.5
			# name baseline at row middle − 0.6 (spec 'ls' anchor): the label is drawn at half size
			var f := nm.get_theme_font("font")
			nm.offset_top = 9.4 - f.get_ascent(nm.get_theme_font_size("font_size")) * nm.scale.y
			for p in ["Plate", "Box", "Name", "Steps"]:
				(row.get_node(p) as CanvasItem).visible = tribes_open and (p != "Box" or lvl > 0)
			row.custom_minimum_size.x = 76.0 if tribes_open else 23.0
			row.mouse_filter = Control.MOUSE_FILTER_STOP if tribes_open else Control.MOUSE_FILTER_IGNORE
			row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var tt := str(t)
			row.gui_input.connect(func(e: InputEvent) -> void:
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					tribes_open = false
					render()
					open_tribe.emit(tt))
	tribe_chips.reset_size()
	var want := tribe_chips.get_combined_minimum_size()
	# column flush with the screen's left edge; strip = content + 7-unit pad above and below (spec strip.pad)
	tribe_btn.size = Vector2(13.0 if tribes_open else 31.0, want.y + 14.0) # closed: the emblems + a clear margin = tap target ≥ 24 px on a 844×390 phone (button is flat, nothing drawn)
	if tribe_btn.is_inside_tree():
		tribe_btn.global_position.x = 0.0
	for sn in ["StripFill", "Strip"]:
		var sp := tribe_btn.get_node_or_null(sn) as Control
		if sp != null:
			sp.offset_bottom = want.y + 14.0

# set 206: every board cell on its projected slot rect (called whenever the camera moves or the field resizes)
func place_cells() -> void:
	var st: Node3D = app.stage
	if st == null or board_grid == null:
		return
	var o: Vector2 = board_grid.get_global_rect().position
	for row in 3:
		for lane in 2:
			var cell: Control = cells["b_%d_%d" % [row, lane]]
			cell.stage = st
			var r: Rect2 = st.slot_rect(0, row, lane)
			cell.position = r.position - o
			cell.size = r.size
	_place_unit_chips(st, o)
	for i in 3: # set 207 P6: labels back · mid · front on the floor, near the centre of their column's near tile (the front edge hides under the tray on phones)
		var row := 2 - i
		var p: Vector2 = st.on_screen(ST3D.slot_pos(0, row, 1) + Vector3(0, 0, ST3D.TILE * 0.12))
		var l: Label = col_labels[i]
		var w := maxf(l.get_combined_minimum_size().x, 10.0)
		l.size = Vector2(w, l.get_combined_minimum_size().y)
		l.position = Vector2(p.x - w / 2.0, p.y - l.size.y / 2.0) - o

func _show_col_labels(on: bool) -> void:
	for l in col_labels:
		l.visible = on

const ODDS_VAR := {"mute": "OddsMute", "r-unc": "OddsUnc", "r-rare": "OddsRare", "r-epic": "OddsEpic", "r-legend": "OddsLegend"}
const RAR_TOK := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}

func _fill_odds(lv: float) -> void: # set 323 (sample r36h E1 + set 307): "Lv.n | ◆% ◆% …" every rarity, 0 % too
	odds_lv.text = "Lv.%d" % int(lv)
	for ch in odds_row.get_children():
		if ch.name.begins_with("Odds_"):
			odds_row.remove_child(ch)
			ch.queue_free()
	var odds := SH.odds_at(lv)
	for r in odds:
		var tok: String = RAR_TOK.get(r, "mute")
		var it: Control = ODDS_ITEM.instantiate()
		it.name = "Odds_" + tok
		odds_row.add_child(it)
		(it.get_node("Gem") as TextureRect).texture = load("res://data/ui_shop/gem_%s.png" % tok)
		var l := it.get_node("Pct") as Label
		l.text = _n(odds[r]) + "%"
		var none := float(odds[r]) <= 0.0 # set 402 spot 3 A1: 0 % is quiet (darker number + gem), back to full colour above 0
		l.theme_type_variation = StringName(ODDS_VAR.get(tok, "OddsMute") + ("0" if none else ""))
		(it.get_node("Gem") as TextureRect).self_modulate = Color(0.5, 0.5, 0.5) if none else Color.WHITE
		l.custom_minimum_size.x = _txt_w(l, "100%") # set 325 step 8 (owner B1): every slot as wide as "100%"
	odds_lv.custom_minimum_size.x = _txt_w(odds_lv, "Lv.88")
	_fit_odds_tag()

static func _txt_w(l: Label, t: String) -> float:
	return l.get_theme_font("font").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x

# set 325 step 8 (owner B1): the tag keeps one width at every shop level — the longest line (Lv.88 + five "100%") + margins;
# never narrower than the scene's own width
func _fit_odds_tag() -> void:
	if not odds_btn.has_meta("w0"):
		odds_btn.set_meta("w0", odds_btn.offset_right - odds_btn.offset_left)
	var w := maxf(float(odds_btn.get_meta("w0")), odds_row.get_combined_minimum_size().x + 16.0)
	for n: Control in [odds_btn, odds_tag, odds_fill]:
		if n != null:
			n.offset_right = n.offset_left + w

func _build_menu() -> void:
	menu = PanelContainer.new()
	menu.name = "Menu"
	menu.visible = false
	var st := TH.box(TH.c("panel"), TH.c("line"), 10, 1, 6, 6)
	st.shadow_color = Color(0, 0, 0, 0.3)
	st.shadow_size = 10
	menu.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	menu.add_child(v)
	menu_new = _menu_btn(v, "MenuNew", TH.ui_text("menu_new"), _on_menu_new)
	_menu_btn(v, "MenuLog", TH.ui_text("menu_log"), func() -> void: _pick("log"))
	_menu_btn(v, "MenuRename", TH.ui_text("rename"), func() -> void: _pick("rename"))
	if ResourceLoader.exists("res://scripts/ui/credits.gd"): # 7f1 (another chat) adds the credits screen
		_menu_btn(v, "MenuCredits", TH.ui_text("g_menu_credits"), func() -> void: _pick("credits"))
	add_child(menu)

func _menu_btn(v: VBoxContainer, nm: String, t: String, fn: Callable) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(170, 36)
	b.pressed.connect(fn)
	v.add_child(b)
	return b

func show_menu(on: bool) -> void:
	menu.visible = on
	_new_confirm = 0
	menu_new.text = TH.ui_text("menu_new")
	if on:
		menu.reset_size()
		var r := btn_menu.get_global_rect()
		var vw := get_viewport_rect().size.x if is_inside_tree() else 854.0
		menu.global_position = Vector2(clampf(r.end.x - menu.size.x, 4.0, vw - menu.size.x - 4.0), r.end.y + 4.0)

func _pick(k: String) -> void:
	show_menu(false)
	menu_pick.emit(k)

func _on_menu_new() -> void:
	var over := bool(P().get("over", false)) if app.P != null else true
	if _new_confirm == 0 and not over:
		_new_confirm = 1
		menu_new.text = TH.ui_text("menu_confirm")
		var tok := maxi(1, Time.get_ticks_msec())
		_new_confirm = tok
		if is_inside_tree():
			get_tree().create_timer(3.0).timeout.connect(func() -> void:
				if _new_confirm == tok:
					_new_confirm = 0
					menu_new.text = TH.ui_text("menu_new"))
		return
	_pick("new")

func _msg_style(on: bool, err: bool = false) -> void:
	if on:
		msg_bar.add_theme_stylebox_override("panel", TH.box(glass(TH.c("hi-bg") if err else TH.c("soft")), TH.c("bad") if err else TH.c("line"), 8, 1, 10, 2))
	else:
		msg_bar.add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 8, 0, 10, 2))

# set 206: the field is a window onto the 3D arena (app.stage): no box, the board cells sit on the camera's projected slot rects

func _new_cell(ref: Dictionary) -> Control:
	var c: Control = Cell.new()
	c.ref = ref
	c.prep = self
	c.name = _key(ref)
	cells[_key(ref)] = c
	return c

static func _key(ref: Dictionary) -> String:
	var at := str(ref["at"])
	if at == "board":
		return "b_%d_%d" % [int(ref["row"]), int(ref["lane"])]
	return ("n_%d" if at == "bench" else "s_%d") % int(ref["i"])

# ---------- state helpers ----------
func P() -> Dictionary:
	return app.P

func unit_at(ref: Dictionary) -> Variant:
	if ref["at"] == "shop":
		return null
	return SH.get_at(P(), ref)

func has_thing(ref: Dictionary) -> bool:
	if ref["at"] == "shop":
		var s: Dictionary = P()["shop"][int(ref["i"])]
		return s.get("id") != null
	return unit_at(ref) != null

func shop_id(ref: Dictionary) -> Variant:
	return P()["shop"][int(ref["i"])].get("id")

func merge_need(id: Variant) -> float:
	var f: Variant = RR.rn_fx(P())["fast"].get(id)
	return float(f) if R.js_or0(f) != 0.0 else float(R.RULES()["shop"]["mergeCount"])

# refs of the Lv1 copies a shop card can be dropped on (buy + merge)
func shop_merge_targets(id: Variant) -> Array:
	var lv1 := SH.all_units(P()).filter(func(x): return x["u"]["id"] == id and float(x["u"]["level"]) == 1.0)
	return lv1.map(func(x): return x["ref"]) if lv1.size() >= maxi(1, int(merge_need(id)) - 1) else []

func merge_targets(u: Dictionary) -> Array:
	if float(u["level"]) >= float(R.RULES()["maxLevel"]):
		return []
	var same := SH.all_units(P()).filter(func(x): return x["u"]["id"] == u["id"] and float(x["u"]["level"]) == float(u["level"]))
	return same.map(func(x): return x["ref"]) if same.size() >= int(merge_need(u["id"])) else []

# ---------- drag ----------
func drag_preview(ref: Dictionary) -> Control:
	var u: Variant = unit_at(ref)
	var id: Variant = u["id"] if u != null else shop_id(ref)
	var c: Dictionary = app.cm[id]
	var w := Control.new()
	var mon := UV.make(c, int(u["level"]) if u != null else 0, 48)
	mon.position = Vector2(-24, -29) # web .ghost translate(-50%, -60%): a little above the finger
	mon.modulate = Color(1, 1, 1, 0.85)
	w.add_child(mon)
	return w

func drag_started(ref: Dictionary) -> void:
	_drag_from = ref
	card.visible = false
	sel = null
	var src: Control = cells.get(_key(ref))
	if src != null: # web .dragging: the picked-up thing stays faint in its place
		src.set_meta("pre_drag", src.modulate)
		src.modulate = Color(1, 1, 1, 0.35)
	_stage_dim_drag(ref, true)
	_show_col_labels(true)
	if app.stage != null: # set 212 (note 12 + C1): the tile rims show only while a unit is dragged
		app.stage.show_rims(true)
	var u: Variant = unit_at(ref)
	_sell_hint(u if ref["at"] != "shop" else null)
	var targets: Array = merge_targets(u) if u != null else shop_merge_targets(shop_id(ref))
	for t in targets:
		var cell: Control = cells.get(_key(t))
		if cell != null and not (t["at"] == ref["at"] and _key(t) == _key(ref)):
			cell.mergeable = true
			restyle(cell)

# set 207 P0: only the cell under the pointer shows "drop ok" (Godot asks _can_drop_data only of the cell under the
# pointer, so the cell it left never cleared itself → every passed cell stayed green until release)
func hover(cell: Control) -> void:
	if _hover != null and _hover != cell and is_instance_valid(_hover) and _hover.drop_ok:
		_hover.drop_ok = false
		restyle(_hover)
	_hover = cell

func _unhover_if_left(at: Vector2) -> void:
	if _hover != null and is_instance_valid(_hover) and not _hover.get_global_rect().has_point(at):
		if _hover.drop_ok:
			_hover.drop_ok = false
			restyle(_hover)
		_hover = null

func _stage_dim_drag(from: Variant, dim: bool) -> void: # the picked-up board unit's sprite stays faint until drop / cancel
	if from is Dictionary and from["at"] == "board" and app.stage != null:
		var cell: Control = cells.get(_key(from))
		app.stage.shade("prep", _key(from), dim or (cell != null and cell.hi < 0))

func _sell_hint(u: Variant) -> void:
	sell_hint.visible = u != null
	if u != null:
		sell_text.text = TH.ui_text("g_sell_hint", {"p": _n(u["paid"])})

func drag_ended() -> void:
	_sell_hint(null)
	_stage_dim_drag(_drag_from, false)
	_show_col_labels(false)
	if app.stage != null:
		app.stage.show_rims(false)
	_drag_from = null
	_hover = null
	for k in cells:
		var cell: Control = cells[k]
		if cell.has_meta("pre_drag"): # a drop re-renders the cells first (look() sets modulate) → restore only a cancelled drag
			if cell.modulate == Color(1, 1, 1, 0.35):
				cell.modulate = cell.get_meta("pre_drag")
			cell.remove_meta("pre_drag")
		if cell.mergeable or cell.drop_ok:
			cell.mergeable = false
			cell.drop_ok = false
			restyle(cell)
	_dock_style(false)

func can_drop(from: Dictionary, to: Dictionary) -> bool:
	if from["at"] == "shop":
		return to["at"] != "shop"
	return true # own unit: board/bench = move/swap/merge · shop = sell

func drop_on(from: Dictionary, to: Dictionary) -> void:
	_dock_style(false)
	if from["at"] == to["at"] and _key(from) == _key(to):
		return
	if from["at"] == "shop":
		if to["at"] == "shop":
			return
		var sid: Variant = shop_id(from)
		var t: Variant = unit_at(to)
		if t != null and t["id"] == sid:
			app.do_buy_merge(int(from["i"]), to)
		elif t != null:
			app.say_err(TH.ui_text("buy_occupied"))
		else:
			app.do_buy(int(from["i"]), to)
		return
	if to["at"] == "shop":
		app.do_sell(from)
		return
	app.do_move(from, to)

# set 339q: the hand shows no empty slots → dropping on the hand area (not on a card) = the first free bench slot
func _free_bench() -> int:
	var b: Array = P()["bench"]
	for i in b.size():
		if b[i] == null:
			return i
	return -1

func _bench_can_drop(_at: Vector2, data: Variant) -> bool:
	if not (data is Dictionary and data.get("ref") is Dictionary):
		return false
	var from: Dictionary = data["ref"]
	return from["at"] != "bench" and _free_bench() >= 0

func _bench_drop(_at: Vector2, data: Variant) -> void:
	if _bench_can_drop(_at, data):
		drop_on(data["ref"], {"at": "bench", "i": float(_free_bench())})

func _dock_can_drop(_at: Vector2, data: Variant) -> bool:
	var ok: bool = data is Dictionary and data.get("ref") is Dictionary and data["ref"]["at"] != "shop"
	_dock_style(ok)
	return ok

func _dock_drop(_at: Vector2, data: Variant) -> void:
	_dock_style(false)
	if data is Dictionary and data.get("ref") is Dictionary and data["ref"]["at"] != "shop":
		app.do_sell(data["ref"])

func _dock_style(sell_over: bool) -> void:
	dock.add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), TH.c("bad") if sell_over else Color(0, 0, 0, 0), 10, 2, 2, 2))

func restyle(cell: Control) -> void:
	var ref: Dictionary = cell.ref
	if ref["at"] == "shop":
		_dock_style(cell.drop_ok)
		return
	cell.look(unit_at(ref) != null)

# ---------- tap = card ----------
func tapped(ref: Dictionary, node: Control) -> void:
	if not has_thing(ref):
		card.visible = false
		sel = null
		render()
		return
	var u: Variant = unit_at(ref)
	sel = {"uid": u["uid"]} if u != null else {"at": "shop", "i": ref["i"], "id": shop_id(ref)}
	hide_msg()
	card.vl = int(u["level"]) if u != null else 1
	_refresh_card()
	render()
	_place_card.call_deferred(node, ref["at"] == "shop")

func sel_ref() -> Variant:
	if sel == null:
		return null
	if sel.has("uid"):
		for x in SH.all_units(P()):
			if float(x["u"]["uid"]) == float(sel["uid"]):
				return x["ref"]
		return null
	var s: Dictionary = P()["shop"][int(sel["i"])]
	return {"at": "shop", "i": sel["i"]} if s.get("id") == sel["id"] else null

func _refresh_card() -> void:
	var ref: Variant = sel_ref()
	if ref == null:
		card.visible = false
		sel = null
		return
	var st := P()
	var ctx := {}
	if ref["at"] == "shop":
		var s: Dictionary = st["shop"][int(ref["i"])]
		var c: Dictionary = app.cm[s["id"]]
		ctx = {"c": c, "level": 1, "perm": {}, "paid": 0, "shop": true, "locked": bool(s.get("locked", false)), "gold": st["gold"], "buy_merge_ok": shop_merge_targets(s["id"]).size() > 0}
	else:
		var u: Dictionary = unit_at(ref)
		ctx = {"c": app.cm[u["id"]], "level": int(u["level"]), "perm": u["perm"], "paid": u["paid"], "shop": false, "merge_ok": merge_targets(u).size() > 0, "rb": app.rune_bonus_at(ref)}
	card.fill(ctx, app.cm)
	card.visible = true

func _place_card(anchor: Control, up: bool) -> void:
	var win := size
	var w := minf(330.0, win.x - 16.0)
	card.custom_minimum_size = Vector2(w, 0)
	card.reset_size()
	var r := anchor.get_global_rect()
	var h := minf(card.get_combined_minimum_size().y, win.y - 16.0)
	var g := 10.0
	var m := 8.0
	var x := 0.0
	var y := 0.0
	var side_fits := win.x - r.end.x - g >= w + m or r.position.x - g >= w + m
	var up_fits := r.position.y - g >= h + m
	if (up and up_fits) or (not side_fits and up_fits):
		y = r.position.y - g - h
		x = clampf(r.position.x + r.size.x / 2.0 - w / 2.0, m, maxf(m, win.x - w - m))
	else:
		var right := win.x - r.end.x >= r.position.x
		x = clampf(r.end.x + g if right else r.position.x - g - w, m, maxf(m, win.x - w - m))
		y = clampf(r.position.y + r.size.y / 2.0 - h / 2.0, m, maxf(m, win.y - h - m))
	card.position = Vector2(x, y)
	card.size = Vector2(w, h)

func _on_card_act(kind: String) -> void:
	if kind == "gloss": # web card footer "คำศัพท์"
		app.popups.open("gloss")
		return
	var ref: Variant = sel_ref()
	if ref == null:
		return
	card.visible = false
	var saved: Variant = sel
	sel = null
	match kind:
		"lock":
			app.do_lock(int(ref["i"]))
		"buy":
			app.do_buy(int(ref["i"]), null)
		"buymerge":
			var mt := shop_merge_targets(shop_id(ref))
			if mt.size() > 0:
				app.do_buy_merge(int(ref["i"]), mt[0])
		"sell":
			app.do_sell(ref)
	if kind == "lock" and saved != null: # the card stays for the lock toggle (web re-renders it)
		sel = saved
		_refresh_card()

# tap anywhere else (not the card, not another place) closes the card (web document pointerdown)
func _input(e: InputEvent) -> void:
	if tribes_open and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not tribe_btn.get_global_rect().has_point(e.global_position) and not tribe_chips.get_global_rect().has_point(e.global_position):
			tribes_open = false
			render()
	if _drag_from != null and e is InputEventMouseMotion:
		_unhover_if_left(e.global_position)
	if menu != null and menu.visible: # click outside / Esc closes the menu (web)
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
			show_menu(false)
		elif e is InputEventMouseButton and e.pressed and not menu.get_global_rect().has_point(e.global_position) and not btn_menu.get_global_rect().has_point(e.global_position):
			show_menu(false)
	if card != null and card.visible and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not card.get_global_rect().has_point(e.global_position):
			for k in cells:
				var cell: Control = cells[k]
				if cell.is_visible_in_tree() and cell.get_global_rect().has_point(e.global_position) and has_thing(cell.ref):
					return
			card.visible = false
			sel = null
			render()

# ---------- messages (C1) ----------
func show_msg(list: Array, err: bool) -> void:
	if list.is_empty():
		return
	msg_label.text = " · ".join(PackedStringArray(list.map(func(x): return str(x))))
	msg_label.visible = true
	_msg_style(true, err)
	_msg_token += 1
	var tok := _msg_token
	if is_inside_tree():
		await get_tree().create_timer(3.5 if err else 2.6).timeout
		if tok == _msg_token:
			hide_msg()

func hide_msg() -> void:
	_msg_token += 1
	msg_label.visible = false
	msg_label.text = ""
	_msg_style(false)

# ---------- draw P ----------
static func _n(x: Variant) -> String:
	var f := float(x)
	return str(int(f)) if f == floorf(f) else str(f)

func render() -> void:
	var st := P()
	_sel_mt = {}
	var sr: Variant = sel_ref() if _drag_from == null else null
	if sr != null:
		var su: Variant = unit_at(sr)
		for t in (merge_targets(su) if su != null else shop_merge_targets(shop_id(sr))):
			if _key(t) != _key(sr):
				_sel_mt[_key(t)] = true
	var S: Dictionary = R.RULES()["shop"]
	var rb: Variant = app.run_boss_at()
	hud_title.text = TH.ui_text("round_boss" if rb != null else "round", {"n": _n(st["round"])}) # set 323: round · trophy wins · heart hearts
	chip_wins.text = _n(st["wins"]) if bool(st["extra"]) else "%s/%s" % [_n(st["wins"]), _n(S["winsToFinish"])]
	chip_hearts.text = _n(st["hearts"])
	chip_gold.text = _n(st["gold"])
	var inc := _n(SH.base_income_at(float(st["round"]) + 1.0))
	next_gold.text = TH.ui_text("g_next_gold", {"g": inc})
	var gchip := chip_gold.get_parent() as Control
	if gchip != null:
		gchip.tooltip_text = TH.ui_text("g_next_gold_tip", {"g": inc, "b": _n(S["winBonus"])})
	# set 212: tribe chip row (shape + count/next step, reached = yellow) · rune button: count + warning when a held rune does nothing
	var entries := SH.team_entries(st)
	var counts := T.count_tribes(entries, app.cm)
	var steps := T.tribe_steps(counts)
	var have := counts.keys().filter(func(t): return float(counts[t]) > 0.0)
	have.sort_custom(func(a, b): return float(counts[a]) > float(counts[b]))
	_fill_tribe_row(counts, steps, have)
	var held := 0
	for id in st["rn"]["bag"]:
		if float(st["rn"]["bag"][id]) > 0.0:
			held += 1
	var unworn := RR.rn_unworn(st).size()
	btn_runes.text = "%d" % held + (" · " + TH.ui_text("not_worn_n", {"n": unworn}) if unworn > 0 else "")
	# enemy strength / boss chip (web diffInfo) · replay count (web replayBtn, shown once a match was played)
	btn_diff.text = TH.ui_text("foe_boss", {"b": str(rb["boss"]["name"])}) if rb != null else _n(BT.foe_want_pct(bool(st["extra"]))) + "%"
	btn_replay.visible = app.replays.size() > 0
	btn_replay.text = "▶ %d" % app.replays.size()
	btn_hi.visible = hi_tribe != null
	if hi_tribe != null:
		btn_hi.text = TH.ui_text("hi_on", {"t": str(hi_tribe)}) + " ✕"
	# shop tray (set 207 P3/B1 · P4/C1)
	var free: float = float(st["rn"]["free"])
	reroll_t.text = TH.ui_text("g_reroll_free", {"n": _n(free)}) if free > 0.0 else _n(S["rerollCost"])
	reroll_coin.visible = free <= 0.0
	_lock_look() # set 323 (note 300 bug): the padlock follows the shop on every render, not only on press
	btn_reroll.disabled = (free <= 0.0 and float(st["gold"]) < float(S["rerollCost"])) or bool(st["over"])
	_fill_odds(SH.shop_lv_of(st))
	_sync_shop(st["shop"].size())
	for i in st["shop"].size():
		_fill_shop(cells["s_%d" % i], i)
	for c in shop_row.get_children():
		_fit_card(c)
	for row in 3:
		for lane in 2:
			_fill_unit(cells["b_%d_%d" % [row, lane]], {"at": "board", "row": float(row), "lane": float(lane)})
	_stage_units()
	for i in st["bench"].size():
		_fill_unit(cells["n_%d" % i], {"at": "bench", "i": float(i)})
		if bench_hand != null: # set 339q (339m E3): no empty slots in the hand
			(cells["n_%d" % i] as Control).visible = st["bench"][i] != null
	if round_box != null: # set 339q: wins / lives change → the water splashes and flows (round_box.gd setters)
		round_box.set("wins_max", maxi(int(S["winsToFinish"]), int(st["wins"])))
		round_box.set("lives_max", int(S["hearts"]))
		round_box.set("round_no", int(st["round"]))
		round_box.set("wins", int(st["wins"]))
		round_box.set("lives", int(st["hearts"]))
		var key := "%s" % str(st.get("seed", "")) # first draw / a new run = no water flow from the old values
		if int(st["round"]) == 1 and int(st["wins"]) == 0 or round_box.get_meta("run", "") != key:
			round_box.set_meta("run", key)
			round_box.snap()
	# fight button: title only (set 207 P5/D2: no unit count, no new-player cue)
	fight_t.text = TH.ui_text("fight_confirm") if app.confirm_empty or app.confirm_runes else TH.ui_text("fight_boss") if rb != null else TH.ui_text("fight")
	btn_fight.disabled = bool(st["over"])
	btn_fight.modulate = Color(1, 1, 1, 0.7) if entries.is_empty() else Color.WHITE
	btn_lock.disabled = bool(st["over"])
	if card.visible:
		_refresh_card()

func _clear(cell: Control) -> void:
	for ch in cell.get_children():
		cell.remove_child(ch)
		ch.queue_free()

# board cell = no drawing of its own (set 212 note 14: tribe + stars are 3D marks at the unit's feet, stage3d) · bench row =
# picture 42 left (no badge, no stars) · name, under it tribe shapes (main first) left + stars right (notes 1/10/19) · no "+ถาวร" (note 13)
func _fill_unit(cell: Control, ref: Dictionary) -> void:
	if ref["at"] == "bench" and bench_hand != null:
		_fill_bench_card(cell, ref)
		return
	var sock: Control = null
	if ref["at"] == "bench": # set 323: every bench cell holds a socket (scenes/bench_socket.tscn): "+" when empty, picture + stars when filled
		sock = cell.get_node_or_null("BenchSocket")
		if sock == null:
			sock = SOCKET.instantiate()
			cell.add_child(sock)
	for ch in cell.get_children():
		if ch != sock:
			cell.remove_child(ch)
			ch.queue_free()
	var u: Variant = unit_at(ref)
	cell.picked = sel != null and u != null and sel.has("uid") and float(sel["uid"]) == float(u["uid"])
	cell.mergeable = _sel_mt.has(_key(ref))
	cell.hi = 0
	if u != null and hi_tribe != null:
		var c0: Dictionary = app.cm[u["id"]]
		var ts := [c0["tribe"]]
		ts.append_array(c0["extraTribes"])
		cell.hi = 1 if ts.has(hi_tribe) else -1
	cell.look(u != null)
	if sock != null:
		_fill_socket(sock, u)
	if u == null:
		return
	var ov := Control.new()
	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cell.add_child(ov)
	var worn: Array = app.runes_on(u)
	if worn.size() > 0:
		var rm := TH.label("◆%d" % worn.size(), 13, "r-epic" if ref["at"] == "board" else "mute", "body_b")
		rm.tooltip_text = ", ".join(PackedStringArray(worn))
		rm.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		rm.offset_left = -26
		rm.offset_top = 0
		rm.offset_right = -3
		rm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ov.add_child(rm)

# set 339q (owner A1, s339m r15 / s339o): a bench unit = the shop card at the unit's level (stats at that level) + stars
# top-right for Lv2–3 · price spot = buy price as in the sample (sell price there = owner's later pick, s339m r8) · ◆n = runes worn
func _fill_bench_card(cell: Control, ref: Dictionary) -> void:
	var cn: Control = cell.get_node_or_null("ShopCard")
	if cn == null:
		cn = SHOP_CARD.instantiate()
		cell.add_child(cn)
	for ch in cell.get_children():
		if ch != cn:
			cell.remove_child(ch)
			ch.queue_free()
	var u: Variant = unit_at(ref)
	cell.picked = sel != null and u != null and sel.has("uid") and float(sel["uid"]) == float(u["uid"])
	cell.mergeable = _sel_mt.has(_key(ref))
	cell.owned = false
	cell.hi = 0
	if u == null:
		cn.visible = false
		cell.look(false)
		return
	cn.visible = true
	var c: Dictionary = app.cm[u["id"]]
	if hi_tribe != null:
		var ts := [c["tribe"]]
		ts.append_array(c["extraTribes"])
		cell.hi = 1 if ts.has(hi_tribe) else -1
	cell.look(true)
	cn.fill(c, card_vals(c, int(u["level"])), false, false, false)
	var ov := Control.new() # the cell is a container: overlays sit in a free holder
	ov.name = "Over"
	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(ov)
	if int(u["level"]) > 1:
		var stl := UV.stars(int(u["level"]), 9)
		stl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stl.position = Vector2(cell.size.x - 8.0 - 9.0 * int(u["level"]), 5.0)
		ov.add_child(stl)
	var worn: Array = app.runes_on(u)
	if worn.size() > 0:
		var rm := TH.label("◆%d" % worn.size(), 11, "r-epic", "body_b")
		rm.tooltip_text = ", ".join(PackedStringArray(worn))
		rm.position = Vector2(cell.size.x - 30.0, 16.0)
		rm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ov.add_child(rm)

func _fill_socket(sock: Control, u: Variant) -> void:
	var empty := u == null
	sock.get_node("PlusH").visible = empty
	sock.get_node("PlusV").visible = empty
	var pic := sock.get_node("Pic") as PicBox
	pic.visible = not empty
	var lv := sock.get_node("Level") as HBoxContainer
	lv.visible = not empty
	for ch in lv.get_children():
		lv.remove_child(ch)
		ch.queue_free()
	if empty:
		return
	var SC: GDScript = load("res://scripts/ui/shop_card.gd")
	pic.texture = SC.unit_pic(str(u["id"]))
	pic.flip_h = SC.mirror_of(str(u["id"]))
	var stl := UV.stars(int(u["level"]), 9)
	stl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lv.add_child(stl)

# set 206: the board units as sprites on the stage (group "prep"), dimmed like their cells when a tribe is highlighted
func _stage_units() -> void:
	var st: Node3D = app.stage
	if st == null:
		return
	var list := []
	for row in 3:
		for lane in 2:
			var u: Variant = unit_at({"at": "board", "row": float(row), "lane": float(lane)})
			if u != null:
				list.append({"id": "b_%d_%d" % [row, lane], "side": 0, "row": row, "lane": lane, "c": app.cm[u["id"]], "level": int(u["level"])})
	st.set_units("prep", list)
	_unit_chips(list)
	for it in list:
		var cell: Control = cells[it["id"]]
		st.shade("prep", it["id"], cell.hi < 0)

# set 207 P9 (user G2) → set 212 (notes 4/15/17): fixed card, nothing moves with state — tribe shapes stacked on the left (main
# first) · picture 42 (no badge) · padlock top-right (gold closed = locked, grey open; tap = lock / unlock) · stats row (level-1
# attack · HP · cooldown) · name bottom-left · price bottom-right. Own a copy → yellowish card · buying it completes a star-up → "อัปดาว" top centre.
# set 323 (sample set 321 eq11, owner C1): the painted card of scenes/shop_card.tscn — tribe body, rarity frame, hub picture,
# tribe coins, name, coin + price (red when you cannot pay), stat pills. A sold slot = an empty frame (set 325 A1). States (merge
# target, drop) = a coloured ring from slot_cell.look(); no ring for picked / locked (set 325 D4). Buying it completes a star-up → "อัปดาว" on the top edge.
func _fill_shop(cell: Control, i: int) -> void:
	var cn: Control = cell.get_node_or_null("ShopCard")
	if cn == null:
		cn = SHOP_CARD.instantiate()
		cell.add_child(cn)
	for ch in cell.get_children():
		if ch != cn and not ch.is_in_group(SHOP3D.GROUP): # set 339v: the 3D hover card stays (shop_card3d.gd owns it)
			cell.remove_child(ch)
			ch.queue_free()
	var s: Dictionary = P()["shop"][i]
	var id: Variant = s.get("id")
	cell.picked = false # set 325 step 8 (owner D4): a picked shop card draws no ring (the card sheet shows the pick)
	cell.hi = 0
	cell.owned = false
	if id == null: # set 325 step 8 (owner A1): a bought slot = an empty dark frame, no text
		cn.visible = false
		cell.look(false, true)
		var e := Panel.new()
		e.name = "EmptySlot"
		var est := TH.box(Color(0, 0, 0, 0.32), TH.c("arena-line"), 10, 2, 0, 0)
		est.corner_radius_top_right = 0 # house shape (ui-patterns V1.9 §6): cut top-left + bottom-right only
		est.corner_radius_bottom_left = 0
		e.add_theme_stylebox_override("panel", est)
		e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var cr := cn.get_node("Card") as Control # owner: the empty frame = the painted card's own size (shop_card.tscn Card inset)
		e.offset_left = cr.offset_left + 1.0 # + the painted frame's own soft edge (measured on the 1920 shot)
		e.offset_top = cr.offset_top + 1.5
		e.offset_right = cr.offset_right - 1.0
		e.offset_bottom = cr.offset_bottom - 1.5
		e.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var wrap := Control.new() # the cell is a container (it would stretch the frame over the whole cell)
		wrap.name = "EmptyWrap"
		wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(e)
		cell.add_child(wrap)
		return
	cn.visible = true
	var c: Dictionary = app.cm[id]
	var cant := float(c["price"]) > float(P()["gold"])
	var mine := SH.all_units(P()).filter(func(x): return x["u"]["id"] == id)
	var lv1 := mine.filter(func(x): return float(x["u"]["level"]) == 1.0).size()
	var ready := lv1 > 0 and float(lv1) >= merge_need(id) - 1.0
	cell.owned = mine.size() > 0
	cell.look(true, true, false, cant) # set 325 step 8 (owner D4): no gold lock ring on shop cards either
	cn.fill(c, card_vals(c, 1), cant, cell.owned, ready)

# stat values a card shows at a level (1–3): HP · ATK · hits · burn · shock · armour / heal per hit (0 = not shown)
# set 339h (owner D1): one row of stat chips per board unit (same chips as the shop card: shop_card.make_chip, owner order,
# values = card_vals at the unit's level), centred on the unit's slot with the row top at the feet (sample p3, set 335)
func _unit_chips(list: Array) -> void:
	if unit_chips == null:
		return
	for ch in unit_chips.get_children():
		unit_chips.remove_child(ch)
		ch.queue_free()
	var SC: GDScript = SHOP_CARD_GD
	for it in list:
		var row := Control.new()
		row.name = "Chips_" + str(it["id"])
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_meta("rl", Vector2i(int(it["row"]), int(it["lane"])))
		var x := 0.0
		for pr in SC.chip_list(card_vals(it["c"], int(it["level"]))):
			var chip: Control = SC.make_chip(pr[0], pr[1])
			chip.position = Vector2(x, 0.0)
			row.add_child(chip)
			x += chip.size.x + SC.CHIP_GAP
		row.size = Vector2(maxf(x - SC.CHIP_GAP, 0.0), SC.CHIP_H)
		unit_chips.add_child(row)
	if app != null and app.stage != null and board_grid != null:
		_place_unit_chips(app.stage, board_grid.get_global_rect().position)

func _place_unit_chips(st: Node3D, o: Vector2) -> void:
	if unit_chips == null:
		return
	for row in unit_chips.get_children():
		var rl: Vector2i = row.get_meta("rl")
		var p: Vector2 = st.on_screen(ST3D.slot_pos(0, rl.x, rl.y))
		var r := row as Control
		r.position = Vector2(roundf(p.x - r.size.x / 2.0), roundf(p.y)) - o

static func card_vals(c: Dictionary, level: int) -> Dictionary:
	var li := clampi(level, 1, 3) - 1
	var out := {}
	for pr in [["hp", "hp"], ["atk", "atk"], ["multi", "multi"], ["burn", "burn"], ["shock", "shock"], ["armor", "armorHit"], ["heal", "healHit"]]:
		var a: Variant = c.get(pr[1])
		out[pr[0]] = float(a[li]) if a is Array and (a as Array).size() > li and a[li] != null else (float(a) if a is float or a is int else 0.0)
	return out

# ---------- lock the whole shop (set 323, sample r36h B1: one button; the per-slot lock state stays the game's) ----------
func lock_all_on() -> bool: # every card in the shop is locked (an empty shop counts as unlocked)
	if app == null or not (app.P is Dictionary) or app.P.is_empty():
		return false
	var any := false
	for s in P()["shop"]:
		if s.get("id") != null:
			any = true
			if not bool(s.get("locked", false)):
				return false
	return any

func _lock_all() -> void:
	if app == null or not (app.P is Dictionary) or app.P.is_empty():
		return
	var on := lock_all_on()
	for i in P()["shop"].size():
		var s: Dictionary = P()["shop"][i]
		if s.get("id") != null and bool(s.get("locked", false)) == on:
			app.do_lock(i)
	_lock_look()

func _lock_look() -> void:
	var on := lock_all_on()
	var tex: Texture2D = load("res://data/ui_shop/icon_lock_s336t.png" if on else "res://data/ui_shop/icon_lock_open_s336t.png") # set 339 (icons S336t)
	lock_icon.texture = tex
	var sh := lock_icon.get_node_or_null("Shadow") as TextureRect
	if sh != null:
		sh.texture = tex
	var lt := btn_lock.get_node_or_null("LockText") as Label
	if lt != null: # set 325 step 8 (owner C1): locked shop → the button reads ปลดล็อก
		lt.text = TH.ui_text("unlock" if on else "lock")

# padlock tapped on a shop card (slot_cell) — same command as the card's lock button
func lock_tapped(ref: Dictionary) -> void:
	if ref["at"] != "shop" or not has_thing(ref):
		return
	app.do_lock(int(ref["i"]))
	if card.visible:
		_refresh_card()

# ---------- set 339 (owner A2c, 4 Dec): rune แผงใหญ่ (T3) gives 6–8 shop slots ----------
# one shop cell per shop entry (the rune can add cells mid-run) · above 5 slots reroll / lock turn icon-only (70 units, own 70-unit
# frame bakes m339_*_icon_*), the gutter + dock move left, the cards fill the freed width and shrink evenly when they still do not fit
# (6 = full size, 7 ≈ ×0.90, 8 ≈ ×0.79). The scene's own spots are kept as metas, so going back to ≤ 5 restores them.
const ICON_W := 70.0
const GUT_PAD := 6.49 # reroll right edge → gutter line (set 339 sample)
const DOCK_PAD := 2.2 # gutter line → dock
var _wide := -1 # -1 unknown · 0 normal · 1 icon-only

func _sync_shop(n: int) -> void:
	var have := shop_row.get_child_count()
	for i in range(have, n):
		var c := _new_cell({"at": "shop", "i": float(i)})
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.resized.connect(_fit_card.bind(c)) # the row sorts its cells later → fit again at the final size
		shop_row.add_child(c)
	for i in range(n, have):
		var k := "s_%d" % i
		var c: Control = cells.get(k)
		cells.erase(k)
		if c != null:
			shop_row.remove_child(c)
			c.queue_free()
	_shop_mode(n > int(R.RULES()["shop"]["slots"]))
	if _wide == 1: # header "3 +25" (the long caption does not fit 70 units); the render sets the long one first every time
		next_gold.text = "+" + next_gold.text.get_slice("+", 1)

static func _keep(n: Control, keys: Array) -> void:
	if n.has_meta("s339"):
		return
	var m := {}
	for k in keys:
		m[k] = n.get(k)
	n.set_meta("s339", m)

static func _back(n: Control) -> void:
	if n.has_meta("s339"):
		var m: Dictionary = n.get_meta("s339")
		for k in m:
			n.set(k, m[k])

func _shop_mode(icon_only: bool) -> void:
	if _wide == int(icon_only):
		return
	_wide = int(icon_only)
	var gut := top_hold.find_child("Gut", true, false) as Control
	var sides := ["offset_left", "offset_right"]
	var parts: Array = [[btn_reroll, sides], [btn_lock, sides], [dock, sides], [next_gold, sides]]
	if gut != null:
		parts.append([gut, sides])
	for pr in [[btn_reroll, "RerollIcon"], [btn_lock, "LockIcon"]]:
		var ic := (pr[0] as Node).get_node_or_null(str(pr[1])) as Control
		if ic != null:
			parts.append([ic, sides])
	for pr in [[btn_reroll, "reroll"], [btn_lock, "lock"]]:
		for f in ["Frame", "FrameFill"]:
			var fr := (pr[0] as Node).get_node_or_null(f) as Control
			if fr != null:
				parts.append([fr, ["texture"]])
	for pr in parts:
		_keep(pr[0], pr[1])
	for pr in parts:
		_back(pr[0])
	var row := btn_reroll.get_node_or_null("Row") as Control
	var lt := btn_lock.get_node_or_null("LockText") as Control
	var gap := chip_gold.get_parent().get_node_or_null("Gap") as Control # the spacer pushes the long caption right
	for n in [row, lt, gap]:
		if n != null:
			n.visible = not icon_only
	if not icon_only:
		return
	for pr in [[btn_reroll, "RerollIcon", "reroll"], [btn_lock, "LockIcon", "lock"]]:
		var b: Control = pr[0]
		b.offset_right = b.offset_left + ICON_W
		var ic := b.get_node_or_null(str(pr[1])) as Control
		if ic != null: # icon centred in the 70-unit frame (anchored to the right edge)
			var hw := (ic.offset_right - ic.offset_left) / 2.0
			ic.offset_left = -ICON_W / 2.0 - hw
			ic.offset_right = -ICON_W / 2.0 + hw
		for f in [["Frame", "border"], ["FrameFill", "fill"]]:
			var fr := b.get_node_or_null(str(f[0])) as Control
			if fr != null:
				fr.set("texture", load("res://data/ui_shop/m339_%s_icon_%s.png" % [pr[2], f[1]]))
	var gl := btn_reroll.offset_right + GUT_PAD
	if gut != null:
		gut.offset_left = gl
		gut.offset_right = gl + 1.0
	dock.offset_left = gl + DOCK_PAD

# cards keep the 5-slot card size (cell of the scene's own dock) and shrink evenly only when they do not fit their cell.
# The cell is a container (it resets its child's scale), so the scaling is done on ShopCard/Card inside it.
func _fit_card(c: Control) -> void:
	var cd := c.get_node_or_null("ShopCard/Card") as Control
	if cd == null:
		return
	if not cd.has_meta("s339"):
		cd.set_meta("s339", [cd.offset_left, cd.offset_top, cd.offset_right, cd.offset_bottom])
	var o: Array = cd.get_meta("s339")
	if _wide != 1 or not dock.has_meta("s339"):
		cd.scale = Vector2.ONE
		cd.set_anchors_preset(Control.PRESET_FULL_RECT)
		cd.offset_left = o[0]; cd.offset_top = o[1]; cd.offset_right = o[2]; cd.offset_bottom = o[3]
		return
	var m: Dictionary = dock.get_meta("s339")
	var sep := float(shop_row.get_theme_constant("separation"))
	var slots := float(R.RULES()["shop"]["slots"])
	var cw := (float(m["offset_right"]) - float(m["offset_left"]) - 4.0 - (slots - 1.0) * sep) / slots # card cell at 5 slots
	var h := c.size.y if c.size.y > 0.0 else 92.0
	var f := clampf(c.size.x / cw, 0.1, 1.0)
	var w := cw - float(o[0]) + float(o[2]) # the card inside its cell (scene insets kept)
	var hh := h - float(o[1]) + float(o[3])
	cd.set_anchors_preset(Control.PRESET_TOP_LEFT)
	cd.size = Vector2(w, hh)
	cd.scale = Vector2(f, f)
	cd.position = Vector2((c.size.x - w * f) / 2.0, (h - hh * f) / 2.0)
