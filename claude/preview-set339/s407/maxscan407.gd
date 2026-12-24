# set 407k: highest value every number of a fight reaches in whole bot runs (food + bosses + extra rounds). args: <runs> <extra rounds up to>
extends SceneTree
const R := preload("res://scripts/rules.gd")
const BT := preload("res://scripts/botteams.gd")
const Battle := preload("res://scripts/battle.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var mx := {}
	var mn := {}
	var cnt := {"n": 0, "maxround": 0.0, "eff": 0, "runes": 0}
	var eff_hist := {}
	for i in int(a[0]):
		var on_match := func(m: Dictionary) -> void:
			var o: Dictionary = {"rules": R.RULES()}
			o.merge((m["opts"] as Dictionary).duplicate(), true)
			o.merge(m["fs"]["opts"], true)
			o["log"] = true
			o["live"] = true
			var res := Battle.simulate((m["units"] as Array).duplicate(true), (m["fs"]["units"] as Array).duplicate(true), o)
			cnt["n"] += 1
			cnt["maxround"] = maxf(cnt["maxround"], float(m["round"]))
			var st := {}
			for e in res["events"]:
				var k := str(e["k"])
				if k == "stat":
					var u := int(e["to"])
					if not st.has(u): st[u] = {}
					st[u].merge(e["s"], true)
					var n := 0
					for q in st[u]:
						if (q as String).ends_with("Amp") or (q as String).ends_with("Taken") or q == "healToAtk":
							if (st[u][q] is float or st[u][q] is int) and float(st[u][q]) > 0.0: n += 1
					eff_hist[n] = int(eff_hist.get(n, 0)) + 1
				var src: Dictionary = e["s"] if k == "stat" else e
				for f in src:
					var v: Variant = src[f]
					if (v is float or v is int) and not f in ["t", "to", "who", "from", "target", "uid"]:
						var id := k + "." + str(f)
						mx[id] = maxf(float(mx.get(id, -1e18)), float(v))
						mn[id] = minf(float(mn.get(id, 1e18)), float(v))
			for u in m["units"]: mx["unit.maxHp"] = maxf(float(mx.get("unit.maxHp", 0.0)), float(u.get("maxHp", u.get("hp", 0.0))))
			for u in m["fs"]["units"]: mx["foe.maxHp"] = maxf(float(mx.get("foe.maxHp", 0.0)), float(u.get("maxHp", u.get("hp", 0.0))))
			var per := {}
			for r in m["rn"]:
				if r is Array and r.size() > 2: per[str(r.slice(1))] = int(per.get(str(r.slice(1)), 0)) + 1
			for p in per: cnt["runes"] = maxi(cnt["runes"], per[p])
		BT.sim_run(R.game()["derived"]["characters"], {}, float(4242 + i), null, on_match, null, {"runes": true, "extra": float(a[1])})
	var ks := mx.keys()
	ks.sort()
	for k in ks: print("INFO ", k, " ", mn.get(k, "-"), " .. ", mx[k])
	print("DONE ", cnt, " states per unit ", eff_hist)
	quit()
