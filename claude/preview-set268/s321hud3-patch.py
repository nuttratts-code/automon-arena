# set 321 note 307 (owner picture of a left shop group: gold row + Lv + buttons): left column of the shop plate, top to bottom =
# gold + "รอบหน้า +N" (right) · reroll · lock, all inside the card height (D no pref -> D1), buttons lower; Lv/odds tag back
# to the single hanging row under the plate (as before note 306). C no pref -> no XP bar (shop level follows the round).
# usage: python s321hud3-patch.py <g286>   (after s321hud2; backups prep.gd.s321hud3 + s299_prep.gd.s321hud3)
import sys, os, shutil
g = sys.argv[1]
def tabs(s): return s.replace('    ', '\t')
def patch(rel, pairs):
    p = os.path.join(g, rel); bak = p + '.s321hud3'
    if os.path.exists(bak): sys.exit('already patched: ' + rel)
    t = open(p, encoding='utf-8').read()
    for old, new in pairs:
        old, new = tabs(old), tabs(new)
        assert t.count(old) == 1, (rel, old[:60], t.count(old))
        t = t.replace(old, new)
    shutil.copy(p, bak); open(p, 'w', encoding='utf-8', newline='\n').write(t)

patch('scripts/ui/prep.gd', [
("""        gt.offset_left = -384.0   # = the Lv/odds row's left edge
        gt.offset_right = -384.0
        gt.anchor_top = 0.0
        gt.anchor_bottom = 0.0
        gt.offset_top = 101.0   # just under the plate's bottom line (Dock bottom 100)
        gt.offset_bottom = 101.0 + GH
        if odds_btn != null:   # Lv/odds = row 2 of the tag
            odds_btn.offset_top += GH
            odds_btn.offset_bottom += GH
""", """        gt.offset_left = -386.0   # set 321 note 307: row 1 of the left column (card top 11), "รอบหน้า" pushed right
        gt.offset_right = -196.0
        gt.anchor_top = 0.0
        gt.anchor_bottom = 0.0
        gt.offset_top = 11.0
        gt.offset_bottom = 11.0 + GH - 2.0
        var gx := Control.new()
        gx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        gx.mouse_filter = Control.MOUSE_FILTER_IGNORE
        gt.add_child(gx)
        var nl := Label.new()
        nl.name = "NextV"
        nl.add_theme_font_override("font", TH.font("body_b"))
        nl.add_theme_font_size_override("font_size", 12)
        nl.add_theme_color_override("font_color", Color(0.93, 0.88, 0.76))
        nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
        gt.add_child(nl)
        _mv299(top.get_node_or_null("Reroll"), top, 0.5, -392, -190, 32.0, 63.0)   # row 2: reroll (was 49.5..95)
        _mv299(lk, top, 0.5, -392, -190, 66.0, 95.5)   # row 3: lock (was 11..45.5)
"""),
("""    (gt.get_node("GoldV") as Label).text = chip_gold.text
""", """    (gt.get_node("GoldV") as Label).text = chip_gold.text
    if gt.get_node_or_null("NextV") != null: (gt.get_node("NextV") as Label).text = next_gold.text
"""),
])

patch('scripts/ui/s299_prep.gd', [
("""                var orc := ou.grow_individual(3, 8, 3, -9.3)
                var gu := _union(["Gold321"])   # set 321 note 306: gold row = row 1 of the same hanging tag (tag top tucked under the plate)
                if gu.size.x > 0.0 and ub.size.x > 0.0:
                    orc = orc.merge(Rect2(gu.position.x - 6.0, ub.end.y - 8.0, gu.size.x + 12.0, 1.0))
                R43S._nine(self, R43S._tex("plate"), orc, 80.0, 0.08, Color(1, 1, 1, 0.97))
""", """                R43S._nine(self, R43S._tex("plate"), ou.grow_individual(3, 8, 3, -9.3), 80.0, 0.08, Color(1, 1, 1, 0.97))   # set 321 note 307: tag = Lv/odds only again
"""),
])
print('ok')
