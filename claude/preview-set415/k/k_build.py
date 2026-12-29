# set 415k (E1 F1 G1): python -I k/k_build.py <game root>  - the food button of the detail panel, one list for shop and fight, both sides.
import sys

ROOT = sys.argv[1]


def patch(path, pairs):
    p = ROOT + "/" + path
    s = open(p, encoding="utf-8", newline="").read()
    assert "\r" not in s, path
    for old, new in pairs:
        assert s.count(old) == 1, (path, s.count(old), old[:80])
        s = s.replace(old, new)
    open(p, "w", encoding="utf-8", newline="").write(s)
    print("ok", path, len(pairs))


FOODS_AT = '''# set 415k (owner E1 F1 G1): the foods that work on each creature of a team, the same list in the shop and in the fight, both sides:
# worn (its pair too) + foods for its row, lane, tribe (tribes given by foods count, as in runes.gd equip_runes) or the whole team.
# Left out: foods that do nothing in a fight, and foods against the other side (only in the list of the corner icon).
# list = compact runes · team = [{id, row, lane}] -> {"row:lane": [[food id, name]]}
func foods_at(list: Array, team: Array) -> Dictionary:
	var eqs := RR.rn_from_compact(list).filter(func(e): return not RN.RUNE_RUN_ONLY().has(e["r"].get("eff")))
	var us := []
	for t in team:
		if t is Dictionary and cm.get(t.get("id")) is Dictionary:
			var c: Dictionary = cm[t["id"]]
			us.append({"row": t["row"], "lane": t["lane"], "tribe": c["tribe"], "extraTribes": (c["extraTribes"] as Array).duplicate()})
	var tr: Array = R.mod("rules")["TRIBES"]
	for e in eqs:
		if e["r"]["eff"] == "addTribe":
			var gain: Variant = e["r"].get("gain") if tr.has(e["r"].get("gain")) else tr[0]
			for u in us:
				if RN._in_scope(u, e["r"], e):
					u["extraTribes"].append(gain)
	var out := {}
	for u in us:
		var l := []
		for e in eqs:
			var pair: bool = RN._same_slot(u, e["partner"])
			if pair or RN._in_scope(u, e["r"], e):
				l.append([str(e["r"]["id"]), _food_name(e) + (TH.ui_text("food_pair") if pair else "")])
		out["%d:%d" % [int(u["row"]), int(u["lane"])]] = l
	return out

func _food_name(e: Dictionary) -> String:
	return str(e["r"]["name"]) + (" ×" + R.js_num(float(e["n"])) if float(R.js_or0(e.get("n"))) > 1.0 else "")

'''

patch("scripts/ui/app.gd", [
    # the fight: both lists know their team
    ('[_rn_battle(runes), [] if rb != null else _rn_battle(fr)], false',
     '[_rn_battle(runes, team_a), [] if rb != null else _rn_battle(fr, team_b)], false'),
    ('[_rn_battle(n), _rn_battle(fn) if x["b"] is Array else []], true',
     '[_rn_battle(n, x["a"]), _rn_battle(fn, x["b"]) if x["b"] is Array else []], true'),
    ('# web rnBattle(): which rune names', FOODS_AT + '# web rnBattle(): which rune names'),
    ('func _rn_battle(list: Array) -> Dictionary:', 'func _rn_battle(list: Array, units: Array) -> Dictionary:'),
    ('	var ids := {} # set 407: "row:lane" -> [[food id, name]] for the panel\'s food list\n', ''),
    ('		var nm := str(r["name"]) + (" ×" + R.js_num(float(e["n"])) if float(R.js_or0(e.get("n"))) > 1.0 else "")\n		if e["slot"]',
     '		var nm := _food_name(e)\n		if e["slot"]'),
    ('			ids[k] = (ids.get(k, []) as Array) + [[str(r["id"]), nm]]\n', ''),
    ('			ids[k2] = (ids.get(k2, []) as Array) + [[str(r["id"]), nm + TH.ui_text("food_pair")]]\n', ''),
    ('	return {"team": team, "slot": slot, "ids": ids}', '	return {"team": team, "slot": slot, "ids": foods_at(list, units)}'),
    # the shop: a creature on the board = the very same list; one that will not fight (bench, extra slot) = what it wears
    ('func foods_on(u: Dictionary) -> Array: # set 407: = runes_on with the ids: [[food id, name]]\n	var out := []\n	for id in P["rn"]["bag"]:\n',
     '''func foods_on(u: Dictionary) -> Array: # set 407: the food list of the shop's detail panel: [[food id, name]]
	for x in SH.board_units(P):
		if is_same(x["u"], u): # set 415k: on the board = the list of the fight
			return foods_at(RR.rn_compact(P), SH.team_entries(P)).get("%d:%d" % [int(x["ref"]["row"]), int(x["ref"]["lane"])], [])
	var out := [] # bench, extra slot: it does not fight, so only what it wears
	for id in P["rn"]["bag"]:
		if RN.RUNE_RUN_ONLY().has((RR.rn_rec(id) if RR.rn_rec(id) is Dictionary else {}).get("eff")):
			continue
'''),
])

patch("scripts/ui/battle.gd", [
    ('var _first := {}     # uids that stood there at the start (a summoned one wears nothing)',
     'var _first := {}     # uid -> "side:row:lane" of the start (a summoned one has no foods)'),
    ('		var at := "%d:%d:%d" % [v["side"], v["row"], v["lane"]]\n', ''),
    ('slot_foods.get(at, []) if own else []', 'slot_foods.get(_first.get(uid, ""), [])'),
    ('		_first[int(k)] = true', '		var u0: Dictionary = view.units[k]\n		_first[int(k)] = "%d:%d:%d" % [u0["side"], u0["row"], u0["lane"]]'),
])
