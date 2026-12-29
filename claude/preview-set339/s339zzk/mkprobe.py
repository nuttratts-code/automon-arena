# set 339zzk: builds a mouse-event probe from s339zzj_shot.gd (outside the sample folder): which drags light blue, and what letting go does
# usage: mkprobe.py <sample root> <out .gd>
import io, sys
s = io.open(sys.argv[1] + '/s339zzj_shot.gd', encoding='utf-8').read().replace('\r\n', '\n')
a = s.index('\t# tapped card + merge mate')
b = s.index('\tprint("DONE")')
body = '''	var ring := func(k: String) -> String:
		var c3: Node = pr.cells[k].get_node_or_null("Card3D")
		var r: Control = c3.card.get_node_or_null("Card/Ring") if c3 != null else null
		return "-" if r == null or not r.visible or r.tint.a == 0.0 else "#" + r.tint.to_html(false)
	var ids := func() -> String:
		return str((app.P["bench"] as Array).map(func(u): return "." if u == null else u["id"])) + " board " + str(app.P["board"][1][0]["id"] if app.P["board"][1][0] != null else ".") + " gold " + str(app.P["gold"])
	for c in [["shop-bench", "s_0", "n_1"], ["shop-same2", "s_0", "n_1"], ["bench-bench", "n_3", "n_1"], ["board-bench", "b", "n_1"], ["shop-board", "s_0", "b"], ["bench-board", "n_3", "b"], ["bench-empty", "n_3", "e"]]:
		await _put(6)
		app.P["bench"][5] = _u("HL-1", 1.0)
		app.P["shop"][0] = {"id": "WY-8" if c[0] == "shop-same2" else "HL-7", "locked": false}
		app.P["gold"] = 50.0
		app.render()
		for q in 6: await process_frame
		var at := func(k: String) -> Vector2:
			if k == "b": return _rect(src).get_center()
			if k == "e": return _rect(pr.cells["b_0_1"]).get_center()
			return mid.call(k)
		var from: Vector2 = at.call(c[1])
		var to: Vector2 = at.call(c[2])
		var before: String = ids.call()
		await _mouse(from)
		await _mouse(from, 1)
		for q in 10: await _mouse(from.lerp(to, (q + 1) / 10.0))
		await _mouse(to)
		await create_timer(0.6).timeout
		for q in 3: await process_frame
		shot.call(c[0] + "-hold")
		var tk: Control = src if c[2] == "b" else (pr.cells["b_0_1"] if c[2] == "e" else pr.cells[c[2]])
		var lit := "drop_ok %s mergeable %s ring %s" % [tk.drop_ok, tk.mergeable, ring.call(c[2]) if String(c[2]).begins_with("n") else "(tile)"]
		await _mouse(to, 0)
		await create_timer(0.35).timeout
		for q in 3: await process_frame
		shot.call(c[0] + "-after")
		print("CASE %s | %s | before %s | after %s | changed %s" % [c[0], lit, before, ids.call(), before != ids.call()])
		await rest.call()
		await create_timer(2.5).timeout
		shot.call(c[0] + "-rest")
		var sk: Array = tk.stage_slot
		print("REST %s | ring %s | tile lit %s" % [c[0], ring.call(c[2]) if String(c[2]).begins_with("n") else "(tile)", app.stage.lit.has(app.stage.key(int(sk[0]), int(sk[1]), int(sk[2]))) if not sk.is_empty() else "-"])
	await _put(4)
	app.set_highlight(app.cm["HL-1"]["tribe"])
	await rest.call()
	shot.call("tribe")
	print("CASE tribe | n_0 %s n_1 %s n_2 %s" % [ring.call("n_0"), ring.call("n_1"), ring.call("n_2")])
	app.set_highlight(null)
'''
io.open(sys.argv[2], 'w', encoding='utf-8', newline='\n').write(s[:a].replace('s339zzj', 's339zzk') + body + s[b:])
