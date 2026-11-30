# set 321: sample harness only — give the player a REAL team (the S259IDS stand-ins) before the prep shots,
# so team-driven UI (tribe row = set 212 chips, counts) shows. Owner B1: show the tribe row as it is now.
# usage: python s321team-patch.py <g286>   (after s321info; backup tests/s239_prep.gd.s321team) · env S321TEAM=1 turns it on
import shutil, sys
g = sys.argv[1]
p = f'{g}/tests/s239_prep.gd'; src = open(p, encoding='utf-8').read(); shutil.copy(p, p + '.s321team')
old = '''		app.battle.visible = false; app.prep.visible = true; app.screen = "prep"
		await _frames()
'''
assert src.count(old) == 1
new = '''		app.battle.visible = false; app.prep.visible = true; app.screen = "prep"
		if OS.get_environment("S321TEAM") == "1" and OS.get_environment("S259IDS") != "": # set 321: real player team = the stand-in ids
			var pst: Dictionary = app.P
			var ids321 := Array(OS.get_environment("S259IDS").split("/"))
			for i in ids321.size():
				var cid := str(ids321[i]).substr(2, 2) + "-" + str(ids321[i]).substr(4)
				var rw := i / 2
				var ln := i % 2
				if rw < pst["board"].size() and ln < pst["board"][rw].size():
					pst["board"][rw][ln] = {"uid": pst["uid"], "id": cid, "level": 1.0, "perm": {}, "paid": 3.0}
					pst["uid"] = float(pst["uid"]) + 1.0
			print("S321TEAM board ", JSON.stringify(pst["board"]))
			app.prep.render()
		await _frames()
'''
src = src.replace(old, new)
open(p, 'w', encoding='utf-8', newline='\n').write(src)
print('s321team ok')
