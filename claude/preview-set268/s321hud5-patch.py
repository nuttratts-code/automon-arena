# set 321 note 309 (owner: gold row centred between the plate top line and the reroll button): measured PC shot (scale 2.25):
# glyph body 22 px under the plate line, 9 px over reroll -> up 3 UI px (gold row 2..19). usage: python s321hud5-patch.py <g286> (after s321hud4)
import sys, os, shutil
p = os.path.join(sys.argv[1], 'scripts/ui/prep.gd'); bak = p + '.s321hud5'
if os.path.exists(bak): sys.exit('already patched')
t = open(p, encoding='utf-8').read()
a = "\t\tgt.offset_top = 5.0   # set 321 note 308: up to the plate top\n\t\tgt.offset_bottom = 5.0 + GH - 3.0\n"
b = "\t\tgt.offset_top = 2.0   # set 321 note 309: centred between plate line and reroll\n\t\tgt.offset_bottom = 2.0 + GH - 3.0\n"
assert t.count(a) == 1; t = t.replace(a, b)
shutil.copy(p, bak); open(p, 'w', encoding='utf-8', newline='\n').write(t); print('ok')
