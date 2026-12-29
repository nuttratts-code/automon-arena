extends "D:/GitHub/automon-arena/claude/preview-set415/z3/z3_base.gd"
# set 415z-7: rare states of the boss bar, set by hand on B1 in a paused fight, panel open. args: <out>
func _initialize() -> void:
	await _boot(A[0])
	view.fx_prepare()
	for i in 30: await process_frame
	var r := _boss("B1", 30.0, 3.0)
	await _go(r[0], r[1], "odd")
	await _to(1200.0)
	view.set_picked(6)
	app.battle._team.picked = 6
	for i in 20: await process_frame
	view.playing = false
	var v: Dictionary = view.units[6]
	var one: float = v["barHp"]
	var full: float = v["maxHp"]
	# name, hp in bars, max in bars, shield in bars, trail in bars, number of bars
	for c in [["shield", 3.6, 5.0, 0.3, 3.6, 5], ["shieldbig", 3.9, 5.0, 1.0, 3.9, 5], ["cut", 3.3, 3.7, 0.0, 3.3, 5], ["cutfull", 3.7, 3.7, 0.1, 3.7, 5], ["cutlast", 0.4, 0.6, 0.0, 0.4, 5], ["two", 2.0, 5.0, 0.0, 4.4, 5], ["twodeep", 1.7, 5.0, 0.0, 4.4, 5], ["seven", 6.6, 7.0, 0.0, 6.8, 7], ["low", 0.02, 5.0, 0.0, 0.02, 5], ["dead", 0.0, 5.0, 0.0, 0.3, 5]]:
		v["hp"] = c[1] * one
		v["maxHp"] = c[2] * one
		v["armor"] = c[3] * one
		v["bars"] = c[5]
		v["down"] = c[0] == "dead"
		app.battle._team._mx0[6] = maxf(full, c[2] * one)
		view.ver += 1
		for i in 3:
			v["trail"] = {"at": c[4] * one, "hp": v["hp"], "wait": 9.0, "age": 0.0, "run": 0.0}
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [A[0], c[0]])
		print("INFO %s %s number %s" % [c[0], view.afx.BAR.life(v), app.battle._team._xn415.map(func(x): return x[2])])
	print("DONE")
	quit()
