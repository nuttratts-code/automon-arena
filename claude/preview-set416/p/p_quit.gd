extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_all.gd"
# set 416g: open the game, wait A[1] pictures, close it: does it end by itself (exit 0)? NOW=1: without waiting for anything
func _initialize() -> void:
	part = "quit"
	seed(1)
	if OS.has_environment("NOW"):
		app = load("res://scenes/main.tscn").instantiate()
		for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]: app.set(k, "user://quit-%s-%s.json" % [OS.get_process_id(), k])
		root.add_child(app)
		while not app.built: await process_frame
	else: await _launch()
	for i in int(A[1]): await process_frame
	print("DONE")
	quit()
