extends "D:/GitHub/automon-arena/claude/preview-set415/s/s_live.gd"
# set 415w: s/s_live.gd + the check of the new chips (w_chk.gd), same args
var chk: RefCounted = load((get_script() as Script).resource_path.get_base_dir() + "/w_chk.gd").new()
func _process(d: float) -> bool:
	if app != null and view != null and is_instance_valid(view): chk.frame(view, _bt())
	return super._process(d)
var bt_: Node = null
func _bt() -> Node:
	if bt_ == null or not is_instance_valid(bt_):
		for n in root.find_children("*", "", true, false):
			if n.has_method("_run_chips"): bt_ = n
	return bt_
func _finalize() -> void: chk.say()
