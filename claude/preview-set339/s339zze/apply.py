# set 339zze: dropping onto a bench that still has a free slot = the card is ADDED (owner A1 B1 C1, 23 Dec) — sample game only.
# Runs ON TOP of ../s339zzd/apply.py. python -I apply.py <game root> test|fix
# test = the new test (must FAIL here) · fix = prep.gd, slot_cell.gd, bench_hand.gd + the new bench_light.gd.
# Undo = *.bak-s339zze beside each changed file, delete scripts/ui/bench_light.gd.
import shutil, sys
from pathlib import Path
G, STEP = Path(sys.argv[1]), sys.argv[2]
HERE = Path(__file__).parent
TAG = ".bak-s339zze"


def rd(p):
    return p.read_bytes().decode("utf8")


def wr(p, s):
    b = p.with_name(p.name + TAG)
    if p.exists() and not b.exists():
        shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))


def one(s, a, b, what):  # keeps the file's own line ends
    nl = "\r\n" if "\r\n" in s else "\n"
    a, b = a.replace("\n", nl), b.replace("\n", nl)
    assert s.count(a) == 1, (what, s.count(a))
    return s.replace(a, b)


TEST = (HERE / "test_bench_add.gd.txt").read_bytes().decode("utf8").replace("\r\n", "\n")

if STEP == "test":
    p = G / "tests/test_ui.gd"
    s = rd(p)
    a = "# set 339zzd (owner E1 + F2): the bench has 6 slots"
    wr(p, one(s, a, TEST.rstrip("\n") + "\n\n" + a, "test"))

if STEP == "fix":
    p = G / "scripts/ui/prep.gd"
    s = rd(p)
    s = one(s, """	if _drag_sell and to["at"] != "shop": # s342w: red = it will be sold, no move/swap under the pointer
		return false
""", """	if _drag_sell and to["at"] != "shop": # s342w: red = it will be sold, no move/swap under the pointer
		return false
	if bench_add(from, to): # set 339zze (owner A1)
		return true
""", "can_drop")
    s = one(s, """	if from["at"] == to["at"] and _key(from) == _key(to):
		return
	if from["at"] == "shop":
		if to["at"] == "shop":
""", """	if from["at"] == to["at"] and _key(from) == _key(to):
		return
	if bench_add(from, to): # set 339zze (owner A1): the card under the pointer stays, the held one takes the free slot
		to = {"at": "bench", "i": float(_free_bench())}
	if from["at"] == "shop":
		if to["at"] == "shop":
""", "drop_on")
    s = one(s, """func _bench_can_drop(_at: Vector2, data: Variant) -> bool:
""", """# set 339zze (owner A1 + B1, 23 Dec): with 5 cards only 7 % of the bench width was not a card, so a drop swapped or merged
# instead of adding. While a slot is free, a drop from the board / shop / overflow slot onto ANY bench card = add (free slot).
# Only a card it can merge with right now keeps its own drop. Swap = drag the bench card up onto the board unit, or a full bench.
func bench_add(from: Dictionary, to: Dictionary) -> bool:
	if to["at"] != "bench" or from["at"] == "bench" or _drag_sell or _free_bench() < 0 or unit_at(to) == null:
		return false
	var u: Variant = unit_at(from)
	if u == null and from["at"] != "shop":
		return false
	var mt: Array = shop_merge_targets(shop_id(from)) if from["at"] == "shop" else merge_targets(u)
	return not mt.any(func(r: Dictionary) -> bool: return _key(r) == _key(to))

# set 339zze (owner C1): would letting go right now add the held card? → bench_hand.gd lights the whole bench
func bench_adds_now() -> bool:
	if not (_drag_from is Dictionary) or not bench_drop.get_global_rect().has_point(_drag_at):
		return false
	var p := _drag_at
	var hit: Control = null
	for c in bench_hand.cards(): # later cards draw on top, the hovered one (z 1) above all
		if c.get_global_rect().has_point(p) and (hit == null or c.z_index >= hit.z_index):
			hit = c
	return bench_add(_drag_from, hit.ref) if hit != null else _bench_can_drop(p, {"ref": _drag_from})

func _bench_can_drop(_at: Vector2, data: Variant) -> bool:
""", "bench_add")
    s = one(s, """		bench_hand.add_child(bench_drop)
		bench_hand.move_child(bench_drop, 0)
""", """		bench_hand.add_child(bench_drop)
		bench_hand.move_child(bench_drop, 0)
		var bl: ColorRect = load("res://scripts/ui/bench_light.gd").new() # set 339zze C1: behind the cards
		bl.tint(TH.c("ok"))
		bench_hand.add_child(bl)
		bench_hand.move_child(bl, 0)
		bench_hand.set("adds_now", bench_adds_now)
""", "light")
    s = one(s, """func _drag_fly_rect() -> Rect2:
""", """func _drag_fly_rect() -> Rect2:
	if not is_inside_tree(): # set 339zze: a drop in a test runs outside a live tree (no viewport), as in set 398
		return Rect2()
""", "fly rect")
    s = one(s, """func drag_started(ref: Dictionary) -> void:
	_drag_from = ref
""", """func drag_started(ref: Dictionary) -> void:
	_drag_from = ref
	_drag_at = Vector2(-1e6, -1e6)
""", "drag_at start")
    s = one(s, """var _drag_from: Variant = null
""", """var _drag_from: Variant = null
var _drag_at := Vector2(-1e6, -1e6) # set 339zze: the pointer while something is held, from the input events (mouse or finger)
""", "drag_at var")
    s = one(s, """	if _drag_from != null and e is InputEventMouseMotion:
""", """	if _drag_from != null and e is InputEventMouseMotion:
		_drag_at = e.position
""", "drag_at move")
    wr(p, s)

    p = G / "scripts/ui/slot_cell.gd"
    s = rd(p)
    s = one(s, """	if ok != drop_ok:
		drop_ok = ok
""", """	var ring: bool = ok and not prep.bench_add(data["ref"], ref) # set 339zze C1: "add" lights the whole bench, not this one card
	if ring != drop_ok:
		drop_ok = ring
""", "ring")
    wr(p, s)

    p = G / "scripts/ui/bench_hand.gd"
    s = rd(p)
    s = one(s, """var _top_keep := -1 # s339u4r5""", """var adds_now := Callable() # set 339zze C1: prep.bench_adds_now — would letting go right now add the held card?
var _top_keep := -1 # s339u4r5""", "var")
    s = one(s, """func _process(_d: float) -> void:
""", """func _process(dt: float) -> void:
""", "dt")
    s = one(s, """			drop.size = dr.size
""", """			drop.size = dr.size
		var light := get_node_or_null("BenchLight") as Control
		if light:
			light.call("aim", Rect2(hcx - room / 2.0, base, room, ch), _adds_now(), dt) # same room left and right of the cards
""", "aim")
    s = one(s, """func _menu_open() -> bool:""", """func _adds_now() -> bool: # set 339zze C1
	return not Engine.is_editor_hint() and is_inside_tree() and get_viewport().gui_is_dragging() and adds_now.is_valid() and bool(adds_now.call())


func _menu_open() -> bool:""", "adds_now")
    wr(p, s)
    (G / "scripts/ui/bench_light.gd").write_bytes((HERE / "bench_light.gd.txt").read_bytes())
print("OK", STEP, G)
