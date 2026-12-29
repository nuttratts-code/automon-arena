# set 339zzk (owner, 23 Dec: A2 B2 C1): a card never shows a blue ring (drag swap + tribe look-up both off) ·
# the floor ring under a board unit lights only when letting go there is taken, and never stays lit after the drop
# order: s339zzg p1-p6, s339zzh p7, s339zzi p8, s339zzj p9, this one. A second run starts from the *.bak-s339zzk files.
# usage: p10.py [tests]  — "tests" = only the new checks (to see them fail on the old code)
import sys, os, shutil
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set339/s339zzg/patches')
from lib import G, rd, wr, sub, func

for f in ['scripts/ui/slot_cell.gd', 'scripts/ui/prep.gd', 'scripts/ui/shop_card3d.gd', 'scripts/ui/card3d/card3d.gd', 'tests/click.gd', 'tests/test_ui.gd']:
    if not os.path.exists(G + f + '.bak-s339zzk'):
        shutil.copyfile(G + f, G + f + '.bak-s339zzk')
    else:
        shutil.copyfile(G + f + '.bak-s339zzk', G + f)

# ---- the checks
s = rd('tests/test_ui.gd')
s = sub(s, '''    P["shop"][0] = {"id": "HL-7", "locked": false}
    _bench_add_drag(app, {"at": "shop", "i": 0.0}, "n_1")
    if P["bench"][1]["id"] != "WN-7" or P["gold"] != 99.0:
        return "full bench: the shop card was bought"
''', '''    P["shop"][0] = {"id": "HL-7", "locked": false}
    ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "n_1")
    if P["bench"][1]["id"] != "WN-7" or P["gold"] != 99.0:
        return "full bench: the shop card was bought"
    if ring:
        return "full bench: a shop card over another card is marked as taken, but the drop is refused"
    # 339zzk (owner C1): the floor ring of a taken tile lights for a shop card only when it merges there
    ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_1_0")
    if ring or P["gold"] != 99.0:
        return "shop card over another board unit: tile lit %s, gold %s (want not lit, not bought)" % [ring, P["gold"]]
    P["shop"][0] = {"id": "PT-1", "locked": false}
    _bench_add_set(app, ["WN-2", "WN-7", "HL-7", "SF-6", "HL-1", "WY-8"], ["PT-1", ""])
    ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_1_0")
    if ring or P["board"][1][0]["level"] != 1.0:
        return "shop card over the same kind, 2 copies only: tile lit %s" % ring
    P["shop"][0] = {"id": "PT-1", "locked": false}
    _bench_add_set(app, ["PT-1", "WN-7", "HL-7", "SF-6", "HL-1", "WY-8"], ["PT-1", ""])
    ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_1_0")
    if not ring or P["board"][1][0]["level"] != 2.0:
        return "shop card = the 3rd copy over a board unit: tile lit %s, level %s (want lit + level 2)" % [ring, P["board"][1][0]["level"]]
    P["shop"][0] = {"id": "HL-7", "locked": false}
    ring = _bench_add_drag(app, {"at": "shop", "i": 0.0}, "b_0_0")
    if not ring or P["board"][0][0] == null or P["board"][0][0]["id"] != "HL-7":
        return "shop card over an empty tile: tile lit %s (want lit + bought)" % ring
''')
wr('tests/test_ui.gd', s)

s = rd('tests/click.gd')
s = sub(s, '''# 339zzj: which ring a card shows (its colour, transparent = none), read from the card picture itself
''', '''# 339zzk: a card shows no ring in any state (owner A2 B2) — no ring part in its picture, no box drawn by its cell
''')
s = func(s, '_ring', '''func _no_ring(k: String) -> bool:
    var cell: Control = app.prep.cells[k]
    var c3: Node = cell.get_node_or_null("Card3D")
    var sb: StyleBoxFlat = cell.get_theme_stylebox("panel") as StyleBoxFlat
    for card: Node in ([c3.card, c3.card_lo] if c3 != null else []):
        var r := card.get_node_or_null("Card/Ring") as Control
        if r != null and r.visible:
            return false
    return sb == null or (sb.border_width_top == 0 and sb.bg_color.a == 0.0)

# the light of a board tile: its colour, null = off
func _tile(k: String) -> Variant:
    var sk: Array = app.prep.cells[k].stage_slot
    var rk: String = app.stage.key(int(sk[0]), int(sk[1]), int(sk[2]))
    return app.stage.tiles[rk].albedo_color if app.stage.lit.has(rk) else null
''')
a = s.index('func _rings() -> void:')
b = s.index('func _clean() -> void:')
r = s[a:b]
r = r.replace('_ring("n_1").a == 0.0, "tapped bench', '_no_ring("n_1"), "tapped bench')
r = r.replace('_ring("n_0").a == 0.0 and _ring("n_1").a == 0.0 and _ring("s_1").a == 0.0, "can merge', '_no_ring("n_0") and _no_ring("n_1") and _no_ring("s_1"), "can merge')
r = sub(r, '''    check(_ring("n_0") == TH.c("accent") and _ring("n_2").a == 0.0, "tribe look-up: ring on that tribe only")
''', '''    check(_no_ring("n_0") and _no_ring("n_2"), "tribe look-up: no ring on cards")
    check(pr.cells["n_0"].modulate.a == 1.0 and pr.cells["n_2"].modulate.a < 0.5, "tribe look-up: the other tribes fade")
''')
r = sub(r, '''    check(_ring("n_0").a == 0.0, "tribe look-up closed: ring off")
''', '''    check(pr.cells["n_2"].modulate.a == 1.0, "tribe look-up closed: no card faded")
''')
r = sub(r, '''    check(_ring("n_1") == pr.cells["n_1"].DROP and _ring("n_0").a == 0.0, "full bench, unit over a card: swap ring on that card only")
''', '''    check(_no_ring("n_1") and _no_ring("n_0"), "full bench, unit over a card (swap): no ring")
''')
r = sub(r, '''    check(_ring("n_1").a == 0.0, "let go elsewhere: swap ring off")
''', '''    check(_no_ring("n_1"), "let go elsewhere: no ring")
    # 339zzk: a shop card over a taken place — the light says yes only when the drop is taken, and goes out after it
    app.P["shop"][0] = {"id": "HL-7", "locked": false}
    app.render()
    await _fr(10)
    var shop := _rect(pr.cells["s_0"]).get_center()
    var ids := func() -> Array: return (app.P["bench"] as Array).map(func(u: Variant) -> Variant: return u["id"])
    var was: Array = ids.call()
    var card1 := _rect(pr.cells["n_1"]).get_center()
    await _hold(shop, card1)
    check(_no_ring("n_1"), "full bench, shop card over another card: no ring")
    await _shot("ring-shop")
    if DisplayServer.get_name() == "headless": # letting go of a CARD copies it from the last drawn frame (prep._drag_fly_rect); no frame here
        await _back(card1, off)
        await create_timer(0.4).timeout
    else:
        await _press(card1, false)
        await create_timer(0.4).timeout
        check(ids.call() == was and app.P["gold"] == 50.0 and _no_ring("n_1"), "full bench, shop card let go on another card: not bought, no ring left")
    await _hold(shop, unit)
    check(_tile("b_1_0") == null, "shop card over another board unit: its tile does not light")
    await _shot("tile-shop")
    await _press(unit, false)
    await create_timer(0.4).timeout
    check(app.P["board"][1][0]["id"] == "WN-2" and app.P["gold"] == 50.0 and _tile("b_1_0") == null, "shop card let go on another board unit: not bought, no light left")
    var free := _rect(pr.cells["b_0_1"]).get_center()
    await _hold(shop, free)
    check(_tile("b_0_1") == pr.cells["b_0_1"].DROP and _tile("b_1_0") == null, "shop card over an empty tile: that tile lights")
    await _back(free, off)
    await create_timer(0.4).timeout
    check(_tile("b_0_1") == null, "let go elsewhere: tile light off")
    await _hold(card1, unit)
    check(_tile("b_1_0") == pr.cells["b_1_0"].DROP, "bench card over a board unit (swap): the tile lights")
    await _back(unit, off)
    await create_timer(0.4).timeout
    app.P["gold"] = 0.0
    app.render()
    await _fr(10)
    await _hold(shop, free)
    await _press(free, false)
    await create_timer(0.4).timeout
    check(app.P["board"][0][1] == null and _tile("b_0_1") == null, "a buy refused for gold: no light left on the tile")
    app.P["gold"] = 50.0
    app.P["bench"][5]["id"] = "WN-2"
    app.P["shop"][0] = {"id": "WN-2", "locked": false}
    app.render()
    await _fr(10)
    await _hold(shop, unit)
    check(_tile("b_1_0") == TH.c("gold"), "shop card = the 3rd copy over a board unit: the tile lights gold")
    await _shot("tile-merge")
    await _back(unit, off)
    await create_timer(0.4).timeout
    check(_tile("b_1_0") == null, "3rd copy let go elsewhere: gold light off")
''')
s = s[:a] + r + s[b:]
assert '_ring("' not in s.replace('_no_ring("', '')
wr('tests/click.gd', s)
if sys.argv[1:] == ['tests']:
    print('TESTS ONLY')
    sys.exit()

# ---- the cell: a card draws no ring; the light goes out with the drop
s = rd('scripts/ui/slot_cell.gd')
s = sub(s, '''        # 339zzj (owner B1 C2 D1): a card (bench + shop) draws no ring for "tapped" (it pops up) and none for "can merge" (its gold glow
        # says so). Left: letting go swaps (full bench) · tribe look-up. Painted on the card's own frame (shop_card3d → card3d.set_ring)
        set_meta("ring", DROP if drop_ok and not mergeable else (TH.c("accent") if hi > 0 else Color.TRANSPARENT))
''', '''        # 339zzj + 339zzk (owner B1 C2 D1 · A2 B2): a card (bench + shop) draws no ring in any state. Tapped = it pops up · can merge = its
        # gold glow · tribe look-up = the other tribes fade (modulate above) · letting go swaps = no mark
''')
s = sub(s, '''    var ring: bool = ok and not prep.bench_add(data["ref"], ref) # set 339zze C1: "add" lights the whole bench, not this one card
    if ring != drop_ok:
''', '''    # set 339zze C1: "add" lights the whole bench, not this one card · 339zzk C1: no light where drop_on refuses
    var ring: bool = ok and prep.lands(data["ref"], ref) and not prep.bench_add(data["ref"], ref)
    if ring != drop_ok:
''')
s = sub(s, '''func _drop_data(_at: Vector2, data: Variant) -> void:
    drop_ok = false
''', '''# 339zzk: the light goes out here — a refused drop draws nothing new, so the cell stayed lit until the next change
func _unlight() -> void:
    if drop_ok:
        drop_ok = false
        prep.restyle(self)

func _drop_data(_at: Vector2, data: Variant) -> void:
    _unlight()
''')
s = sub(s, '''    if what == NOTIFICATION_DRAG_END and prep != null:
        drop_ok = false
''', '''    if what == NOTIFICATION_DRAG_END and prep != null:
        _unlight()
''')
wr('scripts/ui/slot_cell.gd', s)

s = rd('scripts/ui/prep.gd')
s = sub(s, '''func drop_on(from: Dictionary, to: Dictionary) -> void:
''', '''# 339zzk (owner C1): would drop_on take it? A shop card on a taken cell only merges; anything else there is refused with a
# message (can_drop stays true so the message shows)
func lands(from: Dictionary, to: Dictionary) -> bool:
    return from["at"] != "shop" or unit_at(to) == null \\
        or shop_merge_targets(shop_id(from)).any(func(r: Dictionary) -> bool: return _key(r) == _key(to))

func drop_on(from: Dictionary, to: Dictionary) -> void:
''')
wr('scripts/ui/prep.gd', s)

# ---- the card picture: the ring part goes
s = rd('scripts/ui/shop_card3d.gd')
s = sub(s, '''        var rc: Color = (cell as Control).get_meta("ring", Color.TRANSPARENT) # 339zzj: swap / tribe look-up ring (slot_cell.look)
        if rc != c3.get_meta("ring", Color.TRANSPARENT):
            c3.set_ring(rc)
            c3.set_meta("ring", rc)
            wake = 3
''', '')
wr('scripts/ui/shop_card3d.gd', s)
s = rd('scripts/ui/card3d/card3d.gd')
a = s.index('const RING_TEX := ')
b = s.index('# set 339v: viewports render only')
s = s[:a] + s[b:]
wr('scripts/ui/card3d/card3d.gd', s)
print('OK')
