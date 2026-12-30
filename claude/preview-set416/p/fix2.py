# set 416b item 2: applied once to the sample (kept as the exact change list for the port)
exec(open(__file__.replace("fix2.py", "edit.py"), encoding="utf8").read())
edit("../battle.gd", [('''func _live_stat() -> void:
	for f in F:
''', '''var live_raw := {} # set 416b (speed only): the plain values the stats of a fighter hang on; the same as last time = nothing to compare, no copy made
func _live_stat() -> void:
	for f in F:
		var raw := [f.atk, f.atkBonus, f.maxHp, f.multi, f.multiBonus, f.burnHit, f.shockHit, f.armorHit, f.healHit, f.cdMs, f.cdMult, _cd_extra(f), f.hitAmp, f.burnAmp, f.shockAmp,
			f.healAmp, f.armorAmp, f.cdAmp, f.healToAtk, f.burnTaken, f.shockTaken, f.dmgTakenAmp, _atk_of(f) if BOSS != null and f.boss else 0.0]
		if live_raw.get(f.uid) == raw: continue
		live_raw[f.uid] = raw
''')])
edit("app.gd", [('''	var result := _sim(ps, fo, {})
	last_result = result
''', '''	battle.tribe_n = _tribes_of(ps, fo)
	var result := _sim(ps, fo, {"detail": true, "live": true, "cdlog": true}) # set 416b: counted once, with what the battle screen shows (before: plain, then again); p_same.gd: both ways give the same fight
	last_result = result
'''), ('''	var shown := show_result_of(team_a, team_b, result, runes, streak, fd, round, fr, fs)
	# user pick''', '''	# user pick'''),
('''	_show_battle(shown, view_map(team_b), _battle_title''', '''	_show_battle(result, view_map(team_b), _battle_title'''),
('''	battle.tribe_n = [{}, {}] if ps.has("error") or fo.has("error") else [tribe_counts(ps["units"], ps["opts"].get("tribeExtra", [])), tribe_counts(fo["units"], fo["opts"].get("tribeExtraB", []))] # set 407n: tribes of both sides, foods in
''', '''	battle.tribe_n = [{}, {}] if ps.has("error") or fo.has("error") else _tribes_of(ps, fo)
'''),
('''# plays the match again with detail + live stats (display only)''', '''func _tribes_of(ps: Dictionary, fo: Dictionary) -> Array: # set 407n: tribes of both sides, foods in
	return [tribe_counts(ps["units"], ps["opts"].get("tribeExtra", [])), tribe_counts(fo["units"], fo["opts"].get("tribeExtraB", []))]

# plays the match again with detail + live stats (display only)'''),
])
print("ok")
