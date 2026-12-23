# set 339zzj (owner, 23 Dec: A1 B1 C2 D1): floor words off · card rings "tapped" (blue) + "can merge" (gold) off, bench + shop ·
# the two rings left (tribe look-up, swap on a full bench) are painted on the card's own frame instead of the whole cell
# needs make_ring.py + `--headless --import` first (data/ui_shop/s339zzj_ring.png)
# order: s339zzg p1-p6, s339zzh p7, s339zzi p8, this one. A second run starts from the *.bak-s339zzj files.
import sys, os, shutil
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set339/s339zzg/patches')
from lib import G, rd, wr, sub, func, js, save_js

for f in ['scripts/ui/slot_cell.gd', 'scripts/ui/prep.gd', 'scripts/ui/shop_card3d.gd', 'scripts/ui/card3d/card3d.gd', 'tests/click.gd', 'data/ui_th.json', 'data/ui_en.json']:
    if not os.path.exists(G + f + '.bak-s339zzj'):
        shutil.copyfile(G + f, G + f + '.bak-s339zzj')
    else:
        shutil.copyfile(G + f + '.bak-s339zzj', G + f)

# ---- the cell: which state draws what
s = rd('scripts/ui/slot_cell.gd')
s = sub(s, '''const RING := preload("res://scripts/ui/nine_frame.gd")
const RING_TEX := preload("res://data/ui_shop/s339zzg_slot.png")
''', '''''')
s = sub(s, '''var _ring: Control = null
''', '''''')
s = func(s, '_ring_show', '')
s = sub(s, '''# 339zzg: the state ring = the painted outline of the free bench slots (2 cut corners), no code-drawn box
''', '''''')
s = func(s, 'look', '''func look(filled: bool, _shop: bool = false, locked: bool = false, _cant: bool = false) -> void:
    modulate = Color(1, 1, 1, 0.35) if hi < 0 else Color.WHITE # set 320 A1: an unaffordable card is not faded (red price only)
    if stage_slot.is_empty():
        # 339zzj (owner B1 C2 D1): a card (bench + shop) draws no ring for "tapped" (it pops up) and none for "can merge" (its gold glow
        # says so). Left: letting go swaps (full bench) · tribe look-up. Painted on the card's own frame (shop_card3d → card3d.set_ring)
        set_meta("ring", DROP if drop_ok and not mergeable else (TH.c("accent") if hi > 0 else Color.TRANSPARENT))
        add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 0, 0))
        return
    # set 207 P0: arena cells draw no 2D frame — every state lights the tile's rune rim only
    var line := TH.c("line") if filled else TH.c("arena-line")
    if locked or mergeable:
        line = TH.c("gold")
    if hi > 0:
        line = TH.c("accent")
    if picked:
        line = TH.c("sel")
    if drop_ok:
        line = TH.c("gold") if mergeable else DROP # 339zzg: light blue of the arena rings, gold = this drop merges
    if stage != null:
        stage.tint(int(stage_slot[0]), int(stage_slot[1]), int(stage_slot[2]), line if locked or mergeable or hi > 0 or picked or drop_ok else null)
    add_theme_stylebox_override("panel", TH.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 3, 2))
''')
wr('scripts/ui/slot_cell.gd', s)

# ---- the 3D card: a ring painted on its frame = lifts and tilts with the card, never wider than it
s = rd('scripts/ui/card3d/card3d.gd')
s = sub(s, '''# set 339v: viewports render only while this card is in use (the shop keeps a hidden spare)
''', '''const RING_TEX := preload("res://data/ui_shop/s339zzj_ring.png") # white, the outer shape of the card frames
var _rings: Array[NineFrame] = []
func set_ring(col: Color) -> void: # 339zzj: transparent = off · under the level stars, over the painted frame
    if _rings.is_empty():
        if col.a <= 0.0:
            return
        for k: Control in [card, card_lo]:
            var fr := k.get_node("Card/Frame") as Control
            var r := NineFrame.new()
            r.name = "Ring"
            r.texture = RING_TEX
            r.mode = NineFrame.Mode.WHOLE
            fr.add_sibling(r)
            r.set_anchors_preset(Control.PRESET_FULL_RECT)
            r.offset_left = fr.offset_left
            r.offset_top = fr.offset_top
            r.offset_right = fr.offset_right
            r.offset_bottom = fr.offset_bottom
            _rings.append(r)
    for r in _rings:
        r.visible = col.a > 0.0
        r.tint = col

# set 339v: viewports render only while this card is in use (the shop keeps a hidden spare)
''')
wr('scripts/ui/card3d/card3d.gd', s)

s = rd('scripts/ui/shop_card3d.gd')
s = sub(s, '''        var r := str((cell as Control).get_global_rect(),''', '''        var rc: Color = (cell as Control).get_meta("ring", Color.TRANSPARENT) # 339zzj: swap / tribe look-up ring (slot_cell.look)
        if rc != c3.get_meta("ring", Color.TRANSPARENT):
            c3.set_ring(rc)
            c3.set_meta("ring", rc)
            wake = 3
        var r := str((cell as Control).get_global_rect(),''')
wr('scripts/ui/shop_card3d.gd', s)

# ---- the floor words
s = rd('scripts/ui/prep.gd')
s = sub(s, '''var col_labels: Array = []
''', '')
s = sub(s, '''    col_labels = [_part(lay, "ColBack", "Label"), _part(lay, "ColMid", "Label"), _part(lay, "ColFront", "Label")]
''', '')
s = sub(s, '''    xs_label = (col_labels[2] as Label).duplicate()
''', '''    var xt := find_child("ColFront", true, false) as Label # 339zzj A1: back / mid / front on the floor are off; the scene's third label is only the look of this one
    xs_label = xt.duplicate() if xt != null else Label.new()
''')
s = sub(s, '''    (col_labels[2] as Label).get_parent().add_child(xs_label)
''', '''    board_grid.add_child(xs_label)
''')
s = sub(s, '''    for i in 3: # 339zzg: the floor words follow the language
        (col_labels[i] as Label).text = TH.ui_text(["col_back", "col_mid", "g_col_front"][i])
    for l in col_labels: # labels draw above the cells
        if l.get_parent() == board_grid:
            board_grid.move_child(l, -1)
''', '')
a = s.index('\tfor i in 3: # set 207 P6: labels back')
b = s.index('\n# s347 r7b E1 SAMPLE', a)
s = s[:a] + s[b:]
s = func(s, '_show_col_labels', '')
s = sub(s, '''    _show_col_labels(true)
''', '')
s = sub(s, '''    _show_col_labels(false)
''', '')
s = sub(s, '''States (merge
# target, drop) = a coloured ring from slot_cell.look(); no ring for picked / locked (set 325 D4).''', '''No ring
# for picked / locked (set 325 D4) nor for "can merge" (339zzj).''')
wr('scripts/ui/prep.gd', s)

for f in ['data/ui_th.json', 'data/ui_en.json']:
    d = js(f)
    del d['g_col_front']
    save_js(f, d)

# ---- mouse test: rings + floor words
s = rd('tests/click.gd')
s = sub(s, '''    await _bench()
    # one fight
''', '''    await _bench()
    await _rings()
    # one fight
''')
s = sub(s, '''func _clean() -> void:
''', '''# 339zzj: which ring a card shows (its colour, transparent = none), read from the card picture itself
func _ring(k: String) -> Color:
    var c3: Node = app.prep.cells[k].get_node_or_null("Card3D")
    var r: Control = c3.card.get_node_or_null("Card/Ring") if c3 != null else null
    if r == null or not r.visible:
        return Color.TRANSPARENT
    var fr: Control = c3.card.get_node("Card/Frame")
    check(Rect2(r.position, r.size).is_equal_approx(Rect2(fr.position, fr.size)), "ring %s: not on the card frame" % k)
    return r.tint

func _tap(at: Vector2) -> void:
    await _move(at)
    await _press(at, true)
    await _press(at, false)
    await _fr(6)

func _rings() -> void:
    app.start_new_run(4242)
    app.P["gold"] = 50.0
    var put := func(ids: Array) -> void:
        for i in 6:
            app.P["uid"] = float(app.P["uid"]) + 1.0
            app.P["bench"][i] = {"uid": app.P["uid"], "id": ids[i], "level": 1.0, "perm": {}, "paid": 3.0} if i < ids.size() else null
        app.render()
        await _fr(10)
    app.P["uid"] = float(app.P["uid"]) + 1.0
    app.P["board"][1][0] = {"uid": app.P["uid"], "id": "WN-2", "level": 1.0, "perm": {}, "paid": 3.0}
    app.P["shop"][1] = {"id": "HL-1", "locked": false}
    var pr: Node = app.prep
    await put.call(["HL-1", "HL-1", "SF-6", "PL-5"])
    var off := Vector2(_rect(pr.bench_drop).end.x, _rect(pr.bench_drop).position.y - 90.0)
    await _tap(_rect(pr.cells["n_1"]).get_center())
    check(pr.cells["n_1"].picked and _ring("n_1").a == 0.0, "tapped bench card: no ring")
    await _shot("ring-tapped")
    await _tap(_rect(pr.cells["s_1"]).get_center())
    check(pr.cells["n_0"].mergeable and pr.cells["n_1"].mergeable, "tapped shop card: two bench cards can merge with it")
    check(_ring("n_0").a == 0.0 and _ring("n_1").a == 0.0 and _ring("s_1").a == 0.0, "can merge: no ring (bench + shop)")
    await _shot("ring-merge")
    app.set_highlight(app.cm["HL-1"]["tribe"])
    await _fr(10)
    check(_ring("n_0") == TH.c("accent") and _ring("n_2").a == 0.0, "tribe look-up: ring on that tribe only")
    await _shot("ring-tribe")
    app.set_highlight(null)
    await _fr(10)
    check(_ring("n_0").a == 0.0, "tribe look-up closed: ring off")
    await put.call(["HL-1", "WY-8", "SF-6", "PL-5", "PT-1", "HL-1"])
    var unit := _rect(pr.cells["b_1_0"]).get_center()
    await _hold(unit, off)
    var words: Array = pr.board_grid.get_children().filter(func(c: Node) -> bool: return c is Label and c.visible and c != pr.xs_label)
    check(words.is_empty(), "floor words back / mid / front must stay off while a unit is held")
    await _drag(off, _rect(pr.cells["n_1"]).get_center())
    await _fr(6)
    check(_ring("n_1") == pr.cells["n_1"].DROP and _ring("n_0").a == 0.0, "full bench, unit over a card: swap ring on that card only")
    await _shot("ring-swap")
    await _back(_rect(pr.cells["n_1"]).get_center(), off)
    await create_timer(0.4).timeout
    check(_ring("n_1").a == 0.0, "let go elsewhere: swap ring off")

func _clean() -> void:
''')
wr('tests/click.gd', s)
