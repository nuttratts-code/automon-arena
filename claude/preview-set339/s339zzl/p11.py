# set 339zzl (owner, 23 Dec: A1 B1 C1 D1): a picked-up card / unit leaves an EMPTY place (bench, shop, board) · let go =
# cards slide to their new place, a refused drop flies back · merge: the bench closes up only after the copies left
# order: s339zzg p1-p6, s339zzh p7, s339zzi p8, s339zzj p9, s339zzk p10, this one. A second run starts from the *.bak-s339zzl files.
# usage: p11.py [tests]  — "tests" = only the new checks (to see them fail on the old code)
import sys, os, shutil, io
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set339/s339zzg/patches')
from lib import G, rd, wr, sub, func, tabs

HERE = os.path.dirname(os.path.abspath(__file__)).replace('\\', '/') + '/'
FILES = ['scripts/ui/slot_cell.gd', 'scripts/ui/prep.gd', 'scripts/ui/shop_card3d.gd', 'scripts/ui/bench_hand.gd',
         'scripts/ui/drag_card.gd', 'scripts/ui/merge_fly_fx.gd', 'tests/click.gd', 'tests/test_ui.gd']
for f in FILES:
    if not os.path.exists(G + f + '.bak-s339zzl'):
        shutil.copyfile(G + f, G + f + '.bak-s339zzl')
    else:
        shutil.copyfile(G + f + '.bak-s339zzl', G + f)

# ---- the checks
s = rd('tests/test_ui.gd')
s = sub(s, '''    if spr == null or spr["spr"].modulate == load("res://scripts/ui/stage3d.gd").LIT:
        bad = "the picked-up unit's sprite must dim while dragging"
''', '''    if spr == null or spr["spr"].layers != 0 or spr["shadow"].layers != 0: # 339zzl (owner B1): its tile is empty while it is held
        bad = "the picked-up unit must leave its tile while dragging"
''')
s = sub(s, '''    if bad == "" and spr != null and spr["spr"].modulate != load("res://scripts/ui/stage3d.gd").LIT:
        bad = "a cancelled drag must undim the sprite"
''', '''    if bad == "" and spr != null and (spr["spr"].layers == 0 or spr["shadow"].layers == 0):
        bad = "a cancelled drag must bring the unit back"
''')
s = sub(s, '''            bad = "the dragged cell must turn faint"
''', '''            bad = "the dragged cell must be empty"
''')
wr('tests/test_ui.gd', s)

s = rd('tests/click.gd')
s = sub(s, '''func _clean() -> void:
''', tabs(io.open(HERE + 'click_held.gd.txt', encoding='utf-8').read()) + '''
func _clean() -> void:
''')
a = s.index('\tawait _rings()')
s = s[:a] + '\tawait _held()\n' + s[a:]
wr('tests/click.gd', s)
if 'tests' in sys.argv:
    sys.exit()

# ---- the creature on its way back
shutil.copyfile(HERE + 'card_fly.gd.txt', G + 'scripts/ui/card_fly.gd')
t = io.open(G + 'scripts/ui/card_fly.gd', encoding='utf-8').read()
io.open(G + 'scripts/ui/card_fly.gd', 'w', encoding='utf-8', newline='\n').write(tabs(t))

# ---- slot_cell: held = its thing is in the hand
s = rd('scripts/ui/slot_cell.gd')
s = sub(s, '''var drop_ok := false
''', '''var drop_ok := false
var held := false # 339zzl (owner A1 B1): its card / unit is in the hand → this place is empty (cards: shop_card3d.gd hides the picture)
''')
s = sub(s, '''    modulate = Color(1, 1, 1, 0.35) if hi < 0 else Color.WHITE # set 320 A1: an unaffordable card is not faded (red price only)
''', '''    modulate = Color(1, 1, 1, 0.35) if hi < 0 else Color.WHITE # set 320 A1: an unaffordable card is not faded (red price only)
    if held and not stage_slot.is_empty():
        modulate.a = 0.0
''')
wr('scripts/ui/slot_cell.gd', s)

# ---- drag_card: where the held thing is drawn (Godot frees the preview before the drag-end notice)
s = rd('scripts/ui/drag_card.gd')
s = sub(s, '''    _place()
    var p := get_global_transform_with_canvas().origin
''', '''    _place()
    if _prep != null: # 339zzl: [card form?, card top-left, creature rect, its picture, flip] in canvas px
        _prep.set("_held_snap", [_t < 0.5, c3.get_global_transform_with_canvas() * Vector2.ZERO, pic_rect(), pic_tex(), pic_flip()])
    var p := get_global_transform_with_canvas().origin
''')
s = sub(s, '''    c3.modulate.a = 1.0 - e
''', '''    c3.modulate.a = 1.0 - e if _young <= 0 else 0.0
''')
s = sub(s, '''var c3: Control
''', '''var c3: Control
var _young := 3 # 339zzl: frames the new 3D card stays off (it draws without its creature first); its place still shows the card then
''')
s = sub(s, '''    if c3 == null or dt <= 0.0:
        return
''', '''    if c3 == null or dt <= 0.0:
        return
    _young -= 1
''')
wr('scripts/ui/drag_card.gd', s)

# ---- merge_fly_fx: tell when the last copy has left its place
s = rd('scripts/ui/merge_fly_fx.gd')
s = sub(s, '''var _done: Array = [] #''', '''var _left := Callable() # 339zzl (owner D1): called once when this copy is an orb and leaves its place
var _done: Array = [] #''')
s = sub(s, '''tex: Texture2D = null, flip := false) -> void:
    if layer == null or from.size.x <= 0.0:
''', '''tex: Texture2D = null, flip := false, left := Callable()) -> void:
    if layer == null or from.size.x <= 0.0:
        if left.is_valid():
            left.call()
''')
s = sub(s, '''    f._done = done
''', '''    f._done = done
    f._left = left
''')
s = sub(s, 'left := Callable()) -> void:', 'left := Callable()) -> Control:')
s = sub(s, '''            (f as Callable).call()
        return
''', '''            (f as Callable).call()
        return null
''')
s = sub(s, '''    f._build(id, tex, flip)
''', '''    f._build(id, tex, flip)
    return f
''')
s = sub(s, '''    _place()
    if _t >= _wait + FLY_S:
''', '''    _place()
    if _t >= _wait + FLY_S * 0.35 and _left.is_valid():
        _left.call()
        _left = Callable()
    if _t >= _wait + FLY_S:
''')
wr('scripts/ui/merge_fly_fx.gd', s)

# ---- shop_card3d: the picture of a card that moved comes after its cell
s = rd('scripts/ui/shop_card3d.gd')
s = sub(s, '''func deal(cell: Control, slot: int) -> void:
''', '''# 339zzl (owner C1 D1): the cell (tap box, merge aim) is at the new place at once, only the card's picture slides after it
var _fly := {} # cell → [canvas px of its top-left at the start, time, seconds, on top of the others, offset now]
var _in := {} # cell → [time, seconds]: fades in while its creature flies back
var _held_n := {} # cell → frames since its card was picked up
var _wait := 0.0 # > 0: the bench does not close up yet (merge copies still stand there); runs out by itself

func slide(cell: Control, from: Vector2, secs: float, top := false) -> void:
    _fly[cell] = [from, 0.0, secs, top, cell.get_global_transform_with_canvas().affine_inverse() * from]

func stop(cell: Control) -> void:
    _fly.erase(cell)

func fade_in(cell: Control, secs: float) -> void:
    _in[cell] = [0.0, secs]

func bench_wait(on: bool) -> void:
    _wait = 1.0 if on else 0.0

func drawn_at(cell: Control) -> Vector2: # canvas px of the card's top-left as it is drawn now
    return cell.get_global_transform_with_canvas() * ((_fly[cell][4] as Vector2) if _fly.has(cell) else Vector2.ZERO)

func _offset(cell: Control, dt: float) -> Vector2:
    if not _fly.has(cell):
        return Vector2.ZERO
    var f: Array = _fly[cell]
    if _wait <= 0.0 or f[3] or cell.get_parent() != bench:
        f[1] += minf(dt, 1.0 / 30.0)
    var x := clampf(float(f[1]) / float(f[2]), 0.0, 1.0)
    if x >= 1.0:
        _fly.erase(cell)
        return Vector2.ZERO
    f[4] = (cell.get_global_transform_with_canvas().affine_inverse() * (f[0] as Vector2)) * pow(1.0 - x, 3.0) # fast start, soft end
    return f[4]

func _resort(cell: Control) -> void: # the cell is a container: a fresh 3D card makes it sort, which would drop the offset for a frame
    if _fly.has(cell):
        for nm in ["ShopCard", "Card3D"]:
            var c := cell.get_node_or_null(nm) as Control
            if c != null:
                c.position = _fly[cell][4]

func _seen(cell: Control, dt: float) -> float: # 0 = its card is in the hand · 0..1 = coming back · 1 = there
    if _in.has(cell):
        var f: Array = _in[cell]
        f[0] += minf(dt, 1.0 / 30.0)
        if f[0] < f[1]:
            return smoothstep(0.3, 1.0, float(f[0]) / float(f[1]))
        _in.erase(cell)
        return 1.0
    if not bool(cell.get("held")):
        _held_n.erase(cell)
        return 1.0
    _held_n[cell] = int(_held_n.get(cell, 0)) + 1
    return 1.0 if _held_n[cell] <= 2 else 0.0 # the card in the hand is a new 3D card too: it shows from the 3rd frame on (drag_card.gd _young)

func deal(cell: Control, slot: int) -> void:
''')
s = sub(s, '''func _process(_dt: float) -> void:
''', '''func _process(dt: float) -> void:
    _wait = maxf(_wait - dt, 0.0)
''')
s = sub(s, '''        # s342r ②: the picked-up card stays faint in its slot while dragged (the tilt shader ignores the cell's modulate) ·
        # bench cells keep their own dim (tribe highlight) as the still card had it
        var fa: float = (cell as Control).modulate.a if ((cell as Control).has_meta("pre_drag") or (cell as Control).get_parent() == bench) else 1.0
''', '''        # 339zzl (owner A1 B1, was s342r ② faint): the picked-up card leaves its place empty (the tilt shader ignores the cell's
        # modulate, so the share goes in here) · bench cells keep their own dim (tribe highlight) as the still card had it
        var seen := _seen(cell, dt)
        var fa: float = ((cell as Control).modulate.a if (cell as Control).get_parent() == bench else 1.0) * seen
        var ov := cell.get_node_or_null("Over") as Control # the rune mark over a bench card
        if ov != null:
            ov.modulate.a = seen
        # a new 3D card (a card just put on the bench) draws nothing for 1–2 frames → the still card stands in meanwhile, one
        # frame longer than the 3D card stays off
        var fresh := int(c3.get_meta("fresh", 0))
        c3.set_meta("fresh", maxi(fresh - 1, 0))
        if fresh > 1:
            fa = 0.0
''')
s = sub(s, '''        c3.modulate.a = fa
        cn.modulate.a = 0.0
''', '''        if not is_equal_approx(fa, c3.modulate.a): # its shader gets the new alpha now, not one frame later (card3d.gd _process)
            ((c3.get("view") as CanvasItem).material as ShaderMaterial).set_shader_parameter("fade", fa)
        c3.modulate.a = fa
        cn.modulate.a = seen if fresh > 0 else 0.0
''')
s = sub(s, '''    cn.modulate.a = 0.0
    c3.modulate.a = 1.0
''', '''    c3.set_meta("fresh", 4 if cell.get_parent() == bench else 0)
    var again := _resort.bind(cell)
    if not cell.is_connected("sort_children", again):
        cell.connect("sort_children", again)
    cn.modulate.a = 0.0
    c3.modulate.a = 1.0
''')
s = sub(s, '''        c3.z_index = 2 if cell == want or c3.pick_on else 1 # the hovered card's tilted corners draw over its neighbours
''', '''        c3.z_index = 2 if cell == want or c3.pick_on else 1 # the hovered card's tilted corners draw over its neighbours
        var top: bool = _fly.has(cell) and bool(_fly[cell][3])
        var spot := _offset(cell, dt) # the cell has no inner margin: both cards rest at (0, 0)
        if not c3.position.is_equal_approx(spot):
            c3.position = spot
        if not cn.position.is_equal_approx(spot):
            cn.position = spot
        cn.z_index = (4 if top else 1) if fresh > 0 else 0
        if top: # the card that was in the hand: over the others, its shadow is not cut at the shop's line
            c3.z_index = 4
            c3.drop_clip_y = -1.0
''')
s = sub(s, '''    var c3: Control = _on[cell]
    _on.erase(cell)
''', '''    var c3: Control = _on[cell]
    _on.erase(cell)
    _fly.erase(cell)
    _in.erase(cell)
''')
wr('scripts/ui/shop_card3d.gd', s)

# ---- bench_hand: who moved?
s = rd('scripts/ui/bench_hand.gd')
s = sub(s, '''const FRAME := ''', '''const SLIDE_S := 0.12 # 339zzl (owner C1): a card that changed its place slides there
var slider: Node = null # shop_card3d.gd (prep sets it)
var come := {} # uid → canvas px of the top-left of the card that was just let go (prep.gd)
var _had := {} # cell → [uid, position] as of the last frame
var _lay := [] # the room of the hand; changed (resize, hearts, screen shown again) = no slide
const FRAME := ''')
s = sub(s, '''    var top_i := -1
    for i in n:
''', '''    var top_i := -1
    var lay := [size, lo, hi, is_visible_in_tree()]
    var was := {} # uid → where its card was drawn in the last frame
    if slider != null and lay == _lay and lay[3]:
        for cl in _had:
            was[_had[cl][0]] = slider.drawn_at(cl)
    for i in n:
''')
s = sub(s, '''    # s339u4r5 B1 (owner): while something is held, the hand keeps''', '''    if slider != null:
        _slide_moved(list, was)
        _lay = lay
    # s339u4r5 B1 (owner): while something is held, the hand keeps''')
s = sub(s, '''func _adds_now() -> bool:''', '''func _slide_moved(list: Array[Control], was: Dictionary) -> void: # 339zzl C1
    var had := {}
    for c in list:
        var uid := float(c.get_meta("uid", -1.0))
        var old: Array = _had.get(c, [])
        had[c] = [uid, c.position]
        if come.has(uid):
            slider.slide(c, come[uid], SLIDE_S, true)
        elif not was.has(uid):
            slider.stop(c)
        elif old.is_empty() or old[0] != uid or not (old[1] as Vector2).is_equal_approx(c.position):
            slider.slide(c, was[uid], SLIDE_S)
    come = {}
    _had = had


func _adds_now() -> bool:''')
wr('scripts/ui/bench_hand.gd', s)

# ---- prep
s = rd('scripts/ui/prep.gd')
s = sub(s, '''const MFLY := ''', '''const CARD_FLY := preload("res://scripts/ui/card_fly.gd") # 339zzl
const MFLY := ''')
s = sub(s, '''        bench_hand.set("held_at", func() -> Vector2: return _drag_at)
''', '''        bench_hand.set("held_at", func() -> Vector2: return _drag_at)
        bench_hand.set("slider", shop3d) # 339zzl
''')
s = sub(s, '''    var src: Control = cells.get(_key(ref))
    if src != null: # web .dragging: the picked-up thing stays faint in its place
        src.set_meta("pre_drag", src.modulate)
        src.modulate = Color(1, 1, 1, 0.35)
    _stage_dim_drag(ref, true)
''', '''    _back_done()
    _held_snap = []
    _held_id = _thing(ref)
    _held_bench = _bench_uid_list()
    _empty_place(ref, true)
''')
s = func(s, '_stage_dim_drag', '''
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
''')
s = sub(s, '''func drag_ended() -> void:
''', '''func drag_ended() -> void:
    var let: Variant = _drag_from # 339zzl
''')
s = sub(s, '''    _stage_dim_drag(_drag_from, false)
''', '')
s = sub(s, '''        if cell.has_meta("pre_drag"): # a drop re-renders the cells first (look() sets modulate) → restore only a cancelled drag
            if cell.modulate == Color(1, 1, 1, 0.35):
                cell.modulate = cell.get_meta("pre_drag")
            cell.remove_meta("pre_drag")
''', '')
s = sub(s, '''            cell.drop_ok = false
            restyle(cell)
    _dock_style(false)

''', '''            cell.drop_ok = false
            restyle(cell)
    _dock_style(false)
    if let is Dictionary:
        _let_go(let)

''')
# merge: the bench waits until the last copy is an orb and leaves
s = sub(s, '''        _merge_wait[uid] = cb
''', '''        _merge_wait[uid] = cb
        if shop3d != null:
            shop3d.bench_wait(true) # 339zzl (owner D1)
''')
# the copies stand there from the frame their cards go (was: 1–2 frames with nothing, _fly_go waited for the aim first)
s = sub(s, '''    var to := _pic_rect(ref)
    var nf := 0
''', '''    var to := _pic_rect(ref)
    var go := func() -> void: shop3d.bench_wait(false)
    var sp: Array = TH.TRIBE_SHAPE.get(app.cm[id].get("tribe"), ["square", "mute"])
    var fl := []
    for k in froms.size():
        var fr: Dictionary = froms[k]
        fl.append(MFLY.play(_fx_layer(), id, fr["r"], to.get_center(), TH.c(sp[1]), MFLY.GAP_S * float(k), done if k == froms.size() - 1 else [],
            fr.get("tex"), bool(fr.get("flip", false)), go if k == froms.size() - 1 else Callable()))
    var nf := 0
''')
a = s.index('\tif to.size.x <= 0.0:\n\t\tfor f in done:')
b = s.index('# creature picture rect in canvas px: board', a)
s = s[:a] + tabs('''    for f in fl:
        if is_instance_valid(f):
            if to.size.x > 0.0:
                f._to = to.get_center()
            else: # the place is not on screen any more: no flight, only the result
                f._t = 99.0

''') + s[b:]
# the empty shop slot's floor in its own function (bought and held look the same)
a = s.index('\t\tvar e := Panel.new()\n\t\te.name = "EmptySlot"')
b = s.index('\t\tcell.add_child(wrap)\n\t\treturn\n', a)
floor = s[a:b] + '\t\tcell.add_child(wrap)\n\t\treturn wrap\n'
s = s[:a] + '\t\t_empty_floor(cell, cn)\n\t\treturn\n' + s[b + len('\t\tcell.add_child(wrap)\n\t\treturn\n'):]
floor = ''.join(l[1:] if l.startswith('\t') else l for l in floor.splitlines(True))
s = sub(s, '''func _fill_shop(cell: Control, i: int) -> void:
''', '''func _empty_floor(cell: Control, cn: Control) -> Control: # the dark floor + paw of a slot without a card
''' + floor + '''
func _fill_shop(cell: Control, i: int) -> void:
''')
s = sub(s, '''                    _pos_uid[float(u["uid"])]["flip"] = spr.flip_h
''', '''                    _pos_uid[float(u["uid"])]["flip"] = spr.flip_h
                    _pos_uid[float(u["uid"])]["d"] = _board_pic(ref) # 339zzl
''')
s = sub(s, '''    cell.set_meta("pick3d", cell.picked) # r4m A3: the open bench card pops up
''', '''    cell.set_meta("pick3d", cell.picked) # r4m A3: the open bench card pops up
    cell.set_meta("uid", float(u["uid"]) if u != null else -1.0) # 339zzl: bench_hand.gd follows the unit, not the slot
''')
wr('scripts/ui/prep.gd', s)
print('p11 ok')
