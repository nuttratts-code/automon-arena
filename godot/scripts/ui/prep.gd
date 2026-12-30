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
const RB := preload("res://scripts/runboss.gd") # s347 r5: next boss for the skull box
const UV := preload("res://scripts/ui/unit_view.gd")
const SHAPE := preload("res://scripts/ui/shape.gd")
const Cell := preload("res://scripts/ui/slot_cell.gd")
const Card := preload("res://scripts/ui/unit_card.gd")
const DETAIL := preload("res://scripts/ui/detail_panel.gd") # s339u-detail r4k SAMPLE: the r4i panel replaces the old card on screen
const ARENA := preload("res://scripts/ui/arena.gd")
const ST3D := preload("res://scripts/ui/stage3d.gd")
const STAR_FX := preload("res://scripts/ui/board_star_fx.gd") # s342zh SAMPLE (owner ②): board level stars + level-up star effect (style 2 only since 339l)
const SHOP_CARD_GD := preload("res://scripts/ui/shop_card.gd") # set 339h: make_chip / chip_list for the board unit chips
const DRAG_CARD := preload("res://scripts/ui/drag_card.gd") # s342r ② sample
const NINE := preload("res://scripts/ui/nine_frame.gd") # s342w b
const SKIN := preload("res://scripts/ui/pop_skin.gd") # 339zy: text colour on dark painted plates (INK)
const PAW := preload("res://data/ui_shop/s339zz_paw.png") # 339zz: the mark in a bought shop slot (own drawing, claude/preview-set339/s339zz/paw.py)
const PAW_H := 37.4 # UI units: 44 % of the slot height
const PANEL_LINE := preload("res://data/ui_shop/s339zx_panel_line.png") # 339zy: the shop panel's gold line only, middle empty
const SELL_FX := preload("res://scripts/ui/sell_fx.gd") # s342w sample (owner D1): sold creature breaks into pixels
const SUMMON := preload("res://scripts/ui/summon_fx.gd") # s342r ⑤ sample · s342s (owner, swapped): style 3 = summon onto the board, style 2 = merge (G / H test keys)
const MERGE_CARD := preload("res://scripts/ui/merge_card_fx.gd") # s342s (owner B2): merge light on a bench card
const CARD_FLY := preload("res://scripts/ui/card_fly.gd") # 339zzl
const MFLY := preload("res://scripts/ui/merge_fly_fx.gd") # s342zb SAMPLE (owner C): merge = copies fly in first, light after
var _pos_uid := {} # s342zb: uid → {"id", "lv", "r": picture rect, canvas px} of board + bench units at the last render
var _pos_shop := [] # s342zb: shop slot → {"id", "r"} at the last render
var _drop_tex: Texture2D = null # s342ze D1: snapshot of the dragged CARD at the drop (null = creature form → hub picture)
var _drop_r := Rect2() # s342zb: creature picture rect under the pointer at the last drop (the dragged copy flies from there)
var _drop_uid := -1.0
var _drop_shop := -1
var _merge_wait := {} # s342zb: uid that just merged (its copies are still flying) → its merge light Callables, run on arrival
var _fly_layer: CanvasLayer
var _board_uids: Variant = null # s342r ⑤ / s342s: board uid → [level, row, lane] (s342v) at the last render (null = not seen yet: no light on the first show)
var _bench_uids: Variant = null # s342s: bench uid → level at the last render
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
# r4r E2 SAMPLE (owner A1 B1 C1, 9 Dec): the args each part was last drawn with — render() skips the tribe row, the odds
# row and the stage-unit rebuild when they are the same (tap twitch). redraw_all() clears them (= the old always-redraw).
var _e2_keys := {}

func _e2_same(part: String, key: Array) -> bool:
	var old: Variant = _e2_keys.get(part)
	if old is Array and old == key:
		return true
	_e2_keys[part] = key.duplicate(true)
	return false

func redraw_all() -> void:
	_e2_keys = {}
	render()

var tribes_open := false # set 339f (r5 K1): tribe column closed = emblems only · open = rows with count, name, steps
var sel: Variant = null # {uid} (owned) | {at:'shop', i, id} while the card is open
var cells := {} # ref key → cell
var _msg_token := 0
var _drag_from: Variant = null
var _drag_at := Vector2(-1e6, -1e6) # set 339zze: the pointer while something is held, from the input events (mouse or finger)
var _sell_snap: Array = [] # s342x: [texture, flip, rect] of the dragged creature, refreshed every frame by drag_card.gd
var _dc: Control # s342w: the drag preview (drag_card.gd) — its red sell state + picture rect
var _drag_sell := false # s342w: preview says "more than half inside the shop column" = release sells
var _sell_plate: PanelContainer # s342w B1: "ขาย +N 🪙" plate on the dimmed dock
var _sell_veil: Control # s342y A1: dark copy of the shop plate fill (sell veil)
var _sell_lbl: Label
var _sell_lbl2: Label # s342z A1: text after the coin ("+N")
var _sell_edge: Control # s342z A3: copy of the ShopPlate border above the veil (stays bright)
var _hover: Control = null # set 207 P0: the one cell showing "drop ok"
var _sel_mt := {} # 7f2: merge targets of the unit / shop card whose card is open → gold frame (the card hint "กรอบสีทอง")

var hud_title: Label
var chip_hearts: Label
var chip_gold: Label
var chip_wins: Label # set 323: trophy + wins in the round box
var next_gold: Label # set 213 (C)
# s339n (owner s339m A1 B1 C1 ข4, sample only): gold float number at the gold chip + the value counts to the new gold in 0.15 s
const GF_RED := Color8(255, 128, 112) # soft red (−n)
const GF_GREEN := Color8(150, 232, 140) # soft green (+n)
const PRESS_DY := 1.0 # s339p SAMPLE (owner C1 D1): held button sinks 1 UI unit (whole unit = stays crisp)
const FIGHT_GAP := 8.8 # 339zs (owner 339z A1): swords box -> text; swords + text are centred in the button as one group
const FIGHT_MSG_GAP := 4.52 # message plate -> Fight button (10 px at 1920)
const FIGHT_MSG_S := 2.4 # rest-slot message on screen, then it fades (owner 339zs B1); the empty-board one stays as long as "ยืนยันสู้"
const TIP_PLATE := preload("res://scripts/ui/tip_plate.gd")
const HOVER := preload("res://scripts/ui/hover_tip.gd")
const COIN_TEX := preload("res://data/ui_shop/coin_s336t.png")
var msg_plate: Control # 339zzg: the short centred message plate
const T_WARN := preload("res://data/ui_shop/s339zs_warn.png")
const OFF_DIM := Color(0.62, 0.62, 0.62, 1) # s339x H: = nine_frame disabled_tint
const PRESS_DIM := Color(0.85, 0.85, 0.85, 1) # s339p: held button a little darker
const GF_SIZE := 12 # theme units = 0.8 × the gold value (15) → 26 px at 1920
const GF_GAP := 3.6 # units right of the value = 8 px at 1920
const GF_RISE := 7.24 # units = 16 px at 1920 (owner F1: stops inside the panel frame)
var _gold_p: Variant = null # the run state (P) the shown gold belongs to: a new run / resume = no float
var _gold_to := 0.0 # value the chip counts toward
var _gold_rd := 0.0 # round of the shown gold: a new round = round-start income (owner s339n C1)
var _gold_now := 0.0 # value on the chip during the count
var _gold_tw: Tween
var _gf: Label # the one float label (owner s339n A1: a new change replaces the old float)
var _gf_tw: Tween
var _gf_h: Node2D # s339o A1: unsnapped holder of the float (whole screen px)
var _gf_x := 0.0 # s339o: float x in Top units
var _gf_run := 0 # s339o B1: a newer float cancels the wait of the older one
var btn_runes: Button
var btn_hi: Button
var btn_diff: Button
var btn_replay: Button
var msg_bar: PanelContainer
var msg_label: Label
var board_grid: Control # set 206: plain holder, cells placed by place_cells()
var star_layer: Control # s342zh: level-up star effects (above the chips, same space)
var _old_lv := {} # 339zzm-2 (owner B1 C1): uid of a board unit whose level went up where it stands → what it still shows until the light bursts: {lv: shown, to: real, k: cell, st: stage, until: ms, tex: the new form's picture, kept loaded}
const OLD_LV_MS := 4000 # the light never came (its nodes were freed): the next render shows the real form
var _star_hold := {} # s342zh: uid → true while its star row waits for the merge / runs the effect
var unit_chips: Control # set 339h (owner D1): stat chips under the feet of the board units (sample p3 UnitChips, set 335)
var xs_label: Label # s342zf SAMPLE: "ช่องพัก" under the overflow slot
var _grey_mat: ShaderMaterial
var fight_warn: Control # 339zs: the silver message plate over the Fight button (tip_plate.gd), only after a press
var _fight_tw: Tween # runs while the rest-slot message is up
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
var lock_pick := false # s339s pick mode — UNUSED since s339t (stays false; the owner went back to one whole-shop button)
var lock_run: Variant = null # s339t SAMPLE (owner A1 B2 C2): the run whose shop the button locked → button stays ปลดล็อก until pressed (sample: not in the save)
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
var dpanel: Control # s339u-detail r4k SAMPLE: detail_panel.gd
var btn_legend: Button
var btn_menu: Button
var side_rune: Button # s347 r5 SAMPLE (owner B F2 G1): left column food · boss · replay, framed like the gear
var side_boss: Button
var side_replay: Button
var boss_cnt: Label # s347 r5 C: rounds until the next boss, bottom-right in the skull box
var boss_view := false # s347 r5 C: the detail panel shows the next boss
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
	dpanel = DETAIL.new() # s339u-detail r4k SAMPLE (owner H1 J): `card` stays the open / close flag (off-screen, empty); dpanel is what shows
	dpanel.setup(self)
	add_child(dpanel)
	card.visibility_changed.connect(func() -> void:
		if not card.visible:
			boss_view = false
			dpanel.close())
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
	star_layer = Control.new()
	star_layer.name = "StarFx"
	star_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(star_layer)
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
	btn_menu = _part(lay, "GearBtn", "Button") # s347 r4 SAMPLE (owner B1): the gear top-right replaces "⋯"
	msg_bar = _part(lay, "MsgBar", "PanelContainer")
	if msg_bar != null: # s347 r7b H1 (owner): the message bar only shows text → taps go through to the board grid under it
		msg_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for n in msg_bar.find_children("*", "Control", true, false):
			(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	shop3d = s3
	s3.name = "ShopCard3D"
	s3.row = shop_row
	s3.bench = bench_hand # s342r ④ (owner C1): bench cards get the shop's 3D card too
	s3.plate = lay.find_child("ShopPlate", true, false) as Control # s339u-detail r4r cont. 4 (owner A1): drop shadow stops at its gold line
	add_child(s3)
	sell_hint = _part(lay, "SellHint", "PanelContainer")
	sell_text = _part(lay, "SellText", "Label")
	btn_fight = _part(lay, "Fight", "Button")
	fight_t = _part(lay, "FightTitle", "Label")
	btn_hi.pressed.connect(func() -> void: clear_highlight.emit())
	btn_runes.pressed.connect(func() -> void: open_runes.emit())
	btn_replay.pressed.connect(func() -> void: open_replays.emit())
	btn_diff.pressed.connect(func() -> void: open_diff.emit())
	for pr in [[btn_runes, "rune"], [btn_diff, "enemy"], [btn_legend, "legend"]]: # Kenney Board Game Icons (CC0) as pixel icons
		var bb: Button = pr[0]
		if bb.icon == null:
			bb.icon = TH.uicon(str(pr[1]))
		var gpt := bb.icon != null and bb.icon.resource_path.contains("/s347/") # s347 r4 SAMPLE (r2 port notes): GPT icons keep their own 2 tones
		bb.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if gpt else CanvasItem.TEXTURE_FILTER_NEAREST
		for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color"]:
			bb.add_theme_color_override(k, Color.WHITE if gpt else TH.c("ink"))
		if gpt:
			bb.add_theme_constant_override("icon_max_width", roundi(bb.icon.get_width() / 3.75))
		bb.add_theme_constant_override("h_separation", 4)
	if btn_legend.text == "?" and btn_legend.icon != null:
		btn_legend.text = ""
	btn_legend.pressed.connect(func() -> void: open_legend.emit())
	btn_menu.pressed.connect(func() -> void: app.sysm.toggle()) # s347 r4: the pause menu (sys_menu.gd)
	side_rune = _part(lay, "SideRune", "Button")
	side_boss = _part(lay, "SideBoss", "Button")
	side_replay = _part(lay, "SideReplay", "Button")
	# s347 r5c (owner D1, 11 Dec): the 4 icon buttons = icon only (frame + fill hidden, button flat); hover = icon brighter
	for ib: Button in [btn_menu, side_rune, side_boss, side_replay]:
		ib.flat = true
		for fn in ["FrameFill", "Frame"]:
			var fr := ib.get_node_or_null(fn) as CanvasItem
			if fr != null:
				fr.visible = false
		var ic := (ib.get_node_or_null("Icon") if ib.has_node("Icon") else ib.get_node_or_null("GearIcon")) as CanvasItem
		if ic != null:
			ib.mouse_entered.connect(func() -> void: ic.modulate = Color(1.3, 1.3, 1.3) if not ib.disabled else Color.WHITE)
			ib.mouse_exited.connect(func() -> void: ic.modulate = Color.WHITE)
	side_rune.pressed.connect(func() -> void: open_runes.emit())
	side_boss.pressed.connect(_toggle_boss)
	side_replay.pressed.connect(func() -> void: # s347 r5 E1 (owner): the last fight again
		if app.replays.size() > 0: app.watch_replay(app.replays.size() - 1, true))
	boss_cnt = TH.label("", 11, "ink", "body_b")
	boss_cnt.name = "BossCount"
	boss_cnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_cnt.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.055))
	boss_cnt.add_theme_constant_override("outline_size", 4)
	boss_cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT # s347 r7 C1 (owner): the count starts just right of the skull (18x18 icon
	boss_cnt.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM # at 5.55 → right edge 23.55) + 1.5 gap, so it never touches it; 2 digits grow right
	side_boss.add_child(boss_cnt)
	boss_cnt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boss_cnt.offset_left = 25.05
	boss_cnt.offset_right = 14.0
	boss_cnt.offset_bottom = 1.0
	tribe_btn.pressed.connect(func() -> void: # closed → open · open (tap on the strip, not a row) → closed
		tribes_open = not tribes_open
		render())
	odds_btn.pressed.connect(func() -> void: app.open_shop_pop())
	btn_reroll.pressed.connect(func() -> void: app.do_reroll())
	btn_lock.pressed.connect(_lock_press) # s339t: whole shop again (set 323 B1), button holds its state (owner A1)
	btn_fight.pressed.connect(func() -> void:
		_lock_pick_set(false) # s339s: the fight ends pick mode
		fight.emit())
	for b in [btn_reroll, btn_lock, btn_fight]: # s339p SAMPLE (owner C1 D1): press look on the 3 big buttons
		_press_look(b)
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
	var xc := _new_cell({"at": "xslot"}) # s342zf SAMPLE: the overflow slot cell (drag from it / onto its unit)
	xc.stage_slot = [0, -1, -1]
	xc.custom_minimum_size = Vector2.ZERO
	board_grid.add_child(xc)
	var xt := find_child("ColFront", true, false) as Label # 339zzj A1: back / mid / front on the floor are off; the scene's third label is only the look of this one
	xs_label = xt.duplicate() if xt != null else Label.new()
	xs_label.name = "ColXS"
	xs_label.text = TH.ui_text("xs_slot") # 339zt
	xs_label.visible = false
	board_grid.add_child(xs_label)
	fight_warn = TIP_PLATE.new()
	fight_warn.name = "FightWarn"
	fight_warn.visible = false
	btn_fight.get_parent().add_child(fight_warn) # beside the button: the button's dark look never tints it
	btn_fight.resized.connect(_fit_fight)
	var rl := btn_reroll.get_node_or_null("Row/Name") as Label # 339zs: the scene's word follows the language, like the lock button
	if rl != null:
		rl.text = TH.ui_text("reroll")
	# 339zzg (audit #14): only icon-only buttons say their name; a hover text that repeats the screen is gone
	for quiet in [btn_reroll, btn_lock, btn_menu, odds_btn, tribe_btn]:
		if quiet != null:
			(quiet as Control).tooltip_text = ""
	for tp in [[side_rune, "tip_food"], [side_boss, "tip_boss"], [side_replay, "tip_replay"]]:
		if tp[0] != null:
			var word: String = TH.ui_text(tp[1])
			HOVER.attach(tp[0], func() -> Array: return [null, word], true)
	if bench_hand != null: # set 339q: drop area first (behind the cards)
		bench_hand.set("max_slots", int(R.RULES()["shop"]["bench"]))
		bench_hand.set("count_fmt", TH.ui_text("g_bench_n"))
		bench_drop = Control.new()
		bench_drop.name = "BenchDrop"
		bench_drop.mouse_filter = Control.MOUSE_FILTER_STOP
		bench_drop.set_drag_forwarding(Callable(), _bench_can_drop, _bench_drop)
		bench_hand.add_child(bench_drop)
		bench_hand.move_child(bench_drop, 0)
		var bl: Control = load("res://scripts/ui/bench_shadow.gd").new() # 339zzi: soft dark ground while a card is held, behind the cards
		bl.dress(bench_hand.get_node_or_null("BenchCount") as Label, TH.ui_text("g_bench_put"))
		bench_hand.add_child(bl)
		bench_hand.move_child(bl, 0)
		bench_hand.set("takes", bench_takes)
		bench_hand.set("adds_now", bench_adds_now)
		bench_hand.set("held_at", func() -> Vector2: return _drag_at)
		bench_hand.set("held_info", bench_held) # 339zzm
		bench_hand.set("slider", shop3d) # 339zzl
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
	if _e2_same("tribe", [counts, steps, have, tribes_open, str(TH.lang), str(hi_tribe), tribe_btn.is_inside_tree()]): # r4r E2
		return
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
			nm.text = _tribe_nm(t)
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
	var empty := []
	var filled := []
	var has_run: bool = app.P is Dictionary and not (app.P as Dictionary).is_empty()
	var g := _board_zones(st)
	for lane in 2: # same order the cells were made in: far line first, near line on top
		for row in [2, 1, 0]:
			var cell: Control = cells["b_%d_%d" % [row, lane]]
			cell.stage = st
			# s347 r7b E1 (owner B1 C1 D1): every board cell = one zone of a full grid, filled or empty (was r7 B1: the unit's
			# picture box) → any point in a zone taps / drops onto that slot
			var r: Rect2 = g[Vector2i(row, lane)]
			empty.append(cell)
			cell.position = r.position - o
			cell.size = r.size
	if has_run and unit_at({"at": "xslot"}) != null: # the overflow slot keeps its tile box; empty = under the units too
		filled.append(cells["x"])
	else:
		empty.append(cells["x"])
	for cell in empty + filled: # s347 r7 B1: every unit's box sits above every empty tile box
		board_grid.move_child(cell, board_grid.get_child_count() - 1)
	if filled.is_empty(): # s347 r7b: an empty overflow slot box goes under the grid zones (it covered the near front zone)
		board_grid.move_child(cells["x"], 0)
	var xr: Rect2 = st.slot_rect(0, -1, -1) # s342zf
	(cells["x"] as Control).stage = st
	(cells["x"] as Control).position = xr.position - o
	(cells["x"] as Control).size = xr.size
	if xs_label != null: # under the unit's stat chips (they hang from the feet point), on the slot's centre line
		var xp: Vector2 = st.on_screen(ST3D.slot_pos(0, -1, -1))
		var xw := maxf(xs_label.get_combined_minimum_size().x, 10.0)
		xs_label.size = Vector2(xw, xs_label.get_combined_minimum_size().y)
		xs_label.position = Vector2(xp.x - xw / 2.0, xp.y + SHOP_CARD_GD.CHIP_H + 4.0) - o
	_place_unit_chips(st, o)

# s347 r7b E1 SAMPLE (owner B1 C1, 11 Dec): the board tap / drop grid, screen px (same space as slot_rect). Feet points =
# slot_pos on screen. In a line: borders halfway between neighbouring feet, the outer cells as wide as the inner ones (half a
# gap past the end feet). Line border = just under the far line's stat chips (the near units' heads stay theirs). Far zone =
# one line step tall above that border · near zone = from the border to half a step under the near feet.
func _board_zones(st: Node3D) -> Dictionary:
	var f := {}
	for lane in 2:
		for row in 3:
			f[Vector2i(row, lane)] = st.on_screen(ST3D.slot_pos(0, row, lane))
	var step: float = f[Vector2i(0, 1)].y - f[Vector2i(0, 0)].y # far feet line → near feet line
	var cut: float = f[Vector2i(0, 0)].y + SHOP_CARD_GD.CHIP_H + 2.0
	var out := {}
	var y_end: float = f[Vector2i(0, 1)].y + step / 2.0
	if bench_drop != null and bench_drop.is_visible_in_tree(): # s347 r7b F1 (owner): the bench drop band wins below
		y_end = minf(y_end, bench_drop.get_global_rect().position.y)
	var cut2: float = cut + (y_end - cut) * 0.2 # s347 r8j SAMPLE (owner A1 E1): the far line takes the near zone's top 20 %
	for lane in 2:
		var xs := [] # row 2 (back) is leftmost on our side
		for row in [2, 1, 0]:
			xs.append(f[Vector2i(row, lane)].x)
		var gap: float = (xs[2] - xs[0]) / 2.0
		var y0: float = cut - step if lane == 0 else cut2
		var y1: float = cut2 if lane == 0 else y_end
		for i in 3:
			var x0: float = (xs[i] - gap / 2.0) if i == 0 else (xs[i - 1] + xs[i]) / 2.0
			var x1: float = (xs[i] + gap / 2.0) if i == 2 else (xs[i] + xs[i + 1]) / 2.0
			if ST3D.r8d_b1 and dpanel != null: # s347 r8d B1 SAMPLE (owner): the right column's zones end where the panel starts
				x1 = minf(x1, dpanel.pinned_left() - dpanel.GAP)
			out[Vector2i(2 - i, lane)] = Rect2(x0, y0, x1 - x0, y1 - y0)
	return out



const ODDS_VAR := {"mute": "OddsMute", "r-unc": "OddsUnc", "r-rare": "OddsRare", "r-epic": "OddsEpic", "r-legend": "OddsLegend"}
const RAR_TOK := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}

func _fill_odds(lv: float) -> void: # set 323 (sample r36h E1 + set 307): "Lv.n | ◆% ◆% …" every rarity, 0 % too
	if _e2_same("odds", [lv, str(TH.lang)]): # r4r E2
		return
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
	_fit_odds_tag()

static func _txt_w(l: Label, t: String) -> float:
	return l.get_theme_font("font").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x

# 339zr (owner pick 339y O2 + plate A, replaces set 325 B1): every gap is the same, measured from the real text; the divider sits
# in the middle of the first gap; the plate ends as far after the last % as it starts before "Lv" (its width follows the level)
const ODDS_X0 := 4.84 # "Lv" from the tag's left edge = under the first letter of the button names
const ODDS_GAP := 9.0

func _fit_odds_tag() -> void:
	if not odds_row.sort_children.is_connected(_place_odds):
		odds_row.sort_children.connect(_place_odds) # the row sets the heights, _place_odds the x positions after it
	_place_odds()

func _place_odds() -> void:
	if not is_inside_tree(): # filled before the screen is shown: the row's first sort calls this again
		return
	var vp := get_viewport()
	if not vp.size_changed.is_connected(_place_odds): # another window size = other whole pixels
		vp.size_changed.connect(_place_odds, CONNECT_DEFERRED)
	var x := ODDS_X0 - odds_row.position.x
	var k := maxf(get_viewport().get_final_transform().get_scale().x, 0.01) # screen pixels per UI unit
	var gx := odds_row.global_position.x
	var div: Control = null
	for ch: Control in odds_row.get_children():
		if ch.name == "OddsDiv":
			div = ch
			continue
		var w := ch.get_combined_minimum_size().x
		ch.position.x = roundf((gx + x) * k) / k - gx # whole screen pixels: the five gems draw alike
		ch.size.x = w
		x += w + ODDS_GAP
	if div != null: # whole screen pixels, else it draws 2 or 3 px wide by chance
		var dw := maxf(roundf(k), 1.0) / k
		var mid := odds_lv.position.x + odds_lv.size.x + ODDS_GAP / 2.0
		div.size.x = dw
		div.position.x = roundf((gx + mid - dw / 2.0) * k) / k - gx
	var pad_r := ODDS_X0 + float(odds_tag.get("grow_left")) - float(odds_tag.get("grow_right"))
	var tw := x - ODDS_GAP + odds_row.position.x + pad_r
	for n: Control in [odds_btn, odds_tag, odds_fill]:
		if n != null and not is_equal_approx(n.offset_right, n.offset_left + tw):
			n.offset_right = n.offset_left + tw

func _build_menu() -> void: # s347 r4 SAMPLE: the "⋯" dropdown is gone — the gear opens the pause menu (scripts/ui/sys_menu.gd, built by app)
	pass

func _menu_btn(v: VBoxContainer, nm: String, t: String, fn: Callable) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(170, 36)
	b.pressed.connect(fn)
	v.add_child(b)
	return b

func show_menu(on: bool) -> void: # s347 r4: kept for tests/shots.gd — opens / closes the pause menu
	if app == null or app.get("sysm") == null:
		return
	if on:
		app.sysm.open_pause()
	else:
		app.sysm.close_all()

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
	if at == "xslot":
		return "x"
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
	# s342zh (owner B2): an overflow copy still counts, but a buy-merge never targets it (nothing is put on that slot by hand)
	return lv1.map(func(x): return x["ref"]).filter(func(r): return r["at"] != "xslot") if lv1.size() >= maxi(1, int(merge_need(id)) - 1) else []

func merge_targets(u: Dictionary) -> Array:
	if float(u["level"]) >= float(R.RULES()["maxLevel"]):
		return []
	var same := SH.all_units(P()).filter(func(x): return x["u"]["id"] == u["id"] and float(x["u"]["level"]) == float(u["level"]))
	return same.map(func(x): return x["ref"]) if same.size() >= int(merge_need(u["id"])) else []

# ---------- drag ----------
func drag_preview(ref: Dictionary, cell: Control = null, at: Vector2 = Vector2.ZERO) -> Control:
	if unit_at(ref) != null or shop_id(ref) != null: # s342u (owner A1 B1): one preview for every drag — card over bench/shop, creature over the board
		var dc := DRAG_CARD.new()
		dc.setup2(self, ref, cell, at)
		_dc = dc
		_sell_snap = []
		_drag_sell = false
		return dc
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
	_drag_at = Vector2(-1e6, -1e6)
	card.visible = false
	sel = null
	if app.stage != null: # r4n A (owner): the white line shows only while the detail panel is open → off on every prep unit (board + overflow x) when a drag starts
		for k in (app.stage.groups.get("prep", {}) as Dictionary).keys():
			app.stage.outline("prep", k, false)
	for k in cells: # set 403b (B12): the panel closes here → its raised card / lit tile and its merge lights go too
		var c0: Control = cells[k]
		if c0.picked or c0.mergeable or bool(c0.get_meta("pick3d", false)):
			c0.picked = false
			c0.mergeable = false
			c0.set_meta("pick3d", false)
			restyle(c0)
	_back_done()
	_held_snap = []
	_held_id = _thing(ref)
	_held_bench = _bench_uid_list()
	_ml_start(ref)
	if bench_hand != null:
		bench_hand.aim = {}
	_empty_place(ref, true)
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

# 339zzl (owner A1 B1, was: faint card / dark unit): what is held leaves an empty place. A bought shop slot and a held shop card
# look the same (dark floor + paw) · a board unit takes its shadow, chips and stars along
const BACK_S := 0.15 # a refused drop is back in its place after this
var _held_id := "" # what is held: "u<uid>" / "s<creature id>"
var _held_bench: Array = [] # uids on the bench at the pick-up
var _held_snap: Array = [] # drag_card.gd, every frame: [card form?, card top-left, creature rect, picture, flip] in canvas px
var _flying: Control = null # the creature on its way back
var _back_ref: Variant = null
var _gone: Array = [] # [node, layers] of the hidden board unit

func _thing(ref: Dictionary) -> String:
	var u: Variant = unit_at(ref)
	if u != null:
		return "u%s" % float(u["uid"])
	return "s%s" % shop_id(ref) if ref["at"] == "shop" and shop_id(ref) != null else ""

func _bench_uid_list() -> Array:
	return P()["bench"].map(func(u: Variant) -> float: return float(u["uid"]) if u != null else -1.0)

func _empty_place(ref: Dictionary, on: bool) -> void:
	var cell: Control = cells.get(_key(ref))
	if cell == null:
		return
	cell.held = on
	if ref["at"] == "shop":
		_held_floor(cell, on)
	else:
		restyle(cell)
	if ref["at"] == "board" or ref["at"] == "xslot":
		_stage_hide(ref, on)

func _held_floor(cell: Control, on: bool) -> void:
	var f: Variant = cell.get_meta("held_floor") if cell.has_meta("held_floor") else null
	if is_instance_valid(f) and f.get_parent() == cell and (on or shop_id(cell.ref) != null):
		cell.remove_child(f)
		f.queue_free()
	if cell.has_meta("held_floor"):
		cell.remove_meta("held_floor")
	if on:
		cell.set_meta("held_floor", _empty_floor(cell, cell.get_node("ShopCard")))

func _stage_hide(ref: Dictionary, on: bool) -> void: # by render layers: a summon light still running on the sprite sets its visible
	for g in _gone:
		if is_instance_valid(g[0]):
			if g[0] is VisualInstance3D:
				g[0].layers = g[1]
			else:
				g[0].visible = true
	_gone = []
	var v: Variant = app.stage.unit("prep", _key(ref)) if on and app.stage != null else null
	if not (v is Dictionary):
		return
	for n in ["spr", "shadow", "ring"]:
		if v.get(n) == null or not is_instance_valid(v[n]):
			continue
		var all: Array = [v[n]]
		all.append_array((v[n] as Node).find_children("*", "VisualInstance3D", true, false))
		for m in all:
			_gone.append([m, m.layers])
			m.layers = 0
	for nm in ["Chips_", "Stars_"]:
		var ch := unit_chips.get_node_or_null(nm + _key(ref)) as Control if unit_chips != null else null
		if ch != null and ch.visible:
			_gone.append([ch, 0])
			ch.visible = false

# let go: still in its old place = it was not taken → it goes back there · else the bench gets what is new on it
func _let_go(from: Dictionary) -> void:
	if _held_id != "" and _thing(from) == _held_id:
		_go_back(from)
		return
	_empty_place(from, false)
	if bench_hand == null or _held_snap.is_empty() or not is_inside_tree():
		return
	var b := _bench_uid_list()
	for i in b.size():
		var held: bool = "u%s" % b[i] == _held_id
		if b[i] < 0.0 or (_held_bench.has(b[i]) and not held):
			continue
		if held or from["at"] == "shop":
			bench_hand.come[b[i]] = _held_snap[1]
		elif _pos_uid.has(b[i]) and _pos_uid[b[i]].has("d"): # swapped off the board: the creature flies onto its card
			var u: Dictionary = P()["bench"][i]
			var fm: int = SHOP_CARD_GD.form_of(str(u["id"]), int(u["level"]))
			var cell: Control = cells["n_%d" % i]
			shop3d.fade_in(cell, BACK_S)
			CARD_FLY.play(_fx_layer(), SHOP_CARD_GD.unit_pic(str(u["id"]), fm), SHOP_CARD_GD.mirror_of(str(u["id"]), fm), _pos_uid[b[i]]["d"], _card_pic.bind(cell), BACK_S, Callable())

func _go_back(from: Dictionary) -> void:
	var cell: Control = cells.get(_key(from))
	if cell == null or shop3d == null or _held_snap.is_empty() or not is_inside_tree():
		_empty_place(from, false)
		return
	var is_card: bool = from["at"] == "bench" or from["at"] == "shop"
	if is_card and _held_snap[0]:
		_empty_place(from, false)
		if from["at"] == "bench" and bench_hand != null: # 339zzm: the gap closes in the same frame → the hand slides it home
			bench_hand.come[float(unit_at(from)["uid"])] = _held_snap[1]
		else:
			shop3d.slide(cell, _held_snap[1], BACK_S, true)
		return
	var tex: Texture2D = _held_snap[3]
	if tex == null:
		_empty_place(from, false)
		return
	if is_card:
		shop3d.fade_in(cell, BACK_S)
	_back_ref = from
	_flying = CARD_FLY.play(_fx_layer(), tex, _held_snap[4], CARD_FLY.fit(tex, _held_snap[2]), _card_pic.bind(cell) if is_card else _board_pic.bind(from), BACK_S, _back_done)

func _back_done() -> void:
	var b := _flying
	_flying = null
	if is_instance_valid(b):
		b.end()
	if _back_ref is Dictionary:
		var r: Dictionary = _back_ref
		_back_ref = null
		_empty_place(r, false)

func _card_pic(cell: Control) -> Rect2: # the creature as drawn on a shop / bench card (canvas px)
	var cn: Control = SHOP3D._card(cell) if is_instance_valid(cell) and cell.is_visible_in_tree() else null
	if cn == null:
		return Rect2()
	var pic := cn.get_node("Card/ClipMask/Pic") as PicBox
	var t := pic.get_global_transform_with_canvas()
	var r := pic.pic_rect()
	return Rect2(t * r.position, t.get_scale() * r.size)

func _board_pic(ref: Dictionary) -> Rect2: # the creature as drawn on the board (canvas px): its sprite without the empty edge of the frame
	var v: Variant = app.stage.unit("prep", _key(ref)) if app.stage != null else null
	if not (v is Dictionary) or not (v.get("spr") is Sprite3D):
		return Rect2()
	var r := _pic_rect(ref)
	var u := _drawn_rect(v["spr"])
	if (v["spr"] as Sprite3D).flip_h:
		u.position.x = 1.0 - u.end.x
	return Rect2(r.position + r.size * u.position, r.size * u.size)

func _fx_layer() -> CanvasLayer:
	if _fly_layer == null or not is_instance_valid(_fly_layer):
		_fly_layer = CanvasLayer.new()
		_fly_layer.layer = 60
		get_tree().root.add_child(_fly_layer)
	return _fly_layer

# s342w B1 (owner, 7 Dec — TFT-style sell zone): dragging an own unit dims the shop dock (thin dark veil) with one plate
# "ขาย +N 🪙" in the scene's chip look; the creature more than half inside the dock column = veil darker + plate grows
# (sell_over). Replaces the opaque red-bordered panel of set 213 (SellText stays hidden for the layout editor).
func shop_zone() -> Control: # s342x A1: the whole shop plate = sell zone (falls back to the dock)
	var sp := find_child("ShopPlate", true, false) as Control
	return sp if sp != null else dock

func _sell_hint(u: Variant) -> void:
	sell_hint.visible = u != null
	if u == null:
		return
	# s342x B1 (owner): veil + plate cover the whole shop incl. reroll/lock — top_level lifts it out of the Dock container
	var z := shop_zone()
	sell_hint.top_level = true
	var zt := z.get_global_transform()
	sell_hint.global_position = zt.origin
	sell_hint.scale = zt.get_scale()
	sell_hint.size = z.size
	if _sell_plate == null:
		sell_text.visible = false
		sell_hint.z_index = 5 # over the 3D shop cards (z 1–2, shop_card3d.gd)
		# s342y A1 (owner): the veil = the shop plate's own fill picture tinted dark, same NineFrame values as
		# Top/ShopPlateFill — the old box veil only covered the plate's rect, the painted plate draws past it (grow),
		# so an undimmed strip showed between the gold border and the button column (looked like a shadow)
		var src := find_child("ShopPlateFill", true, false)
		_sell_veil = NINE.new()
		_sell_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if src != null:
			for k in ["texture", "margin_px", "corner_scale", "grow_left", "grow_top", "grow_right", "grow_bottom", "texture_filter"]:
				_sell_veil.set(k, src.get(k))
		sell_hint.add_child(_sell_veil)
		# s342z A3 (owner: keep the border bright): the veil dimmed the plate's gold border too → a copy of Top/ShopPlate
		# (same NineFrame values) drawn over the veil; it turns red with the real one (sell_over)
		var eb := find_child("ShopPlate", true, false)
		_sell_edge = NINE.new()
		_sell_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if eb != null:
			for k in ["texture", "mode", "margin_px", "corner_scale", "grow_left", "grow_top", "grow_right", "grow_bottom", "texture_filter"]:
				_sell_edge.set(k, eb.get(k))
		# 339zy (owner A2): since 339zp ShopPlate's picture is body + line in one, so this copy hid the whole shop.
		# Line-only picture, same drawn size (grow_* stay copied): corners 150 px at 4.5 px per UI unit, middle stretched
		_sell_edge.texture = PANEL_LINE
		_sell_edge.mode = NineFrame.Mode.NINE
		_sell_edge.margin_px = 150.0
		_sell_edge.corner_scale = 1.0 / 4.5
		_sell_edge.open_seams = true # 339zr: no dark dots at the seams
		sell_hint.add_child(_sell_edge)
		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sell_hint.add_child(cc)
		_sell_plate = PanelContainer.new()
		_sell_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ps := StyleBoxEmpty.new()
		ps.content_margin_left = 22
		ps.content_margin_right = 22
		ps.content_margin_top = 10
		ps.content_margin_bottom = 10
		_sell_plate.add_theme_stylebox_override("panel", ps)
		cc.add_child(_sell_plate)
		# s342w b (owner A1): the painted info-box frame of the tray (m338_info fill + border, same NineFrame values as
		# Tray/Info) tinted red — was a code-drawn chip box of set 213
		# s342x A1 (owner, 7 Dec — centre was blurred): own textures baked at this plate's drawn size (151.4 x 68 units x 4.5,
		# claude/preview-set342/s342x/s342x_sell_frame.py) — m338_info was baked for Tray/Info (4.2:1) and got stretched x2
		for f in [["s342x_sell_fill", Color(1.0, 0.42, 0.40)], ["s342x_sell_border", Color(1.0, 0.36, 0.32)]]:
			var nf: Control = NINE.new()
			nf.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# s342y A1 (owner): no mipmaps — drawn at ~0.42 the GPU mixed two mip levels along the line = thick/thin steps
			nf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			nf.texture = load("res://data/ui_shop/%s.png" % f[0])
			nf.margin_px = 46.0
			nf.corner_scale = 0.222222
			nf.grow_left = 7.7 # 339zy: was 9.4 / 6.0, the text sat right of the box middle
			nf.grow_top = 6.65
			nf.grow_right = 7.7
			nf.grow_bottom = 7.35
			nf.tint = f[1]
			_sell_plate.add_child(nf)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		_sell_plate.add_child(hb)
		_sell_lbl = Label.new()
		_sell_lbl.add_theme_font_override("font", TH.font("display"))
		_sell_lbl.add_theme_font_size_override("font_size", 20)
		_sell_lbl.add_theme_color_override("font_color", SKIN.INK) # 339zy: the box is dark in both themes (light theme had dark text on it)
		hb.add_child(_sell_lbl)
		# s342z A1 (owner): word → coin → +amount ("ขาย 🪙 +N" / "Sell 🪙 +N"); the text's {coin} marks the icon spot
		var coin := TextureRect.new()
		coin.texture = load("res://data/ui_shop/coin_s336t.png")
		coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coin.custom_minimum_size = Vector2(24, 24)
		hb.add_child(coin)
		_sell_lbl2 = _sell_lbl.duplicate() as Label
		hb.add_child(_sell_lbl2)
	var parts := TH.ui_text("g_sell_drop", {"p": _n(u["paid"])}).split("{coin}")
	_sell_lbl.text = parts[0].strip_edges()
	_sell_lbl2.text = parts[1].strip_edges() if parts.size() > 1 else ""
	_sell_lbl.visible = _sell_lbl.text != ""
	_sell_lbl2.visible = _sell_lbl2.text != ""
	sell_over(false)

func sell_over(on: bool) -> void: # called by drag_card.gd when its red sell state changes
	_drag_sell = on
	sell_hint.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	if _sell_veil != null: # fill picture alpha is 0.9 → tint alpha / 0.9 keeps the old 0.42 / 0.62 darkness
		_sell_veil.set("tint", Color(0.02, 0.02, 0.05, (0.62 if on else 0.42) / 0.9))
	if _sell_plate != null:
		# s342x B1 (owner): no scale-up when red (scaled text/frame went soft) — brighter only
		_sell_plate.modulate = Color(1.15, 1.1, 1.0) if on else Color(0.9, 0.9, 0.9)
	# s342w b (owner B1): the shop's painted plate border turns red (no code-drawn line)
	var sp := find_child("ShopPlate", true, false)
	if sp != null:
		sp.set("tint", Color(1.0, 0.32, 0.28) if on else Color.WHITE)
	if _sell_edge != null:
		_sell_edge.set("tint", Color(1.0, 0.32, 0.28) if on else Color.WHITE)

func _sell_drop(ref: Dictionary) -> void: # s342w D1: pixel break-up where the creature was, then the sale
	# s342x cause (owner: no break-up at some shop spots): a release on the reroll/lock buttons or below the shop sells in
	# drag_ended, and Godot deletes the drag preview before DRAG_END → _dc was gone. Use the live preview, else the snapshot.
	if _dc != null and is_instance_valid(_dc) and _dc.has_method("pic_rect"):
		SELL_FX.spawn(get_tree().root, _dc.pic_tex(), _dc.pic_flip(), _dc.pic_rect())
	elif _sell_snap.size() == 3 and _sell_snap[0] != null:
		SELL_FX.spawn(get_tree().root, _sell_snap[0], _sell_snap[1], _sell_snap[2])
	_sell_snap = []
	_drag_sell = false
	app.do_sell(ref)

func cancel_drag() -> void: # set 403b (B6, owner A1): Esc while something is held (sys_menu.gd) = it goes back, nothing is sold
	_drag_sell = false # else a unit red over the shop is sold in drag_ended
	get_viewport().gui_cancel_drag()

func drag_ended() -> void:
	var let: Variant = _drag_from # 339zzl
	# s342w: released with the creature red (over half in the dock column) but the pointer below the dock → no drop
	# target took it (can_drop refuses while red) → sell here. Every cell gets DRAG_END; the first call does it.
	if _drag_from is Dictionary and _drag_from["at"] != "shop" and _drag_sell and not get_viewport().gui_is_drag_successful():
		var from: Dictionary = _drag_from
		_drag_from = null
		_sell_drop(from)
	_drag_sell = false
	_dc = null
	var sp := find_child("ShopPlate", true, false) # s342w b: the red shop border goes back after any drag end
	if sp != null:
		sp.set("tint", Color.WHITE)
	_sell_hint(null)
	if app.stage != null:
		app.stage.show_rims(false)
	_drag_from = null
	_hover = null
	_ml_end()
	for k in cells:
		var cell: Control = cells[k]
		if cell.mergeable or cell.drop_ok:
			cell.mergeable = false
			cell.drop_ok = false
			restyle(cell)
	_dock_style(false)
	if let is Dictionary:
		_let_go(let)

# s342ze ① (owner, 7 Dec): the flying copy starts where the drag preview is SEEN at the drop. Over the bench it is the
# card (form < 0.5) → the picture square on that card (same proportions as _pic_rect's bench card) · else the creature
# picture (drag_card pic_rect). Was: a 96-px creature square above the pointer even when the card showed (s342zd ①).
func _drag_fly_rect() -> Rect2:
	if not is_inside_tree(): # set 339zze: a drop in a test runs outside a live tree (no viewport), as in set 398
		return Rect2()
	if _dc != null and is_instance_valid(_dc) and _dc.has_method("pic_rect"):
		if float(_dc.get("_t")) >= 0.5:
			return _dc.pic_rect()
		var c3: Control = _dc.get("c3")
		if c3 != null:
			# s342ze D1 (owner, 7 Dec): the bare creature left floating on the grass looked wrong (the whole card vanished in
			# one frame) → the WHOLE card, as last drawn on screen, shrinks into the orb: crop it from the last frame
			var t := c3.get_global_transform_with_canvas()
			var a := t * Vector2.ZERO
			var b := t * c3.size
			var cr := Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (b - a).abs())
			var K := get_tree().root.get_final_transform()
			var img := get_tree().root.get_texture().get_image()
			var sr := Rect2i(Vector2i((K * cr.position).round()), Vector2i(K.basis_xform(cr.size).round())).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
			if sr.size.x > 0 and sr.size.y > 0:
				_drop_tex = ImageTexture.create_from_image(img.get_region(sr))
				return Rect2(K.affine_inverse() * Vector2(sr.position), K.affine_inverse().basis_xform(Vector2(sr.size)))
			var w := cr.size.x * 0.8 # no snapshot: the picture square on the card
			return Rect2(Vector2(cr.get_center().x - w * 0.5, cr.position.y + cr.size.y * 0.42 - w * 0.5), Vector2(w, w))
	var DCS := load("res://scripts/ui/drag_card.gd") # fallback (no preview): the old creature square above the pointer
	var mp := get_viewport().get_mouse_position()
	return Rect2(mp + Vector2(-DCS.MON_PX * 0.5, -DCS.MON_PX - DCS.LIFT), Vector2(DCS.MON_PX, DCS.MON_PX))

func can_drop(from: Dictionary, to: Dictionary) -> bool:
	if to["at"] == "xslot": # s342zh SAMPLE (owner B2): closed to the player — no drop, swap, merge or buy onto it
		return false
	if from["at"] == "shop":
		return to["at"] != "shop"
	if _drag_sell and to["at"] != "shop": # s342w: red = it will be sold, no move/swap under the pointer
		return false
	if bench_add(from, to): # set 339zze (owner A1)
		return true
	if from["at"] == "xslot" and to["at"] != "shop": # s342zh (owner B2): out = an empty slot or a same id + level unit (merge)
		var a: Variant = unit_at(from)
		var b: Variant = unit_at(to)
		return b == null or (a != null and str(b["id"]) == str(a["id"]) and float(b["level"]) == float(a["level"]))
	return true # own unit: board/bench = move/swap/merge · shop = sell

# 339zzk (owner C1): would drop_on take it? A shop card on a taken cell only merges; anything else there is refused with a
# message (can_drop stays true so the message shows)
func lands(from: Dictionary, to: Dictionary) -> bool:
	return from["at"] != "shop" or unit_at(to) == null \
		or shop_merge_targets(shop_id(from)).any(func(r: Dictionary) -> bool: return _key(r) == _key(to))

func drop_on(from: Dictionary, to: Dictionary) -> void:
	_dock_style(false)
	_drop_tex = null
	_drop_r = _drag_fly_rect() # s342zb: where the dragged copy is drawn at the drop
	var du: Variant = unit_at(from)
	_drop_uid = float(du["uid"]) if du != null else -1.0
	_drop_shop = int(from["i"]) if from["at"] == "shop" else -1
	var goal := bench_goal(from, to) # 339zzm (owner A1 D1): where the gap is, not the cell under the pointer
	if goal.has("merge"):
		_bench_moved()
		to = goal["merge"]
	elif goal.has("k"):
		if from["at"] != "bench" or int(goal["k"]) != _bench_line(null).find(du):
			app.do_insert(from, int(goal["k"]))
		return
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
		_sell_drop(from)
		return
	app.do_move(from, to)

# set 339q: the hand shows no empty slots → dropping on the hand area (not on a card) = the first free bench slot
func _free_bench() -> int:
	var b: Array = P()["bench"]
	for i in b.size():
		if b[i] == null:
			return i
	return -1

# set 339zze (owner A1 + B1, 23 Dec): with 5 cards only 7 % of the bench width was not a card, so a drop swapped or merged
# instead of adding. While a slot is free, a drop from the board / shop / overflow slot onto ANY bench card = add (free slot).
# Only a card it can merge with right now keeps its own drop. Swap = drag the bench card up onto the board unit, or a full bench.
func bench_add(from: Dictionary, to: Dictionary) -> bool:
	if to["at"] != "bench" or from["at"] == "bench" or _drag_sell or _free_bench() < 0 or unit_at(to) == null:
		return false
	var u: Variant = unit_at(from)
	if u == null and from["at"] != "shop":
		return false
	var mt: Array = shop_merge_targets(shop_id(from)) if from["at"] == "shop" else merge_targets(u)
	return not mt.any(func(r: Dictionary) -> bool: return _key(r) == _key(to))

# 339zzm (owner A1 D1, 24 Dec) — replaces the bench ↔ bench swap (339zze) and "always at the end": a card let go on the bench goes into
# the gap · over the middle of a card it can merge with = merge · a full bench + a board unit / shop card = as before (swap / merge)
func _bench_line(without: Variant) -> Array: # the bench cards from the left
	return P()["bench"].filter(func(x: Variant) -> bool: return x != null and not is_same(x, without))

func _merge_refs(from: Dictionary) -> Array: # the places it can be dropped on to merge
	var u: Variant = unit_at(from)
	var l: Array = shop_merge_targets(shop_id(from)) if from["at"] == "shop" else (merge_targets(u) if u != null else [])
	return l.filter(func(r: Dictionary) -> bool: return _key(r) != _key(from) and r["at"] != "xslot")

func bench_held() -> Dictionary: # → bench_hand.gd, every frame
	if not (_drag_from is Dictionary) or _thing(_drag_from) != _held_id:
		return {}
	var own: bool = _drag_from["at"] == "bench"
	var c3: Variant = _dc.get("c3") if is_instance_valid(_dc) else null
	return {"own": cells[_key(_drag_from)] if own else null,
		"over": not _drag_sell and (own or _free_bench() >= 0) and bench_drop.get_global_rect().has_point(_drag_at),
		"x": (c3.get_global_transform_with_canvas() * (c3.size * 0.5)).x if c3 is Control else _drag_at.x,
		"merges": _merge_refs(_drag_from).filter(func(r: Dictionary) -> bool: return r["at"] == "bench").map(func(r: Dictionary) -> Control: return cells[_key(r)])}

func bench_goal(from: Dictionary, to: Dictionary) -> Dictionary:
	if to["at"] != "bench" or _drag_sell or (from["at"] != "bench" and _free_bench() < 0):
		return {}
	if bench_hand != null and not bench_hand.aim.is_empty():
		return bench_hand.aim
	if _merge_refs(from).any(func(r: Dictionary) -> bool: return _key(r) == _key(to)): # no frame aimed yet (tests): the card under the pointer
		return {"merge": to}
	var t: Variant = unit_at(to)
	var line := _bench_line(null if from["at"] == "bench" else unit_at(from))
	return {"k": line.find(t) if t != null else P()["bench"].slice(0, int(to["i"])).filter(func(x: Variant) -> bool: return x != null).size()}

func _bench_moved() -> void: # the cards moved aside since the last render: a merge copy flies off from where it stands now
	if not is_inside_tree():
		return
	for i in P()["bench"].size():
		var u: Variant = P()["bench"][i]
		if u != null and _pos_uid.has(float(u["uid"])):
			_pos_uid[float(u["uid"])]["r"] = _pic_rect({"at": "bench", "i": float(i)})

# 339zzm (owner B1 C1 E1 + "a line as round a picked unit, not hazy"): while a unit is held, a line runs round every copy that would
# merge with it — grey = it will be 2 stars, gold = 3 stars. From the pick-up: all copies, weak · over one of them: only the ones this
# drop uses, full. The held one is lit too.
const ML_WEAK := 0.45
const ML_S := 0.12 # s, in and out
var _ml_refs: Array = [] # every copy but the held one (all_units order, as the merge picks its third copy)
var _ml_need := 3
var _ml_lv := 1 # level of the copies
var _ml_now := {} # key ("held" = in the hand) → strength now

func _ml_start(ref: Dictionary) -> void:
	_ml_end()
	var id: Variant = null
	var u: Variant = unit_at(ref)
	id = u["id"] if u != null else shop_id(ref)
	_ml_lv = int(u["level"]) if u != null else 1
	_ml_need = int(merge_need(id))
	_ml_refs = []
	if not _merge_refs(ref).is_empty():
		for x in SH.all_units(P()):
			if not is_same(x["u"], u) and x["u"]["id"] == id and int(x["u"]["level"]) == _ml_lv:
				_ml_refs.append(x["ref"])

func merge_aim() -> Variant: # the copy that letting go now would merge with
	if _drag_sell or _ml_refs.is_empty():
		return null
	if bench_drop.get_global_rect().has_point(_drag_at) and (_drag_from["at"] == "bench" or _free_bench() >= 0):
		return bench_hand.aim.get("merge")
	return _hover.ref if is_instance_valid(_hover) and _hover.mergeable and _hover.get_global_rect().has_point(_drag_at) else null

func _ml_want() -> Dictionary: # key → strength
	var out := {}
	if _drag_sell or _ml_refs.is_empty():
		return out
	var aim: Variant = merge_aim()
	out["held"] = ML_WEAK if aim == null else 1.0
	var left := _ml_need - 2 # copies used besides the held one and the one under it
	for r in _ml_refs:
		if aim == null:
			out[_key(r)] = ML_WEAK
		elif _key(r) == _key(aim):
			out[_key(r)] = 1.0
		elif left > 0:
			left -= 1
			out[_key(r)] = 1.0
	return out

func _ml_step(dt: float) -> void:
	var want := _ml_want()
	for k in want:
		if not _ml_now.has(k):
			_ml_now[k] = 0.0
	for k in _ml_now.keys():
		_ml_now[k] = move_toward(_ml_now[k], want.get(k, 0.0), dt / ML_S)
		_ml_draw(k, _ml_now[k])
		if _ml_now[k] <= 0.0:
			_ml_now.erase(k)

func _ml_draw(k: String, v: float) -> void:
	if k == "held":
		if is_instance_valid(_dc) and _dc.has_method("merge_line"):
			_dc.merge_line(v, _ml_lv)
	elif k.begins_with("n_"):
		shop3d.merge_line(cells[k], v, _ml_lv)
	elif app.stage != null:
		var s: Variant = app.stage.unit("prep", k)
		app.stage.merge_line("prep", k, v, _ml_lv, _drawn_rect(s["spr"]) if s is Dictionary and s.get("spr") is Sprite3D else Rect2(0, 0, 1, 1))

func _ml_end() -> void:
	for k in _ml_now:
		_ml_draw(k, 0.0)
	_ml_now = {}
	_ml_refs = []

func _process(dt: float) -> void:
	if _drag_from is Dictionary and not _ml_refs.is_empty():
		_ml_step(dt)

# 339zzg: the held card can go on the bench as a new card (from the shop or the board, a free slot is left)
func bench_takes() -> bool:
	return _drag_from is Dictionary and _drag_from["at"] != "bench" and not _drag_sell and _free_bench() >= 0 \
		and (_drag_from["at"] == "shop" or unit_at(_drag_from) != null) and _bench_can_drop(Vector2.ZERO, {"ref": _drag_from})

# set 339zze (owner C1): would letting go right now add the held card? → bench_hand.gd lights the whole bench
func bench_adds_now() -> bool:
	if not (_drag_from is Dictionary) or not bench_drop.get_global_rect().has_point(_drag_at):
		return false
	var p := _drag_at
	var hit: Control = null
	for c in bench_hand.cards(): # later cards draw on top, the hovered one (z 1) above all
		if c.get_global_rect().has_point(p) and (hit == null or c.z_index >= hit.z_index):
			hit = c
	return bench_add(_drag_from, hit.ref) if hit != null else _bench_can_drop(p, {"ref": _drag_from})

func _bench_can_drop(_at: Vector2, data: Variant) -> bool:
	if not (data is Dictionary and data.get("ref") is Dictionary):
		return false
	var from: Dictionary = data["ref"]
	return (from["at"] == "bench" or _free_bench() >= 0) and not _drag_sell # 339zzm: a bench card too (the gap)

func _bench_drop(_at: Vector2, data: Variant) -> void:
	if _bench_can_drop(_at, data):
		drop_on(data["ref"], {"at": "bench", "i": float(_free_bench())} if _free_bench() >= 0 else data["ref"])

func _dock_can_drop(_at: Vector2, data: Variant) -> bool:
	var ok: bool = data is Dictionary and data.get("ref") is Dictionary and data["ref"]["at"] != "shop"
	return ok

func _dock_drop(_at: Vector2, data: Variant) -> void:
	_dock_style(false)
	if data is Dictionary and data.get("ref") is Dictionary and data["ref"]["at"] != "shop":
		_sell_drop(data["ref"])

func _dock_style(sell_over: bool) -> void:
	dock.add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 2, 2, 2)) # s342w b: no code-drawn edge (sell = ShopPlate tint, sell_over)

func restyle(cell: Control) -> void:
	var ref: Dictionary = cell.ref
	if ref["at"] == "shop":
		_dock_style(cell.drop_ok)
		return
	cell.look(unit_at(ref) != null)

# ---------- tap = card ----------
func tapped(ref: Dictionary, node: Control) -> void:
	if lock_pick: # s339s SAMPLE (owner A1 B2): in pick mode a tap on a shop card = lock / unlock, nothing else opens
		if ref["at"] == "shop" and has_thing(ref):
			app.do_lock(int(ref["i"]))
		return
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

# s347 r5 C (owner): the next boss round from this round on → {r, rb} · null when no boss is left
func next_boss(st0: Variant = null) -> Variant:
	var st: Variant = st0 if st0 != null else app.P
	if not (st is Dictionary) or not st.has("round"):
		return null
	var last := R.js_i32(RB.RUN_STAGE()["settings"].get("lastStage"))
	for r in range(maxi(1, R.js_i32(st["round"])), last + 1):
		var rb: Variant = RB.run_boss_at({"round": float(r), "seed": st["seed"]})
		if rb != null:
			return {"r": r, "rb": rb}
	return null

func _toggle_boss() -> void:
	if boss_view and card.visible:
		card.visible = false
		render()
		return
	if next_boss() == null:
		return
	sel = null
	boss_view = true
	_refresh_card()
	render()

func _refresh_card() -> void:
	if boss_view: # s347 r5 C: the boss in the monster detail spot
		var nb: Variant = next_boss()
		if nb == null:
			boss_view = false
			card.visible = false
			return
		var rb: Dictionary = nb["rb"]
		var bc: Dictionary = RB.run_boss_char(rb["boss"], float(rb["k"]), null, bool(P().get("extra", false)))
		card.visible = true
		card.position = Vector2(-9999, -9999)
		dpanel.open({"c": bc, "level": 1, "perm": {}, "paid": 0, "shop": false, "gold": 0, "boss": {"b": rb["boss"], "k": rb["k"]}}, 1)
		return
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
		ctx = {"c": app.cm[u["id"]], "level": int(u["level"]), "perm": u["perm"], "paid": u["paid"], "shop": false, "merge_ok": merge_targets(u).size() > 0, "rb": app.rune_bonus_at(ref), "u": u}
	card.visible = true # s339u-detail r4k SAMPLE: no card.fill (owner J: no buy / sell / คำศัพท์) — the panel shows instead
	card.position = Vector2(-9999, -9999)
	dpanel.open(ctx, card.vl)

func _place_card(anchor: Control, up: bool) -> void:
	if dpanel != null: # s339u-detail r4k SAMPLE: the panel has its own fixed place (K1/K2); the old card stays off-screen
		card.position = Vector2(-9999, -9999)
		return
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
	if app != null and app.counting: # set 416e: the fight is being counted
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F2: # s342p d SAMPLE CHEAT (owner A1): see the ★★★ shop card
		_cheat_3star()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_F3 or e.keycode == KEY_F4): # s342zh SAMPLE: star effect again
		_star_test(e.keycode == KEY_F3)
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F6: # s342zj SAMPLE CHEAT (owner A1 B1 C1): 2-row chips
		_cheat_two_rows()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_G or e.keycode == KEY_H): # s342r ⑤ SAMPLE
		_summon_test(e.keycode == KEY_G)
		return
	if tribes_open and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not tribe_btn.get_global_rect().has_point(e.global_position) and not tribe_chips.get_global_rect().has_point(e.global_position):
			tribes_open = false
			render()
	if _drag_from != null and e is InputEventMouseMotion:
		_drag_at = e.position
		_unhover_if_left(e.global_position)
	# s347 r4: Esc, the hotkeys and the pause menu live in sys_menu.gd (its _input runs before this one)
	if card != null and card.visible and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not dpanel.get_global_rect().has_point(e.global_position): # s339u-detail r4k SAMPLE: taps on the panel keep it open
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
	# 339zzg (audit #9): a plate as wide as its text, in the middle; the income line is gone (the +n beside the gold says it)
	var up := "ร้านขึ้นเป็นระดับ "
	var said: Array = list.map(func(x: Variant) -> String: return TH.ui_text("g_shop_up", {"n": str(x).trim_prefix(up).get_slice(" ", 0)}) if str(x).begins_with(up) else TH.food(str(x))).filter(func(x: String) -> bool: return not x.begins_with("รายได้ "))
	if said.is_empty():
		return
	msg_label.text = "\n".join(PackedStringArray(said)) # set 414e: one message per line
	msg_label.visible = true
	msg_label.self_modulate.a = 0.0 # the plate shows it
	if msg_plate == null:
		msg_plate = TIP_PLATE.new()
		msg_plate.name = "MsgPlate"
		msg_plate.modulate.a = 0.0
		msg_plate.z_index = 5
		msg_bar.get_parent().add_child(msg_plate)
	msg_plate.call("even", said)
	msg_plate.call("warn", err)
	if is_inside_tree():
		var mr := msg_bar.get_global_rect()
		msg_plate.call("place", Vector2(get_viewport_rect().size.x / 2.0 - msg_plate.size.x / 2.0, mr.get_center().y - msg_plate.size.y / 2.0))
		create_tween().tween_property(msg_plate, "modulate:a", 1.0, 0.2)
	_msg_token += 1
	var tok := _msg_token
	if is_inside_tree():
		await get_tree().create_timer(3.5 if err else 2.6).timeout
		if tok == _msg_token:
			hide_msg()

func hide_msg() -> void:
	if msg_plate != null:
		if is_inside_tree():
			create_tween().tween_property(msg_plate, "modulate:a", 0.0, 0.2)
		else:
			msg_plate.modulate.a = 0.0
	_msg_token += 1
	msg_label.visible = false
	msg_label.text = ""
	_msg_style(false)

# ---------- draw P ----------
# s339n: every gold change in prep (buy · buy+merge · reroll · rune buy · sell · round start) = diff vs the last shown gold →
# one float (−n soft red / +n soft green, sign carries the meaning) + the value counts 0.15 s; round-start income arrives in one
# render → one sum (B1). Hidden prep (run end) or another run = no float, value set at once.
func _gold_show(st: Dictionary) -> void:
	var g := float(st["gold"])
	if not is_same(st, _gold_p) or not is_visible_in_tree():
		_gold_p = st
		_gold_to = g
		_gold_rd = float(st["round"])
		_gold_tick(g)
		if _gold_tw != null:
			_gold_tw.kill()
		_gf_run += 1 # s339o: cancels a float still waiting to rise (B1)
		if _gf != null:
			_gf.visible = false
		return
	var from := _gold_now
	var d := g - _gold_to
	if float(st["round"]) != _gold_rd: # s339n C1: start_round clears the leftover gold, then pays this round's income →
		_gold_rd = float(st["round"]) # float "+all of this round's gold" (one sum, B1) and the value counts 0 → new
		from = 0.0
		d = g
	_gold_to = g
	if d == 0.0:
		if _gold_tw == null or not _gold_tw.is_running():
			_gold_tick(g)
		return
	_gold_float(d, g)
	if _gold_tw != null:
		_gold_tw.kill()
	_gold_tick(from)
	_gold_tw = create_tween()
	_gold_tw.tween_method(_gold_tick, from, g, 0.15)

func _gold_tick(v: float) -> void:
	_gold_now = v
	chip_gold.text = _n(roundf(v))

# s339o A1: the float hangs on a Node2D holder (Controls snap to whole UI units = 1.87 px@1600 / 2.25 px@1920 → the rise
# was drawn as 7–9 jumps); each frame the holder lands on whole screen px → 1 px steps, glyphs stay sharp.
# s339o B1: the rise starts after the heavy frame(s) that follow a buy/reroll (53–90 ms) — waits ≥ 2 frames, then the first
# frame < 40 ms (max 5) — so the tween's first step is not a 60 ms jump. s339o E1: x from the wider of the old / new value.
func _gold_float(d: float, g: float) -> void:
	var top := top_hold
	if top == null:
		return
	if _gf == null:
		_gf_h = Node2D.new()
		_gf_h.name = "GoldFloatHold"
		top.add_child(_gf_h)
		_gf = Label.new()
		_gf.name = "GoldFloat"
		_gf.theme_type_variation = &"ShopGold" # same font (Plex SemiBold) + the gold value's Label shadow, no outline
		_gf.add_theme_font_size_override("font_size", GF_SIZE)
		_gf.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_gf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gf_h.add_child(_gf)
	if _gf_tw != null:
		_gf_tw.kill()
	_gf_run += 1
	var run := _gf_run
	var f := _gf.get_theme_font("font")
	var minus := "−" if f != null and f.has_char(0x2212) else "-"
	_gf.text = ("+" if d > 0.0 else minus) + _n(absf(d))
	_gf.add_theme_color_override("font_color", GF_GREEN if d > 0.0 else GF_RED)
	_gf.size = _gf.get_combined_minimum_size()
	_gf.position = Vector2.ZERO
	# start right of the value at its centre line (Top units), then rise; E1: right edge of the wider of old / new value text
	var inv := top.get_global_transform().affine_inverse()
	var vr := chip_gold.get_global_rect()
	var p0 := inv * vr.position
	var p1 := inv * vr.end
	var vf := chip_gold.get_theme_font("font")
	var vs := chip_gold.get_theme_font_size("font_size")
	var w_old := vf.get_string_size(chip_gold.text, HORIZONTAL_ALIGNMENT_LEFT, -1, vs).x
	var w_new := vf.get_string_size(_n(roundf(g)), HORIZONTAL_ALIGNMENT_LEFT, -1, vs).x
	var gx := p1.x + maxf(0.0, w_new - w_old) * (p1.x - p0.x) / maxf(vr.size.x, 0.001) + GF_GAP
	var y0 := (p0.y + p1.y) * 0.5 - _gf.size.y * 0.5
	_gf_x = gx
	_gf_place(y0)
	_gf.modulate.a = 1.0
	_gf.visible = true
	# B1: hold still through the heavy frame(s) after the action
	var n := 0
	while true:
		var t0 := Time.get_ticks_usec()
		await get_tree().process_frame
		if run != _gf_run:
			return
		n += 1
		if (n >= 2 and Time.get_ticks_usec() - t0 < 40000) or n >= 5:
			break
	_gf_tw = create_tween()
	_gf_tw.tween_method(_gf_place, y0, y0 - GF_RISE, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_gf_tw.parallel().tween_property(_gf, "modulate:a", 0.35, 0.45).set_delay(0.25)
	_gf_tw.tween_property(_gf, "modulate:a", 0.0, 0.15)
	_gf_tw.tween_callback(func() -> void: _gf.visible = false)

# s339o A1: holder at (x, y) Top units, rounded to whole screen px
func _gf_place(y: float) -> void:
	var m := SHOP_CARD_GD.px_xform(top_hold)
	_gf_h.position = m.affine_inverse() * (m * Vector2(_gf_x, y)).round()

static func _n(x: Variant) -> String:
	var f := float(x)
	return str(int(f)) if f == floorf(f) else str(f)

# s342p d SAMPLE CHEAT (sample s342h/g only, never port): the first shop card's creature → 2× Lv2 + 2× Lv1 on empty bench
# slots + 50 gold, so that card shows ★★★ (buy → 3rd Lv2 → drag-merge to Lv3). Needs 4 empty bench slots.
func _cheat_3star() -> void:
	var st: Dictionary = P()
	var id: Variant = null
	for s in st["shop"]:
		if s.get("id") != null:
			id = s["id"]
			break
	if id == null:
		return
	var free := []
	for i in st["bench"].size():
		if st["bench"][i] == null:
			free.append(i)
	if free.size() < 4:
		print("cheat F2: need 4 empty bench slots, have %d" % free.size())
		return
	var pr := float(app.cm[id]["price"])
	for k in 4:
		var lv := 2.0 if k < 2 else 1.0
		st["bench"][free[k]] = {"uid": st["uid"], "id": id, "level": lv, "perm": {}, "paid": pr * (3.0 if lv == 2.0 else 1.0)}
		st["uid"] = float(st["uid"]) + 1.0
	st["gold"] = float(st["gold"]) + 50.0
	render()

# s342zj SAMPLE CHEAT (owner A1 B1 C1, sample s342h/g only, never port): F6 = test the 2-row board stat chips —
# PL-7 Lv1 on the first empty board slot + PL-7 Lv1 on the first empty bench slot + first shop card = PL-7 + 50 gold
# (buy that card → 3 copies → Lv2 → the level-up stars land on a 2-row unit).
# s342zl (owner A1 C1): with the set 326 G1 rule (4 chips per row) no creature has 2 rows, so F6 also switches on the
# display-only test stats (card_vals chip_test: PL-7 shows 7 chips = 4 bottom + 3 above; the fight is unchanged).
func _cheat_two_rows() -> void:
	var st: Dictionary = P()
	var id := CHIP_TEST_ID
	if not app.cm.has(id):
		app.say_err("F6: ไม่พบ PL-7 ในข้อมูล")
		return
	chip_test = true
	var spot: Variant = null
	for row in 3:
		for lane in 2:
			if spot == null and st["board"][row][lane] == null:
				spot = {"at": "board", "row": float(row), "lane": float(lane)}
	var bn: Variant = SH.first_empty_bench(st)
	if spot == null or bn == null:
		app.say_err("F6: ต้องมีช่องว่างบนสนาม 1 ช่อง + ม้านั่ง 1 ช่อง")
		return
	var pr := float(app.cm[id]["price"])
	for ref in [spot, bn]:
		SH.put(st, ref, {"uid": st["uid"], "id": id, "level": 1.0, "perm": {}, "paid": pr})
		st["uid"] = float(st["uid"]) + 1.0
	if st["shop"].size() > 0:
		st["shop"][0] = {"id": id, "locked": false}
	st["gold"] = float(st["gold"]) + 50.0
	render()

func render() -> void:
	var st := P()
	_merge_fly_start(st)
	_snap_pos.call_deferred()
	_place_cells_later.call_deferred() # s347 r7 B1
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
	_gold_show(st)
	var inc := _n(SH.base_income_at(float(st["round"]) + 1.0))
	next_gold.text = TH.ui_text("g_next_gold", {"g": inc})
	var gchip := chip_gold.get_parent() as Control
	if gchip != null:
		var gl := [TH.ui_text("g_gold_win", {"b": _n(S["winBonus"])})] if float(S["winBonus"]) != 0.0 else []
		gl.append(TH.ui_text("g_gold_keep"))
		HOVER.attach(gchip, func() -> Array: return [COIN_TEX, TH.ui_text("g_next_gold", {"g": inc}).strip_edges(), gl])
	# set 212: tribe chip row (shape + count/next step, reached = yellow) · rune button: count + warning when a held rune does nothing
	var entries := SH.team_entries(st)
	var counts: Dictionary = app.board_tribes(st)   # set 407n (owner A1): foods that add to a tribe count here too, as in the fight
	var steps := T.tribe_steps(counts)
	var have := counts.keys().filter(func(t): return float(counts[t]) > 0.0)
	have.sort_custom(func(a, b): return float(counts[a]) > float(counts[b]))
	_fill_tribe_row(counts, steps, have)
	var held := 0
	for id in st["rn"]["bag"]:
		if float(st["rn"]["bag"][id]) > 0.0:
			held += 1
	var unworn := RR.rn_unworn(st).size()
	btn_runes.text = "%d" % held + (" " + TH.ui_text("not_worn_n", {"n": unworn}) if unworn > 0 else "")
	# enemy strength / boss chip (web diffInfo) · replay count (web replayBtn, shown once a match was played)
	btn_diff.text = TH.ui_text("foe_boss", {"b": RB.shown_name(rb["boss"])}) if rb != null else _n(BT.foe_want_pct(bool(st["extra"]))) + "%"
	btn_replay.visible = false # s347 r5: the left-column replay box replaces the "▶ n" chip
	side_replay.disabled = app.replays.size() == 0
	side_replay.modulate.a = 1.0 if app.replays.size() > 0 else 0.45
	var nb: Variant = next_boss(st)
	var bd: int = -1 if nb == null else int(nb["r"]) - R.js_i32(st["round"])
	boss_cnt.text = str(bd) if bd > 0 else "" # r5b B1: no number on the boss round itself
	btn_replay.text = "▶ %d" % app.replays.size()
	btn_hi.visible = hi_tribe != null
	if hi_tribe != null:
		btn_hi.text = TH.ui_text("hi_on", {"t": _tribe_nm(hi_tribe)}) + " ✕"
	# shop tray (set 207 P3/B1 · P4/C1)
	var free: float = float(st["rn"]["free"])
	reroll_t.text = TH.ui_text("g_reroll_free", {"n": _n(free)}) if free > 0.0 else _n(S["rerollCost"])
	reroll_coin.visible = free <= 0.0
	_lock_look() # set 323 (note 300 bug): the padlock follows the shop on every render, not only on press
	btn_reroll.disabled = (free <= 0.0 and float(st["gold"]) < float(S["rerollCost"])) or bool(st["over"]) or shop_full_locked() # s339q R1 (owner B1)
	if free <= 0.0 and float(st["gold"]) < float(S["rerollCost"]): # s339p SAMPLE (owner E1 F2): price red when gold is short (button stays off)
		reroll_t.add_theme_color_override("font_color", GF_RED)
	else:
		reroll_t.remove_theme_color_override("font_color")
	_reroll_look(free <= 0.0 and float(st["gold"]) < float(S["rerollCost"])) # s339x H
	_fill_odds(SH.shop_lv_of(st))
	_sync_shop(st["shop"].size())
	for i in st["shop"].size():
		_fill_shop(cells["s_%d" % i], i)
	_deal_swing(st)
	for c in shop_row.get_children():
		_fit_card(c)
	for row in 3:
		for lane in 2:
			_fill_unit(cells["b_%d_%d" % [row, lane]], {"at": "board", "row": float(row), "lane": float(lane)})
	_fill_unit(cells["x"], {"at": "xslot"})
	_stage_units()
	for i in st["bench"].size():
		_fill_unit(cells["n_%d" % i], {"at": "bench", "i": float(i)})
		if bench_hand != null: # set 339q (339m E3): no empty slots in the hand
			(cells["n_%d" % i] as Control).visible = st["bench"][i] != null
	_bench_merge_fx(st)
	if round_box != null: # set 339q: wins / lives change → the water splashes and flows (round_box.gd setters)
		round_box.set("tip_lang", "en" if TH.lang == "en" else "th")
		round_box.set("lang", "en" if TH.lang == "en" else "th") # 339zt: the word over the round number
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
	var xs_on: bool = st.get("xs") != null # s342zf SAMPLE (owner C1): a unit on the overflow slot = grey Fight + warning
	_fit_fight()
	btn_fight.disabled = bool(st["over"]) # 339zs: a unit on the rest slot only looks off, the press must come through (message)
	var ff := btn_fight.get_node_or_null("Frame")
	if ff != null:
		if not ff.has_meta("hover0"):
			ff.set_meta("hover0", ff.get("hover_gain"))
		ff.set("tint", ff.get("disabled_tint") if xs_on else Color.WHITE)
		ff.set("hover_gain", 1.0 if xs_on else ff.get_meta("hover0"))
	if _grey_mat == null: # s342zf: real grey (a tint alone kept the plate blue) — the plate + its frame / swords pictures
		var sh := Shader.new()
		sh.code = "shader_type canvas_item;
void fragment() { vec4 c = texture(TEXTURE, UV) * COLOR; COLOR = vec4(vec3(dot(c.rgb, vec3(0.299, 0.587, 0.114))), c.a); }"
		_grey_mat = ShaderMaterial.new()
		_grey_mat.shader = sh
		for n in ["Frame", "Swords"]:
			var ch := btn_fight.get_node_or_null(n) as CanvasItem
			if ch != null:
				ch.use_parent_material = true
	btn_fight.material = _grey_mat if xs_on else null
	btn_fight.modulate = Color(0.55, 0.55, 0.55, 1) if xs_on else Color.WHITE
	xs_label.visible = xs_on
	if app.stage != null and app.stage.has_method("xs_mark"):
		app.stage.xs_mark(xs_on)
	if app.confirm_empty and entries.is_empty() and not xs_on: # 339zs (owner B1): up as long as the button says "ยืนยันสู้"
		_fight_msg("fight_warn_empty", 0.0)
	elif not xs_on or _fight_tw == null: # the rest slot is free again, or its time is over
		_fight_msg_off()
	btn_lock.disabled = bool(st["over"])
	if card.visible:
		_refresh_card()

# s339p SAMPLE (owner C1): while held, every child of the button (frame, fill, icon, text) sinks PRESS_DY and darkens; release = back.
func _press_look(b: BaseButton) -> void:
	var held := {}
	b.button_down.connect(func() -> void:
		if not held.is_empty() or (b == btn_fight and app.P.get("xs") != null): # the black button stays still (339zs)
			return
		for ch in b.get_children():
			if ch is Control:
				held[ch] = (ch as Control).modulate
				(ch as Control).position.y += PRESS_DY
				(ch as Control).modulate = (ch as Control).modulate * PRESS_DIM)
	b.button_up.connect(func() -> void:
		for ch in held:
			if is_instance_valid(ch):
				(ch as Control).position.y -= PRESS_DY
				(ch as Control).modulate = held[ch]
		held.clear())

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
		if ch != cn and not ch.is_in_group(SHOP3D.GROUP): # s342r ④: the bench 3D card stays (shop_card3d.gd owns it)
			cell.remove_child(ch)
			ch.queue_free()
	var u: Variant = unit_at(ref)
	cell.picked = sel != null and u != null and sel.has("uid") and float(sel["uid"]) == float(u["uid"])
	cell.set_meta("pick3d", cell.picked) # r4m A3: the open bench card pops up
	cell.set_meta("uid", float(u["uid"]) if u != null else -1.0) # 339zzl: bench_hand.gd follows the unit, not the slot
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
	# s342r ④ (owner C1): level stars = the shop's star row on the top frame line (with its shine; ★★ grey · ★★★ gold) instead
	# of the old overlay · glow + sway like the shop: gold up-star glow = can merge now · pale duplicate glow = another copy owned
	var lvl := int(u["level"])
	cn.fill(c, vals_now(c, lvl, u["perm"]), false, false, lvl > 1, lvl, true) # s342t: bench = level stars · 339zzp: with the permanent bonuses (runes count only on the field)
	var mt := merge_targets(u)
	var twin := SH.all_units(P()).filter(func(x): return x["u"]["id"] == u["id"] and float(x["u"]["uid"]) != float(u["uid"])).size() > 0
	var gk := 2 if mt.size() > 0 else (1 if twin else 0)
	cell.set_meta("g3d", [gk, gk > 0])
	var ov := Control.new() # the cell is a container: overlays sit in a free holder
	ov.name = "Over"
	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.z_index = 3 # over the bench 3D card
	cell.add_child(ov)
	var worn: Array = app.runes_on(u)
	if worn.size() > 0:
		var rm := TH.label("◆%d" % worn.size(), 11, "r-epic", "body_b")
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
	var fm: int = SC.form_of(str(u["id"]), int(u["level"])) # set 339zzc
	pic.texture = SC.unit_pic(str(u["id"]), fm)
	pic.flip_h = SC.mirror_of(str(u["id"]), fm)
	var stl := UV.stars(int(u["level"]), 9)
	stl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lv.add_child(stl)

# s339x H (owner): Reroll off = name, coin and icon as dark as the frame; the price dims too unless it is red (gold short).
# self_modulate: _press_look keeps / restores modulate while the button is held, so the two never overwrite each other.
func _reroll_look(price_red: bool) -> void:
	var off := OFF_DIM if btn_reroll.disabled else Color.WHITE
	for n in ["Row/Name", "Row/Coin", "RerollIcon"]:
		var c := btn_reroll.get_node_or_null(n) as CanvasItem
		if c != null:
			c.self_modulate = off
	reroll_t.self_modulate = Color.WHITE if price_red else off

# 339zs (owner 339z A1): swords + gap + text = one group in the middle of the button, for every text and language
func _fit_fight() -> void:
	var sw := btn_fight.get_node_or_null("Swords") as Control
	if sw == null or not is_inside_tree(): # outside the tree the theme font is not there yet: wrong widths (resized / render call again)
		return
	var x := (btn_fight.size.x - (sw.size.x + FIGHT_GAP + _txt_w(fight_t, fight_t.text))) / 2.0
	sw.position.x = x
	fight_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	fight_t.autowrap_mode = TextServer.AUTOWRAP_OFF
	fight_t.offset_left = x + sw.size.x + FIGHT_GAP
	fight_t.offset_right = 0.0

# 339zs: the message over the Fight button. secs 0 = stays until render() takes it away
func _fight_msg(key: String, secs: float) -> void:
	_fight_msg_off()
	fight_warn.call("fill", T_WARN, TH.ui_text(key))
	fight_warn.visible = true
	_place_fight_msg.call_deferred()
	if secs > 0.0:
		_fight_tw = create_tween()
		_fight_tw.tween_interval(secs)
		_fight_tw.tween_property(fight_warn, "modulate:a", 0.0, 0.25)
		_fight_tw.tween_callback(_fight_msg_off)

func _fight_msg_off() -> void:
	if _fight_tw != null:
		_fight_tw.kill()
		_fight_tw = null
	fight_warn.visible = false
	fight_warn.modulate.a = 1.0

func fight_msg_xs() -> void: # app._on_fight: pressed while a unit waits on the rest slot
	_fight_msg("fight_warn_xs", FIGHT_MSG_S)

func _place_fight_msg() -> void: # centred on the Fight button, never closer than 4 units to the screen's right edge
	if not is_inside_tree():
		return
	var gr := btn_fight.get_global_rect()
	var x := minf(gr.get_center().x - fight_warn.size.x / 2.0, get_viewport_rect().size.x - 4.0 - fight_warn.size.x)
	fight_warn.call("place", Vector2(x, gr.position.y - FIGHT_MSG_GAP - fight_warn.size.y))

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
				list.append({"id": "b_%d_%d" % [row, lane], "side": 0, "row": row, "lane": lane, "c": app.cm[u["id"]], "level": int(u["level"]), "uid": float(u["uid"])})
	var xu: Variant = P().get("xs") # s342zf: the overflow unit stands on the stage too (row -1)
	if xu is Dictionary:
		list.append({"id": "x", "side": 0, "row": -1, "lane": -1, "c": app.cm[xu["id"]], "level": int(xu["level"]), "uid": float(xu["uid"])})
	# r4r E2 (owner A1 B1): same units (spot, creature, level, uid) on the same stage, its sprites still there → keep them
	# and their stat chips (no rebuild); a summon / merge light running on a kept sprite plays to its end (B1)
	var sig := [st.get_instance_id(), st.arena_loaded, chip_test, long_test]
	for it in list:
		sig.append([str(it["id"]), int(it["row"]), int(it["lane"]), str(it["c"].get("id")), int(it["level"]), float(it["uid"])])
	var stale := _old_lv_step(st, list)
	var keep := _e2_same("stage", sig) and _stage_intact(st, list) and not stale
	var look := list # as shown: a unit that waits for its light keeps its old level (the key above holds the real one → no rebuild meanwhile)
	if not keep:
		st.set_units("prep", list)
		if not _old_lv.is_empty():
			look = list.map(func(x: Dictionary) -> Dictionary: return _as_shown(x))
			for i in list.size():
				if int(look[i]["level"]) != int(list[i]["level"]): # the new form was built just now = its picture + shadow are ready for the burst
					var nv: Dictionary = st.unit("prep", list[i]["id"])
					_old_lv[float(list[i]["uid"])]["tex"] = nv["spr"].texture
					_drawn_rect(nv["spr"])
					st.add_unit("prep", look[i])
	for it in list: # r4m B1 (cause fix 9 Dec): white line around the picked board unit AFTER the sprites are rebuilt (set_units frees the old ones)
		st.outline("prep", it["id"], sel != null and sel.has("uid") and float(sel["uid"]) == float(it["uid"]))
	var now := {} # s342r ⑤ / s342s SAMPLE (owner A1): a unit new on the board (bought / moved up from the bench) = summon light
	# (style 3, owner swap s342s) · a unit already on the board whose level went up (merge kept its uid) = merge light (style 2)
	# s342v (owner A1 C1, 7 Dec): a unit moved to another board spot (drag, swap = both units) = summon light too
	var hid := [] # s342zg (owner A1 C1): merge results new on the board, hidden until their copies arrive
	for it in list:
		now[it["uid"]] = [it["level"], it["row"], it["lane"]]
		if _board_uids is Dictionary:
			var old: Variant = (_board_uids as Dictionary).get(it["uid"])
			var came: bool = old != null and int(it["level"]) > int(old[0]) and not _old_lv.has(float(it["uid"])) # 339zzm-2: the result left the rest slot for a tile = it comes in with the light too
			if (old == null or came) and _merge_wait.has(float(it["uid"])):
				# s342zg: a merge result that came from the bench (s342zf: results go to the board) = a merge, not a summon →
				# no ring rise now; the slot stays empty while the copies fly, then the merge light (style 2) brings it in
				var v: Variant = st.unit("prep", it["id"])
				if v is Dictionary:
					for n in ["spr", "shadow", "ring"]:
						if v.get(n) != null and is_instance_valid(v[n]):
							v[n].visible = false
				hid.append(str(it["id"]))
				_star_hold[float(it["uid"])] = true # s342zh
				_later(float(it["uid"]), _merge_reveal.bind(it))
			elif old == null:
				_summon(it, 3)
			elif int(it["level"]) > int(old[0]):
				_later(float(it["uid"]), _level_up.bind(it))
			elif int(it["row"]) != int(old[1]) or int(it["lane"]) != int(old[2]):
				_summon(it, 3)
	_board_uids = now
	if not keep:
		_unit_chips(look)
	else:
		_new_vals(list)
	for id in hid: # s342zg C1: its stat chips wait too
		var ch := unit_chips.get_node_or_null("Chips_" + id) as Control if unit_chips != null else null
		if ch != null:
			ch.visible = false
	for it in list:
		var cell: Control = cells[it["id"]]
		st.shade("prep", it["id"], cell.hi < 0)

# 339zzm-2: which board units still show their old level. true = one stopped waiting without its light (moved, sold, another run, too late) → rebuild
func _old_lv_step(st: Node3D, list: Array) -> bool:
	var now := Time.get_ticks_msec()
	var here := {}
	for it in list:
		var uid := float(it["uid"])
		here[uid] = it
		var old: Variant = (_board_uids as Dictionary).get(it["uid"]) if _board_uids is Dictionary else null
		if old != null and int(it["level"]) > int(old[0]) and int(it["row"]) == int(old[1]) and int(it["lane"]) == int(old[2]):
			var lv := int(_old_lv[uid]["lv"]) if _old_lv.has(uid) else int(old[0]) # a second merge before the first light: still the oldest form
			_old_lv[uid] = {"lv": lv, "to": int(it["level"]), "k": str(it["id"]), "st": st.get_instance_id(), "until": now + OLD_LV_MS}
	var stale := false
	for uid in _old_lv.keys():
		var e: Dictionary = _old_lv[uid]
		var it: Variant = here.get(uid)
		if it == null or str(it["id"]) != str(e["k"]) or int(it["level"]) != int(e["to"]) or int(e["st"]) != st.get_instance_id() or now > int(e["until"]):
			_old_lv.erase(uid)
			stale = true
	return stale

func _as_shown(it: Dictionary) -> Dictionary:
	var e: Variant = _old_lv.get(float(it["uid"]))
	if e == null:
		return it
	var o := it.duplicate()
	o["level"] = int(e["lv"])
	return o

# the unit turns into its new form now: sprite, shadow, ring, chips, tap box
func _form_set(it: Dictionary) -> void:
	var uid := float(it["uid"])
	var st: Node3D = app.stage
	if int(_old_lv[uid]["to"]) > int(it["level"]): # a second merge is on its way: this level until then
		_old_lv[uid]["lv"] = int(it["level"])
	else:
		_old_lv.erase(uid)
	st.add_unit("prep", it)
	st.outline("prep", it["id"], sel != null and sel.has("uid") and float(sel["uid"]) == uid)
	st.shade("prep", it["id"], cells[it["id"]].hi < 0)
	for nm in ["Chips_", "Stars_"]:
		var ch := unit_chips.get_node_or_null(nm + str(it["id"])) if unit_chips != null else null
		if ch != null:
			unit_chips.remove_child(ch)
			ch.queue_free()
	_unit_chip_row(it)
	_chips_place()
	_snap_unit(_ref_of(it))
	_place_cells_later.call_deferred()

func _ref_of(it: Dictionary) -> Dictionary:
	return {"at": "xslot"} if str(it["id"]) == "x" else {"at": "board", "row": float(it["row"]), "lane": float(it["lane"])}

func _form_burst(it: Dictionary) -> Variant: # summon_fx at the burst → the new sprite, null when the unit is not there any more
	var uid := float(it["uid"])
	if not _old_lv.has(uid) or app.stage == null:
		return null
	_star_hold[uid] = true # s342zh: its new stars wait for the star effect
	_form_set(it)
	_star_fx(it, STAR_FX.BURST_T)
	return app.stage.unit("prep", it["id"])["spr"]

func _show_stars(uid: float) -> void: # the star row of this unit, wherever it stands by now
	_star_hold.erase(uid)
	var at: Variant = (_board_uids as Dictionary).get(uid) if _board_uids is Dictionary else null
	if at == null or unit_chips == null:
		return
	var row := unit_chips.get_node_or_null("Stars_" + ("x" if int(at[1]) < 0 else "b_%d_%d" % [int(at[1]), int(at[2])])) as Control
	if row != null:
		row.visible = true

# r4r E2: the stage still holds exactly these prep units with live sprites (else rebuild)
func _stage_intact(st: Node3D, list: Array) -> bool:
	if st.count("prep") != list.size():
		return false
	for it in list:
		var v: Variant = st.unit("prep", it["id"])
		if not (v is Dictionary) or not is_instance_valid(v.get("spr")):
			return false
	if unit_chips != null and unit_chips.get_child_count() < list.size():
		return false
	return true

# s342s SAMPLE (owner B2): a bench unit whose level went up (merge onto it) → merge light on its card
func _bench_merge_fx(st: Dictionary) -> void:
	var now := {}
	for i in st["bench"].size():
		var u: Variant = st["bench"][i]
		if u == null:
			continue
		now[u["uid"]] = int(u["level"])
		if _bench_uids is Dictionary:
			var old: Variant = (_bench_uids as Dictionary).get(u["uid"])
			if old != null and int(u["level"]) > int(old):
				_later(float(u["uid"]), _merge_card.bind(i, u))
	_bench_uids = now

# s342zg SAMPLE (owner C1): the last copy arrived → shadow, ring + chips back, merge light (style 2 hides the sprite, then bursts it in)
func _merge_reveal(it: Dictionary) -> void:
	if app.stage == null:
		return
	var v: Variant = app.stage.unit("prep", it["id"])
	var here: bool = app.stage.shown == "prep"
	if v is Dictionary:
		for n in ["shadow", "ring"]:
			if v.get(n) != null and is_instance_valid(v[n]):
				v[n].visible = here
	var ch := unit_chips.get_node_or_null("Chips_" + str(it["id"])) as Control if unit_chips != null else null
	if ch != null:
		ch.visible = true
	if not here: # 339zzm-2: the fight began while the copies flew → no light, show_group brings the unit back
		_show_stars(float(it["uid"]))
		return
	_star_fx(it) # s342zh: before the merge light touches the sprite (head point = its rest pose)
	_summon(it, 2)

# s342zh SAMPLE: a board unit whose level went up in place (merge onto it) → star effect + merge light
# 339zzm-2 (owner B1 C1): the old form stands on; at the burst _form_burst puts the new one there
func _level_up(it: Dictionary) -> void:
	if app.stage == null or not _old_lv.has(float(it["uid"])): # moved, sold, another run: it shows its real form already
		return
	if app.stage.shown != "prep": # the fight began while the copies flew
		_form_set(it)
		return
	_summon(it, 2, _form_burst.bind(it))

# s342zh SAMPLE (owner ②): the level-up star effect from the orb burst / the head to the unit's star row
func _star_fx(it: Dictionary, t0 := 0.0) -> void:
	var uid := float(it.get("uid", -1.0))
	var st: Node3D = app.stage
	var v: Variant = st.unit("prep", it["id"]) if st != null else null
	if not (v is Dictionary) or star_layer == null or int(it["level"]) < 2:
		_star_hold.erase(uid)
		return
	var o := board_grid.get_global_rect().position
	var base: Vector3 = ST3D.slot_pos(0, int(it["row"]), int(it["lane"]))
	var mid := base + Vector3(0, 0.6, 0)
	var top := base + Vector3(0, 1.2, 0)
	var spr: Variant = v.get("spr")
	if spr is Sprite3D and is_instance_valid(spr): # the frame has empty space around the creature → use its drawn pixels
		var s3 := spr as Sprite3D
		var ab: AABB = s3.get_aabb()
		var gt: Transform3D = s3.global_transform
		var ur: Rect2 = _drawn_rect(s3) # 0..1 of the frame, y down
		var cx := ab.position.x + ab.size.x * (ur.position.x + ur.size.x / 2.0)
		if s3.flip_h:
			cx = -cx
		var ty := ab.end.y - ab.size.y * ur.position.y
		var by := ab.end.y - ab.size.y * ur.end.y
		mid = gt * Vector3(cx, (ty + by) / 2.0, 0.0)
		top = gt * Vector3(cx, ty, 0.0)
	var id := str(it["id"])
	STAR_FX.play(star_layer, id, int(it["level"]), st.on_screen(mid) - o, st.on_screen(top) - o, _show_stars.bind(uid), t0)

static var _drawn := {} # s342zh: texture id → drawn-pixel rect of frame 0 (0..1)
static func _drawn_rect(s3: Sprite3D) -> Rect2:
	var tex := s3.texture
	if tex == null:
		return Rect2(0, 0, 1, 1)
	var k := tex.get_rid().get_id()
	if not _drawn.has(k):
		var r := Rect2(0, 0, 1, 1)
		var im := tex.get_image()
		if im != null:
			if im.is_compressed():
				im.decompress()
			var fw := im.get_width() / maxi(1, s3.hframes)
			var fh := im.get_height()
			var ur := im.get_region(Rect2i(0, 0, fw, fh)).get_used_rect()
			if ur.size.x > 0:
				r = Rect2(float(ur.position.x) / fw, float(ur.position.y) / fh, float(ur.size.x) / fw, float(ur.size.y) / fh)
		_drawn[k] = r
	return _drawn[k]

func _star_test(_next: bool) -> void: # s342zh SAMPLE keys: F3 / F4 = play the star effect again (first Lv2+ board unit; one style since 339l)
	get_window().title = "s342zh  star effect  (F3 / F4 = again)"
	var list := []
	for row in 3:
		for lane in 2:
			var u: Variant = unit_at({"at": "board", "row": float(row), "lane": float(lane)})
			if u != null and int(u["level"]) >= 2:
				list.append({"id": "b_%d_%d" % [row, lane], "row": row, "lane": lane, "c": app.cm[u["id"]], "level": int(u["level"]), "uid": float(u["uid"])})
	if list.is_empty():
		app.say_err("ไม่มีตัวเลเวล 2+ บนสนาม (F2 = ทางลัดซื้อ ★★★)")
		return
	var it: Dictionary = list[0]
	_old_lv[float(it["uid"])] = {"lv": int(it["level"]) - 1, "to": int(it["level"]), "k": str(it["id"]), "st": app.stage.get_instance_id(), "until": Time.get_ticks_msec() + OLD_LV_MS}
	_level_up(it)

# s342zb SAMPLE (owner C): the merge light waits until the flying copies arrive
func _later(uid: float, f: Callable) -> void:
	if _merge_wait.has(uid):
		(_merge_wait[uid] as Array).append(f)
	else:
		f.call()

func _unit_refs(st: Dictionary) -> Array:
	var out := []
	for row in 3:
		for lane in 2:
			out.append({"at": "board", "row": float(row), "lane": float(lane)})
	for i in st["bench"].size():
		out.append({"at": "bench", "i": float(i)})
	out.append({"at": "xslot"})
	return out

# a unit whose level went up = merge → every copy that left (board / bench / the shop card just bought) flies into it
func _merge_fly_start(st: Dictionary) -> void:
	_merge_wait = {}
	if _pos_uid.is_empty():
		return
	var now := {}
	for ref in _unit_refs(st):
		var u: Variant = unit_at(ref)
		if u != null:
			now[float(u["uid"])] = [str(u["id"]), int(u["level"]), ref]
	for uid in now:
		var o: Variant = _pos_uid.get(uid)
		if o == null or int(now[uid][1]) <= int(o["lv"]):
			continue
		var id: String = now[uid][0]
		var froms := []
		if o.has("k") and str(o["k"]) != _key(now[uid][2]): # s342zg (owner B1): the unit that stays moved (bench → board /
			froms.append(o) # overflow slot, s342zf rule) → its own card flies in too, from where it stood
		for ou in _pos_uid:
			if not now.has(ou) and _pos_uid[ou]["id"] == id:
				froms.append({"r": _drop_r, "tex": _drop_tex} if ou == _drop_uid else _pos_uid[ou])
		for si in _pos_shop.size():
			if _pos_shop[si]["id"] == id and (si >= st["shop"].size() or str(shop_id({"at": "shop", "i": float(si)})) != id):
				froms.append({"r": _drop_r, "tex": _drop_tex} if si == _drop_shop else _pos_shop[si])
		if froms.is_empty():
			continue
		var cb := [] # same Array object: _later fills it during this render, the last copy runs it
		_merge_wait[uid] = cb
		if shop3d != null:
			shop3d.bench_wait(true) # 339zzl (owner D1)
		_fly_go.call_deferred(now[uid][2], id, froms, cb)
	_drop_uid = -1.0
	_drop_shop = -1

func _fly_go(ref: Dictionary, id: String, froms: Array, done: Array) -> void:
	# s342ze ② (owner C1, 7 Dec): aim only after the bench hand has re-laid out. process_frame fires BEFORE the nodes'
	# _process, so bench_hand.gd moves the cards later in that frame → measured 1 frame after the merge = the old spot
	# (s342zd: aim x 478 vs real 427). Wait until the target rect holds still for 1 frame (max 20 frames).
	var to := _pic_rect(ref)
	var go := func() -> void: shop3d.bench_wait(false)
	var sp: Array = TH.TRIBE_SHAPE.get(app.cm[id].get("tribe"), ["square", "mute"])
	var fl := []
	for k in froms.size():
		var fr: Dictionary = froms[k]
		fl.append(MFLY.play(_fx_layer(), id, fr["r"], to.get_center(), TH.c(sp[1]), MFLY.GAP_S * float(k), done if k == froms.size() - 1 else [],
			fr.get("tex"), bool(fr.get("flip", false)), go if k == froms.size() - 1 else Callable()))
	var nf := 0
	for i in 20:
		await get_tree().process_frame
		var r2 := _pic_rect(ref)
		nf = i + 1
		if i > 0 and r2.is_equal_approx(to):
			break
		to = r2
	for f in fl:
		if is_instance_valid(f):
			if to.size.x > 0.0:
				f._to = to.get_center()
			else: # the place is not on screen any more: no flight, only the result
				f._t = 99.0

# creature picture rect in canvas px: board = its 3D sprite on screen · bench / shop card = a square on the card's upper part
func _pic_rect(ref: Dictionary) -> Rect2:
	if ref["at"] == "board" or ref["at"] == "xslot":
		var v: Variant = app.stage.unit("prep", _key(ref))
		var cam := get_viewport().get_camera_3d()
		if not (v is Dictionary) or cam == null or not (v.get("spr") is Node3D):
			return Rect2()
		var spr: VisualInstance3D = v["spr"]
		var bb := spr.get_aabb()
		# s342zc (owner: copies flew in from odd directions): a summon light running on this sprite holds it sunk below
		# its spot (summon_fx home - tall, rising over 1 s) → measure it where it rests (summon home), not where it is now
		var xf := spr.global_transform
		for n in SUMMON._live:
			if is_instance_valid(n) and n.spr == spr:
				xf.origin = spr.get_parent().global_transform * n.home
		var r := Rect2(cam.unproject_position(xf * bb.get_endpoint(0)), Vector2.ZERO)
		for i in range(1, 8):
			r = r.expand(cam.unproject_position(xf * bb.get_endpoint(i)))
		return r
	var key := ("n_%d" if ref["at"] == "bench" else "s_%d") % int(ref["i"])
	if not cells.has(key) or not (cells[key] as Control).is_visible_in_tree():
		return Rect2()
	var c: Control = cells[key]
	var t := c.get_global_transform_with_canvas()
	var a := t * Vector2.ZERO
	var b := t * c.size
	var w := absf(b.x - a.x) * 0.8
	return Rect2(Vector2((a.x + b.x) * 0.5 - w * 0.5, minf(a.y, b.y) + absf(b.y - a.y) * 0.42 - w * 0.5), Vector2(w, w))

# s347 r7 B1 (owner): tap box of a board unit = the opaque pixels of all its idle frames, on screen, joined with its chip rows
# (canvas px, same space as slot_rect). Empty Rect2 when the sprite is not there yet.
var _used_px := {}
func _hit_rect(ref: Dictionary, row: int, lane: int) -> Rect2:
	var v: Variant = app.stage.unit("prep", _key(ref))
	var cam := get_viewport().get_camera_3d()
	if not (v is Dictionary) or cam == null or not (v.get("spr") is Sprite3D):
		return Rect2()
	var spr: Sprite3D = v["spr"]
	var t := spr.texture
	if t == null:
		return Rect2()
	var hf := maxi(1, spr.hframes)
	var vf := maxi(1, spr.vframes)
	var fw := float(t.get_width() / hf)
	var fh := float(t.get_height() / vf)
	var ck := "%d_%d_%d" % [t.get_instance_id(), hf, vf]
	if not _used_px.has(ck): # union of every frame's used rect, in frame px (cached per texture)
		var img := t.get_image()
		var u := Rect2()
		if img != null:
			img = img.duplicate()
			img.decompress()
			for fy in vf:
				for fx in hf:
					var fr := img.get_region(Rect2i(int(fw) * fx, int(fh) * fy, int(fw), int(fh))).get_used_rect()
					if fr.size.x > 0:
						u = Rect2(fr) if u.size.x <= 0.0 else u.merge(Rect2(fr))
		_used_px[ck] = u
	var used: Rect2 = _used_px[ck]
	if used.size.x <= 0.0:
		return Rect2()
	var xf := spr.global_transform # where it rests (a running summon light holds it sunk, see _pic_rect)
	for n in SUMMON._live:
		if is_instance_valid(n) and n.spr == spr:
			xf.origin = spr.get_parent().global_transform * n.home
	var bb := spr.get_aabb()
	var x0 := used.position.x / fw
	var x1 := used.end.x / fw
	if spr.flip_h:
		var a := 1.0 - x1
		x1 = 1.0 - x0
		x0 = a
	var y0 := used.position.y / fh
	var y1 := used.end.y / fh
	var r := Rect2()
	var first := true
	for q in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x0, y1), Vector2(x1, y1)]:
		var lp := Vector3(bb.position.x + q.x * bb.size.x, bb.end.y - q.y * bb.size.y, bb.position.z)
		var sp := cam.unproject_position(xf * lp)
		r = Rect2(sp, Vector2.ZERO) if first else r.expand(sp)
		first = false
	if unit_chips != null: # the unit's own stat chips count as the unit (they hang from its feet)
		for ch in unit_chips.get_children():
			if ch is Control and ch.has_meta("rl") and ch.get_meta("rl") == Vector2i(row, lane) and (ch as Control).visible:
				r = r.merge((ch as Control).get_global_rect())
	return r

func _place_cells_later() -> void: # s347 r7 B1: after a render the unit sprites change → tap boxes follow 2 frames later
	await get_tree().process_frame
	await get_tree().process_frame
	place_cells()

func _snap_unit(ref: Dictionary) -> void:
	var u: Variant = unit_at(ref)
	if u != null:
		_pos_uid[float(u["uid"])] = {"id": str(u["id"]), "lv": int(u["level"]), "r": _pic_rect(ref), "k": _key(ref)} # k: s342zg
		if ref["at"] == "board" or ref["at"] == "xslot": # its sprite frame now, so the flying copy starts exactly as it looked
			var v: Variant = app.stage.unit("prep", _key(ref))
			if v is Dictionary and v.get("spr") is Sprite3D:
				var spr: Sprite3D = v["spr"]
				var fw := spr.texture.get_width() / maxi(1, spr.hframes)
				var at := AtlasTexture.new()
				at.atlas = spr.texture
				at.region = Rect2(fw * (spr.frame % maxi(1, spr.hframes)), 0, fw, spr.texture.get_height() / maxi(1, spr.vframes))
				_pos_uid[float(u["uid"])]["tex"] = at
				_pos_uid[float(u["uid"])]["flip"] = spr.flip_h
				_pos_uid[float(u["uid"])]["d"] = _board_pic(ref) # 339zzl

func _snap_pos() -> void:
	await get_tree().process_frame
	var st := P()
	_pos_uid = {}
	for ref in _unit_refs(st):
		_snap_unit(ref)
	_pos_shop = []
	for i in st["shop"].size():
		var sid: Variant = shop_id({"at": "shop", "i": float(i)})
		_pos_shop.append({"id": str(sid) if sid != null else "", "r": _pic_rect({"at": "shop", "i": float(i)})})

func _merge_card(i: int, u: Dictionary) -> void:
	var sp: Array = TH.TRIBE_SHAPE.get(app.cm[u["id"]].get("tribe"), ["square", "mute"])
	MERGE_CARD.play(cells["n_%d" % i], TH.c(sp[1]))

func _summon(it: Dictionary, use_style := -1, at_burst := Callable()) -> void: # s342r ⑤ SAMPLE
	var st: Node3D = app.stage
	var v: Variant = st.unit("prep", it["id"])
	if not (v is Dictionary) or not st.has_method("slot_pos"):
		return
	var sp: Array = TH.TRIBE_SHAPE.get(it["c"].get("tribe"), ["square", "mute"])
	SUMMON.play(st, v["spr"], st.slot_pos(0, int(it["row"]), int(it["lane"])), TH.c(sp[1]), use_style, at_burst)

func _summon_test(summon: bool) -> void: # s342s SAMPLE keys (owner C1): G = summon light (style 3) · H = merge light (style 2) on the
	# first board unit; H also plays the bench-card merge light on the first bench card
	get_window().title = "s342s  G = summon (3 ring rise) · H = merge (2 orb burst + bench card)"
	var done := false
	for row in 3:
		for lane in 2:
			var u: Variant = unit_at({"at": "board", "row": float(row), "lane": float(lane)})
			if u != null and not done:
				_summon({"id": "b_%d_%d" % [row, lane], "row": row, "lane": lane, "c": app.cm[u["id"]]}, 3 if summon else 2)
				done = true
	if not summon:
		var b: Array = P()["bench"]
		for i in b.size():
			if b[i] != null:
				_merge_card(i, b[i])
				return

# set 207 P9 (user G2) → set 212 (notes 4/15/17): fixed card, nothing moves with state — tribe shapes stacked on the left (main
# first) · picture 42 (no badge) · padlock top-right (gold closed = locked, grey open; tap = lock / unlock) · stats row (level-1
# attack · HP · cooldown) · name bottom-left · price bottom-right. Own a copy → yellowish card · buying it completes a star-up → "อัปดาว" top centre.
# set 323 (sample set 321 eq11, owner C1): the painted card of scenes/shop_card.tscn — tribe body, rarity frame, hub picture,
# tribe coins, name, coin + price (red when you cannot pay), stat pills. A bought slot = a dark floor + a paw, no line (339zz). No ring
# for picked / locked (set 325 D4) nor for "can merge" (339zzj). Buying it completes a star-up → "อัปดาว" on the top edge.
# s342m (owner F1 G1 H1): new shop cards swing in 3D — on every reroll / new round, and the first time the shop shows;
# a card kept by the lock (locked before, same creature) does not swing; left → right order comes from the slot index
var shop3d: Node = null
var _deal_seen := -1
var _deal_prev: Array = [] # [id, locked] per slot as of the last render

func _deal_swing(st: Dictionary) -> void:
	var now: Array = []
	for s in st["shop"]:
		now.append([s.get("id"), bool(s.get("locked", false))])
	if int(app.deal_n) != _deal_seen and shop3d != null:
		_deal_seen = int(app.deal_n)
		for i in now.size():
			if now[i][0] == null:
				continue
			var kept: bool = i < _deal_prev.size() and bool(_deal_prev[i][1]) and _deal_prev[i][0] == now[i][0]
			if not kept:
				shop3d.deal(cells["s_%d" % i], i)
	_deal_prev = now

func _empty_floor(cell: Control, cn: Control) -> Control: # the dark floor + paw of a slot without a card
	var e := Panel.new()
	e.name = "EmptySlot"
	var est := TH.box(Color(0, 0, 0, 0.32), Color(0, 0, 0, 0), 10, 0, 0, 0)
	est.corner_radius_top_right = 0 # house shape (ui-patterns V1.9 §6): cut top-left + bottom-right only
	est.corner_radius_bottom_left = 0
	e.add_theme_stylebox_override("panel", est)
	e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cr := cn.get_node("Card") as Control # owner: the floor = the painted card's own size (shop_card.tscn Card inset)
	e.offset_left = cr.offset_left + 1.0 # + the painted frame's own soft edge (measured on the 1920 shot)
	e.offset_top = cr.offset_top + 1.5
	e.offset_right = cr.offset_right - 1.0
	e.offset_bottom = cr.offset_bottom - 1.5
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wrap := Control.new() # the cell is a container (it would stretch the frame over the whole cell)
	wrap.name = "EmptyWrap"
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paw := TextureRect.new() # on the slot's centre, both ways
	paw.name = "Paw"
	paw.texture = PAW
	paw.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	paw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	paw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paw.set_anchors_preset(Control.PRESET_CENTER)
	var pw := PAW_H * PAW.get_width() / PAW.get_height()
	paw.offset_left = -pw / 2.0
	paw.offset_right = pw / 2.0
	paw.offset_top = -PAW_H / 2.0
	paw.offset_bottom = PAW_H / 2.0
	e.add_child(paw)
	wrap.add_child(e)
	cell.add_child(wrap)
	return wrap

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
	cell.set_meta("pick3d", sel != null and not sel.has("uid") and int(sel["i"]) == i and P()["shop"][i].get("id") == sel["id"]) # r4m A3: the open card pops up (no ring)
	cell.hi = 0
	cell.owned = false
	if id == null: # 339zz (owner, was 325 A1 + 339zr B1): a bought slot = the dark floor without a line + the paw, no text
		cn.visible = false
		cell.look(false, true)
		_empty_floor(cell, cn)
		return
	cn.visible = true
	var c: Dictionary = app.cm[id]
	var cant := float(c["price"]) > float(P()["gold"])
	var mine := SH.all_units(P()).filter(func(x): return x["u"]["id"] == id)
	var lv1 := mine.filter(func(x): return float(x["u"]["level"]) == 1.0).size()
	var ready := lv1 > 0 and float(lv1) >= merge_need(id) - 1.0
	cell.owned = mine.size() > 0
	cell.look(true, true, false, cant) # set 325 step 8 (owner D4): no gold lock ring on shop cards either
	var lv2 := mine.filter(func(x): return float(x["u"]["level"]) == 2.0).size()
	var up_lv := 3 if ready and float(lv2) >= merge_need(id) - 1.0 else 2 # s342p c (owner C2): this buy makes the last Lv2 → card shows ★★★
	cn.fill(c, card_vals(c, 1), cant, cell.owned, ready, up_lv, false, bool(s.get("locked", false)), lock_pick) # s339r M3 · s339s D1

# stat values a card shows at a level (1–3): HP · ATK · hits · burn · shock · armour / heal per hit (0 = not shown)
# set 339h (owner D1): one row of stat chips per board unit (same chips as the shop card: shop_card.make_chip, owner order,
# values = card_vals at the unit's level), centred on the unit's slot with the row top at the feet (sample p3, set 335)
func _unit_chips(list: Array) -> void:
	if unit_chips == null:
		return
	for ch in unit_chips.get_children():
		unit_chips.remove_child(ch)
		ch.queue_free()
	for it in list:
		_unit_chip_row(it)
	_chips_place()

func _chips_place() -> void:
	if app != null and app.stage != null and board_grid != null:
		_place_unit_chips(app.stage, board_grid.get_global_rect().position)

func _unit_chip_row(it: Dictionary) -> void: # 339zzm-2: one unit (its form changes alone at the burst)
	var SC: GDScript = SHOP_CARD_GD
	if unit_chips != null:
		var row := Control.new()
		row.name = "Chips_" + str(it["id"])
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_meta("rl", Vector2i(int(it["row"]), int(it["lane"])))
		var vals := _tag_vals(it) # 339zzp
		row.set_meta("vals", vals)
		# s342zl SAMPLE (owner A1 B1 = set 326 G1): same rows as the cards (shop_card.chip_rows): chips 1–4 on the bottom row
		# at the feet, 5+ on the row above ("up" px); every row centred.
		var rows := []
		var rw := []
		for rl in SC.chip_rows(SC.chip_list(vals)):
			var cs := []
			var w := 0.0
			for pr in rl:
				var chip: Control = SC.make_chip(pr[0], pr[1])
				w += (SC.CHIP_GAP if not cs.is_empty() else 0.0) + chip.size.x
				cs.append(chip)
			rows.append(cs)
			rw.append(w)
		var bw := 0.0
		for v in rw:
			bw = maxf(bw, float(v))
		for ri in rows.size(): # ri 0 = bottom row → lowest y in the row box
			var x := (bw - float(rw[ri])) / 2.0
			for ch in rows[ri]:
				var cc := ch as Control
				var h: Node2D = SC.px_holder(cc, ri) # s342zm: Node2D holder → whole screen px (shop_card.px_snap)
				h.position = Vector2(x, SC.ROW_STEP * float(rows.size() - 1 - ri))
				row.add_child(h)
				x += cc.size.x + SC.CHIP_GAP
		var up: float = SC.ROW_STEP * float(maxi(rows.size() - 1, 0)) # no chips → 0 (s342zl: rows is [] then)
		row.size = Vector2(bw, SC.CHIP_H + up)
		row.set_meta("up", up)
		unit_chips.add_child(row)
		if int(it["level"]) >= 2: # s342zh SAMPLE (owner ②, N1): level stars like the bench card, centred on top of the chip row
			var sr: Label = STAR_FX.make_row(int(it["level"]))
			sr.name = "Stars_" + str(it["id"])
			sr.set_meta("rl", Vector2i(int(it["row"]), int(it["lane"])))
			sr.set_meta("up", up) # s342zi B1: 2 chip rows → the stars go one row higher (row 3)
			sr.set_meta("stars", true)
			sr.visible = not _star_hold.has(float(it["uid"]))
			unit_chips.add_child(sr)

# 339zzp: same units on the stage, but a rune went on / off or a permanent bonus came in → only the tag rows with other numbers are
# made again (the values are not in the "stage" key: that would rebuild the sprites and stop a running summon / merge light)
func _new_vals(list: Array) -> void:
	if unit_chips == null:
		return
	var any := false
	for it0 in list:
		var it := _as_shown(it0)
		var id := str(it["id"])
		var old := unit_chips.get_node_or_null("Chips_" + id) as Control
		if old == null or old.get_meta("vals") == _tag_vals(it):
			continue
		var was := {} # name → [place among the rows, visible]: a row that waits for its light stays hidden
		for nm in ["Chips_", "Stars_"]:
			var ch := unit_chips.get_node_or_null(nm + id) as Control
			if ch != null:
				was[nm + id] = [ch.get_index(), ch.visible]
		for nm in was:
			var ch := unit_chips.get_node(nm)
			unit_chips.remove_child(ch)
			ch.queue_free()
		_unit_chip_row(it)
		for nm in was:
			var ch := unit_chips.get_node_or_null(nm) as Control
			if ch != null:
				unit_chips.move_child(ch, int(was[nm][0]))
				ch.visible = bool(was[nm][1])
		any = true
	if any:
		_chips_place()

# 339zzp: the numbers under a field unit. A unit that still shows its old form (waits for the merge light) keeps the numbers it had.
var _tag_last := {} # uid → [level, values]
func _tag_vals(it: Dictionary) -> Dictionary:
	var ref := _ref_of(it)
	var u: Variant = unit_at(ref)
	var lv := int(it["level"])
	var uid := float(it.get("uid", -1.0))
	if not (u is Dictionary) or float(u["uid"]) != uid:
		return card_vals(it["c"], lv)
	if int(u["level"]) != lv:
		var had: Variant = _tag_last.get(uid)
		return had[1] if had is Array and int(had[0]) == lv else vals_now(it["c"], lv, u["perm"])
	var v := vals_now(it["c"], lv, u["perm"], app.rune_bonus_at(ref))
	_tag_last[uid] = [lv, v]
	return v

func _place_unit_chips(st: Node3D, o: Vector2) -> void:
	if unit_chips == null:
		return
	for row in unit_chips.get_children():
		var rl: Vector2i = row.get_meta("rl")
		var p: Vector2 = st.on_screen(ST3D.slot_pos(0, rl.x, rl.y))
		var r := row as Control
		var up: float = float(r.get_meta("up", 0.0)) # s342zi B1: extra chip rows stack upward from the feet row
		var y := p.y - up - r.size.y + STAR_FX.ROW_LIFT if r.has_meta("stars") else p.y - up # s342zh: stars sit on top of the chips
		r.position = Vector2(roundf(p.x - r.size.x / 2.0), roundf(y)) - o
		if not r.has_meta("stars") and r.is_inside_tree(): # s342zm (owner D1 Y1): chips on whole screen px, centred on the feet, bottom row top = feet
			SHOP_CARD_GD.px_snap(r, r.get_viewport_transform() * p)

# 339zzp (owner A1 B1 D1): what an own unit has on top of its innate values = permanent + runes (rb = app.rune_bonus_at, field only).
# The one sum for the details panel ("(+n)") and for the tags / cards (vals_now) · keys as card_vals · cd in ms, below 0 = faster
static func vals_added(c: Dictionary, level: int, perm: Variant, rb: Variant = null) -> Dictionary:
	var out := {}
	for k in DETAIL.KEY8:
		out[k] = 0.0
	if perm is Dictionary and not (perm as Dictionary).is_empty():
		var u := {"id": c["id"], "level": float(level), "row": 0.0, "lane": 0.0, "perm": {}}
		var a := T.unit_of(c, u, R.RULES(), null)
		u["perm"] = perm
		var b := T.unit_of(c, u, R.RULES(), null)
		for k in out:
			out[k] = float(b[DETAIL.KEY8[k]]) - float(a[DETAIL.KEY8[k]])
	if rb is Dictionary:
		for k in out:
			out[k] += float(rb.get("cd" if k == "cd" else DETAIL.KEY8[k], 0.0))
	return out

# innate + added = the numbers a tag or a card of an own unit shows
static func vals_now(c: Dictionary, level: int, perm: Variant, rb: Variant = null) -> Dictionary:
	var out := card_vals(c, level)
	var d := vals_added(c, level, perm, rb)
	for k in d:
		if float(d[k]) != 0.0:
			out[k] = snappedf(float(out.get(k, 0.0)) + float(d[k]) / (1000.0 if k == "cd" else 1.0), 0.01)
	return out

static func card_vals(c: Dictionary, level: int) -> Dictionary:
	var li := clampi(level, 1, 3) - 1
	var out := {}
	for pr in [["hp", "hp"], ["atk", "atk"], ["multi", "multi"], ["burn", "burn"], ["shock", "shock"], ["armor", "armorHit"], ["heal", "healHit"]]:
		var a: Variant = c.get(pr[1])
		out[pr[0]] = float(a[li]) if a is Array and (a as Array).size() > li and a[li] != null else (float(a) if a is float or a is int else 0.0)
	var cdm: Variant = c.get("cdMs") # s347 r8l (owner B1): the unit's cooldown in seconds at this level (chip after atk)
	out["cd"] = (float(cdm[li]) if cdm is Array and (cdm as Array).size() > li and cdm[li] != null else (float(cdm) if cdm is float or cdm is int else 0.0)) / 1000.0
	if chip_test and String(c.get("id", "")) == CHIP_TEST_ID: # s342zl SAMPLE CHEAT (owner C1): F6 → 7 chips on PL-7 (4 bottom + 3 above)
		for k in CHIP_TEST:
			if float(out[k]) == 0.0:
				out[k] = float(CHIP_TEST[k][li])
	if long_test >= 0 and String(c.get("id", "")) == CHIP_TEST_ID: # s339l r2 SAMPLE (owner C1): display-only long numbers, 4 chips
		out = {"hp": float(LONG_TEST_HP[long_test]), "atk": 999.0, "multi": 10.0, "burn": 99.0, "shock": 0.0, "armor": 0.0, "heal": 0.0}
	return out

# s342zl SAMPLE CHEAT (owner C1, sample s342h/g only, never port): F6 switches on DISPLAY-ONLY test stats for PL-7, so its
# cards / bench / board chips show 7 chips (2 rows). The fight still uses the real values (only card_vals reads these).
static var chip_test := false
const CHIP_TEST_ID := "PL-7"
static var long_test := -1 # s339l r2 SAMPLE: index into LONG_TEST_HP, -1 = off (display only, never port)
const LONG_TEST_HP := [999, 1200, 12000]
const CHIP_TEST := {"shock": [2.0, 4.0, 8.0], "armor": [3.0, 6.0, 12.0], "heal": [2.0, 4.0, 8.0]}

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

# s339q R1 SAMPLE (owner B1): every slot holds a locked card → a reroll would change nothing (paid or free) → reroll off.
# An empty slot (bought card) keeps reroll on: the reroll fills it.
func shop_full_locked() -> bool:
	if app == null or not (app.P is Dictionary) or app.P.is_empty() or P()["shop"].is_empty():
		return false
	for s in P()["shop"]:
		if s.get("id") == null or not bool(s.get("locked", false)):
			return false
	return true

func _lock_all() -> void:
	if app == null or not (app.P is Dictionary) or app.P.is_empty():
		return
	var on := lock_all_on()
	for i in P()["shop"].size():
		var s: Dictionary = P()["shop"][i]
		if s.get("id") != null and bool(s.get("locked", false)) == on:
			app.do_lock(i)
	_lock_look()

# s339s SAMPLE (owner A1 C1 D1 F1): the lock button = pick mode on / off (whole-shop lock dropped). Locks stay until the
# player taps them off (game rule, shop.gd refill keeps them on reroll + new round). Button: pick mode = sunk + เสร็จ ·
# any card locked = closed padlock + ล็อกอยู่ (also after a reroll that refilled a bought slot) · none = open padlock + ล็อก.
func any_locked() -> bool:
	if app == null or not (app.P is Dictionary) or app.P.is_empty():
		return false
	for s in P()["shop"]:
		if s.get("id") != null and bool(s.get("locked", false)):
			return true
	return false

func _lock_press() -> void: # s339t SAMPLE (owner A1 B2 C2): ล็อก = lock every card in the shop now · ปลดล็อก = unlock every card.
	# The button keeps ปลดล็อก (closed padlock) until pressed, also when a bought slot refills unlocked (B2) or a reroll changes
	# only the unlocked slots (C2 = shop.gd refill rule, unchanged) or a new round starts.
	if app == null or not (app.P is Dictionary) or app.P.is_empty():
		return
	var on := not lock_on()
	lock_run = app.P if on else null
	var turn := [] # 416g: all of them in one go (before: saved and drawn once per card)
	for i in P()["shop"].size():
		var s: Dictionary = P()["shop"][i]
		if s.get("id") != null and bool(s.get("locked", false)) != on:
			turn.append(i)
	if turn.is_empty():
		render()
	else:
		app.do_locks(turn)

func lock_on() -> bool: # s339t: the button's own state (not the cards'), ends with the run
	return lock_run != null and app != null and is_same(lock_run, app.P)

func _lock_pick_set(on: bool) -> void:
	if lock_pick == on:
		return
	lock_pick = on
	if on:
		card.visible = false
		sel = null
	_lock_sink.call_deferred() # after the press look's button_up has put the parts back
	render()

func _lock_sink() -> void: # pick mode holds the s339p press look (sink PRESS_DY + PRESS_DIM) until it ends
	var sunk := bool(btn_lock.get_meta("s339s_sunk", false))
	if sunk == lock_pick:
		return
	btn_lock.set_meta("s339s_sunk", lock_pick)
	for ch in btn_lock.get_children():
		if ch is Control:
			var k := ch as Control
			if lock_pick:
				k.set_meta("s339s_mod", k.modulate)
				k.position.y += PRESS_DY
				k.modulate = k.modulate * PRESS_DIM
			else:
				k.position.y -= PRESS_DY
				k.modulate = k.get_meta("s339s_mod", Color.WHITE)

# 339zt (owner J1): the tribe's name in the game language, same words as the detail panel
static func _tribe_nm(t: Variant) -> String:
	return str(DETAIL.TRIBE_EN.get(str(t), t)) if DETAIL._en() else str(t)

func _lock_look() -> void:
	var on := lock_on() # s339t (owner A1): the button's state (s339s any_locked · set 325 C1 lock_all_on)
	var tex: Texture2D = load("res://data/ui_shop/icon_lock_s336t.png" if on else "res://data/ui_shop/icon_lock_open_s336t.png") # set 339 (icons S336t)
	lock_icon.texture = tex
	var sh := lock_icon.get_node_or_null("Shadow") as TextureRect
	if sh != null:
		sh.texture = tex
	var lt := btn_lock.get_node_or_null("LockText") as Label
	if lt != null: # set 325 step 8 (owner C1): locked shop → the button reads ปลดล็อก
		lt.text = TH.ui_text("unlock" if on else "lock") # s339t A1 = set 325 C1 words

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
