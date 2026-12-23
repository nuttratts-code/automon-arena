# set 347 r8 (11 Dec, chat 9): shots of the CURRENT battle screen (before any change) next to the shop screen, same 6-unit team.
# Shots: 1 shop · 2 battle start · 3 battle mid · 4 battle mid + tapped unit · 5 battle end. Prints R8_UNIT side x y (feet screen px) for the far-line stagger check.
# Run: <godot console> --path . --resolution 1600x900 -s res://tools/s347/s347r8_shot.gd -- <out dir> <tag>
extends SceneTree

var out := ""
var tag := ""
var app: Node

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/s347r8-%s-%s.png" % [out, n, tag])

func _units() -> void:
	var st: Node = app.battle.view.stage
	var ft := root.get_final_transform()
	for side in 2:
		for row in 3:
			for lane in 2:
				var p: Vector2 = ft * st.on_screen(st.slot_pos(side, row, lane))
				print("R8_SLOT side=%d row=%d lane=%d x=%.1f y=%.1f" % [side, row, lane, p.x, p.y])

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	tag = args[1]
	DirAccess.make_dir_recursive_absolute(out)
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s347r8-%s.json" % k)
	app.start_new_run(4244)
	var team := [["HL-3", 3.0], ["HL-2", 3.0], ["HL-6", 2.0], ["PL-6", 3.0], ["PL-4", 2.0], ["PL-8", 2.0]]
	var uid := 500.0
	for n in team.size():
		app.P["board"][n / 2][n % 2] = {"uid": uid, "id": team[n][0], "level": team[n][1], "perm": {"hp": 20.0}, "paid": 3.0}
		uid += 1.0
	app.P["uid"] = uid
	app.P["round"] = 6.0
	app.P["wins"] = 3.0
	app.screen = "prep"
	app.render()
	await _wait(1.5)
	_units()
	await _shot("1-shop")
	app.set_speed(1, false)
	app._on_fight()
	await _wait(0.6)
	await _shot("2-battle-start")
	app.battle.view.advance(5000.0)
	await _wait(0.4)
	_units()
	await _shot("3-battle-mid")
	for v in app.battle.view.units.values():
		if v["side"] == 0:
			app.battle._on_unit_tapped(v["uid"])
			break
	await _wait(0.4)
	await _shot("4-battle-tap")
	app.battle.unpick()
	app.battle.skip_now()
	await _wait(1.0)
	await _shot("5-battle-end")
	print("R8: done")
	quit()
