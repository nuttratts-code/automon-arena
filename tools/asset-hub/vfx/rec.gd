# set 411zh: records the approved fight effects for the hub tab "เอฟเฟกต์" from a copy of the Godot sample. How to run: tools/asset-hub/README.md "Effects tab"
# args: <out folder> <plain|arena> [ids,…]. Per effect: <out>/<id>/<bg>_NNN.webp at 60 pictures a second of fight time x1 + <bg>.json
extends SceneTree
const AFX := preload("res://scripts/ui/attack_fx.gd")
const SWIRL := preload("res://scripts/ui/afx_swirl.gd")
const OWN := ["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"]
const FOE := ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"]
const F3 := ["PL-7", "PL-5", "SF-7"]
const PRE := 6   # still pictures before an effect that has no run
const TAIL := 8  # still pictures after everything is gone
const CAP := 170
const RING := 84 # pictures the ring of a skill stays lit: 1.4 s, battle_view.gd _tag_proc()
# id, group, name, what it does, its number
const LIST := [
	["fire1", "ไฟ", "ร่าง 1", "hit fire 1", 14], ["fire2", "ไฟ", "ร่าง 2", "hit fire 2", 28], ["fire3", "ไฟ", "ร่าง 3", "hit fire 3", 56], ["fire_tick", "ไฟ", "ตอนไฟไหม้", "tick fire burn", 6],
	["bolt1", "สายฟ้า", "ร่าง 1", "hit bolt 1", 14], ["bolt2", "สายฟ้า", "ร่าง 2", "hit bolt 2", 28], ["bolt3", "สายฟ้า", "ร่าง 3", "hit bolt 3", 56], ["bolt_tick", "สายฟ้า", "ตอนช็อต", "tick bolt shock", 5],
	["hit1", "ตีธรรมดา", "ครั้งเดียว", "plain 1", 12], ["hit5", "ตีธรรมดา", "5 ครั้ง", "plain 5", 12],
	["shield", "โล่และฟื้น", "โล่", "good armor", 8], ["heal", "โล่และฟื้น", "ฟื้น HP", "good heal", 8],
	["cleanse", "โล่และฟื้น", "ล้างสถานะ", "good cleanse", 0], ["revive", "โล่และฟื้น", "ชุบชีวิต", "revive", 40],
	["buff_atk", "บัฟ", "พลังโจมตี", "good atkUp", 8], ["buff_burn", "บัฟ", "ไฟต่อฮิต", "good burnHitUp", 8], ["buff_shock", "บัฟ", "ช็อตต่อฮิต", "good shockHitUp", 8],
	["buff_multi", "บัฟ", "มัลติฮิต", "good multiUp", 1], ["buff_hp", "บัฟ", "HP สูงสุด", "good hpUp", 8], ["buff_armor", "บัฟ", "เกราะต่อฮิต", "good armorHitUp", 8],
	["buff_cool", "บัฟ", "คูลดาวน์", "good cdPct", 3], ["skill_ring", "สกิล", "วงตอนใช้สกิล", "ring", 0],
]
var app: Control
func _wait(s: float) -> void: await create_timer(s).timeout
func _t(ids: Array) -> Array:
	var o := []
	for i in 6: o.append({"id": ids[i], "level": 3.0 if ids[i] in F3 else 1.0, "row": float(i / 2), "lane": float(i % 2)})
	return o
func _img() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var A := OS.get_cmdline_user_args()
	var bg: String = A[1]
	var only := A[2].split(",") if A.size() > 2 else PackedStringArray()
	await process_frame
	app = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	await _wait(0.5)
	app.zoom_s = 0.0
	app.start_new_run(4244)
	for n in 6: app.P["board"][n / 2][n % 2] = null
	var own := _t(OWN)
	var foe := _t(FOE)
	for n in 6: app.P["board"][n / 2][n % 2] = {"uid": 500.0 + n, "id": own[n]["id"], "level": own[n]["level"], "perm": {}, "paid": 3.0}
	app.P["uid"] = 510.0
	app.P["round"] = 12.0
	app.P["wins"] = 7.0
	app.P["rn"]["bag"] = {}
	app.screen = "prep"
	app.render()
	await _wait(0.35)
	app.set_speed(1, false)
	var ps: Dictionary = app.player_side(own, [], 0.0)
	var fo: Dictionary = app.foe_units(foe, 100.0, 12.0, [], 0.0)
	if ps.has("error") or fo.has("error"): print("INFO ERROR team ", ps.get("error"), " ", fo.get("error"))
	var res: Dictionary = app._sim(ps, fo, {})
	app._show_battle(app.show_result_of(own, foe, res, [], 0.0, 100.0, 12.0, [], 0.0), app.view_map(foe), "411zh", [app._rn_battle([]), app._rn_battle([])], false, {"team": own, "boss": null})
	var k := 0
	while (not app.battle.visible or not app.battle.view.playing) and k < 400:
		await process_frame
		k += 1
	var view: Node = app.battle.view
	view.advance(60.0)
	view.playing = false
	await _wait(0.45)
	app.battle.unpick()
	Engine.time_scale = 0.0
	var who := {} # "side id" -> uid
	for u in view.units.values(): who["%d %s" % [int(u["side"]), u["id"]]] = u["uid"]
	SWIRL.pick = 8 # the owner's fire (27 Dec), as in fx411_demo.gd
	view._num(who.values()[0], 1.0, "hit") # makes the number layer
	view.nums.clear()
	view.nums.hold = true
	var keep := {} # plain: the layers of every 3D node, to bring back only the creatures of this effect
	if bg == "plain":
		for n in app.stage.find_children("*", "VisualInstance3D", true, false):
			if n is Light3D: continue
			keep[n] = n.layers
			n.layers = 0
		var e: Environment = app.stage.env_node.environment.duplicate()
		e.background_mode = Environment.BG_COLOR
		e.background_color = Color(0.13, 0.14, 0.18)
		e.fog_enabled = false
		e.volumetric_fog_enabled = false
		app.stage.env_node.environment = e
		var top := CanvasLayer.new()
		top.layer = 50
		root.add_child(top)
		view.nums.reparent(top)
		for n in app.get_children():
			if n is CanvasItem and n != app.post: n.visibility_layer = 0
			if n is CanvasLayer: n.visible = false
		(app.post.material as ShaderMaterial).set_shader_parameter("vignette", 0.0)
	for L in LIST:
		if not only.is_empty() and not L[0] in only: continue
		await _one(A[0], bg, L, view, who, keep)
	print("DONE")
	quit()

func _one(out: String, bg: String, L: Array, view: Node, who: Dictionary, keep: Dictionary) -> void:
	var w: PackedStringArray = L[3].split(" ")
	var strike := w[0] in ["hit", "plain"]
	var from: int = who["0 SF-7" if L[3].contains("bolt") else "0 PL-7" if w[0] == "hit" else "0 PL-1"]
	var to: int = who["1 HL-3" if strike or w[0] == "tick" else "0 HL-3"]
	var dir := "%s/%s" % [out, L[0]]
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(bg): DirAccess.remove_absolute("%s/%s" % [dir, f])
	for n in keep: n.layers = 0
	if bg == "plain":
		for id in ([from, to] if strike else [to]):
			var v: Dictionary = app.stage.unit("battle", id)
			for part in [v["spr"], v["shadow"]]:
				for n in [part] + part.find_children("*", "VisualInstance3D", true, false):
					if keep.has(n): n.layers = keep[n]
	var me: Dictionary = app.stage.unit("battle", to)
	var slot := str(view.units[to]["cell"].name).substr(1).replace("_", ":") # its ring on the ground
	if w[0] == "ring" and keep.has(app.stage.rims.get(slot)): app.stage.rims[slot].layers = keep[app.stage.rims[slot]]
	if w[0] == "revive": app.stage.set_down("battle", to, true)
	var fx: Node3D = AFX.new()
	fx.stage = app.stage
	fx.hold = true
	app.stage.add_child(fx)
	view.afx = fx
	fx.rate = 1.0
	fx._n = 100
	view.nums.clear()
	view.nums.rate = 1.0
	for i in 4: await process_frame
	var a: Vector2 = app.stage.on_screen(app.stage.unit("battle", from)["home"])
	var b: Vector2 = app.stage.on_screen(app.stage.unit("battle", to)["home"])
	var box := Vector2i(900, 640) if strike else Vector2i(420, 310)
	var mid := (a + b) * 0.5 if strike else b
	var vp := root.get_texture().get_image().get_size()
	mid *= float(vp.x) / float(app.stage.vp.x) # on_screen() = the game's own units
	var at := Vector2i(clampi(int(mid.x) - box.x / 2, 0, vp.x - box.x), clampi(int(mid.y) - int(box.y * (0.66 if strike else 0.5)), 0, vp.y - box.y))
	var at_hit: int = ceili(AFX.LEAD * 60.0) if strike else PRE
	var still := 0
	var n := 0
	if w[0] == "hit": fx.hit("battle", from, to, int(w[2]), true, w[1])
	if w[0] == "plain": fx.plain("battle", from, to, {to: int(w[1])})
	while n < CAP and still < TAIL:
		if n == at_hit:
			match w[0]:
				"hit": view._num(to, float(L[4]), "hit")
				"plain":
					var all: Array[float] = []
					for i in int(w[1]): all.append(float(L[4]))
					if all.size() > 1: view._climb(to, all)
					else: view._num(to, all[0], "hit")
				"tick":
					fx.tick("battle", to, w[1])
					view._num(to, float(L[4]), w[2])
				"good": view._good({"k": w[1] if w[1] in ["armor", "heal", "atkUp", "cdPct", "cleanse"] else "buff", "what": "pct" if w[1] == "cleanse" else w[1], "to": to, "amount": float(L[4]), "pct": float(L[4]), "t": 0.0})
				"revive": # as fx411_demo.gd rise()
					me["down"] = false
					fx.revive("battle", to, false)
					app.stage.set_down("battle", to, false)
					view._num(to, float(L[4]), "+revive")
				"ring": view._tag_proc(view.units[to]) # the fight's time stands still: its flash and its end are moved by hand below
			if strike or w[0] == "tick": fx.jerk("battle", to, 1.0)
			fx.seek(0.0)
			view.nums.seek(0.0)
		var im: Image = (await _img()).get_region(Rect2i(at, box))
		im.convert(Image.FORMAT_RGB8)
		im.save_webp("%s/%s_%03d.webp" % [dir, bg, n], true, 0.92)
		fx.seek(1.0 / 60.0)
		view.nums.seek(1.0 / 60.0)
		if w[0] == "ring" and me.get("flash") is Tween and me["flash"].is_valid(): me["flash"].custom_step(1.0 / 60.0)
		if w[0] == "ring" and n == at_hit + RING: view._cell_style(view.units[to]["cell"], true, false)
		n += 1
		if n > at_hit and fx.live.is_empty() and fx.after.is_empty() and fx.hits.is_empty() and fx.ticks.is_empty() and fx.bufs.is_empty() and fx.jerks.is_empty() and fx.revs.is_empty() and not app.stage.lit.has(slot) and view.nums.live.is_empty(): still += 1
	var j := FileAccess.open("%s/%s.json" % [dir, bg], FileAccess.WRITE)
	j.store_string(JSON.stringify({"group": L[1], "name": L[2], "order": LIST.find(L), "n": n, "hit": at_hit, "w": box.x, "h": box.y}))
	j.close()
	print("INFO ", L[0], " ", bg, " pictures ", n, " hit ", at_hit, " crop ", at, " of ", vp, " left ", fx.live.size() + fx.after.size() + fx.bufs.size())
	fx.clear()
	fx.queue_free()
	view.afx = null
	for i in 3: await process_frame
