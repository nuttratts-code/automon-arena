# set 416e item 3 (name -> first shop): applied once to the sample, after fix8
exec(open(__file__.replace("fix9-draft.py", "edit.py"), encoding="utf8").read())
edit("shop_card3d.gd", [
('''func _attach(cell: Control) -> void:
''', '''# set 416e (speed, same look): the cards of the first shop are made while the game loads (app.gd boot), before: five in the picture in which the shop
# comes. They wait in the spare pool like a card that was sold.
func prepare(count: int) -> void:
	if not is_inside_tree() or not _pool.is_empty() or not _on.is_empty():
		return
	var box := Control.new()
	box.visible = false
	add_child(box)
	for i in count:
		var c3: Control = CARD3D.new()
		box.add_child(c3) # _ready builds it
		c3._unhint(c3.card)
		c3._unhint(c3.card_lo)
		c3.set_live(false)
		box.remove_child(c3)
		_pool.append(c3)
	box.queue_free()

func _attach(cell: Control) -> void:
'''),
])
edit("app.gd", [
('''	battle.make_cols() # 416b: this too
''', '''	battle.make_cols() # 416b: this too
	prep.shop3d.prepare(5) # 416e: and the cards of the first shop
'''),
])
