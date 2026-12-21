# builds s339z_empty.gd.txt from s339z_fight.gd.txt (same set-up part). usage: python mk_empty.py <fight func name>
import sys
s=open('s339z_fight.gd.txt',encoding='utf-8').read()
a=s.index('	var unit := _u('); head=s[:a].replace('# set 339z spot 3: Fight button + warning, every state, TH + EN, now vs A / B (changed at run time only, no game file touched)','# set 339z spot 3b: empty board = no label, full colour; warning only on press (real press function). Built by mk_empty.py')
body='''	P["board"][0][0] = null
	var t: Label = pr.fight_t
	var sw: Control = pr.btn_fight.get_node("Swords")
	for lang in ["th", "en"]:
		TH.lang = lang
		TH._ui = {}
		for st in ["before", "press"]:
			app.confirm_empty = false
			pr.redraw_all()
			await process_frame
			if st == "press": app.FUNC()
			await create_timer(0.5).timeout
			if lang == "en": t.text = EN["confirm" if st == "press" else "fight"]
			root.get_texture().get_image().save_png("%s/e-%s-%s-now.png" % [a[0], lang, st])
			var w := t.get_theme_font("font").get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.get_theme_font_size("font_size")).x
			var ol := t.offset_left
			var sx := sw.position.x
			var x := (154.0 - (29.76 + GAP + w)) / 2.0
			sw.position.x = x
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			t.offset_left = x + 29.76 + GAP
			pr.btn_fight.modulate = Color.WHITE
			pr.fight_warn.visible = false
			for i in 4: await process_frame
			root.get_texture().get_image().save_png("%s/e-%s-%s-D1.png" % [a[0], lang, st])
			sw.position.x = sx
			t.offset_left = ol
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	print("DONE")
	quit()
'''.replace('FUNC',sys.argv[1])
open('s339z_empty.gd.txt','w',encoding='utf-8',newline='').write(head+body)
