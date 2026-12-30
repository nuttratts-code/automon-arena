extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416f: the button "next" alone, the same run seed = the same shop in old and new game. args: <out>. ms of app._on_next() and the two pictures after it, 3 rounds
func _initialize() -> void:
	part = "next"
	await _launch()
	app.start_new_run(416)
	await _wait(0.5)
	for r in 3:
		_go_round(5 + r * 4, 0)
		await _wait(0.6)
		app.next_foe() # the same foe list in both
		seed(416 + r)
		pr.btn_fight.pressed.emit()
		while app.get("counting") == true: await process_frame
		while not view.playing: await process_frame
		bt.skip_now()
		await _wait(1.0)
		var t := Time.get_ticks_usec()
		app._on_next()
		var a := (Time.get_ticks_usec() - t) / 1000.0
		var pics := []
		for i in 3:
			t = Time.get_ticks_usec()
			await process_frame
			pics.append(roundi((Time.get_ticks_usec() - t) / 1000.0))
		print("INFO round %d: _on_next %.1f ms, pictures after it %s, shop %s" % [5 + r * 4, a, pics, app.P["shop"].map(func(s): return s.get("id"))])
		app.offer.visible = false
	print("DONE")
	quit()
