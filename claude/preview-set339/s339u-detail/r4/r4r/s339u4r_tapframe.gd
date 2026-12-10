# s339u-detail r4r PROBE (read-only): the tap frame after E1, split by engine stage — tapped() · rest of the process step
# (other nodes' _process + deferred calls, until frame_pre_draw) · drawing (pre → post draw) · wait to the next frame.
# Plus the 2 deferred calls tapped() leaves (_place_card, _snap_pos) timed alone. Args: <out dir> <tag> tapframe
extends "res://tools/card3d_test/s339u4k_check.gd"

var _tp := 0
var _tq := 0
func _pre() -> void: _tp = Time.get_ticks_usec()
func _post() -> void: _tq = Time.get_ticks_usec()

func _fr(label: String, f: Callable) -> void:
	var a := Time.get_ticks_usec()
	f.call()
	var b := Time.get_ticks_usec()
	await process_frame
	var c := Time.get_ticks_usec()
	print("S339U4R_TF %s call=%.1f process_rest=%.1f draw=%.1f to_next=%.1f total=%.1f" % [label, (b - a) / 1000.0, (_tp - b) / 1000.0, (_tq - _tp) / 1000.0, (c - _tq) / 1000.0, (c - a) / 1000.0])

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var p: Control = app.prep
	p.card.visible = false
	p.sel = null
	p.render()
	await create_timer(1.0).timeout
	RenderingServer.frame_pre_draw.connect(_pre)
	RenderingServer.frame_post_draw.connect(_post)
	for rep in 3:
		await _fr("idle", func(): pass)
		for ref in [{"at": "shop", "i": 2}, {"at": "board", "row": 1, "lane": 0}, {"at": "bench", "i": 0}]:
			await _fr("tap " + str(ref), func(): p.tapped(ref, _cell(ref)))
			for i in 3:
				await _fr("  +%d" % (i + 1), func(): pass)
			await create_timer(0.4).timeout
	# the deferred calls alone
	for ref in [{"at": "shop", "i": 2}, {"at": "board", "row": 1, "lane": 0}]:
		var a := Time.get_ticks_usec()
		p._place_card(_cell(ref), ref["at"] == "shop")
		var b := Time.get_ticks_usec()
		p._snap_pos()
		var c := Time.get_ticks_usec()
		print("S339U4R_TF deferred %s _place_card=%.1f _snap_pos=%.1f" % [str(ref), (b - a) / 1000.0, (c - b) / 1000.0])
