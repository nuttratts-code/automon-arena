extends Node
# set 411 SAMPLE page: a team of one kind fights; keys 1 2 3 = strike of a form 1 / 2 / 3 creature · 4 = numbers on / off · 5 = play / stop the real fight · 6 = fire / lightning team · S = slow motion
const AFX := preload("res://scripts/ui/attack_fx.gd")
const SWIRL := preload("res://scripts/ui/afx_swirl.gd") # 411zm
var app: Control
var fx: Node3D
var uid := {}
var foes := []
var foe_ids := ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"]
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

func _t(ids: Array) -> Array:
	var o := []
	for i in 6: o.append({"id": ids[i], "level": 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o

func _ready() -> void:
	SWIRL.pick = 8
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
	lab.text = "%s · 1 2 3 ร่าง · 7 ช็อตทำงาน · 8 ไฟเผา · 9 ตีธรรมดา · 0 ตีหลายที (2 5 100) · B โล่/ฮีล/บัฟ · 5 เล่น/หยุดสู้จริง · 4 เลข (%s) · 6 สลับไฟ/สายฟ้า · S ช้า (%s)" % ["เพลิงเผา" if kind == "fire" else "สายฟ้า", "เปิด" if num_on else "ปิด", "เปิด" if slow else "ปิด"]
	lab.text = "ไฟร่าง 3: %s   ·   V แบบถัดไป (แล้วยิงให้ดู) · C ยิงแบบเดิมซ้ำ\n" % SWIRL.NAMES[SWIRL.pick] + lab.text
	lab.text += " · H บัฟครบทุกสี · R สะท้อนดาเมจ · F ล้ม · G ฟื้น · X ฟื้นแบบสั้น (x8)"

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
	app.set_meta("foe407", {"tier": 1.0, "stage": 11.0, "span": 0.0, "round": 12.0, "team": _t(foe_ids), "pct": 100.0, "rn": [], "s": 0.0})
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
	var to: Variant = foes[(n - 1) % foes.size()]
	await get_tree().create_timer(AFX.LEAD).timeout
	if fx == null: return
	fx.jerk("battle", to, 1.0) # 411x
	if num_on:
		app.battle.view.afx = fx
		app.battle.view._num(to, [12.0, 24.0, 38.0][lv - 1], "hit") # sample value, no damage is dealt here

var only3 := false # 411zs: with nothing pressed forms 1, 2, 3 strike in turn (true = only form 3, as in 411zm)
func look(step: int) -> void: # 411zm: the next look of fire form 3, shown at once
	if fx == null or kind != "fire": return
	SWIRL.pick = (SWIRL.pick + step) % SWIRL.NAMES.size()
	_text()
	auto = 0.0
	strike(3)

func plain(many: int) -> void: # 411za: a plain hit, sample values
	if fx == null: return
	var who: Array = uid.values()
	var to: Variant = foes[n % foes.size()]
	fx.plain("battle", who[n % who.size()], to, {to: many})
	n += 1
	auto = 0.0
	await get_tree().create_timer(AFX.LEAD).timeout
	if fx == null: return
	fx.jerk("battle", to, 1.0)
	if not num_on: return
	if many == 1:
		app.battle.view._num(to, 12.0, "hit")
		return
	var all: Array[float] = []
	for i in many: all.append(12.0)
	app.battle.view._climb(to, all)

const GOOD := ["armor", "heal", "atkUp", "burnHitUp", "shockHitUp", "multiUp", "cdPct", "cleanse"]
var g_n := 0
func good() -> void: # 411zc: shield, heal, buffs in turn on the own team (sample values)
	if fx == null: return
	var who: Array = uid.values()
	var to: Variant = who[g_n % who.size()]
	var what: String = GOOD[g_n % GOOD.size()]
	g_n += 1
	auto = 0.0
	fx.buf("battle", to, AFX.BUF.WHAT[what])
	if num_on and not what in ["cdPct", "cleanse"]: app.battle.view._num(to, 8.0, "+" + what)

func buffs() -> void: # 411zg: every colour at once, on the own team + one of the others
	if fx == null: return
	auto = 0.0
	var who: Array = uid.values() + [foes[0]]
	var all := ["cdPct", "cleanse", "atkUp", "burnHitUp", "shockHitUp", "multiUp", "hpUp"]
	for i in mini(all.size(), who.size()):
		fx.buf("battle", who[i], AFX.BUF.WHAT[all[i]])
		if num_on and i > 1: app.battle.view._num(who[i], 8.0, "+" + all[i])

func reflect() -> void: # 411zg: a plain hit that comes back to the one who hit (sample values)
	if fx == null: return
	var who: Array = uid.values()
	var a: Variant = who[n % who.size()]
	var to: Variant = foes[n % foes.size()]
	n += 1
	auto = 0.0
	fx.plain("battle", a, to, {to: 1})
	fx.plain("battle", to, a, {a: 1}, false, true)
	await get_tree().create_timer(AFX.LEAD).timeout
	if fx == null: return
	fx.jerk("battle", to, 1.0)
	fx.jerk("battle", a, -1.0)
	if num_on:
		app.battle.view._num(to, 12.0, "hit")
		app.battle.view._num(a, 5.0, "reflect")

var lying: Array = []
func fall() -> void: # 411zi: one of the own team falls (no picture, owner A), G brings all of them back
	if fx == null: return
	auto = 0.0
	var up: Array = uid.values().filter(func(i: Variant) -> bool: return not i in lying)
	if up.is_empty(): return
	lying.append(up[0])
	app.stage.set_down("battle", up[0], true)

func rise(quick: bool) -> void: # nobody lies there = one whose HP is gone gets up at once. quick = the light of x8 x16
	if fx == null: return
	auto = 0.0
	var who: Array = lying if not lying.is_empty() else [uid.values()[n % uid.size()]]
	n += 1
	for i in who:
		var v: Variant = app.stage.unit("battle", i)
		if v == null: continue
		v["down"] = false
		fx.revive("battle", i, quick)
		app.stage.set_down("battle", i, false)
		if num_on and not quick: app.battle.view._num(i, 40.0, "+revive")
	lying = []

func tick(k: String) -> void: # 411v: what the status looks like when it hurts (sample values)
	if fx == null: return
	var to: Variant = foes[n % foes.size()]
	n += 1
	auto = 0.0
	if k != "hit": fx.tick("battle", to, k)
	fx.jerk("battle", to, 1.0) # 411w
	if num_on:
		if k in ["bolt", "hit"]: app.battle.view._num(to, 12.0, "hit")
		if k != "hit": app.battle.view._num(to, 7.0, "shock" if k == "bolt" else "burn")

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	match (e as InputEventKey).physical_keycode:
		KEY_1: strike(1)
		KEY_2: strike(2)
		KEY_3: strike(3)
		KEY_V: look(1)
		KEY_C: look(0)
		KEY_7: tick("bolt")
		KEY_8: tick("fire")
		KEY_9: plain(1)
		KEY_0: plain([2, 5, 100][n % 3])
		KEY_B: good()
		KEY_H: buffs()
		KEY_R: reflect()
		KEY_F: fall()
		KEY_G: rise(false)
		KEY_X: rise(true)
		KEY_5: if fx != null: app.battle.view.playing = not app.battle.view.playing
		KEY_6: swap()
		KEY_4:
			num_on = not num_on
			_text()
		KEY_S:
			slow = not slow
			Engine.time_scale = 0.2 if slow else 1.0
			_text()

func _process(d: float) -> void: # nothing pressed: a strike every 1.6 s; fire = form 3 only (411zm), lightning = form 1, 2, 3 in turn
	if fx == null or app.battle.view.playing: return
	auto += d
	if auto > 1.6:
		auto = 0.0
		strike(3 if only3 and kind == "fire" else n % 3 + 1)
