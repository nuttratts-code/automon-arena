extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416b: V-Sync on, window in front, nothing touched: press on fight, camera move, opening, 5 s of the fight, end and result card. Run it on the old and the new game in turns (GAME=)
func _initialize() -> void:
	await _boot("")
	await _pace("shop", 1.0)
	var a := Time.get_ticks_usec()
	app._on_fight()
	var b := Time.get_ticks_usec()
	await process_frame
	await process_frame
	print("INFO press on fight: %d ms, its picture %d ms" % [(b - a) / 1000, (Time.get_ticks_usec() - a) / 1000])
	await _pace("camera move", 0.6)
	await _pace("opening", 1.4)
	while not view.playing or view.clock <= 1.0: await process_frame
	await _pace("fight", 5.0)
	await _pace("fight later", 5.0)
	print("DONE")
	quit()
