"""set 339zu build (owner: A2 + B1 + F1). python apply.py <game> <dir of s339zu_bake.py a2> [<game that already imported them>]
New pictures for the shop only: s339zu_{reroll_border,lock_fill,lock_border}.png + 3 path lines in prep_layout.tscn; m339_*_icon_* = same names.
With the 3rd argument the .import files and imported textures are copied from there (no headless import beside the owner's open editor).
Undo = the *.bak-s339zu files + delete the s339zu_* pictures."""
import glob
import os
import re
import shutil
import sys

G, N = sys.argv[1:3]
SRC = sys.argv[3] if len(sys.argv) > 3 else None
UI = G + '/data/ui_shop/'
NEW = {'s339zu_reroll_border': ('reroll_border', 'm338_reroll_border'), 's339zu_lock_fill': ('lock_fill', 'm338_lock_fill'),
       's339zu_lock_border': ('lock_border', 'm338_lock_border')}
ICON = [f'{n}_icon_{k}' for n in ('reroll', 'lock') for k in ('fill', 'border')]

p = G + '/scenes/prep_layout.tscn'
t = open(p, 'rb').read(); t2 = t
for new, (_, old) in NEW.items():
    a, b = f'res://data/ui_shop/{old}.png"'.encode(), f'res://data/ui_shop/{new}.png"'.encode()
    assert t2.count(a) == 1, (old, t2.count(a)); t2 = t2.replace(a, b)

names = []
for new, (pic, old) in NEW.items():
    shutil.copyfile(f'{N}/{pic}.png', UI + new + '.png'); names.append(new)
    if not SRC:                       # same import settings as the old picture (mipmaps); Godot writes its own uid + path
        s = open(UI + old + '.png.import', encoding='utf-8').read()
        s = re.sub(r'(?m)^(uid|path|path\.\w+)=.*\n', '', s); s = re.sub(r'(?s)\[deps\].*?(?=\[params\])', f'[deps]\n\nsource_file="res://data/ui_shop/{new}.png"\n\n', s)
        open(UI + new + '.png.import', 'w', encoding='utf-8', newline='\n').write(s)
for k in ICON:
    f = UI + 'm339_' + k + '.png'
    if not os.path.exists(f + '.bak-s339zu'):
        shutil.copyfile(f, f + '.bak-s339zu')
    shutil.copyfile(f'{N}/{k}.png', f); names.append('m339_' + k)
if SRC:
    for n in names:
        shutil.copyfile(f'{SRC}/data/ui_shop/{n}.png.import', UI + n + '.png.import')
        fs = glob.glob(f'{SRC}/.godot/imported/{n}.png-*'); assert fs, n
        for f in fs:
            shutil.copyfile(f, G + '/.godot/imported/' + os.path.basename(f))
if not os.path.exists(p + '.bak-s339zu'):
    open(p + '.bak-s339zu', 'wb').write(t)
open(p, 'wb').write(t2)
print('applied', G, len(names), 'pictures, 3 scene lines')
