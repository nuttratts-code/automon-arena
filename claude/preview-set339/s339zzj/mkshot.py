# set 339zzj: builds g/s339zzj_shot.gd from the 339zzi drag script (mouse events, own user:// folder via run.sh):
# tapped bench card + its merge mate · tribe look-up · drag over the ground · merge · swap on a full bench
import io
s = io.open('D:/GitHub/automon-scratch/s339zzf/g/s339zzi_drag.gd', encoding='utf-8').read().replace('\r\n', '\n')
a = s.index('\tfor st in ["n0"')
b = s.index('func _plain(')
s = s[:a].replace('s339zzi', 's339zzj') + '''	var ground := Vector2(d.get_center().x, d.position.y - 170.0)
	var rest := func() -> void:
		await _mouse(ground, -1)
		Input.parse_input_event(_plain(ground))
		await create_timer(0.7).timeout
		for q in 3: await process_frame
	# tapped card + merge mate (the owner's shot: two of a kind on the bench)
	for st in ["tap", "tap2", "tribe"]:
		await _put(4)
		app.P["bench"][1] = _u("HL-1", 1.0)
		if st == "tap2": app.P["shop"][1] = {"id": "HL-1", "locked": false}
		app.P["gold"] = 20.0
		app.render()
		for q in 6: await process_frame
		if st == "tribe":
			app.set_highlight(app.cm["HL-1"]["tribe"])
		else:
			var k := "n_1" if st == "tap" else "s_1"
			await _mouse(mid.call(k))
			await _mouse(mid.call(k), 1)
			await _mouse(mid.call(k), 0)
		await rest.call()
		shot.call(st)
		print("INFO %s open %s" % [st, pr.card.visible])
		if st == "tribe": # the pointer on a lit card: it lifts and tilts
			var p: Vector2 = mid.call("n_0") + Vector2(28, -22)
			await _mouse(p, -1)
			Input.parse_input_event(_plain(p))
			await create_timer(0.9).timeout
			shot.call("tribe-hover")
			app.set_highlight(null)
		await rest.call()
		pr.card.visible = false
		pr.sel = null
	for st in ["away", "merge", "swap"]:
		await _put(6 if st == "swap" else 3)
		if st == "swap" and app.P["bench"][5] == null:
			app.P["bench"][5] = _u("HL-1", 1.0)
		if st == "merge":
			app.P["bench"][1] = _u("WN-2", 1.0)
			app.P["bench"][2] = _u("WN-2", 1.0)
		app.P["gold"] = 20.0
		app.render()
		for q in 6: await process_frame
		var from: Vector2 = _rect(src).get_center()
		var to: Vector2 = ground if st == "away" else mid.call("n_1")
		await _mouse(from)
		await _mouse(from, 1)
		for q in 10: await _mouse(from.lerp(to, (q + 1) / 10.0))
		await _mouse(to)
		await create_timer(0.6).timeout
		for q in 3: await process_frame
		shot.call(st)
		print("INFO %s drop_ok %s mergeable %s" % [st, pr.cells["n_1"].drop_ok, pr.cells["n_1"].mergeable])
		await _mouse(to, 0)
		await create_timer(0.5).timeout
	print("DONE")
	quit()
''' + s[b:]
s = s.replace('for i in app.P["bench"].size(): app.P["bench"][i] = _u(B[i], 1.0) if i < n else null', 'for i in app.P["bench"].size(): app.P["bench"][i] = _u(B[i], 1.0) if i < mini(n, B.size()) else null')
io.open('D:/GitHub/automon-scratch/s339zzf/g/s339zzj_shot.gd', 'w', encoding='utf-8', newline='\n').write(s)
