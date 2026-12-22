# set 402e spot 2: python mk2.py <s402e_shot.gd of spot 3> <out .gd>
import sys
s=open(sys.argv[1],encoding='utf8').read()
def rep(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
rep('func _initialize() -> void:','''const VAR := {"now": 0, "a1": 1, "a2": 2} # a1 = duplicate: no sway + steady glow · a2 = duplicate: no sway, glow still breathes · up-star untouched
var vv := "now"
func _cards() -> Array:
	return pr.find_children("*", "", true, false).filter(func(x): return x.has_method("fill_card") and "_glow_kind" in x)
func _pre() -> void: # after every _process, before the draw
	for c in _cards():
		if c._glow_kind != 1 or vv == "now": continue
		c._sway_on = false
		if vv == "a1": c._glow_set(c._glow * float(c.GLOW_DUP[1]) * 0.78, c.GLOW_DUP[0], 1.04, 0.15) # the middle of the 55-100 % range
func _clip(v: String, n: int, step: int) -> void:
	vv = v
	await _w(1.5) # sway / glow eased in or out
	for i in n:
		await RenderingServer.frame_post_draw
		if i % step == 0:
			_en()
			var im := root.get_texture().get_image()
			im = im.get_region(Rect2i(int(im.get_width() * 110 / 1920.0), int(im.get_height() * 5 / 1080.0), int(im.get_width() * 1700 / 1920.0), int(im.get_height() * 336 / 1080.0)))
			im.save_png("%s/%s-%s-%03d.png" % [out, lang, v, i])
		await process_frame
func _initialize() -> void:''')
rep('''	P["shop"] = []''','''	# WY-1 and PT-4 = duplicates (1 owned), SF-5 = up-star (need - 1 owned), WN-7 and HL-8 = plain
	P["board"][0][0] = _u("WY-1", 1.0); P["board"][0][1] = _u("PT-4", 1.0)
	for i in int(pr.merge_need("SF-5")) - 1: P["bench"][i] = _u("SF-5", 1.0)
	P["shop"] = []''')
i=s.index('		await _set3(["now", "a1", "a2"], "")'); j=s.index('	print("DONE")')
s=s[:i]+'''		await _set3(["a1"], "") # spots 1 + 3 as picked = the base
		Engine.time_scale = 1.0
		for c in _cards(): if c._glow_kind > 0: print("KIND ", c.get_path(), " ", c._glow_kind, " sway ", c._sway_on)
		RenderingServer.frame_pre_draw.connect(_pre)
		for vn: String in VAR: await _clip(vn, 120 if lang == "th" and a[2] == "1920x1080" else 46, 1 if lang == "th" and a[2] == "1920x1080" else 15)
'''+s[j:]
s=s.replace('user://s402e','user://s402e2').replace('# set 402e spot 3 (','# set 402e spot 2: duplicate cards now / A1 / A2, frames for a clip; base = spot 3 (')
open(sys.argv[2],'w',encoding='utf8',newline='\n').write(s)
