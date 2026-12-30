extends "D:/GitHub/automon-arena/claude/preview-set416/p/p_end.gd"
# set 416c, the proof: the same first match with the plates of the card worked out BEFORE the end (nothing else changed),
# then the card alone with other contents (no fight): which contents need new plates, and what does that cost.
# args: <out> <round> <i>
const TH := preload("res://scripts/ui/theme.gd")
const KEYS := ["m338_info_fill,m338_info_border|2736|1080|46|0.222222", "m338_lock_fill,s339zzg_lock_silver|226|140|40|0.222222", "m338_lock_fill,s339zzg_lock_silver|447|140|40|0.222222",
	"m338_lock_fill,s339zzg_lock_silver|514|140|40|0.222222", "m338_lock_fill,m338_lock_border|338|198|40|0.222222", "m338_lock_fill,m338_lock_border|558|198|40|0.222222", "fight_btn|675|221|104|0.198571428571",
	"m338_lock_fill,s339zzg_lock_silver|230|140|40|0.222222", "m338_lock_fill,s339zzg_lock_silver|450|140|40|0.222222", "m338_lock_fill,s339zzg_lock_silver|518|140|40|0.222222"]
func _card(n: String, d: Dictionary) -> void:
	app.battle.result_box.visible = false
	for i in 20: await process_frame
	var had: Array = PBK._cache.keys()
	var out := []
	app.battle.show_result(d)
	for i in 6:
		var a := Time.get_ticks_usec()
		await process_frame
		var new := PBK._cache.keys().filter(func(k): return not had.has(k))
		had.append_array(new)
		out.append("%.0f ms%s" % [(Time.get_ticks_usec() - a) / 1000.0, "" if new.is_empty() else " (new: %s)" % ", ".join(PackedStringArray(new.map(func(k): var q: PackedStringArray = k.split("|"); return q[0].get_slice(",", 1 if "," in q[0] else 0) + " " + q[1] + "x" + q[2])))])
	print("INFO card %s: %s" % [n, " · ".join(PackedStringArray(out))])
func _initialize() -> void:
	await _boot("")
	app.zoom_s = 0.6
	for k in KEYS:
		var q: PackedStringArray = k.split("|")
		PBK.tex(Array(q[0].split(",")), int(q[1]) / PBK.D, int(q[2]) / PBK.D, int(q[3]), float(q[4]))
	print("INFO worked out before: %d plates" % PBK._cache.size())
	_team_of(int(A[1]), int(A[2]))
	await _one("first match, plates ready")
	var ch := {"hearts": "4", "wins": "10/10", "gold": "+1"}
	var base := {"title": "ชนะ", "win": 0, "sub": "รอบ 5", "chips": ch, "msgs": [], "next_text": TH.ui_text("n_prep")}
	for v in [["no message", {}], ["same again", {}], ["other numbers", {"chips": {"hearts": "3", "wins": "9/10", "gold": "+2"}}], ["1 message", {"msgs": ["ได้ทองจากอาหาร +2"]}], ["3 messages", {"msgs": ["ก", "ข", "ค"]}],
		["6 messages", {"msgs": ["ก", "ข", "ค", "ง", "จ", "ฉ"]}], ["6 messages again", {"msgs": ["ก", "ข", "ค", "ง", "จ", "ฉ"]}], ["last round", {"next_text": TH.ui_text("n_end")}], ["replay", {"chips": null, "next_text": TH.ui_text("n_back")}]]:
		var d := base.duplicate(true)
		d.merge(v[1], true)
		await _card(v[0], d)
	print("DONE")
	quit()
