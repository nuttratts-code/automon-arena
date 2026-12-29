extends RefCounted
# set 415w: is every stun / no skills / cooldown stop / slower on the creature: chip there, jumped once, body dull? Used by w_live.gd and w_slive.gd every frame
const KEY := {"stun": "stun", "silence": "nosk", "freeze": "halt", "cdSlowPct": "cdSlow"}
var i := 0
var ev_of: Variant = null
var open := [] # [event, key, chip seen, jump seen, dull seen, t0]
var sum := {} # key → [events, chip, jump, dull, creature down at once]
var jumps := {} # key → times a chip started to be big
var last := {} # uid key → s since
var bad := []
var slow := {} # uid → product as the fight's own stat says
var procs_sil := 0

func frame(view: Node, bt: Node) -> void:
	if view == null or not is_instance_valid(view) or view.result == null or bt == null: return
	if not is_same(ev_of, view.result):
		ev_of = view.result
		i = 0
		open = []
		last = {}
	while i < int(view.idx) and i < view.events.size():
		var e: Dictionary = view.events[i]
		i += 1
		if e["k"] == "buff" and KEY.has(str(e.get("what"))) and view.units.has(int(e["to"])): open.append([e, KEY[str(e["what"])], false, false, false, Engine.get_process_frames()])
		elif e["k"] == "proc" and str(e.get("when")) not in ["passive", "matchStart"]: # a creature with the sign must not use a skill (the rule itself says so)
			var u: Dictionary = view.units[int(e["who"])]
			if float(u.get("silL", 0.0)) > 0.0 and float(u["silT"]) < float(e["t"]) and float(u["silT"]) + float(u["silL"]) > float(e["t"]): bad.append(["skill while the sign is on", u["id"], e["t"], e.get("when")])
	for v in view.units.values():
		var cj: Variant = v.get("cj")
		if not cj is Dictionary: continue
		for k in cj:
			var id := "%d %s" % [int(v["uid"]), k]
			if float(cj[k][1]) <= 0.0 and float(last.get(id, 1.0)) > 0.0: jumps[k] = int(jumps.get(k, 0)) + 1
			last[id] = float(cj[k][1])
		if v.get("stat") is Dictionary and (v["stat"] as Dictionary).has("cdSlow"): slow[int(v["uid"])] = v["stat"]["cdSlow"]
	var keep := []
	for o in open:
		var v: Dictionary = view.units[int(o[0]["to"])]
		var n: int = Engine.get_process_frames() - int(o[5])
		var down: bool = v.get("down") == true
		if not down:
			for x in bt._effects(v):
				if x[0] == o[1]: o[2] = true
			var cj: Variant = v.get("cj")
			if cj is Dictionary and cj.has(o[1]) and float(cj[o[1]][1]) < 0.4: o[3] = true
			var s: Variant = view.stage.unit("battle", int(v["uid"])) if view.stage != null else null
			if s != null and not (s["spr"] as Sprite3D).modulate.is_equal_approx(view.stage.LIT): o[4] = true
		if n < 12 and not down:
			keep.append(o)
			continue
		var r: Array = sum.get_or_add(o[1], [0, 0, 0, 0, 0])
		r[0] += 1
		for q in 3: if o[2 + q]: r[1 + q] += 1
		if down: r[4] += 1
		elif not o[2] and bad.size() < 40: bad.append(["no chip", o[1], v["id"], o[0]["t"], o[0]["amount"], view.speed])
	open = keep

func say() -> void:
	for k in sum: print("INFO CHIP %s: events %d, chip %d, big %d, body coloured %d, down at once %d, times big in all %d" % [k, sum[k][0], sum[k][1], sum[k][2], sum[k][3], sum[k][4], int(jumps.get(k, 0))])
	print("INFO CHIP big %s" % [jumps])
	for b in bad: print("FAIL chip ", b)
