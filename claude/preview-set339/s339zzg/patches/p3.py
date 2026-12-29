# set 339zzg steps 3, 4, 5 + clock part of 6: hover boxes, free bench slots, drop rings, message plate, silver clock
from lib import *
import io, re
from PIL import Image, ImageDraw, ImageFilter

# --- painted pieces: slot outline (2 cut corners like the cards) + silver clock border (Lock's border without its gold)
S = 4; W, H, CUT, LINE = 383, 333, 38, 6   # card frame 85.2 x 74.1 units x 4.5
def shape(grow):
    g = grow * S; w = W * S; h = H * S; c = CUT * S
    return [(c + g * .41, g), (w - g, g), (w - g, h - c - g * .41), (w - c - g * .41, h - g), (g, h - g), (g, c + g * .41)]
def lay(outer, inner, a):
    m = Image.new('L', (W * S, H * S), 0); d = ImageDraw.Draw(m)
    d.polygon(shape(outer), fill=a)
    if inner is not None: d.polygon(shape(inner), fill=0)
    return m.resize((W, H), Image.LANCZOS)
line = lay(1, 1 + LINE, 255)
soft = lay(1, 14, 90).filter(ImageFilter.GaussianBlur(6))
clip = lay(1, None, 255)
a = Image.new('L', (W, H), 0)
px = a.load(); l = line.load(); s_ = soft.load(); k = clip.load()
for y in range(H):
    for x in range(W):
        px[x, y] = max(l[x, y], min(s_[x, y], k[x, y]))
im = Image.new('RGBA', (W, H), (255, 255, 255, 0)); im.putalpha(a); im.save(G + 'data/ui_shop/s339zzg_slot.png')
fl = Image.new('RGBA', (W, H), (255, 255, 255, 0)); fl.putalpha(clip); fl.save(G + 'data/ui_shop/s339zzg_slot_fill.png')
b = Image.open(G + 'data/ui_shop/m338_lock_border.png').convert('RGBA'); p = b.load()
for y in range(b.height):
    for x in range(b.width):
        r, g, bl, al = p[x, y]; v = (r * 3 + g * 5 + bl * 2) / 10
        p[x, y] = (min(255, round(v * 0.93)), min(255, round(v * 1.0)), min(255, round(v * 1.08)), al)
b.save(G + 'data/ui_shop/s339zzg_lock_silver.png')

# --- tip_plate.gd: works without an icon
s = rd('scripts/ui/tip_plate.gd')
s = sub(s, '    var key := "%s|%s|%s" % [icon.resource_path, title, lines]', '    var key := "%s|%s|%s" % [icon.resource_path if icon != null else "", title, lines]')
s = sub(s, '    var iw := ih * icon.get_width() / icon.get_height()\n', '    var iw := ih * icon.get_width() / icon.get_height() if icon != null else 0.0\n')
s = sub(s, '    var tx := PAD + box + (11.0 if one else 14.0) * PX\n', '    var tx := PAD + box + (11.0 if one else 14.0) * PX if icon != null else PAD # 339zzg: no icon = the text starts at the padding\n    _icon.visible = icon != null\n')
s = s.rstrip('\n') + tabs('''

# 339zzg: a message that says "this did not work" carries a red line
func warn(on: bool) -> void:
    _frame.modulate = Color(1.0, 0.62, 0.58) if on else Color.WHITE
''')
wr('scripts/ui/tip_plate.gd', s)

# --- hover_tip.gd: the one hover box of the game
io.open(G + 'scripts/ui/hover_tip.gd', 'w', encoding='utf-8', newline='\n').write(tabs('''extends "res://scripts/ui/tip_plate.gd"
# set 339zzg (audit 339zzf #14): the one hover box. Only for things the screen does not already say (rule + sources:
# claude/preview-set339/s339zzf/notes.md). attach(control, content, beside) — content() returns [icon or null, title, lines].
# It opens over the thing (beside = right of it, for the icons at the left edge), never during a drag or a press.
const WAIT := 0.15 # s
const GAP := 4.52 # 10 px at 1920

static func attach(c: Control, content: Callable, beside: bool = false) -> void:
    c.tooltip_text = ""
    c.set_meta("hover_tip", content)
    if c.has_meta("hover_on"):
        return
    c.set_meta("hover_on", true)
    c.mouse_entered.connect(func() -> void: _enter(c, beside))
    c.mouse_exited.connect(func() -> void: _leave(c))

static func _box(c: Control) -> Control:
    if not c.is_inside_tree():
        return null
    var root := c.get_tree().root
    var t := root.get_node_or_null("HoverTip") as Control
    if t == null:
        t = (load("res://scripts/ui/hover_tip.gd") as GDScript).new()
        t.name = "HoverTip"
        t.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
        t.visible = false
        root.add_child(t)
    return t

static func _enter(c: Control, beside: bool) -> void:
    var t := _box(c)
    if t != null:
        t.call("_ask", c, beside)

static func _leave(c: Control) -> void:
    var t := _box(c)
    if t != null and t.get("_who") == c:
        t.set("_who", null)
        t.visible = false

var _who: Control = null
var _beside := false
var _in := 0.0

func _ask(c: Control, beside: bool) -> void:
    _who = c
    _beside = beside
    _in = WAIT
    visible = false
    set_process(true)

func _process(dt: float) -> void:
    if _who == null or not is_instance_valid(_who) or not _who.is_visible_in_tree() or get_viewport().gui_is_dragging() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _who = null
        visible = false
        set_process(false)
        return
    _in -= dt
    if _in > 0.0:
        return
    var x: Array = (_who.get_meta("hover_tip") as Callable).call()
    fill(x[0], x[1], x[2] if x.size() > 2 else [])
    var r := _who.get_global_rect()
    var scr := get_viewport_rect().size
    var at := Vector2(r.end.x + GAP, r.get_center().y - size.y / 2.0) if _beside else Vector2(r.get_center().x - size.x / 2.0, r.position.y - GAP - size.y)
    if not _beside and at.y < GAP: # no room over it (the gold line at the top edge)
        at.y = r.end.y + GAP
    place(Vector2(clampf(at.x, GAP, maxf(GAP, scr.x - size.x - GAP)), clampf(at.y, GAP, maxf(GAP, scr.y - size.y - GAP))))
    visible = true
'''))

# --- bench_slots.gd: outlines of the free slots
io.open(G + 'scripts/ui/bench_slots.gd', 'w', encoding='utf-8', newline='\n').write(tabs('''extends Control
# set 339zzg (owner C1, 23 Dec): while a card that the bench can take is held, every FREE slot shows a thin outline in the light
# blue of the arena rings; with the pointer over the bench they are brighter with a faint fill. Cards never move. The free slots
# sit right, left, right … of the hand; with too little room they tuck behind the end card and only their free strip is drawn.
const LINE := preload("res://data/ui_shop/s339zzg_slot.png")
const FILL := preload("res://data/ui_shop/s339zzg_slot_fill.png")
const COL := Color("#5fd6ff") # stage3d.gd rune ring
const FADE := 0.12 # s
const PEEK := 6.0 # the least a slot shows (5 cards fill the room)
var free := 0
var rects: Array = [] # [rect on screen, part of the picture 0..1 (x, width)] — read by the tests
var _k := 0.0
var _hot := 0.0

func _init() -> void:
    name = "BenchSlots"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

# cx = middle of the hand · n cards at `step`, `pitch` when there is room · fr = card frame (size, y in it) · room = width of the bench
func aim(cx: float, n: int, step: float, pitch: float, fr: Rect2, room: float, slots: int, show_it: bool, hot: bool, dt: float) -> void:
    _k = move_toward(_k, 1.0 if show_it else 0.0, dt / FADE)
    _hot = move_toward(_hot, 1.0 if hot else 0.0, dt / FADE)
    visible = _k > 0.0
    if not visible:
        return
    free = maxi(0, slots - n)
    rects = []
    var w := fr.size.x
    if n == 0: # empty bench: a row of its own, a little narrower when it has to be
        var p := minf(pitch, room / maxf(1.0, slots))
        var w0 := minf(w, p - (pitch - w) * 0.35)
        for i in free:
            rects.append([Rect2(cx + (i - (free - 1) / 2.0) * p - w0 / 2.0, fr.position.y, w0, fr.size.y), 0.0, 1.0])
    else:
        var half := (n - 1) * step / 2.0 + w / 2.0 # hand edge, measured on the card frames
        var count := [ceili(free / 2.0), floori(free / 2.0)]
        for sd in 2:
            var c: int = count[sd]
            if c == 0:
                continue
            var s := minf(pitch, maxf(room / 2.0 - half, PEEK) / c)
            for j in range(1, c + 1):
                var out_e := half + j * s
                var in_e := maxf(out_e - w, half + (j - 1) * s)
                var part := (out_e - in_e) / w
                if sd == 0:
                    rects.append([Rect2(cx + in_e, fr.position.y, out_e - in_e, fr.size.y), 1.0 - part, part])
                else:
                    rects.append([Rect2(cx - out_e, fr.position.y, out_e - in_e, fr.size.y), 0.0, part])
    queue_redraw()

func _draw() -> void:
    var ts := LINE.get_size()
    for r in rects:
        var src := Rect2(r[1] * ts.x, 0, r[2] * ts.x, ts.y)
        draw_texture_rect_region(FILL, r[0], src, Color(COL, 0.13 * _hot * _k))
        draw_texture_rect_region(LINE, r[0], src, Color(COL, lerpf(0.6, 1.0, _hot) * _k))
'''))
s = rd('scripts/ui/bench_hand.gd')
s = sub(s, 'var adds_now := Callable()', 'var takes := Callable() # 339zzg: prep.bench_takes — can the bench take the held card at all?\nvar adds_now := Callable()')
s = sub(s, '''        var light := get_node_or_null("BenchLight") as Control
        if light:
            light.call("aim", Rect2(hcx - room / 2.0, base, room, ch), _adds_now(), dt) # same room left and right of the cards
''', '''        var fs := get_node_or_null("BenchSlots") as Control # 339zzg: outlines of the free slots, same room left and right of the cards
        if fs:
            var fw := FRAME.size * card_scale
            var held: bool = not Engine.is_editor_hint() and is_inside_tree() and get_viewport().gui_is_dragging() and takes.is_valid() and bool(takes.call())
            fs.call("aim", hcx, n, step, pitch, Rect2(Vector2(0, base + FRAME.position.y * card_scale), fw), room, max_slots, held, held and _adds_now(), dt)
''')
s = sub(s, 'var _top_keep := -1', 'const FRAME := Rect2(7.5, 5.95, 92, 80) # the painted card frame inside the 107 x 91.9 card box\nvar _top_keep := -1')
wr('scripts/ui/bench_hand.gd', s)

# --- slot_cell.gd: painted ring with 2 cut corners, light blue = drop here, gold = merge
s = rd('scripts/ui/slot_cell.gd')
s = sub(s, '        line = TH.c("ok")\n        bw = 3\n', '        line = TH.c("gold") if mergeable else DROP # 339zzg: light blue of the arena rings, gold = this drop merges\n        bw = 3\n')
s = sub(s, '    st.set_border_width_all(bw)\n', '    st = TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 0, 0)\n    _ring_show(line if bw > 0 and stage_slot.is_empty() else null)\n')
s = sub(s, 'func look(filled: bool,', '''# 339zzg: the state ring = the painted outline of the free bench slots (2 cut corners), no code-drawn box
func _ring_show(col: Variant) -> void:
    if _ring == null:
        if col == null:
            return
        _ring = RING.new()
        _ring.texture = RING_TEX
        _ring.margin_px = 60.0
        _ring.corner_scale = 1.0 / 4.5
        _ring.open_seams = true
        _ring.z_index = 4 # over the 3D card in the cell
        _ring.top_level = false
        _ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(_ring, false, Node.INTERNAL_MODE_BACK)
    _ring.visible = col != null
    if col != null:
        _ring.modulate = col

func look(filled: bool,''')
s = sub(s, 'const GLASS := 0.94', 'const RING := preload("res://scripts/ui/nine_frame.gd")\nconst RING_TEX := preload("res://data/ui_shop/s339zzg_slot.png")\nconst DROP := Color("#5fd6ff")\nvar _ring: Control = null\nconst GLASS := 0.94')
wr('scripts/ui/slot_cell.gd', s)

# --- prep.gd
s = rd('scripts/ui/prep.gd')
s = sub(s, 'const TIP_PLATE := preload("res://scripts/ui/tip_plate.gd")\n', 'const TIP_PLATE := preload("res://scripts/ui/tip_plate.gd")\nconst HOVER := preload("res://scripts/ui/hover_tip.gd")\nconst COIN_TEX := preload("res://data/ui_shop/coin_s336t.png")\nvar msg_plate: Control # 339zzg: the short centred message plate\n')
s = sub(s, '    btn_legend.tooltip_text = TH.ui_text("lg_t")\n', '')
s = re.sub(r'\tbtn_runes\.tooltip_text = [^\n]*\n\tbtn_diff\.tooltip_text = [^\n]*\n', '', s)
s = sub(s, '    btn_menu.tooltip_text = TH.ui_text("s347_menu_tip")\n', '')
s = sub(s, '    btn_reroll.tooltip_text = TH.ui_text("reroll")\n', '')
m = re.search(r'\tfor tp in \[\[odds_btn, "tip_odds"\][^\n]*\n[^\n]*\n[^\n]*\n', s); assert m
s = s[:m.start()] + tabs('''    # 339zzg (audit #14): only icon-only buttons say their name; a hover text that repeats the screen is gone
    for quiet in [btn_reroll, btn_lock, btn_menu, odds_btn, tribe_btn]:
        if quiet != null:
            (quiet as Control).tooltip_text = ""
    for tp in [[side_rune, "tip_food"], [side_boss, "tip_boss"], [side_replay, "tip_replay"]]:
        if tp[0] != null:
            var word: String = TH.ui_text(tp[1])
            HOVER.attach(tp[0], func() -> Array: return [null, word], true)
''') + s[m.end():]
s = sub(s, '        gchip.tooltip_text = TH.ui_text("g_next_gold_tip", {"g": inc, "b": _n(S["winBonus"])})\n', '''        var gl := [TH.ui_text("g_gold_win", {"b": _n(S["winBonus"])})] if float(S["winBonus"]) != 0.0 else []
        gl.append(TH.ui_text("g_gold_keep"))
        HOVER.attach(gchip, func() -> Array: return [COIN_TEX, TH.ui_text("g_next_gold", {"g": inc}).strip_edges(), gl])
''')
s = s.replace('\t\trm.tooltip_text = ", ".join(PackedStringArray(worn))\n', '')
s = re.sub(r'\tbtn_lock\.tooltip_text = [^\n]*\n', '', s)
s = sub(s, '''        var bl: ColorRect = load("res://scripts/ui/bench_light.gd").new() # set 339zze C1: behind the cards
        bl.tint(TH.c("ok"))
        bench_hand.add_child(bl)
        bench_hand.move_child(bl, 0)
''', '''        var bl: Control = load("res://scripts/ui/bench_slots.gd").new() # 339zzg C1: outlines of the free slots, behind the cards
        bench_hand.add_child(bl)
        bench_hand.move_child(bl, 0)
        bench_hand.set("takes", bench_takes)
''')
s = sub(s, '# set 339zze (owner C1): would letting go right now', '''# 339zzg: the held card can go on the bench as a new card (from the shop or the board, a free slot is left)
func bench_takes() -> bool:
    return _drag_from is Dictionary and _drag_from["at"] != "bench" and not _drag_sell and _free_bench() >= 0 \\
        and (_drag_from["at"] == "shop" or unit_at(_drag_from) != null) and _bench_can_drop(Vector2.ZERO, {"ref": _drag_from})

# set 339zze (owner C1): would letting go right now''')
m = re.search(r'\tmsg_label\.text = " · "\.join[^\n]*\n\tmsg_label\.visible = true\n\t_msg_style\(true, err\)\n', s); assert m
s = s[:m.start()] + tabs('''    # 339zzg (audit #9): a plate as wide as its text, in the middle; the income line is gone (the +n beside the gold says it)
    var said: Array = list.map(func(x: Variant) -> String: return TH.food(str(x))).filter(func(x: String) -> bool: return not x.begins_with("รายได้ "))
    if said.is_empty():
        return
    msg_label.text = " · ".join(PackedStringArray(said))
    msg_label.visible = true
    msg_label.self_modulate.a = 0.0 # the plate shows it
    if msg_plate == null:
        msg_plate = TIP_PLATE.new()
        msg_plate.name = "MsgPlate"
        msg_plate.modulate.a = 0.0
        msg_plate.z_index = 5
        msg_bar.get_parent().add_child(msg_plate)
    msg_plate.call("fill", null, msg_label.text)
    msg_plate.call("warn", err)
    if is_inside_tree():
        var mr := msg_bar.get_global_rect()
        msg_plate.call("place", Vector2(get_viewport_rect().size.x / 2.0 - msg_plate.size.x / 2.0, mr.get_center().y - msg_plate.size.y / 2.0))
        create_tween().tween_property(msg_plate, "modulate:a", 1.0, 0.2)
''') + s[m.end():]
s = sub(s, 'func hide_msg() -> void:\n', 'func hide_msg() -> void:\n    if msg_plate != null:\n        if is_inside_tree():\n            create_tween().tween_property(msg_plate, "modulate:a", 0.0, 0.2)\n        else:\n            msg_plate.modulate.a = 0.0\n')
wr('scripts/ui/prep.gd', s)
# scene copies of the cut words
s = rd('scenes/prep_layout.tscn')
s = re.sub(r'(?m)^tooltip_text = "(สุ่มใหม่|ล็อก|โอกาสเจอ:|เมนู|อาหาร|บอส|รีเพลย์|เผ่า)"\n', '', s)
wr('scenes/prep_layout.tscn', s)

# --- battle: no hover words on speed / stop / close, dead one on the food mark, silver clock (nothing to press)
s = rd('scripts/ui/battle.gd')
for k in [r'\tsb\.tooltip_text = [^\n]*\n', r'\tbtn_stop\.tooltip_text = [^\n]*\n', r'\t\t\tmk\.tooltip_text = [^\n]*\n']:
    s, c = re.subn(k, '', s); assert c == 1, k
s = sub(s, '    PB.skin(cpl, PB.lock_parts())\n', '    PB.skin(cpl, PB.still_parts()) # 339zzg: nothing to press = silver\n')
s = sub(s, '    var p := PB.panel(PB.lock_parts(), Vector4(9.6, 0, 10.7, 0))\n', '    var p := PB.panel(PB.still_parts(), Vector4(9.6, 0, 10.7, 0)) # 339zzg: result chips, nothing to press\n')
wr('scripts/ui/battle.gd', s)
s = rd('scripts/ui/live.gd')
s, c = re.subn(r'\tx\.tooltip_text = [^\n]*\n', '', s); assert c == 1
wr('scripts/ui/live.gd', s)
s = rd('scripts/ui/plate_bake.gd')
s = sub(s, 'static func info_parts() -> Array:', '# 339zzg: the same plate with a silver line = nothing to press (frame rule 339ze)\nstatic func still_parts() -> Array:\n    return ["m338_lock_fill", "s339zzg_lock_silver"]\n\nstatic func info_parts() -> Array:')
wr('scripts/ui/plate_bake.gd', s)
s = rd('scripts/ui/detail_panel.gd')
s = s.replace('"รูนที่ใส่อยู่ "', 'TH.ui_text("g_food_worn") + " "').replace('"รูนที่ใส่อยู่"', 'TH.ui_text("g_food_worn")')
wr('scripts/ui/detail_panel.gd', s)
texts({'g_gold_win': ('ชนะ +{b}', 'Win +{b}'), 'g_gold_keep': ('เงินที่เหลือไม่ทบรอบ', 'Unspent gold is lost'), 'g_food_worn': ('อาหารที่ใส่อยู่', 'Food')})
print('p3 ok')
