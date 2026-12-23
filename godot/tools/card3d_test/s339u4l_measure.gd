# s339u-detail r4k step 6 MEASURE ONLY (9 Dec): what stays put when the bench is empty / 1 card / full.
# Reads rects; changes no game file. Args: <out dir> <tag> measure
extends "res://tools/card3d_test/s339u3_panel.gd"

func _m(n: String) -> void:
	var p: Control = app.prep
	var bh: Control = p.bench_hand
	var s := "S339U4L %s bench_n=%d" % [n, bh.cards().size()]
	for nm in ["BenchDrop", "BenchCount"]:
		var c := bh.get_node_or_null(nm) as Control
		s += " %s=%s vis=%s" % [nm, str(_r(c)) if c else "none", str(c.is_visible_in_tree()) if c else "-"]
	s += " hand=%s" % str(_r(bh))
	var bt := 1e9
	for k in p.cells:
		var cell: Control = p.cells[k]
		if cell.is_visible_in_tree() and cell.ref["at"] == "bench": bt = minf(bt, cell.get_global_rect().position.y)
	s += " vis_bench_top=%s fight=%s shopplate=%s" % [str(bt), str(_r(p.btn_fight)), str(_drawn(p.find_child("ShopPlate", true, false)))]
	print(s)

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	for i in app.P["bench"].size(): app.P["bench"][i] = null
	app.prep.render(); await create_timer(0.6).timeout; _m("0")
	app.P["gold"] = 99; app.do_buy(0, null); app.prep.render(); await create_timer(0.6).timeout; _m("1")
	await _fill_all(); _m("full")
