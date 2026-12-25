extends Node
# set 411 SAMPLE page: a lightning team fights; keys 1 = skill strike · 2 = plain strike · 3 = play / stop the real fight · 4 = code / Gemini pictures · 5 = numbers on / off · S = slow motion
const AFX := preload("res://scripts/ui/attack_fx.gd")
var app: Control
var fx: Node3D
var uid := {}
var foes := []
var n := 0
var auto := 0.0
var slow := false
var num_on := true
var lab: Label

func _t(ids: Array) -> Array:
	var o := []
	for i in 6: o.append({"id": ids[i], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o

func _ready() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://fx411-%s.json" % k)
	add_child(app)
	await get_tree().create_timer(0.5).timeout
	await fight()
	var cl := CanvasLayer.new()
	cl.layer = 100
	lab = Label.new()
	lab.position = Vector2(12, 6)
	lab.add_theme_font_size_override("font_size", 13)
	lab.add_theme_color_override("font_outline_color", Color.BLACK)
	lab.add_theme_constant_override("outline_size", 5)
	cl.add_child(lab)
	add_child(cl)
	_text()

func _text() -> void:
	lab.text = "ตัวอย่างสายฟ้า · 1 ท่าใหญ่ · 2 ท่าเล็ก · 3 เล่น/หยุดการสู้จริง · 4 สลับแบบ (ตอนนี้: %s) · 5 ตัวเลขดาเมจ (%s) · S ช้าลง 5 เท่า (%s)" % ["ภาพ Gemini" if AFX.look == "paint" else "โค้ด", "เปิด" if num_on else "ปิด", "เปิด" if slow else "ปิด"]

func fight() -> void:
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var own := _t(["HL-1", "PT-2", "WY-1", "SF-7", "SF-8", "SF-1"])
	for i in own.size():
		app.P["board"][i / 2][i % 2] = {"uid": 500.0 + i, "id": own[i]["id"], "level": 1.0, "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": 12.0, "team": _t(["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"]), "pct": 100.0, "rn": [], "s": 0.0})
	app.screen = "prep"
	app.render()
	await get_tree().create_timer(0.35).timeout
	app.set_speed(1, false)
	app.confirm_runes = true
	app._on_fight()
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 600:
		await get_tree().process_frame
		k += 1
	var view: Node = app.battle.view
	view.advance(60.0)
	view.playing = false
	for u in view.units.values():
		if int(u["side"]) == 0: uid[u["id"]] = u["uid"]
		else: foes.append(u["uid"])
	fx = AFX.new()
	fx.stage = app.stage
	app.stage.add_child(fx)

func strike(big: bool) -> void:
	if fx == null: return
	fx.hit("battle", uid.get("SF-8" if big else "SF-1"), foes[n % foes.size()], big)
	n += 1
	if num_on:
		var to: Variant = foes[(n - 1) % foes.size()]
		await get_tree().create_timer(AFX.LEAD).timeout
		app.battle.view.afx = fx
		app.battle.view._num(to, 38.0 if big else 12.0, "hit") # sample value, no damage is dealt here

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	match (e as InputEventKey).physical_keycode:
		KEY_1: strike(true)
		KEY_2: strike(false)
		KEY_3: app.battle.view.playing = not app.battle.view.playing
		KEY_4:
			AFX.look = "paint" if AFX.look == "code" else "code"
			_text()
		KEY_5:
			num_on = not num_on
			_text()
		KEY_S:
			slow = not slow
			Engine.time_scale = 0.2 if slow else 1.0
			_text()

func _process(d: float) -> void: # nothing pressed: a strike every 1.6 s, big and small in turn
	if fx == null or app.battle.view.playing: return
	auto += d
	if auto > 1.6:
		auto = 0.0
		strike(n % 2 == 0)
