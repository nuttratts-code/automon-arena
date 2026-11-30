# set 321 note 310c: equal spacing re-fit (owner A1 all spots · B1 S6/P8 · C1 <= 0.5 · D1 both buttons taller · E1 lock icon P8)
# numbers from the flat-black shot (S321FLAT pair), edge = outer side of the light frame line. Usage: python s321eq-patch.py <g286>
import sys, os, shutil
g = sys.argv[1]
def patch(rel, pairs):
    p = os.path.join(g, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70]); s = s.replace(old, new)
    shutil.copy(p, p + '.s321eq'); open(p, 'w', encoding='utf-8').write(s)
patch('scripts/ui/prep.gd', [
 ('\t\t\t\tvar y := dv.size.y * 0.5\n', '\t\t\t\tvar y := dv.size.y * 0.5 - (0.6 if _sp321() else 0.0)   # set 321 note 310c: frame lines sit 0.9 higher at a row bottom -> diamond centred on the visible gap\n'),
 ('var DX := 28.55 ', 'var DX := 27.31 '),
 ('-392.0 + DX, -190.0 + DX, 28.3, 65.6)', '-392.0 + DX, -190.0 + DX, 24.04, 62.68)   # 310c D1: visible 37.3..72.6 (35.4 tall)'),
 ('-392.0 + DX, -190.0 + DX, 68.2, 96.5)', '-392.0 + DX, -190.0 + DX, 65.15, 94.43)   # 310c D1: visible 78.6..104.3 (25.7 tall)'),
 ('-384.3 + DX, -198.1 + DX, 5.4, 31.4)', '-384.3 + DX, -198.1 + DX, 3.0, 29.0)   # 310c: ink 21.0..31.3'),
 ('-183.7 + DX, -182.7 + DX, 10.7, 94.8)', '-183.7 + DX, -182.7 + DX, 8.94, 92.33)'),
 ('-181.5 + DX, 342.5 + DX, 5.0, 101.0)', '-181.5 + DX, 342.5 + DX, 3.0, 99.0)   # 310c: card line P 8 under the plate line'),
 ('_mv299(so, top, 0.5, -360.1, -170.1, 96.4, 128.4)', '_mv299(so, top, 0.5, -360.22, -171.38, 94.01, 126.01)'),
 ('\t\tif ch is CenterContainer: _o321(ch as Control, Vector4(37, 0, 0, 0))', '\t\tif ch is CenterContainer: _o321(ch as Control, Vector4(42.84, 0, 0, 0))   # 310c E1: lock icon P 8 to the right line'),
 ('\t\ttribe_chips.add_theme_constant_override("v_separation", 4)', '\t\ttribe_chips.add_theme_constant_override("v_separation", 3)'),
 ('add_theme_constant_override("margin_right", 8)\n\t\t\t\tif r.get_child_count()', 'add_theme_constant_override("margin_right", 6)\n\t\t\t\tif r.get_child_count()'),
 ('custom_minimum_size.y = 10.0   # divider', 'custom_minimum_size.y = 11.8   # divider'),
 ('end.y - 9.3 + 11.8)', 'end.y - 9.3 + 11.2)'),
 ('\t\tinf.offset_left = 5.7\n\t\tinf.offset_right = 5.7 + w', '\t\tinf.offset_left = 4.7\n\t\tinf.offset_right = 4.7 + w'),
 ('cc.offset_left = -11.4', 'cc.offset_left = -10.4'),
 ('cc.offset_right = 8.4', 'cc.offset_right = 7.3'),
 ('_o321(btn_fight, Vector4(2.5, -0.3, 2.5, -0.3))', '_o321(btn_fight, Vector4(1.8, -0.3, 1.8, -0.3))'),
 ('end.x + 7.4 + btn_fight', 'end.x + 6.3 + btn_fight'),
 ('_mv299(bench_row, trc, 0.5, cx - 200.0 - c0, cx + 200.0 - c0, 62.7, 128.7)',
  'for s in bench_row.get_children():\n\t\t\tif s is Control: (s as Control).custom_minimum_size.x = 63.43   # 310c: visible socket gap 6\n\t\t_mv299(bench_row, trc, 0.5, cx - 201.29 - c0, cx + 201.29 - c0, 64.3, 130.3)'),
])
patch('scripts/ui/s299_prep.gd', [('ub.grow_individual(10.0, 6.1, 4.1, _inset() + 2.9)', 'ub.grow_individual(8.88, 5.2, 4.1, 4.5)')])
patch('scripts/ui/r43.gd', [('.grow_individual(9.7, 10, 9.7, 9.6)', '.grow_individual(9.6, 9.8, 9.97, 9.9)')])
print('ok')
