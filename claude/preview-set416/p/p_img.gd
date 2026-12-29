extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_pace.gd"
# set 416b: what the pictures of the fight log cost the first time, piece by piece (ms), one creature per picture of the game
var a := 0
func _tick() -> String:
	var b := Time.get_ticks_usec()
	var s := "%.1f" % ((b - a) / 1000.0)
	a = Time.get_ticks_usec()
	return s
func _initialize() -> void:
	await _boot("")
	app._on_fight()
	var fl: Node = view.flog
	var todo: Array = fl._todo
	fl._todo = []
	for x in todo:
		await process_frame
		var id: int = x[0]
		var u: Dictionary = view.units[id]
		var ms := []
		a = Time.get_ticks_usec()
		if x[1] == 0:
			var form: Variant = fl.SC.form_of(str(u["id"]), int(u["level"])); ms.append("form " + _tick())
			var t: Texture2D = fl.SC.unit_pic(str(u["id"]), form); ms.append("load " + _tick())
			fl._px(t); ms.append("read " + _tick())
			var how: Dictionary = fl._how(id, u["side"] == 0); ms.append("how " + _tick())
			var one: Image = fl._paint(how, "live"); ms.append("live " + _tick())
			fl._paint(how, "dead"); ms.append("dead " + _tick())
			fl._t(one); ms.append("texture " + _tick())
		elif x[1] == 1:
			view.AFX.body(view.stage.unit("battle", id)["spr"]); ms.append("body " + _tick())
		else:
			fl.get_parent()._team._body407(id); ms.append("box " + _tick())
		print("INFO ", u["id"], " ", ms)
	print("DONE")
	quit()
