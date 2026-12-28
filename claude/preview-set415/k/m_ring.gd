extends "D:/GitHub/automon-arena/claude/preview-set415/k/l_shots.gd"
# set 415m: l_shots.gd + the floor ring: tapped boss, boss that uses a skill, let go, another creature tapped. args as l_shots.gd
func _lit(b: Node) -> Array: # every ring that shows now: [key, x, z]
	var o := []
	for rk in b.view.stage.rims:
		var m: MeshInstance3D = b.view.stage.rims[rk]
		if m.visible: o.append([rk, snappedf(m.position.x, 0.001), snappedf(m.position.z, 0.001)])
	return o

func _boss(id: String) -> void:
	await super(id)
	var b: Node = app.battle
	var st: Node = b.view.stage
	b.view.unit_tapped.emit(-1) # the panel closes, it no longer holds the ring
	await create_timer(0.3).timeout
	for u in b.view.units.values():
		if int(u["side"]) != 1: continue
		st.set_down("battle", u["uid"], false)
		var f: Vector3 = st.unit("battle", u["uid"])["shadow"].position
		var want := [snappedf(f.x, 0.001), snappedf(f.z, 0.001)]
		b.view.set_picked(u["uid"])
		var a := _lit(b)
		check(a.size() == 1 and [a[0][1], a[0][2]] == want, "%s tapped: one ring, under it %s want %s" % [id, a, want])
		b.view.set_picked(null)
		check(_lit(b).is_empty(), "%s let go: no ring" % id)
		b.view._tag_proc(u)
		a = _lit(b)
		check(a.size() == 1 and [a[0][1], a[0][2]] == want, "%s skill: one ring, under it %s" % [id, a])
		await create_timer(0.3).timeout
		await _snap("skill-" + id)
		await create_timer(1.6).timeout
		check(_lit(b).is_empty(), "%s after the skill: no ring" % id)
		print("INFO ring ", id, " ", a, " cells ", u["cells"], " first cell ", st.slot_pos(1, int(u["row"]), int(u["lane"])))
	for u in b.view.units.values():
		if int(u["side"]) != 0: continue
		b.view.set_picked(u["uid"])
		var a := _lit(b)
		var p: Vector3 = st.slot_pos(0, int(u["row"]), int(u["lane"]))
		check(a.size() == 1 and absf(a[0][1] - p.x) < 0.002 and absf(a[0][2] - p.z) < 0.002, "%s own %s: ring on its slot %s" % [id, u["id"], a])
	b.view.set_picked(null)
