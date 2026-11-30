# set 321 note 310c round 2 (after the main-line measure rule): fine fit to S6 / P8. Usage: python s321eq2-patch.py <g286>  (after s321eq-patch.py)
import sys, os, shutil
g = sys.argv[1]
def patch(rel, pairs):
    p = os.path.join(g, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70]); s = s.replace(old, new)
    shutil.copy(p, p + '.s321eq2'); open(p, 'w', encoding='utf-8').write(s)
patch('scripts/ui/prep.gd', [
 ('var DX := 27.31 ', 'var DX := 27.71 '),
 ('-392.0 + DX, -190.0 + DX, 24.04, 62.68)   # 310c D1: visible 37.3..72.6 (35.4 tall)', '-392.0 + DX, -189.31 + DX, 24.35, 62.75)   # 310c D1: visible 37.9..72.9 (35.1 tall)'),
 ('-392.0 + DX, -190.0 + DX, 65.15, 94.43)   # 310c D1: visible 78.6..104.3 (25.7 tall)', '-392.0 + DX, -189.31 + DX, 65.46, 94.56)   # 310c D1: visible 78.9..104.7 (25.7 tall)'),
 ('-384.3 + DX, -198.1 + DX, 3.0, 29.0)', '-384.3 + DX, -198.1 + DX, 2.85, 28.85)'),
 ('_o321(rr.get_node_or_null("Col") as Control, Vector4(37, 0, 0, 0))', '_o321(rr.get_node_or_null("Col") as Control, Vector4(38.66, 0, 0, 0))'),
 ('Vector4(42.84, 0, 0, 0))   # 310c E1', 'Vector4(43.46, 0, 0, 0))   # 310c E1'),
 ('\t\tinf.offset_left = 4.7\n\t\tinf.offset_right = 4.7 + w', '\t\tinf.offset_left = 3.7\n\t\tinf.offset_right = 3.7 + w'),
 ('cc.offset_left = -10.4', 'cc.offset_left = -9.4'),
 ('cc.offset_right = 7.3', 'cc.offset_right = 6.0'),
 ('end.x + 6.3 + btn_fight', 'end.x + 5.0 + btn_fight'),
 ('\t\t\tn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER\n', '\t\t\tn.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if _sp321() else HORIZONTAL_ALIGNMENT_CENTER   # 310c: same right pad for 1 and 2\n'),
 ('add_theme_constant_override("margin_right", 6)\n\t\t\t\tif r.get_child_count()', 'add_theme_constant_override("margin_right", 7)\n\t\t\t\tif r.get_child_count()'),
])
patch('scripts/ui/s299_prep.gd', [
 ('ub.grow_individual(8.88, 5.2, 4.1, 4.5)', 'ub.grow_individual(9.68, 5.2, 4.1, 5.0)'),
 ('ou.grow_individual(3, 8, 3, -9.3)', 'ou.grow_individual(4.09 if OS.get_environment("S321SPACE") != "0" else 3.0, 8, 1.88 if OS.get_environment("S321SPACE") != "0" else 3.0, -9.3)'),
])
print('ok')
