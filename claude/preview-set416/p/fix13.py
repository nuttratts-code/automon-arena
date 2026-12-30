# set 416g item 7 (detail panel, windows) + the result card and the run end laid out after the busiest picture of the opening: applied once to the sample, after fix12
exec(open(__file__.replace("fix13.py", "edit.py"), encoding="utf8").read())
edit("shop_card.gd", [
('''	for id in ids:
		for f in ["", F3, F3_SIL]:
''', '''	for t in TRIBE_FILE: # where the ink of a tribe icon is: read back from the graphics card, 3 to 4 ms each
		tribe_icon(t, 8.0).free()
	for id in ids:
		for f in ["", F3, F3_SIL]:
'''),
])
edit("app.gd", [
('''	SHOP_CARD_PICS.keep_all(cm.keys()) # 416g: and every card picture
''', '''	SHOP_CARD_PICS.keep_all(cm.keys()) # 416g: and every card picture
	for k in SHOP_CARD_PICS.TRIBE_FILE.values(): # 416g: the detail panel's tribe icons
		prep.DETAIL._ink(SHOP_CARD_PICS.tex("res://data/ui_shop/glyphol_%s.png" % k))
'''),
])
edit("battle.gd", [
('''	_card_todo = true
''', '''	_card_todo = true
	_card_in = 4 # 416g: not in the first picture of the opening, that one has the most to do already
'''),
('''var _card_todo := false
''', '''var _card_todo := false
var _card_in := 0
'''),
('''		if _card_todo: _card_ahead()
		else: PB.take_one()
''', '''		if _card_todo:
			_card_in -= 1
			if _card_in < 0: _card_ahead()
		else: PB.take_one()
'''),
])
