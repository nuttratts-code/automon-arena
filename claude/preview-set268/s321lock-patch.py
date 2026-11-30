# set 321: padlock = GPT flat pair 1 (owner pick). Both icons on ONE canvas size (open's), body bottom-aligned -> same body size on the button.
# Lock button: open icon when the shop is not locked, closed when locked (A1). Harness: S321LOCKED=1 locks every shop card before the prep shots.
# usage: python s321lock-patch.py <g286>   (after s321team; backups prep.gd.s321lock, tests/s239_prep.gd.s321lock)
import shutil, sys
from PIL import Image
import os; g = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__))
c = Image.open(f'{here}/S321-lockflat1_closed.png').convert('RGBA'); o = Image.open(f'{here}/S321-lockflat1_open.png').convert('RGBA')
W, H = max(c.size[0], o.size[0]), max(c.size[1], o.size[1])
for im, nm in ((c, 'icon_lock'), (o, 'icon_lock_open')):
    cv = Image.new('RGBA', (W, H)); cv.alpha_composite(im, ((W - im.size[0]) // 2, H - im.size[1]))
    cv.resize((160, round(160 * H / W)), Image.LANCZOS).save(f'{g}/ui_r48/{nm}.png')
def patch(p, pairs, bak):
    src = open(p, encoding='utf-8').read(); shutil.copy(p, p + bak)
    for old, new in pairs:
        assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
    open(p, 'w', encoding='utf-8', newline='\n').write(src)
patch(f'{g}/scripts/ui/prep.gd', [(
'''			lki.texture = (load("res://scripts/ui/r43.gd") as GDScript)._tex("icon_lock")''',
'''			lki.texture = (load("res://scripts/ui/r43.gd") as GDScript)._tex("icon_lock" if on else "icon_lock_open")   # set 321: flat pair 1, open = not locked'''), (
'''			lki.custom_minimum_size = Vector2(14, 18)''',
'''			lki.custom_minimum_size = Vector2(15, 20)   # set 321: canvas holds the lifted shackle -> a bit taller box keeps the body size''')], '.s321lock')
patch(f'{g}/tests/s239_prep.gd', [(
'''			app.prep.render()
		await _frames()
''',
'''			app.prep.render()
		if OS.get_environment("S321LOCKED") == "1": # set 321: every shop card locked -> closed padlock
			for s321 in app.P["shop"]:
				if s321.get("id") != null: s321["locked"] = true
			app.prep.render()
		await _frames()
''')], '.s321lock')
print('s321lock ok')
