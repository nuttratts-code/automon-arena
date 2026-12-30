extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_end.gd"
# set 416c: pictures of the result card, old and new game, px by px (p_cmp.py): 0, 3, 6 messages, skip in the first picture of the fight, again + skip. Fixed step (p_card.sh)
# args: <out> <msgs: 0|3|6> <x16|skip|now>
func _snap(k: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [A[0], k])
func _shots(n: String) -> void:
	for i in 24:
		await process_frame
		if i in [0, 1, 2, 3, 6, 23]: await _snap("%s-%02d" % [n, i])
func _initialize() -> void:
	seed(416)
	DirAccess.make_dir_recursive_absolute(A[0])
	await _boot("")
	app.zoom_s = 0.6
	_team_of(18, 5)
	seed(417)
	app.set_speed(16 if A[2] == "x16" else 1, false)
	app._on_fight()
	app.pending_end["r"]["msgs"] = ["ได้ทองจากอาหาร +2", "ชั้นบนได้พลังโจมตี +3 ถาวร จากสกิลระหว่างสู้ของเพื่อนที่ยืนอยู่ข้างกัน", "ค", "ง", "จ", "ฉ"].slice(0, int(A[1]))
	while not view.playing: await process_frame
	if A[2] == "skip": for i in 100: await process_frame
	if A[2] == "now": for i in 2: await process_frame # the card is being laid out unseen right now
	if A[2] != "x16": app.battle.skip_now()
	while not view.is_ended: await process_frame
	await _shots("card")
	print("INFO msgs after %s" % [app.msgs])
	app.battle.replay_again()
	for i in 40: await process_frame
	await _snap("again")
	app.battle.skip_now()
	await _shots("card2")
	app._on_next()
	for i in 90: await process_frame
	await _snap("next")
	print("DONE")
	quit()
