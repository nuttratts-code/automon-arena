extends "D:/GitHub/automon-arena/claude/preview-set415/t/t_clip.gd"
# set 415z STILLS, on the copy s415z/g: base pictures of each missing thing + what can be shown with the game's own effects.
# args: <out> <bar|phase|vanish|avoid|carry|perm|last|plus|dash0|dash1|dash2>
const SIX := ["HL-1", "WY-1", "PL-1", "PT-1", "SF-1", "WN-1"]
const FOES := ["WY-7", "PT-4", "WY-1", "PL-3", "HL-3", "WN-1"]
const TWO := [2, 2, 2, 2, 2, 2]
const AF := preload("res://scripts/ui/attack_fx.gd")
const DN := preload("res://scripts/ui/dmg_num.gd")

func _box(uid: int) -> Array: # foot and top of its body, pixels of the picture
	var s: Sprite3D = view.stage.unit("battle", uid)["spr"]
	var b: Rect2 = AF.body(s)
	var vt := s.get_viewport().get_final_transform()
	var o: Vector3 = view.stage.unit("battle", uid)["home"]
	var a: Vector2 = vt * (view.stage.on_screen(o + Vector3.RIGHT * b.position.x + AF._up() * b.position.y) as Vector2)
	var z: Vector2 = vt * (view.stage.on_screen(o + Vector3.RIGHT * b.end.x + AF._up() * b.end.y) as Vector2)
	return [int(minf(a.x, z.x)), int(minf(a.y, z.y)), int(maxf(a.x, z.x)), int(maxf(a.y, z.y))]

func _snap(tag: String, t0: float, offs: Array, ids: Array, at: Callable = Callable(), lead := 12.0) -> void:
	await _to(t0 + minf(0.0, float(offs[0])) * 1000.0 - 20.0)
	for u in ids: print("INFO BOX %s uid %d %s %s" % [tag, u, view.units[u]["id"], _box(u)])
	var done := false
	for o in offs:
		while view.clock < t0 + float(o) * 1000.0 and not view.is_ended:
			await process_frame
			if not done and at.is_valid() and view.clock >= t0 - lead:
				done = true
				at.call()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [A[0], tag, ("m%03d" if float(o) < 0.0 else "p%03d") % int(absf(float(o)) * 1000.0)])
	print("INFO %s clock %d ended %s" % [tag, view.clock, view.is_ended])

var seed_ := 700.0
func _boss(id: String, hp: float, atk: float) -> Array:
	var b: Dictionary = RB9.run_boss_by_id(id)
	var cm: Dictionary = app.cm.duplicate()
	cm[id] = RB9.run_boss_char(b, 1.0)
	var tm := _team(SIX, TWO)
	for u in tm:
		u["maxHp"] = float(u["maxHp"]) * hp
		u["atk"] = float(u["atk"]) * atk
	return [_sim(tm, RB9.run_boss_team(b, 1.0), {"seed": seed_}), cm]

func _first(res: Dictionary, ok: Callable) -> Dictionary:
	for e in res["events"]: if ok.call(e): return e
	return {}

