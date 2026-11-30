# set 321 note 310c round 3: last fine fit (plate edges, button width, icons, Lv tag frame). Usage: python s321eq3-patch.py <g286>
import sys, os, shutil
g = sys.argv[1]
def patch(rel, pairs):
    p = os.path.join(g, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70]); s = s.replace(old, new)
    shutil.copy(p, p + '.s321eq3'); open(p, 'w', encoding='utf-8').write(s)
patch('scripts/ui/prep.gd', [
 ('-392.0 + DX, -189.31 + DX, 24.35, 62.75)', '-392.0 + DX, -190.19 + DX, 24.35, 62.75)'),
 ('-392.0 + DX, -189.31 + DX, 65.46, 94.56)', '-392.0 + DX, -190.19 + DX, 65.46, 94.56)'),
 ('Vector4(38.66, 0, 0, 0))', 'Vector4(37.88, 0, 0, 0))'),
 ('Vector4(43.46, 0, 0, 0))   # 310c E1', 'Vector4(42.0, 0, 0, 0))   # 310c E1'),
])
patch('scripts/ui/s299_prep.gd', [
 ('ub.grow_individual(9.68, 5.2, 4.1, 5.0)', 'ub.grow_individual(9.08, 5.2, 2.87, 5.0)'),
 ('ou.grow_individual(4.09 if', 'ou.grow_individual(4.93 if'),
 ('8, 1.88 if OS', '8, 2.72 if OS'),
])
print('ok')
