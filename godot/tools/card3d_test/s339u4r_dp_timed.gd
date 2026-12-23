# s339u-detail r4r PROBE (read-only): detail_panel.gd with every helper timed (inclusive µs + calls). Used by s339u4r_panel_split.gd.
extends "res://scripts/ui/detail_panel.gd"

var tm := {} # name → [calls, µs]
var t_build := 0
var sync_us := -1

func _acc(n: String, t0: int) -> void:
	var a: Array = tm.get(n, [0, 0])
	tm[n] = [a[0] + 1, a[1] + Time.get_ticks_usec() - t0]

func _plate(kind: String, on := false):
	var t0 := Time.get_ticks_usec()
	var r = super._plate(kind, on)
	_acc("_plate", t0)
	return r

func _lb(t: String, fs: int, col: Color, bold := false):
	var t0 := Time.get_ticks_usec()
	var r = super._lb(t, fs, col, bold)
	_acc("_lb", t0)
	return r

func _tw(t: String, fs: int, bold := true):
	var t0 := Time.get_ticks_usec()
	var r = super._tw(t, fs, bold)
	_acc("_tw", t0)
	return r

func _lh(fs: int):
	var t0 := Time.get_ticks_usec()
	var r = super._lh(fs)
	_acc("_lh", t0)
	return r

func _cell_w():
	var t0 := Time.get_ticks_usec()
	var r = super._cell_w()
	_acc("_cell_w", t0)
	return r

func _panel_rect():
	var t0 := Time.get_ticks_usec()
	var r = super._panel_rect()
	_acc("_panel_rect", t0)
	return r

func _badge():
	var t0 := Time.get_ticks_usec()
	var r = super._badge()
	_acc("_badge", t0)
	return r

func _badge_piece(c: Dictionary) -> void:
	var t0 := Time.get_ticks_usec()
	super._badge_piece(c)
	_acc("_badge_piece", t0)

func _card_size() -> void:
	var t0 := Time.get_ticks_usec()
	super._card_size()
	_acc("_card_size", t0)

func _hud_off(pr: Rect2) -> void:
	var t0 := Time.get_ticks_usec()
	super._hud_off(pr)
	_acc("_hud_off", t0)

func _hud_back() -> void:
	var t0 := Time.get_ticks_usec()
	super._hud_back()
	_acc("_hud_back", t0)

func _tex(t: Texture2D, x: float, y: float, w_ui: float, fade := 1.0, snap := true, filt := CanvasItem.TEXTURE_FILTER_NEAREST):
	var t0 := Time.get_ticks_usec()
	var r = super._tex(t, x, y, w_ui, fade, snap, filt)
	_acc("_tex", t0)
	return r

func _val(v: Array, x: float, y: float, fs: int) -> void:
	var t0 := Time.get_ticks_usec()
	super._val(v, x, y, fs)
	_acc("_val", t0)

func _star_tex(on: bool):
	var t0 := Time.get_ticks_usec()
	var r = super._star_tex(on)
	_acc("_star_tex", t0)
	return r

func _diamond(x: float, y: float, m: float, col: Color) -> void:
	var t0 := Time.get_ticks_usec()
	super._diamond(x, y, m, col)
	_acc("_diamond", t0)

func _card_i(c: Dictionary, vals: Dictionary, cd_txt: String, ctx: Dictionary, vl: int):
	var t0 := Time.get_ticks_usec()
	var r = super._card_i(c, vals, cd_txt, ctx, vl)
	_acc("_card_i", t0)
	return r

func _cd_chip(cd: Control, vals: Dictionary, cd_txt: String) -> void:
	var t0 := Time.get_ticks_usec()
	super._cd_chip(cd, vals, cd_txt)
	_acc("_cd_chip", t0)

func _stats(ctx: Dictionary, vl: int):
	var t0 := Time.get_ticks_usec()
	var r = super._stats(ctx, vl)
	_acc("_stats", t0)
	return r

func _skill_node(c: Dictionary, vl: int):
	var t0 := Time.get_ticks_usec()
	var r = super._skill_node(c, vl)
	_acc("_skill_node", t0)
	return r

func _tab_stars(hold3: Control) -> void:
	var t0 := Time.get_ticks_usec()
	super._tab_stars(hold3)
	_acc("_tab_stars", t0)

func _stat_box(st: Dictionary, x: float, y: float, cw: float, rh: float):
	var t0 := Time.get_ticks_usec()
	var r = super._stat_box(st, x, y, cw, rh)
	_acc("_stat_box", t0)
	return r

func _divider(x0: float, gap: float, y: float, col: Color) -> void:
	var t0 := Time.get_ticks_usec()
	super._divider(x0, gap, y, col)
	_acc("_divider", t0)

func _hg():
	var t0 := Time.get_ticks_usec()
	var r = super._hg()
	_acc("_hg", t0)
	return r

func _skill_bb(txt: String):
	var t0 := Time.get_ticks_usec()
	var r = super._skill_bb(txt)
	_acc("_skill_bb", t0)
	return r

func _build(ctx: Dictionary, vl: int, my: int) -> void:
	t_build = Time.get_ticks_usec()
	sync_us = -1
	await super._build(ctx, vl, my)

func _fit(rt: RichTextLabel, my: int) -> bool:
	if sync_us < 0: sync_us = Time.get_ticks_usec() - t_build # _build ran without a frame break up to here
	return await super._fit(rt, my)
