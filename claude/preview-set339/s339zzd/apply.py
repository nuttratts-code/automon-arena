# set 339zzd: bench 5 -> 6 in the sample game (owner E1; F2 = a run saved with 5 slots is dropped, no converter).
# Runs ON TOP of ../s339zzc/apply.py. python -I apply.py <game root> test|fix
# test = the new test (must FAIL here) · fix = the value + the script default. Undo = *.bak-s339zzd beside each changed file.
# Not changed on purpose: game.json "hash" (made by src/tools/exportdata.mjs at the port) · prep_layout.tscn placeholder text
# "0/5" (overwritten at run time; the scene may be open in the owner's editor).
import shutil, sys
from pathlib import Path
G, STEP = Path(sys.argv[1]), sys.argv[2]
TAG = ".bak-s339zzd"


def rd(p):
    return p.read_bytes().decode("utf8")


def wr(p, s):
    b = p.with_name(p.name + TAG)
    if not b.exists():
        shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))


def one(s, a, b, what):  # keeps the file's own line ends
    nl = "\r\n" if "\r\n" in s else "\n"
    a, b = a.replace("\n", nl), b.replace("\n", nl)
    assert s.count(a) == 1, (what, s.count(a))
    return s.replace(a, b)


TEST = '''# set 339zzd (owner E1 + F2): the bench has 6 slots — the 6th card is a real slot, a 7th buy is refused, and a run saved
# with 5 slots is not loaded (its data hash is another one; even with the right hash the bench length stops it)
func test_bench_six() -> String:
	_cleanup()
	var app := _app_tmp()
	app.start_new_run(4242)
	var bad := _bench_six_bad(app)
	app.queue_free()
	_cleanup()
	return bad if bad != "" else "ok"

func _bench_six_bad(app: Control) -> String:
	var P: Dictionary = app.P
	if int(R.RULES()["shop"]["bench"]) != 6 or P["bench"].size() != 6 or app.B["bench"].size() != 6:
		return "bench = %s slots, the run has %d, the bot %d (want 6)" % [R.RULES()["shop"]["bench"], P["bench"].size(), app.B["bench"].size()]
	if not app.prep.cells.has("n_5") or app.prep.cells.has("n_6"):
		return "the prep screen has not exactly 6 bench cells"
	for i in 5:
		P["bench"][i] = {"uid": 901.0 + i, "id": ["WN-2", "WN-7", "PT-1", "SF-6", "HL-1"][i], "level": 1.0, "paid": 3.0, "perm": {}}
	P["gold"] = 99.0
	P["uid"] = 990.0
	app.prep.render()
	if not app.prep._bench_can_drop(Vector2.ZERO, {"ref": {"at": "shop", "i": 0.0}}):
		return "5 cards on the bench: the 6th slot takes no drop"
	var id := str(P["shop"][0]["id"])
	app.do_buy(0, null)
	if P["bench"][5] == null or str(P["bench"][5]["id"]) != id:
		return "the 6th buy did not land in slot 6"
	var h: Control = app.prep.bench_hand
	h._process(0.0)
	var l: Array = h.cards()
	if l.size() != 6 or (h.get_node("BenchCount") as Label).text != TH.ui_text("g_bench_n").format({"n": 6, "m": 6}):
		return "hand shows %d cards, count %s (want 6 and 6/6)" % [l.size(), (h.get_node("BenchCount") as Label).text]
	if app.prep._bench_can_drop(Vector2.ZERO, {"ref": {"at": "shop", "i": 1.0}}):
		return "a full bench still takes a drop"
	var g: float = P["gold"]
	var r: Variant = app.do_buy(1, null)
	if (r is Dictionary and R.js_seq(r.get("ok"), true)) or P["gold"] != g or P["shop"][1]["id"] == null:
		return "a 7th unit was bought with a full bench"
	# the save: 6 slots read back, 5 slots refused both ways
	var six := SV.make_save(P, app.B, app.stats, app.started_at, app.data_hash)
	var a := SV.read_save(six, app.cm, R.RULES(), app.data_hash)
	if a["status"] != "ok":
		return "a 6-slot save does not read back: %s" % [a]
	var P5: Dictionary = P.duplicate(true)
	var B5: Dictionary = app.B.duplicate(true)
	P5["bench"].resize(5)
	B5["bench"].resize(5)
	var same := SV.read_save(SV.make_save(P5, B5, app.stats, app.started_at, app.data_hash), app.cm, R.RULES(), app.data_hash)
	if same["status"] != "bad":
		return "a 5-slot bench passes as a 6-slot save (%s)" % same["status"]
	var r5: Dictionary = R.RULES().duplicate(true)
	r5["shop"]["bench"] = 5.0
	var chars: Array = R.game()["derived"]["characters"]
	if SV.data_hash(chars, r5) == SV.data_hash(chars, R.RULES()):
		return "the data hash does not see the bench size"
	return ""

'''

t = G / "tests/test_ui.gd"
if STEP == "test":
    s = rd(t)
    s = one(s, "# set 339zzc (owner B2 C1 D1): ★★★ = the form-3 picture on the bench card,", TEST + "# set 339zzc (owner B2 C1 D1): ★★★ = the form-3 picture on the bench card,", "test spot")
    s = one(s, "p2.cells.size() != 6 + 5 + 5 + 1: # board + shop + bench", "p2.cells.size() != 6 + 5 + int(R.RULES()[\"shop\"][\"bench\"]) + 1: # board + shop + bench", "cells count")
    wr(t, s)
elif STEP == "fix":
    p = G / "data/game.json"
    wr(p, one(rd(p), '"rerollCost":1,"bench":5,"hearts":5', '"rerollCost":1,"bench":6,"hearts":5', "shop.bench"))
    p = G / "scripts/ui/bench_hand.gd"
    wr(p, one(rd(p), "@export var max_slots := 5        # game rule shop.bench (prep.gd sets it; 6 = ค่าเสนอ, needs balance-import)",
              "@export var max_slots := 6        # game rule shop.bench (prep.gd sets it; 6 since set 339zzd)", "max_slots"))
else:
    sys.exit("step?")
print(STEP, "done:", G)
