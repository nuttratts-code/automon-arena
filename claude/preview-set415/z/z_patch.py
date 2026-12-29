# set 415z STILLS: small hacks in the COPY s415z/g only (never s339zzf/g). python -I z_patch.py <game root>
import sys, pathlib
root = pathlib.Path(sys.argv[1])
assert 's415z' in str(root), 'copy only'
def edit(name, pairs):
    p = root / 'scripts/ui' / name
    s = p.read_bytes().decode('utf-8')
    nl = '\r\n' if '\r\n' in s else '\n'
    for a, b in pairs:
        a, b = a.replace('\n', nl), b.replace('\n', nl)
        if b in s: continue
        assert s.count(a) == 1, (name, s.count(a), a)
        s = s.replace(a, b)
    p.write_bytes(s.encode('utf-8'))
edit('stage3d.gd', [('func lens_now() -> Array: # [zoom, centre] at the current k\n',
  'var z415: Variant = null # 415z: [zoom, centre] of the last fall\nfunc lens_now() -> Array: # [zoom, centre] at the current k\n\tif z415 != null: return z415\n')])
edit('attack_fx.gd', [('const LEAN := 0.45 ', 'static var LEAN := 0.45 ')])
edit('dmg_num.gd', [('\tn.text = text\n', '\tn.text = ("+" + text) if plus415 and why.begins_with("+") else text\n'),
  ('var stage: Node3D\n', 'static var plus415 := true\nvar stage: Node3D\n')])
print('patched')
edit('px_num.gd', [('\t"9": [', '\t"+": ["......", "..WW..", "..WW..", "WWWWWW", "WWWWWW", "..WW..", "..WW..", "......"],\n\t"9": [')])
