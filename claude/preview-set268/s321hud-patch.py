# set 321 note 305 (owner 304b + A2 3 rows + B1 tab as tall as the Lv tag): round box = "รอบ N" / trophy wins/10 / heart hearts,
# width fitted to the text; gold moves to a small tab Gold321 (coin + gold + "รอบหน้า +N") tucked under the shop plate's TOP edge,
# same plate.png 9-slice as the odds tag (m 80, sc 0.08). Env S321GOLD=c|l|r (centre / above lock-reroll / above the right cards),
# S321HUD=0 = off. Needs ui_r48/icon_trophy.png + icon_heart.png (S321-gpt-heart-split.py).
# usage: python s321hud-patch.py <g286>   (after s321tribe3; backups prep.gd.s321hud + s299_prep.gd.s321hud)
import sys, os, shutil
g = sys.argv[1]
def tabs(s): return s.replace('    ', '\t')
def patch(rel, pairs):
    p = os.path.join(g, rel); bak = p + '.s321hud'
    if os.path.exists(bak): sys.exit('already patched: ' + rel)
    t = open(p, encoding='utf-8').read()
    for old, new in pairs:
        old, new = tabs(old), tabs(new)
        assert t.count(old) == 1, (rel, old[:60], t.count(old))
        t = t.replace(old, new)
    shutil.copy(p, bak); open(p, 'w', encoding='utf-8', newline='\n').write(t)

patch('scripts/ui/prep.gd', [
("""        _lock299_icon(lk321)
""", """        _lock299_icon(lk321)
    _hud321(st, S)
"""),
("""func _tribe_left321() -> void:""", """func _hud321(st: Dictionary, S: Dictionary) -> void:   # set 321 note 305: round box 3 rows + gold tab on the shop plate
    if OS.get_environment("S321HUD") == "0" or OS.get_environment("S302R43") != "1":
        return
    var inf := find_child("Info299", true, false) as Control
    var lk := find_child("Lock299", true, false) as Control
    if inf == null or lk == null:
        return
    var top := lk.get_parent() as Control
    var R43: GDScript = load("res://scripts/ui/r43.gd")
    var hc := inf.get_node_or_null("ChipHearts") as Control
    var gc := inf.get_node_or_null("ChipGold") as Control
    if hc == null or gc == null:
        return
    var wc := inf.get_node_or_null("ChipWins") as Control
    if wc == null:
        wc = hc.duplicate() as Control
        wc.name = "ChipWins"
        inf.add_child(wc)
        var wv0 := wc.find_child("Value", true, false) as Label
        if wv0 != null: wv0.add_theme_color_override("font_color", Color("#FFD47B"))
        for pr in [[wc, "icon_trophy"], [hc, "icon_heart"]]:
            var ic := (pr[0] as Control).get_node_or_null("Row/Icon") as TextureRect
            if ic != null:
                ic.remove_meta("art")
                ic.texture = R43._tex(pr[1])
                ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
                ic.custom_minimum_size = Vector2(19, 17)
        gc.visible = false
        for ch in [wc, hc]:   # rows start under the title (no chip padding) so the box fits the text
            (ch as Control).add_theme_stylebox_override("panel", StyleBoxEmpty.new())
    var rb: Variant = app.run_boss_at()
    hud_title.text = TH.ui_text("round_boss" if rb != null else "round", {"n": _n(st["round"])})
    var wv := wc.find_child("Value", true, false) as Label
    if wv != null:
        wv.text = _n(st["wins"]) if bool(st["extra"]) else "%s/%s" % [_n(st["wins"]), _n(S["winsToFinish"])]
    hud_title.clip_text = false
    var fnt := hud_title.get_theme_font("font")
    var w := fnt.get_string_size(hud_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hud_title.get_theme_font_size("font_size")).x
    w = maxf(w, maxf(wc.get_combined_minimum_size().x, hc.get_combined_minimum_size().x)) + 2.0
    inf.offset_right = inf.offset_left + w
    _mv299(hud_title, inf, 0.0, 0, w, 0, 19)
    _mv299(wc, inf, 0.0, 0, w, 20, 40)
    _mv299(hc, inf, 0.0, 0, w, 41, 60)
    var dv := inf.get_node_or_null("Div302") as Control
    if dv != null: _mv299(dv, inf, 0.0, 0, w, 21, 22)
    var gt := top.get_node_or_null("Gold321") as HBoxContainer
    if gt == null:
        gt = HBoxContainer.new()
        gt.name = "Gold321"
        gt.add_theme_constant_override("separation", 3)
        var co := TextureRect.new()
        co.texture = R43._tex("coin")
        co.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        co.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        co.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        co.custom_minimum_size = Vector2(12, 10)
        co.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        co.mouse_filter = Control.MOUSE_FILTER_IGNORE
        gt.add_child(co)
        for pr in [["GoldV", 10, Color("#FFD47B")], ["NextV", 9, Color(0.93, 0.88, 0.76)]]:
            var l := Label.new()
            l.name = pr[0]
            l.add_theme_font_override("font", TH.font("body_b"))
            l.add_theme_font_size_override("font_size", pr[1])
            l.add_theme_color_override("font_color", pr[2])
            l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            l.mouse_filter = Control.MOUSE_FILTER_IGNORE
            gt.add_child(l)
        top.add_child(gt)
        var sp := OS.get_environment("S321GOLD")
        var x := -291.0 if sp == "l" else (383.0 if sp == "r" else 0.0)   # l = lock/reroll column centre · r = right edge of the cards · c = plate centre
        gt.anchor_left = 0.5
        gt.anchor_right = 0.5
        gt.offset_left = x
        gt.offset_right = x
        gt.grow_horizontal = Control.GROW_DIRECTION_BEGIN if sp == "r" else Control.GROW_DIRECTION_BOTH
        gt.anchor_top = 0.0
        gt.anchor_bottom = 0.0
        gt.offset_top = -6.0   # plate top line = Dock top 4 - 4 (s299_prep tray plate) -> visible strip -12..0, centred
        gt.offset_bottom = -6.0
        gt.grow_vertical = Control.GROW_DIRECTION_BOTH
    (gt.get_node("GoldV") as Label).text = chip_gold.text
    (gt.get_node("NextV") as Label).text = next_gold.text
    gt.tooltip_text = gc.tooltip_text
    gt.mouse_filter = Control.MOUSE_FILTER_PASS

func _tribe_left321() -> void:"""),
])

patch('scripts/ui/s299_prep.gd', [
("""                R43S._nine(self, R43S._tex("plate"), ou.grow_individual(3, 8, 3, -9.3), 80.0, 0.08, Color(1, 1, 1, 0.97))
""", """                R43S._nine(self, R43S._tex("plate"), ou.grow_individual(3, 8, 3, -9.3), 80.0, 0.08, Color(1, 1, 1, 0.97))
            var gu := _union(["Gold321"])   # set 321 note 305: gold tab = the odds tag mirrored onto the plate's top edge
            if gu.size.x > 0.0 and ub.size.x > 0.0:
                var R43G: GDScript = load("res://scripts/ui/r43.gd")
                var pt := ub.position.y - 4.0
                R43G._nine(self, R43G._tex("plate"), Rect2(gu.position.x - 7.0, pt - 12.0, gu.size.x + 14.0, 21.0), 80.0, 0.08, Color(1, 1, 1, 0.97))
"""),
])
print('ok')
