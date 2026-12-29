# s339u-detail r4r PROBE (read-only, owner C1): prep.render() split — the same calls render() makes, timed one by one
# (nothing picked, so no panel). Args: <out dir> <tag> rsplit
extends "res://tools/card3d_test/s339u4k_check.gd"

const TM := preload("res://scripts/team.gd")
const SH := preload("res://scripts/shop.gd")

var tm := {}
func _t(n: String, f: Callable) -> void:
	var a := Time.get_ticks_usec()
	f.call()
	tm[n] = tm.get(n, 0.0) + (Time.get_ticks_usec() - a) / 1000.0

func _mock() -> void:
	ctl.force_at = Vector2(-1, -1)
	await _fill_all()
	var p: Control = app.prep
	p.card.visible = false
	p.sel = null
	p.render()
	await create_timer(1.0).timeout
	for rep in 4:
		var a := Time.get_ticks_usec()
		p.render()
		var whole := (Time.get_ticks_usec() - a) / 1000.0
		await create_timer(0.3).timeout
		tm = {}
		var st: Dictionary = p.P()
		_t("head(merge_fly,hud,gold,texts)", func():
			p._merge_fly_start(st)
			p._gold_show(st))
		var counts := {}
		_t("tribe_row", func():
			var entries: Array = SH.team_entries(st)
			counts = TM.count_tribes(entries, app.cm)
			var steps: Variant = TM.tribe_steps(counts)
			var have := counts.keys().filter(func(t): return float(counts[t]) > 0.0)
			p._fill_tribe_row(counts, steps, have))
		_t("lock_look", func(): p._lock_look())
		_t("fill_odds", func(): p._fill_odds(SH.shop_lv_of(st)))
		_t("sync_shop", func(): p._sync_shop(st["shop"].size()))
		_t("fill_shop x5", func():
			for i in st["shop"].size(): p._fill_shop(p.cells["s_%d" % i], i))
		_t("deal_swing", func(): p._deal_swing(st))
		_t("fit_card", func():
			for c in p.shop_row.get_children(): p._fit_card(c))
		_t("fill_unit board x6 + xslot", func():
			for row in 3:
				for lane in 2:
					p._fill_unit(p.cells["b_%d_%d" % [row, lane]], {"at": "board", "row": float(row), "lane": float(lane)})
			p._fill_unit(p.cells["x"], {"at": "xslot"}))
		_t("stage_units", func(): p._stage_units())
		_t("fill_unit bench", func():
			for i in st["bench"].size(): p._fill_unit(p.cells["n_%d" % i], {"at": "bench", "i": float(i)}))
		_t("bench_merge_fx", func(): p._bench_merge_fx(st))
		var ks: Array = tm.keys()
		ks.sort_custom(func(x, y): return tm[x] > tm[y])
		var s := ""
		var sum := 0.0
		for k in ks:
			s += " %s=%.1f" % [k, tm[k]]
			sum += tm[k]
		print("S339U4R_RS rep%d render()=%.1f · parts sum=%.1f |%s" % [rep, whole, sum, s])
		await create_timer(0.3).timeout
