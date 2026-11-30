# set 321 note 306 (owner: A3 gold row under the reroll button = the left hanging tag grows to 2 rows, Lv/odds moves down ·
# B2 no "รอบหน้า +N" · C1 socket A frame · D1 bottom-left): round box = ONE row "รอบ N | trophy wins/10  heart hearts" (owner picture).
# Replaces the s321hud gold tab on the plate's top edge (S321GOLD no longer used).
# usage: python s321hud2-patch.py <g286>   (after s321hud; backups prep.gd.s321hud2 + s299_prep.gd.s321hud2)
import sys, os, shutil
g = sys.argv[1]
def tabs(s): return s.replace('    ', '\t')
def patch(rel, pairs):
    p = os.path.join(g, rel); bak = p + '.s321hud2'
    if os.path.exists(bak): sys.exit('already patched: ' + rel)
    t = open(p, encoding='utf-8').read()
    for old, new in pairs:
        old, new = tabs(old), tabs(new)
        assert t.count(old) == 1, (rel, old[:60], t.count(old))
        t = t.replace(old, new)
    shutil.copy(p, bak); open(p, 'w', encoding='utf-8', newline='\n').write(t)

OLD_BOX = """    hud_title.clip_text = false
    var fnt := hud_title.get_theme_font("font")
    var w := fnt.get_string_size(hud_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hud_title.get_theme_font_size("font_size")).x
    w = maxf(w, maxf(wc.get_combined_minimum_size().x, hc.get_combined_minimum_size().x)) + 2.0
    inf.offset_right = inf.offset_left + w
    _mv299(hud_title, inf, 0.0, 0, w, 0, 19)
    _mv299(wc, inf, 0.0, 0, w, 20, 40)
    _mv299(hc, inf, 0.0, 0, w, 41, 60)
    var dv := inf.get_node_or_null("Div302") as Control
    if dv != null: _mv299(dv, inf, 0.0, 0, w, 21, 22)
"""
NEW_BOX = """    hud_title.clip_text = false   # set 321 note 306: one row  รอบ N | trophy wins  heart hearts
    hud_title.add_theme_font_size_override("font_size", 18)
    for vl in [wc.find_child("Value", true, false), hc.find_child("Value", true, false)]:
        if vl is Label: (vl as Label).add_theme_font_size_override("font_size", 18)
    var fnt := hud_title.get_theme_font("font")
    var tw := fnt.get_string_size(hud_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
    var ww := wc.get_combined_minimum_size().x
    var hw := hc.get_combined_minimum_size().x
    var H := maxf(28.0, maxf(wc.get_combined_minimum_size().y, hc.get_combined_minimum_size().y))
    var x := 0.0
    _mv299(hud_title, inf, 0.0, x, x + tw, 0, H)
    x += tw + 9.0
    var dv := inf.get_node_or_null("Div302") as Control
    if dv != null: _mv299(dv, inf, 0.0, x, x + 1.0, 5.0, H - 5.0)   # vertical gold divider
    x += 10.0
    _mv299(wc, inf, 0.0, x, x + ww, 0, H)
    x += ww + 12.0
    _mv299(hc, inf, 0.0, x, x + hw, 0, H)
    x += hw + 2.0
    inf.offset_top = 130.0 - H   # bottom stays on the bench's bottom line (Info299 tray rect 64..130)
    inf.offset_bottom = 130.0
    inf.offset_right = inf.offset_left + x
"""
OLD_TAB_START = """    var gt := top.get_node_or_null("Gold321") as HBoxContainer"""
OLD_TAB_END = """    gt.mouse_filter = Control.MOUSE_FILTER_PASS
"""
NEW_TAB = """    var gt := top.get_node_or_null("Gold321") as HBoxContainer   # set 321 note 306: gold row under the reroll button (left hanging tag, row 1)
    if gt == null:
        var GH := 20.0
        gt = HBoxContainer.new()
        gt.name = "Gold321"
        gt.add_theme_constant_override("separation", 4)
        var co := TextureRect.new()
        co.texture = R43._tex("coin")
        co.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        co.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        co.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        co.custom_minimum_size = Vector2(16, 14)
        co.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        co.mouse_filter = Control.MOUSE_FILTER_IGNORE
        gt.add_child(co)
        var l := Label.new()
        l.name = "GoldV"
        l.add_theme_font_override("font", TH.font("body_b"))
        l.add_theme_font_size_override("font_size", 15)
        l.add_theme_color_override("font_color", Color("#FFD47B"))
        l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        l.mouse_filter = Control.MOUSE_FILTER_IGNORE
        gt.add_child(l)
        top.add_child(gt)
        gt.anchor_left = 0.5
        gt.anchor_right = 0.5
        gt.offset_left = -384.0   # = the Lv/odds row's left edge
        gt.offset_right = -384.0
        gt.anchor_top = 0.0
        gt.anchor_bottom = 0.0
        gt.offset_top = 101.0   # just under the plate's bottom line (Dock bottom 100)
        gt.offset_bottom = 101.0 + GH
        if odds_btn != null:   # Lv/odds = row 2 of the tag
            odds_btn.offset_top += GH
            odds_btn.offset_bottom += GH
    (gt.get_node("GoldV") as Label).text = chip_gold.text
    gt.tooltip_text = gc.tooltip_text
    gt.mouse_filter = Control.MOUSE_FILTER_PASS
    _tribe_left321()   # the tribe column hangs from the odds line, which moved down
"""

p = os.path.join(g, 'scripts/ui/prep.gd'); t = open(p, encoding='utf-8').read()
a = t.index(tabs(OLD_TAB_START)); b = t.index(tabs(OLD_TAB_END), a) + len(tabs(OLD_TAB_END))
OLD_TAB = t[a:b].replace('\t', '    ')
patch('scripts/ui/prep.gd', [(OLD_BOX, NEW_BOX), (OLD_TAB, NEW_TAB)])

patch('scripts/ui/s299_prep.gd', [
("""                R43S._nine(self, R43S._tex("plate"), ou.grow_individual(3, 8, 3, -9.3), 80.0, 0.08, Color(1, 1, 1, 0.97))
            var gu := _union(["Gold321"])   # set 321 note 305: gold tab = the odds tag mirrored onto the plate's top edge
            if gu.size.x > 0.0 and ub.size.x > 0.0:
                var R43G: GDScript = load("res://scripts/ui/r43.gd")
                var pt := ub.position.y - 4.0
                R43G._nine(self, R43G._tex("plate"), Rect2(gu.position.x - 7.0, pt - 12.0, gu.size.x + 14.0, 21.0), 80.0, 0.08, Color(1, 1, 1, 0.97))
""", """                var orc := ou.grow_individual(3, 8, 3, -9.3)
                var gu := _union(["Gold321"])   # set 321 note 306: gold row = row 1 of the same hanging tag (tag top tucked under the plate)
                if gu.size.x > 0.0 and ub.size.x > 0.0:
                    orc = orc.merge(Rect2(gu.position.x - 6.0, ub.end.y - 8.0, gu.size.x + 12.0, 1.0))
                R43S._nine(self, R43S._tex("plate"), orc, 80.0, 0.08, Color(1, 1, 1, 0.97))
"""),
])
print('ok')
