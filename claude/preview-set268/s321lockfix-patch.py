# set 321: lock button icon + label follow the shop state on every render().
# Cause (note 300): _lock299_icon ran only when the layout was built and when the lock button was pressed;
# render() never refreshed it, so locking cards by data (harness S321LOCKED, or a reroll / buy that changes the
# locks) left the open padlock + "ล็อก". Fix: render() re-draws the lock button icon after the shop cells.
# Harness: prints S321LOCK on=<bool> after the S321LOCKED render (evidence in the log).
# usage: python s321lockfix-patch.py <g286>   (after s321lock; backups prep.gd.s321lockfix, tests/s239_prep.gd.s321lockfix)
import shutil, sys
g = sys.argv[1]
def patch(p, pairs, bak):
    src = open(p, encoding='utf-8').read(); shutil.copy(p, p + bak)
    for old, new in pairs:
        assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
    open(p, 'w', encoding='utf-8', newline='\n').write(src)
patch(f'{g}/scripts/ui/prep.gd', [(
'''	for i in st["shop"].size():
		_fill_shop(cells["s_%d" % i], i)
''',
'''	for i in st["shop"].size():
		_fill_shop(cells["s_%d" % i], i)
	var lk321 := find_child("Lock299", true, false)   # set 321: lock icon + label follow the shop state (was build/press only)
	if lk321 is Button:
		_lock299_icon(lk321)
''')], '.s321lockfix')
patch(f'{g}/tests/s239_prep.gd', [(
'''				if s321.get("id") != null: s321["locked"] = true
			app.prep.render()
''',
'''				if s321.get("id") != null: s321["locked"] = true
			app.prep.render()
			print("S321LOCK on=", app.prep._lock_on299())
''')], '.s321lockfix')
print('s321lockfix ok')
