# Set 342c: still shop card vs flat 3D hover card (pointer at card 0 centre) + tilted; prints screen phase numbers, dumps the card viewport. Optional 2nd arg = runtime nearest-read test. Run windowed: <godot> --path godot --resolution 1600x900 -s res://tools/card3d_test/blur_shot.gd -- <outdir> [exp]
extends SceneTree
var out := ""
var ctl: Node
func _shot(n: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	Engine.max_fps = 60
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.set_meta("no_boot", true)
	root.add_child(app)
	app.zoom_s = 0.0
	for i in 10:
		await process_frame
	app.name_scr.visible = false
	app.player_name = "Shot"
	for k in ["save_file", "log_file", "replays_file", "history_file", "runcodes_file", "prefs_file", "forms_file"]:
		app.set(k, "user://s342c-%s.json" % k)
	app.start_new_run(4242)
	for i in 10:
		await process_frame
	var row: Control = app.prep.shop_row
	ctl = app.prep.get_node("ShopCard3D")
	ctl.force_at = Vector2(5, 5)
	await create_timer(0.4).timeout
	await _shot("a_still")
	var cell := row.get_child(0) as Control
	var t := cell.get_global_transform_with_canvas()
	var sc: Control = cell.get_node("ShopCard")
	var gr := sc.get_global_rect()
	var fs := root.get_final_transform().get_scale()
	print("final scale ", fs, " canvas cell xform ", t, " shopcard rect ", gr, " screen TL ", root.get_final_transform() * gr.position)
	ctl.force_at = t * (cell.size * 0.5)
	await create_timer(1.2).timeout
	await _shot("b_flat")
	var c3 := cell.get_node_or_null("Card3D")
	if c3:
		var vw: Control = c3.get("view")
		var vp: SubViewport = c3.get("vp")
		print("tilt ", c3.get("tilt"), " hover ", c3.get("hover"), " os ", c3.get("_os"), " vp size ", vp.size, " c3 size ", c3.size, " view pos ", vw.position, " view size ", vw.size, " view global ", vw.get_global_rect(), " screen TL ", root.get_final_transform() * (c3.get_global_transform_with_canvas() * vw.position))
		var plane: Vector2 = c3.size + Vector2(20, 20)
		print("plane ", plane, " plane*os ", plane * float(c3.get("_os")), " plane TL screen ", root.get_final_transform() * (c3.get_global_transform_with_canvas() * Vector2(-10, -10)))

	# experiment (runtime only): card_tex sampled pixel_smooth-style (sharp texels, ~1 screen px blended edge)
	if c3 and OS.get_cmdline_user_args().size() > 1:
		var vw2: ColorRect = c3.get("view")
		var mat := vw2.material as ShaderMaterial
		var sh := Shader.new()
		var code: String = mat.shader.code
		code = code.replace("vec4 c = texture(card_tex, cuv);", "vec2 ts = vec2(textureSize(card_tex, 0)); vec4 c = texelFetch(card_tex, ivec2(clamp(floor(cuv * ts), vec2(0.0), ts - 1.0)), 0);")
		sh.code = code
		mat.shader = sh
		await create_timer(0.5).timeout
		await _shot("b_flat_exp")
		ctl.force_at = t * (cell.size * Vector2(0.78, 0.25))
		await create_timer(1.2).timeout
		await _shot("c_tilt_exp")
		print("EXP OK")
		quit()
		return
	if c3:
		(c3.get("vp") as SubViewport).get_texture().get_image().save_png(out + "/vp_flat.png")
	ctl.force_at = t * (cell.size * Vector2(0.78, 0.25))
	await create_timer(1.2).timeout
	await _shot("c_tilt")
	print("BLUR OK")
	quit()
