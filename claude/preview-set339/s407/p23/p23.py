# set 407w (round 26, owner A1 B3): the shield's words stand on the HP line, in the place of the shield + number.
#   python -I p23.py <game root>   (after p22)
# "HP 861/861 … [shield] กันดาเมจได้ 70" / "Blocks 70 damage" · the shield line of p22 leaves the state list ·
# HP part wider, cooldown part = 180 px (was half / half, 251 px each) for every unit, shield or not, so the bars never jump.
# Patched from the *.bak-s407w copy (made on the first run). Undo = put that copy back. Texts: p22's st_armoron stays in use.
import os, shutil, sys

p = os.path.join(sys.argv[1], "scripts/ui/detail_panel.gd")
EDITS = [
    ('const NUM_COL := {"armor": ARM8, "burn": BTM.MK_COL["burn"], "shock": BTM.MK_COL["shock"]}   # set 407v: states with a number\n', ''),
    ('func _nums() -> Array:   # shield / shock / burn on the unit now: [kind, number]\n',
     'func _nums() -> Array:   # shock / burn on the unit now: [kind, number] (the shield = the HP line, set 407w)\n'),
    ('return NUM_COL.has(q[0]))\n', 'return BTM.MK_COL.has(q[0]))\n'),
    ('			var ns := _nums()\n'
     '			for q in ns.filter(func(n: Array) -> bool: return n[0] == "armor"): _rowsd.append({"y": y, "num": q}); y += step   # set 407v (owner B3): the shield on top\n', ''),
    ('			for q in ns.filter(func(n: Array) -> bool: return n[0] != "armor"): _rowsd.append({"y": y, "num": q}); y += step\n',
     '			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += step\n'),
    ('_u(20.0), _u(20.0))), NUM_COL[k])\n', '_u(20.0), _u(20.0))), BTM.MK_COL[k])\n'),
    ('r["num"][1], 8, NUM_COL[k])\n', 'r["num"][1], 8, BTM.MK_COL[k])\n'),
    ('	var h := floorf((float(_g["IW"]) - _u(4.0) - gap) / 2.0 * px_s) / px_s\n',
     '	var bw := _u(180.0)   # cooldown part; the HP part gets the rest = room for the shield\'s words (set 407w, owner B3)\n'
     '	var h := floorf((float(_g["IW"]) - _u(4.0) - gap - bw) * px_s) / px_s\n'),
    ('	var b := Rect2(a.position + Vector2(h + gap, 0.0), a.size)\n',
     '	var b := Rect2(a.position + Vector2(h + gap, 0.0), Vector2(bw, a.size.y))\n'),
    ('		var tw := _tx(_ov, m, f, a.end.x, cy, BTM.R_num(arm), 8, ARM8, true)\n',
     '		var part := TH.ui_text("st_armoron", {"n": "\\t"}).split("\\t")\n'
     '		var tw := 0.0\n'
     '		for q in [[part[1], TXT8], [BTM.R_num(arm), ARM8], [part[0], TXT8]]:   # from the right end\n'
     '			if q[0] != "": tw += _tx(_ov, m, f, a.end.x - tw, cy, q[0], 8, q[1], true)\n'),
]
if not os.path.exists(p + ".bak-s407w"): shutil.copy2(p, p + ".bak-s407w")
t = open(p + ".bak-s407w", "rb").read().decode("utf-8")
assert "\r\n" not in t
for old, new in EDITS:
    assert t.count(old) == 1, (t.count(old), old[:90])
    t = t.replace(old, new)
assert "NUM_COL" not in t
open(p, "wb").write(t.encode("utf-8"))
print("ok", p)
