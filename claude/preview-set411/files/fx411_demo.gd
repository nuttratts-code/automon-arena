extends Node
# set 411 SAMPLE page: a team of one kind fights; keys 1 2 3 = strike of a form 1 / 2 / 3 creature · 4 = numbers on / off · 5 = play / stop the real fight · 6 = fire / lightning team · S = slow motion · 7 = next detail of fire form 3 · 8 = fire form 3 before / now (411n)
const AFX := preload("res://scripts/ui/attack_fx.gd")
var app: Control
var fx: Node3D
var uid := {}
var foes := []
var n := 0
var auto := 0.0
var slow := false
var num_on := true
const BY := {"fire": ["PL-1", "PL-5", "PL-7"], "bolt": ["SF-1", "SF-8", "SF-7"]} # form 1, 2, 3 of each kind
var kind := "fire" # set 411e
var busy := false
var team := ["HL-1", "PT-2", "WY-1", "PL-7", "PL-5", "PL-1"]
var forms := {"SF-7": 3.0, "SF-8": 2.0, "PL-7": 3.0, "PL-5": 2.0} # the rest = form 1
var lab: Label
const LOOK := AFX.FIRE.LOOK
const DETAIL := ["ก เส้นไฟอย่างเดียว", "ข + ปลายไฟฉีก", "ค + แกนกลางสว่าง", "ง + สะเก็ดไฟเพิ่ม", "จ + ควัน", "ฉ ครบทุกอย่าง"]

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
	lab.text = "ตัวอย่าง%s · 1 ร่าง 1 · 2 ร่าง 2 · 3 ร่าง 3 · 5 เล่น/หยุดการสู้จริง · 4 ตัวเลขดาเมจ (%s) · 6 สลับไฟ/สายฟ้า · S ช้าลง 5 เท่า (%s)" % ["เพลิงเผา" if kind == "fire" else "สายฟ้า", "เปิด" if num_on else "ปิด", "เปิด" if slow else "ปิด"]
	if kind == "fire": lab.text += "\nไฟร่าง 3: %s · 7 ดีเทลแบบถัดไป · 8 สลับไฟเดิม/ไฟใหม่" % (DETAIL[LOOK.V8.detail] if LOOK.look == 8 else "ไฟเดิม (รอบก่อน)")

func swap() -> void: # the other kind: a new fight with its team
	if busy: return
	busy = true
	if is_instance_valid(fx):
		fx.clear()
		fx.queue_free()
	fx = null
	kind = "bolt" if kind == "fire" else "fire"
	team = ["HL-1", "PT-2", "WY-1", BY[kind][2], BY[kind][1], BY[kind][0]]
	_text()
	await fight()
	busy = false

func fight() -> void:
	uid = {}
	foes = []
	app.zoom_s = 0.0
	app.start_new_run(4244)
	var own := _t(team)
	for i in own.size():
		app.P["board"][i / 2][i % 2] = {"uid": 500.0 + i, "id": own[i]["id"], "level": forms.get(own[i]["id"], 1.0), "perm": {}, "paid": 3.0}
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
	view.afx = fx

func strike(lv: int) -> void:
	if fx == null: return
	fx.hit("battle", uid.get(BY[kind][lv - 1]), foes[n % foes.size()], lv, true, kind)
	n += 1
	if num_on:
		var to: Variant = foes[(n - 1) % foes.size()]
		await get_tree().create_timer(AFX.LEAD).timeout
		if fx == null: return
		app.battle.view.afx = fx
		app.battle.view._num(to, [12.0, 24.0, 38.0][lv - 1], "hit") # sample value, no damage is dealt here

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	match (e as InputEventKey).physical_keycode:
		KEY_1: strike(1)
		KEY_2: strike(2)
		KEY_3: strike(3)
		KEY_5: if fx != null: app.battle.view.playing = not app.battle.view.playing
		KEY_6: swap()
		KEY_7, KEY_8:
			if kind != "fire" or fx == null: return
			fx.clear()
			if e.physical_keycode == KEY_8: LOOK.look = 7 if LOOK.look == 8 else 8
			elif LOOK.look == 8: LOOK.V8.detail = (LOOK.V8.detail + 1) % DETAIL.size()
			LOOK.look = LOOK.look if e.physical_keycode == KEY_8 else 8
			auto = 0.0
			_text()
			strike(3)
		KEY_4:
			num_on = not num_on
			_text()
		KEY_S:
			slow = not slow
			Engine.time_scale = 0.2 if slow else 1.0
			_text()

func _process(d: float) -> void: # nothing pressed: a strike every 1.6 s, form 1, 2, 3 in turn
	if fx == null or app.battle.view.playing: return
	auto += d
	if auto > 1.6:
		auto = 0.0
		strike(n % 3 + 1)
