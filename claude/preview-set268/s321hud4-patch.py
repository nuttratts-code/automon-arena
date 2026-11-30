# set 321 note 308 (owner: "too much room on top" -> only reroll grows, bigger than lock): gold row up to the plate top (5..22),
# reroll 24..63 (39 tall), lock unchanged 66..95.5. usage: python s321hud4-patch.py <g286> (after s321hud3; backup prep.gd.s321hud4)
import sys, os, shutil
p = os.path.join(sys.argv[1], 'scripts/ui/prep.gd'); bak = p + '.s321hud4'
if os.path.exists(bak): sys.exit('already patched')
t = open(p, encoding='utf-8').read()
for a, b in [("\t\tgt.offset_top = 11.0\n\t\tgt.offset_bottom = 11.0 + GH - 2.0\n", "\t\tgt.offset_top = 5.0   # set 321 note 308: up to the plate top\n\t\tgt.offset_bottom = 5.0 + GH - 3.0\n"),
             ("-392, -190, 32.0, 63.0)", "-392, -190, 24.0, 63.0)")]:
    assert t.count(a) == 1, a; t = t.replace(a, b)
shutil.copy(p, bak); open(p, 'w', encoding='utf-8', newline='\n').write(t); print('ok')
