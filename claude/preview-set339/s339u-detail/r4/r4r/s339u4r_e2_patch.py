import sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src, encoding='utf-8').read()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    if c != n:
        sys.exit("count %d != %d for: %s" % (c, n, old[:80]))
    s = s.replace(old, new)

# 1) state + helpers next to tribes_open
rep("var tribes_open := false # set 339f",
"""# r4r E2 SAMPLE (owner A1 B1 C1, 9 Dec): the args each part was last drawn with — render() skips the tribe row, the odds
# row and the stage-unit rebuild when they are the same (tap twitch). redraw_all() clears them (= the old always-redraw).
var _e2_keys := {}

func _e2_same(part: String, key: Array) -> bool:
	var old: Variant = _e2_keys.get(part)
	if old is Array and old == key:
		return true
	_e2_keys[part] = key.duplicate(true)
	return false

func redraw_all() -> void:
	_e2_keys = {}
	render()

var tribes_open := false # set 339f""")

# 2) tribe row: skip when counts / steps / order / open / language / highlight are the same
rep("""func _fill_tribe_row(counts: Dictionary, steps: Dictionary, have: Array) -> void:
	for ch in tribe_chips.get_children():""",
"""func _fill_tribe_row(counts: Dictionary, steps: Dictionary, have: Array) -> void:
	if _e2_same("tribe", [counts, steps, have, tribes_open, str(TH.lang), str(hi_tribe), tribe_btn.is_inside_tree()]): # r4r E2
		return
	for ch in tribe_chips.get_children():""")

# 3) odds row: skip when the shop level and language are the same
rep("""func _fill_odds(lv: float) -> void: # set 323 (sample r36h E1 + set 307): "Lv.n | ◆% ◆% …" every rarity, 0 % too
	odds_lv.text = "Lv.%d" % int(lv)""",
"""func _fill_odds(lv: float) -> void: # set 323 (sample r36h E1 + set 307): "Lv.n | ◆% ◆% …" every rarity, 0 % too
	if _e2_same("odds", [lv, str(TH.lang)]): # r4r E2
		return
	odds_lv.text = "Lv.%d" % int(lv)""")

# 4) stage units: keep sprites + chips when the same units stand on the same spots (white line + tribe dim still every time)
rep("""	st.set_units("prep", list)
	for it in list: # r4m B1""",
"""	# r4r E2 (owner A1 B1): same units (spot, creature, level, uid) on the same stage, its sprites still there → keep them
	# and their stat chips (no rebuild); a summon / merge light running on a kept sprite plays to its end (B1)
	var sig := [st.get_instance_id(), st.arena_loaded, chip_test, long_test]
	for it in list:
		sig.append([str(it["id"]), int(it["row"]), int(it["lane"]), str(it["c"].get("id")), int(it["level"]), float(it["uid"])])
	var keep := _e2_same("stage", sig) and _stage_intact(st, list)
	if not keep:
		st.set_units("prep", list)
	for it in list: # r4m B1""")
rep("""	_board_uids = now
	_unit_chips(list)""",
"""	_board_uids = now
	if not keep:
		_unit_chips(list)""")
rep("""# s342s SAMPLE (owner B2): a bench unit whose level went up (merge onto it) → merge light on its card
func _bench_merge_fx(""",
"""# r4r E2: the stage still holds exactly these prep units with live sprites (else rebuild)
func _stage_intact(st: Node3D, list: Array) -> bool:
	if st.count("prep") != list.size():
		return false
	for it in list:
		var v: Variant = st.unit("prep", it["id"])
		if not (v is Dictionary) or not is_instance_valid(v.get("spr")):
			return false
	if unit_chips != null and unit_chips.get_child_count() < list.size():
		return false
	return true

# s342s SAMPLE (owner B2): a bench unit whose level went up (merge onto it) → merge light on its card
func _bench_merge_fx(""")
open(dst, 'w', encoding='utf-8', newline='\n').write(s)
print("ok")
