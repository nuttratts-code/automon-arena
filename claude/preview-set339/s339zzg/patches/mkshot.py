# builds g/s339zzg_drag.gd from the 339zze drag script: real mouse, bench 0-5 cards, merge, board tile, hover boxes, message
import io, re
s = io.open('D:/GitHub/automon-arena/claude/preview-set339/s339zze/s339zze_shot.gd.txt', encoding='utf-8').read().replace('\r\n', '\n')
a = s.index('\t# 1 add over a card')
s = s[:a].replace('s339zze', 's339zzg') + '''	var shot := func(nm: String) -> void: root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, full, nm])
	var shop0: Array = (app.P["shop"] as Array).duplicate(true)
	for st in ["n0", "n1", "n2", "n3", "n4", "n5", "away", "merge", "board"]:
		var n := int(st.substr(1)) if st.length() == 2 else 3
		await _put(n)
		if st == "merge":
			app.P["bench"][1] = _u("WN-2", 1.0)
			app.P["board"][0][0] = _u("WN-2", 1.0)
		app.P["gold"] = 20.0
		app.P["shop"] = shop0.duplicate(true)
		app.render()
		for q in 6: await process_frame
		var from: Vector2 = _rect(src).get_center() if st in ["merge"] else mid.call("s_1")
		var to: Vector2 = d.position + Vector2(d.size.x * 0.5, d.size.y * 0.75)
		if st == "away": to = Vector2(d.get_center().x, d.position.y - 170.0)
		if st == "merge": to = mid.call("n_1")
		if st == "board":
			for k in pr.cells:
				var rf: Dictionary = pr.cells[k].ref
				if rf["at"] == "board" and int(rf["row"]) == 0 and int(rf["lane"]) == 1: to = _rect(pr.cells[k]).get_center()
		await _mouse(from)
		await _mouse(from, 1)
		for q in 10: await _mouse(from.lerp(to, (q + 1) / 10.0))
		await _mouse(to)
		await create_timer(0.6).timeout
		for q in 3: await process_frame
		shot.call(st)
		var bl: Control = pr.bench_hand.get_node("BenchSlots")
		var b0 := _count()
		print("INFO %s: outlines %s free %d shown %d" % [st, bl.visible, 6 - b0, bl.rects.size() if bl.visible else 0])
		await _mouse(to, 0)
		await create_timer(0.5).timeout
		print("INFO %s dropped: bench %d -> %d gold %s outlines %s" % [st, b0, _count(), app.P["gold"], bl.visible])
	await _put(2)
	for h in [["gold", pr.chip_gold.get_parent()], ["food", pr.side_rune], ["boss", pr.side_boss], ["reroll", pr.btn_reroll]]:
		await _mouse(Vector2(d.get_center().x, d.position.y - 170.0), -1)
		await _mouse(_rect(h[1]).get_center())
		Input.parse_input_event(_plain(_rect(h[1]).get_center()))
		await create_timer(0.7).timeout
		var hc := root.gui_get_hovered_control()
		print("INFO hovered ", hc.get_path() if hc != null else "none", " want ", (h[1] as Control).get_path(), " filter ", (h[1] as Control).mouse_filter)
		shot.call("tip-" + h[0])
		var t := root.get_node_or_null("HoverTip") as Control
		print("INFO tip %s: %s" % [h[0], t != null and t.visible])
	pr.show_msg(["รายได้ +13 (รอบละ 13)", "ร้านขึ้นเป็นระดับ 2 (ขึ้นเองตามรอบ)"], false)
	await create_timer(0.4).timeout
	shot.call("msg")
	pr.show_msg([TH.ui_text("m_offer_first")], true)
	await create_timer(0.4).timeout
	shot.call("msg-err")
	print("DONE")
	quit()
func _plain(w: Vector2) -> InputEventMouseMotion: # a move with no button held
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * w
	e.global_position = e.position
	return e
'''
if 'const TH' not in s:
    s = re.sub(r'(?m)^(extends SceneTree[^\n]*\n)', r'\1const TH := preload("res://scripts/ui/theme.gd")\n', s, count=1)
io.open('D:/GitHub/automon-scratch/s339zzf/g/s339zzg_drag.gd', 'w', encoding='utf-8', newline='\n').write(s)
