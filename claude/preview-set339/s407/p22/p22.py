# set 407v (round 25, owner A1 B3): the shield gets its own line in the fight panel's state list, like burn / shock.
#   python -I p22.py <game root>   (after p21)
# Line = shield symbol + "กันดาเมจได้ {n}" / "Blocks {n} damage", number in the shield's blue · first line, then buffs, shock, burn.
# The shield + number at the end of the HP bar stays. The shop's panel has no states: unchanged.
# Patched from the *.bak-s407v copies (made on the first run). Undo = put those copies back.
import json, os, shutil, sys

root = sys.argv[1]
FILES = {
    "scripts/ui/detail_panel.gd": [
        ('func _nums() -> Array:   # burn / shock on the unit now: [kind, number]\n',
         'func _nums() -> Array:   # shield / shock / burn on the unit now: [kind, number]\n'),
        ('.filter(func(q: Array) -> bool: return BTM.MK_COL.has(q[0]))\n',
         '.filter(func(q: Array) -> bool: return NUM_COL.has(q[0]))\n'),
        ('const ARM8 := Color8(150, 200, 250)\n',
         'const ARM8 := Color8(150, 200, 250)\n'
         'const NUM_COL := {"armor": ARM8, "burn": BTM.MK_COL["burn"], "shock": BTM.MK_COL["shock"]}   # set 407v: states with a number\n'),
        ('			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += step   # set 407m (owner D1): buffs first, as on the field\n'
         '			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += step\n',
         '			var ns := _nums()\n'
         '			for q in ns.filter(func(n: Array) -> bool: return n[0] == "armor"): _rowsd.append({"y": y, "num": q}); y += step   # set 407v (owner B3): the shield on top\n'
         '			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += step   # set 407m (owner D1): buffs before shock / burn, as on the field\n'
         '			for q in ns.filter(func(n: Array) -> bool: return n[0] != "armor"): _rowsd.append({"y": y, "num": q}); y += step\n'),
        ('_u(20.0), _u(20.0))), BTM.MK_COL[k])\n', '_u(20.0), _u(20.0))), NUM_COL[k])\n'),
        ('r["num"][1], 8, BTM.MK_COL[k])\n', 'r["num"][1], 8, NUM_COL[k])\n'),
    ],
    "data/ui_th.json": [('"st_burnon": "โดนดาเมจ {n} / วิ",', '"st_armoron": "กันดาเมจได้ {n}",\n"st_burnon": "โดนดาเมจ {n} / วิ",')],
    "data/ui_en.json": [('"st_burnon": "Takes {n} damage / s",', '"st_armoron": "Blocks {n} damage",\n"st_burnon": "Takes {n} damage / s",')],
}
done = {}
for f, edits in FILES.items():
    p = os.path.join(root, f)
    if not os.path.exists(p + ".bak-s407v"): shutil.copy2(p, p + ".bak-s407v")
    t = open(p + ".bak-s407v", "rb").read().decode("utf-8")
    assert "\r\n" not in t, f
    for old, new in edits:
        assert t.count(old) == 1, (f, t.count(old), old[:90])
        t = t.replace(old, new)
    if f.endswith(".json"): json.loads(t)
    done[p] = t
for p, t in done.items():   # all files checked first, then written
    open(p, "wb").write(t.encode("utf-8"))
    print("ok", p)
