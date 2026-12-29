# set 339zzi: blue slot outlines of the bench -> one soft dark shadow + "put a card here" on an empty bench
# order: s339zzg p1-p6, s339zzh p7, this one. Run from anywhere (paths are literal).
import sys, os, shutil
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set339/s339zzg/patches')
from lib import G, rd, wr, sub, texts

# a second run starts from the backups again
for f in ['scripts/ui/bench_hand.gd', 'scripts/ui/prep.gd', 'tests/click.gd', 'data/ui_th.json', 'data/ui_en.json']:
    if not os.path.exists(G + f + '.bak-s339zzi'):
        shutil.copyfile(G + f, G + f + '.bak-s339zzi')
    else:
        shutil.copyfile(G + f + '.bak-s339zzi', G + f)
shutil.copyfile('D:/GitHub/automon-arena/claude/preview-set339/s339zzi/bench_shadow.gd.txt', G + 'scripts/ui/bench_shadow.gd')

s = rd('scripts/ui/bench_hand.gd')
s = sub(s, '''        var fs := get_node_or_null("BenchSlots") as Control # 339zzg: outlines of the free slots, same room left and right of the cards
        if fs:
''', '''        var fs := get_node_or_null("BenchShadow") as Control # 339zzi: dark ground under the whole bench, same room left and right of the middle
        if fs:
''')
s = sub(s, '''            fs.call("aim", hcx, n, step, pitch, Rect2(Vector2(0, base + FRAME.position.y * card_scale), fw), room, max_slots, held, held and _adds_now(), dt)
''', '''            fs.call("aim", Rect2(hcx - room / 2.0, base + FRAME.position.y * card_scale, room, fw.y), held, held and _adds_now(), n == 0, (inv * (held_at.call() as Vector2)).x if held and held_at.is_valid() else 0.0, dt)
''')
s = sub(s, '''const FRAME := Rect2(7.5,''', '''var held_at := Callable() # 339zzi: the pointer while a card is held (mouse or finger)
const FRAME := Rect2(7.5,''')
wr('scripts/ui/bench_hand.gd', s)

s = rd('scripts/ui/prep.gd')
s = sub(s, '''        var bl: Control = load("res://scripts/ui/bench_slots.gd").new() # 339zzg C1: outlines of the free slots, behind the cards
        bench_hand.add_child(bl)
''', '''        var bl: Control = load("res://scripts/ui/bench_shadow.gd").new() # 339zzi: soft dark ground while a card is held, behind the cards
        bl.dress(bench_hand.get_node_or_null("BenchCount") as Label, TH.ui_text("g_bench_put"))
        bench_hand.add_child(bl)
''')
s = sub(s, '''        bench_hand.set("adds_now", bench_adds_now)
''', '''        bench_hand.set("adds_now", bench_adds_now)
        bench_hand.set("held_at", func() -> Vector2: return _drag_at)
''')
wr('scripts/ui/prep.gd', s)

texts({'g_bench_put': ('วางการ์ดตรงนี้', 'Place a card here')})

s = rd('tests/click.gd')
s = sub(s, '''    # one fight
    app.start_new_run(4242)
''', '''    await _bench()
    # one fight
    app.start_new_run(4242)
''')
s = sub(s, '''func _clean() -> void:
''', '''# 339zzi: the bench while a shop card is held (button down, moves, button up)
func _hold(from: Vector2, to: Vector2) -> void:
    await _move(from)
    await _press(from, true)
    await _drag(from, to)

func _back(from: Vector2, to: Vector2) -> void:
    await _drag(from, to)
    await _press(to, false)

func _drag(from: Vector2, to: Vector2) -> void:
    for i in 10:
        var e := InputEventMouseMotion.new()
        e.button_mask = MOUSE_BUTTON_MASK_LEFT
        e.relative = (to - from) / 10.0
        await _send(e, from.lerp(to, (i + 1) / 10.0))
    await create_timer(0.4).timeout

func _press(p: Vector2, down: bool) -> void:
    var e := InputEventMouseButton.new()
    e.button_index = MOUSE_BUTTON_LEFT
    e.pressed = down
    e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
    await _send(e, p)

func _bench() -> void:
    app.start_new_run(4242)
    app.P["gold"] = 50.0
    app.render()
    await _fr(20)
    var pr: Node = app.prep
    var sh: Control = pr.bench_hand.get_node("BenchShadow")
    var lb: Label = sh.get_node("BenchHint")
    var area := _rect(pr.bench_drop)
    var on := area.position + Vector2(area.size.x * 0.8, area.size.y * 0.5)
    var off := Vector2(area.end.x, area.position.y - 90.0) # bare ground right of the board tiles
    var dark := func() -> float: return float((sh.material as ShaderMaterial).get_shader_parameter("dark"))
    check(not sh.visible, "bench: no shadow while nothing is held")
    for i in 2:
        var from := _rect(pr.cells["s_%d" % i]).get_center()
        await _hold(from, off)
        var far: float = dark.call()
        check(sh.visible and far > 0.0, "bench %d: a held card must darken the bench" % i)
        check(lb.is_visible_in_tree() == (i == 0), "bench %d: the words belong to an empty bench only" % i)
        check(lb.text == TH.ui_text("g_bench_put") and lb.get_minimum_size().x < lb.size.x, "bench: words '%s'" % lb.text)
        if i == 0:
            check(absf(_rect(lb).get_center().x - _rect(pr.bench_hand.get_node("BenchCount")).get_center().x) < 1.0, "bench: words not above the count")
            check(_rect(sh).encloses(area.grow(-6.0)), "bench: the shadow must cover the drop area %s %s" % [_rect(sh), area])
        await _shot("bench-%d" % i)
        await _press(off, false)
        await create_timer(0.4).timeout
        check(not sh.visible and pr.bench_hand.cards().size() == i, "bench %d: let go outside the bench = no shadow, no card" % i)
        await _hold(from, on)
        check(dark.call() > far + 0.05, "bench %d: darker with the pointer over the bench" % i)
        check(lb.is_visible_in_tree() == (i == 0), "bench %d: the words stay while the held card is beside them" % i)
        if i == 0:
            await _drag(on, area.get_center())
            check(not lb.is_visible_in_tree(), "bench: no words under the held card")
        if DisplayServer.get_name() == "headless": # the drop copies the screen (prep._drag_fly_rect): no picture there
            await _back(on, off)
            app.do_buy(i, null)
        else:
            await _press(on if i > 0 else area.get_center(), false)
        await create_timer(0.4).timeout
        check(not sh.visible and pr.bench_hand.cards().size() == i + 1, "bench %d: let go on the bench = one card more" % i)

func _clean() -> void:
''')
wr('tests/click.gd', s)

# the outlines are gone (their ring picture stays: slot_cell.gd draws it on a card)
for f in ['scripts/ui/bench_slots.gd', 'scripts/ui/bench_slots.gd.uid']:
    if os.path.exists(G + f):
        os.replace(G + f, G + f + '.bak-s339zzi')

# shots with real drags: from the 339zzg script
s = rd('s339zzg_drag.gd')
s = s.replace('BenchSlots', 'BenchShadow').replace('s339zzg', 's339zzi')
s = s.replace('for st in ["n0",', 'for st in ["n0", "away0",')
s = s.replace('var n := int(st.substr(1)) if st.length() == 2 else 3', 'var n := 0 if st == "away0" else (int(st.substr(1)) if st.length() == 2 else 3)')
s = s.replace('if st == "away":', 'if st.begins_with("away"):')
a = s.index('\tawait _put(2)\n\tfor h in [["gold"'); b = s.index('\tprint("DONE")')
s = s[:a] + s[b:]
s = s.replace('print("INFO %s: outlines %s free %d shown %d" % [st, bl.visible, 6 - b0, bl.rects.size() if bl.visible else 0])',
              'print("INFO %s: shadow %s words %s dark %s" % [st, bl.visible, bl.get_node("BenchHint").is_visible_in_tree(), bl.material.get_shader_parameter("dark")])')
s = s.replace('gold %s outlines %s', 'gold %s shadow %s')
assert 'rects' not in s
open(G + 's339zzi_drag.gd', 'w', encoding='utf-8', newline='\n').write(s)
print('ok')
