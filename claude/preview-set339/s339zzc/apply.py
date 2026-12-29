# set 339zzc: ★★★ = form-3 card picture (panel, bench, drag) + dark shape until this player has unlocked it (owner B2 C1 D1).
# Runs ON TOP of ../s339zza/apply.py, after make_pics.py + a headless --import. python -I apply.py <game root> test|fix
# test = the new tests + every test / shot script gets its own forms_file (must FAIL here) · fix = the game scripts.
# Undo = *.bak-s339zzc beside each changed game script / test file (tool scripts: only the word "forms_file" added to a list).
import shutil, sys
from pathlib import Path
G, STEP = Path(sys.argv[1]), sys.argv[2]
TAG = ".bak-s339zzc"

def rd(p): return p.read_bytes().decode("utf8")
def wr(p, s):
    b = p.with_name(p.name + TAG)
    if not b.exists(): shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))
def one(s, a, b, what, n=1):  # keeps the file's own line ends
    nl = "\r\n" if "\r\n" in s else "\n"
    a, b = a.replace("\n", nl), b.replace("\n", nl)
    assert s.count(a) == n, (what, s.count(a))
    return s.replace(a, b)

if STEP == "test":
    # --- every script that already keeps away from the owner's user:// files: the unlock list too ---
    k = 0
    for p in sorted(G.glob("tools/**/*.gd")) + sorted(G.glob("*.gd")):
        s = rd(p)
        t = s.replace('"runcodes_file", "prefs_file"]', '"runcodes_file", "prefs_file", "forms_file"]')
        t = t.replace('app.runcodes_file = "user://preview-runcodes.json"', 'app.runcodes_file = "user://preview-runcodes.json"; app.set("forms_file", "user://preview-forms.json")')
        if t != s and '"forms_file"]' not in s:
            p.write_bytes(t.encode("utf8")); k += 1
    print("tool scripts:", k)
    p = G / "tests/shots.gd"; s = rd(p)
    s = one(s, '	app.runcodes_file = "user://shots-runcodes.json"\n', '	app.runcodes_file = "user://shots-runcodes.json"\n	app.set("forms_file", "user://shots-forms.json") # set 339zzc\n', "shots")
    s = one(s, '"shots-runcodes.json"', '"shots-runcodes.json", "shots-forms.json"', "shots cleanup")
    wr(p, s)
    p = G / "tests/test_ui.gd"; s = rd(p)
    assert "test_form3_cards" not in s, "already in"
    s = one(s, """	(_opts["root"] as Window).add_child(app)
	app.build()
	return app
""", """	app.set("forms_file", "user://test-forms.json") # set 339zzc: never the owner's own unlock list
	(_opts["root"] as Window).add_child(app)
	app.build()
	return app
""", "_app")
    s = one(s, '"test-runcodes.json", "test-prefs.json"]', '"test-runcodes.json", "test-prefs.json", "test-forms.json"]', "_cleanup")
    s = one(s, "# set 342 (owner A1 C1): hub card tab placement", """# set 339zzc (owner B2 C1 D1): ★★★ = the form-3 picture on the bench card, in the hand and in the detail panel; a form 3 this
# player never had = its dark shape (panel only); a shop card stays form 1, also with the gold word UPGRADE (up_lv 3, no stars)
func _pic_name(card: Node) -> String:
	var t: Texture2D = (card.get_node("Card/ClipMask/Pic") as PicBox).texture
	return t.resource_path.get_file() if t != null else "none"

func test_form3_cards() -> String:
	for c in R.game()["derived"]["characters"]: # every creature of the game has both pictures, the shape 1 px bigger on each side
		var id := str(c["id"])
		var a := load("res://data/units/%s_f3.png" % id) as Texture2D if ResourceLoader.exists("res://data/units/%s_f3.png" % id) else null
		var b := load("res://data/units/%s_f3_sil.png" % id) as Texture2D if ResourceLoader.exists("res://data/units/%s_f3_sil.png" % id) else null
		if a == null or b == null or b.get_size() != a.get_size() + Vector2(2, 2):
			return "%s: form-3 picture or its dark shape missing / wrong size" % id
	_cleanup()
	var app := _app_tmp()
	app.start_new_run(4242)
	var bad := _form3_bad(app)
	app.queue_free()
	_cleanup()
	return bad if bad != "" else "ok"

func _form3_bad(app: Control) -> String:
	var P: Dictionary = app.P
	P["bench"][0] = {"uid": 901.0, "id": "WN-2", "level": 2.0, "paid": 9.0, "perm": {}}
	P["bench"][1] = {"uid": 902.0, "id": "WY-8", "level": 3.0, "paid": 27.0, "perm": {}}
	app.prep.render()
	var n0 := _pic_name(app.prep.cells["n_0"].get_node("ShopCard"))
	var n1 := _pic_name(app.prep.cells["n_1"].get_node("ShopCard"))
	if n0 != "WN-2.png" or n1 != "WY-8_f3.png":
		return "bench ★★ + ★★★ show %s + %s, want WN-2.png + WY-8_f3.png" % [n0, n1]
	var pb := app.prep.cells["n_1"].get_node("ShopCard/Card/ClipMask/Pic") as PicBox
	if pb.place != Vector3(4, 0, 1) or not pb.flip_h: # hub: card_f3 + units_f3 mirror of WY-8 (its form 1 has neither)
		return "bench ★★★: the hub placement + facing of form 3 are not used (%s, flip %s)" % [pb.place, pb.flip_h]
	var dc: Control = load("res://scripts/ui/drag_card.gd").new()
	dc.set("_lvl", 3)
	dc._build_mon("WY-8")
	var dn: String = (dc.pic_tex() as Texture2D).resource_path.get_file()
	dc.free()
	if dn != "WY-8_f3.png":
		return "a ★★★ in the hand shows %s, want WY-8_f3.png" % dn
	# the unlock list: from zero, own ★★★ only, kept in the file, a broken file = empty
	if not app.has_method("f3_open"):
		return "no unlock list"
	app.set("forms_file", "user://test-forms.json")
	app.set("_forms_of", "")
	if app.f3_open("WY-8") or app.f3_open("WN-2"):
		return "the unlock list must start empty"
	var card: Control = (load("res://scenes/shop_card.tscn") as PackedScene).instantiate()
	card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	card.size = Vector2(107, 92)
	(card.get_node("Card/ClipMask/Pic") as Control).size = Vector2(91, 66) # no layout pass in this test
	var c: Dictionary = app.cm["WY-8"]
	var v: Dictionary = app.prep.card_vals(c, 3)
	card.fill(c, v, false, false, true, 3, false) # gold UPGRADE = a shop card
	var up := _pic_name(card)
	card.fill(c, v, false, false, true, 3, true)
	var f3 := _pic_name(card)
	var r3: Rect2 = (card.get_node("Card/ClipMask/Pic") as PicBox).pic_rect()
	card.fill(c, v, false, false, true, 3, true, false, false, true)
	var sil := _pic_name(card)
	var rs: Rect2 = (card.get_node("Card/ClipMask/Pic") as PicBox).pic_rect()
	var art: Vector2 = r3.size / (card.get_node("Card/ClipMask/Pic") as PicBox).texture.get_size() # not the real art px, only a bound
	card.free()
	if up != "WY-8.png" or f3 != "WY-8_f3.png" or sil != "WY-8_f3_sil.png":
		return "card pictures: UPGRADE %s · ★★★ %s · locked %s" % [up, f3, sil]
	if not rs.get_center().is_equal_approx(r3.get_center()) or rs.size.x <= r3.size.x or rs.size.x > r3.size.x + art.x * 4.0:
		return "the dark shape does not stand where the picture will: %s vs %s" % [rs, r3]
	var ctx := {"c": c, "level": 1, "shop": true}
	if not app.prep.dpanel._sil(ctx, 3) or app.prep.dpanel._sil(ctx, 2):
		return "panel, never unlocked: ★★★ = dark shape, ★★ = the picture"
	if app.prep.dpanel._sil({"c": c, "level": 1, "boss": {}}, 3):
		return "the boss card has no dark shape"
	var kb: String = app.prep.dpanel._kb(ctx, [])
	app.render() # the own ★★★ on the bench counts now
	if not app.f3_open("WY-8") or app.f3_open("WN-2") or app.prep.dpanel._sil(ctx, 3):
		return "an own ★★★ unlocks its form 3 (and only that one)"
	if app.prep.dpanel._kb(ctx, []) == kb:
		return "an open panel must redraw when the form is unlocked"
	var txt: Variant = SV.load_text("user://test-forms.json")
	if txt != "{\\"v\\":1,\\"f3\\":[\\"WY-8\\"]}":
		return "unlock file reads %s" % [txt]
	P["bench"][1] = null
	app.start_new_run(77) # another run, read back from the file
	app.set("_forms_of", "")
	if not app.f3_open("WY-8"):
		return "the unlock list must stay for the next run"
	for t in ["{broken", "[]", "{\\"f3\\":5}", "{\\"f3\\":[5,null,\\"NO-1\\",{\\"id\\":\\"WY-8\\"}]}"]:
		SV.store_text("user://test-forms.json", t)
		app.set("_forms_of", "")
		if app.f3_open("WY-8") or app.f3_open("NO-1"):
			return "a broken unlock file must read as empty: %s" % t
	return ""

# set 342 (owner A1 C1): hub card tab placement""", "tests")
    wr(p, s)

if STEP == "fix":
    p = G / "scripts/ui/pic_box.gd"; s = rd(p)
    s = one(s, """func _init() -> void:
""", """## set 339zzc: art px of extra edge around the picture (the dark shape's light edge = 1) — the fit uses the size without it, so the
## shape stands exactly where the real picture will
@export var pad := 0:
	set(v):
		pad = v
		queue_redraw()

func _init() -> void:
""", "pad")
    s = one(s, "	var ts := texture.get_size()\n", "	var ts := texture.get_size() - Vector2.ONE * float(pad * 2)\n", "fit")
    s = one(s, """		return Rect2(Vector2(ax, size.y - dw.y), dw)
	var w := dw * place.z
	return Rect2(Vector2(ax + dw.x * 0.5 + place.x - w.x * 0.5, size.y + place.y - w.y), w)
""", """		return Rect2(Vector2(ax, size.y - dw.y), dw).grow(k * float(pad))
	var w := dw * place.z
	return Rect2(Vector2(ax + dw.x * 0.5 + place.x - w.x * 0.5, size.y + place.y - w.y), w).grow(k * place.z * float(pad))
""", "rect")
    wr(p, s)

    p = G / "scripts/ui/shop_card.gd"; s = rd(p)
    s = one(s, """static var _mirror := {}
static var _card := {} # set 342: ID → Vector3(x, y, k) from the hub card tab (form 1; card_f3 waits for form-3 shop cards)
""", """const F3 := "_f3" # set 339zzc (owner C1): form 3 = ★★★ — its picture UNITS % (ID + F3), its keys in _mirror + _card
const F3_SIL := "_f3_sil" # the dark shape of a form 3 this player never had (owner B2), 1 art px bigger on every side
static var _mirror := {}
static var _card := {} # set 342: ID → Vector3(x, y, k) from the hub card tab (ID + F3 = card_f3)
""", "consts")
    s = one(s, """static func mirror_of(id: String) -> bool:
""", """# set 339zzc: the form a unit of this level shows (★ and ★★ = 1, ★★★ = 3); no form-3 picture (boss, a new creature) = form 1
static func form_of(id: String, lv: int) -> int:
	return 3 if lv >= 3 and ResourceLoader.exists(UNITS % (id + F3)) else 1

static func mirror_of(id: String, form := 1) -> bool:
""", "mirror head")
    s = one(s, """			if d.get("units") is Dictionary:
				for k in d["units"]:
					var u: Variant = d["units"][k]
					if k is String and u is Dictionary and u.get("mirror") is bool:
						_mirror[k] = u["mirror"]
			if d.get("card") is Dictionary: # HARD RULE 7: numbers only, clamped like the hub (x, y ±60 card units, k 0.2..4)
				for k in d["card"]:
					var c: Variant = d["card"][k]
					if k is String and c is Dictionary and _num(c.get("x")) and _num(c.get("y")) and _num(c.get("k")):
						_card[k] = Vector3(clampf(float(c["x"]), -60.0, 60.0), clampf(float(c["y"]), -60.0, 60.0), clampf(float(c["k"]), 0.2, 4.0))
	return bool(_mirror.get(id, _mirror.get("_default", false)))
""", """			for part in [["units", "card", ""], ["units_f3", "card_f3", F3]]:
				if d.get(part[0]) is Dictionary:
					for k in d[part[0]]:
						var u: Variant = d[part[0]][k]
						if k is String and u is Dictionary and u.get("mirror") is bool:
							_mirror[k + part[2]] = u["mirror"]
				if d.get(part[1]) is Dictionary: # HARD RULE 7: numbers only, clamped like the hub (x, y ±60 card units, k 0.2..4)
					for k in d[part[1]]:
						var c: Variant = d[part[1]][k]
						if k is String and c is Dictionary and _num(c.get("x")) and _num(c.get("y")) and _num(c.get("k")):
							_card[k + part[2]] = Vector3(clampf(float(c["x"]), -60.0, 60.0), clampf(float(c["y"]), -60.0, 60.0), clampf(float(c["k"]), 0.2, 4.0))
	return bool(_mirror.get(id + (F3 if form == 3 else ""), _mirror.get("_default", false)))
""", "read both forms")
    s = one(s, """static func card_of(id: String) -> Vector3: ## set 342: where the picture sits in this creature's own card ((0, 0, 1) = auto fit)
	mirror_of(id) # reads the file once
	return _card.get(id, Vector3(0, 0, 1))

static func unit_pic(id: String) -> Texture2D:
	var t := tex(UNITS % id)
""", """static func card_of(id: String, form := 1) -> Vector3: ## set 342: where the picture sits in this creature's own card ((0, 0, 1) = auto fit)
	mirror_of(id) # reads the file once
	return _card.get(id + (F3 if form == 3 else ""), Vector3(0, 0, 1))

static func unit_pic(id: String, form := 1, sil := false) -> Texture2D:
	var t := tex(UNITS % (id + ((F3_SIL if sil else F3) if form == 3 else "")))
""", "card_of + unit_pic")
    s = one(s, "stars := false, locked := false, pick := false) -> void:\n", "stars := false, locked := false, pick := false, sil := false) -> void:\n", "fill head")
    s = one(s, "	var key := [c, vals, cant, owned, upstar, up_lv, stars, locked, pick, str(TH.lang)]\n", "	var key := [c, vals, cant, owned, upstar, up_lv, stars, locked, pick, sil, str(TH.lang)]\n", "key")
    s = one(s, "	last_fill = [c, vals, cant, owned, upstar, up_lv, stars, locked, pick]\n", "	last_fill = [c, vals, cant, owned, upstar, up_lv, stars, locked, pick, sil]\n", "last_fill")
    s = one(s, """	pic.texture = unit_pic(str(c.get("id")))
	pic.flip_h = mirror_of(str(c.get("id")))
	pic.place = card_of(str(c.get("id"))) # set 342: hub card tab (the 3D hover card builds the same scene, so it follows)
""", """	# set 339zzc (owner C1): ★★★ = form 3. Only with stars = the unit's own level: a shop card with the gold word UPGRADE has
	# up_lv 3 too and sells a ★. sil (owner B2) = the dark shape, only the detail panel asks for it
	var cid := str(c.get("id"))
	var fm := form_of(cid, up_lv if stars else 1)
	pic.pad = 1 if sil and fm == 3 else 0
	pic.texture = unit_pic(cid, fm, sil)
	pic.flip_h = mirror_of(cid, fm)
	pic.place = card_of(cid, fm) # set 342: hub card tab (the 3D hover card builds the same scene, so it follows)
""", "fill pic")
    wr(p, s)

    p = G / "scripts/ui/card3d/card3d.gd"; s = rd(p)
    s = one(s, "stars := false, locked := false, pick := false) -> void:\n", "stars := false, locked := false, pick := false, sil := false) -> void:\n", "fill_card head")
    s = one(s, "up_lv, stars, locked, pick)", "up_lv, stars, locked, pick, sil)", "fill_card calls", 2)
    wr(p, s)

    p = G / "scripts/ui/shop_card3d.gd"; s = rd(p)
    s = one(s, "a[8] if a.size() > 8 else false)", "a[8] if a.size() > 8 else false, a[9] if a.size() > 9 else false)", "fill_from")
    wr(p, s)

    p = G / "scripts/ui/drag_card.gd"; s = rd(p)
    s = one(s, """	_pic.texture = SC.unit_pic(id)
	_pic.flip_h = SC.mirror_of(id)
""", """	var fm: int = SC.form_of(id, _lvl) # set 339zzc (owner C1): a ★★★ in the hand = form 3
	_pic.texture = SC.unit_pic(id, fm)
	_pic.flip_h = SC.mirror_of(id, fm)
""", "drag pic")
    wr(p, s)

    p = G / "scripts/ui/prep.gd"; s = rd(p)
    s = one(s, """	pic.texture = SC.unit_pic(str(u["id"]))
	pic.flip_h = SC.mirror_of(str(u["id"]))
""", """	var fm: int = SC.form_of(str(u["id"]), int(u["level"])) # set 339zzc
	pic.texture = SC.unit_pic(str(u["id"]), fm)
	pic.flip_h = SC.mirror_of(str(u["id"]), fm)
""", "socket pic")
    wr(p, s)

    p = G / "scripts/ui/detail_panel.gd"; s = rd(p)
    s = one(s, """	var kb := JSON.stringify([c["id"], ctx["level"], ctx["shop"], ctx.get("perm", {}), ctx.get("rb"), runes, ctx.get("gold", 0), get_tree().root.size])
""", """	var kb := _kb(ctx, runes) + str(get_tree().root.size)
""", "kb")
    s = one(s, """func open(ctx: Dictionary, vl: int) -> void:""", """func _kb(ctx: Dictionary, runes: Array) -> String: # set 339zzc: + unlocked or not, so a merge to ★★★ redraws an open panel
	var id := str(ctx["c"]["id"])
	return JSON.stringify([id, ctx["level"], ctx["shop"], ctx.get("perm", {}), ctx.get("rb"), runes, ctx.get("gold", 0), app.f3_open(id)])

# set 339zzc (owner B2): the ★★★ view of a creature this player never turned into form 3 = its dark shape
func _sil(ctx: Dictionary, vl: int) -> bool:
	return vl >= 3 and ctx.get("boss") == null and not app.f3_open(str(ctx["c"]["id"]))

func open(ctx: Dictionary, vl: int) -> void:""", "helpers")
    s = one(s, "fill(c, vals, cant, false, vl > 1, vl, true)", "fill(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))", "still card", 3)
    s = one(s, "fill_card(c, vals, cant, false, vl > 1, vl, true)", "fill_card(c, vals, cant, false, vl > 1, vl, true, false, false, _sil(ctx, vl))", "3D card", 3)
    wr(p, s)

    p = G / "scripts/ui/app.gd"; s = rd(p)
    s = one(s, """const RUNCODES_MAX := 60
""", """const RUNCODES_MAX := 60
# set 339zzc (owner B2 D1, 23 Dec): the creatures this player once had at ★★★ in the own team → their form 3 is known from then on
# (the detail panel shows the others as a dark shape). {"v":1,"f3":["WN-2",…]}: one list for every run, counted from zero.
var forms_file := "user://forms.json" # tests + shot scripts point it at their own file
var _forms := {} # id → true
var _forms_of := "" # the file _forms was read from
""", "vars")
    s = one(s, """# ---------- offline Log (set 200, user A1)""", """# ---------- unlocked forms (set 339zzc) ----------
func f3_open(id: String) -> bool:
	_read_forms()
	return _forms.has(id)

# our own file but still read as untrusted (HARD RULE 7): size limit, ids of the character list only, anything else = empty
func _read_forms() -> void:
	if _forms_of == forms_file:
		return
	_forms_of = forms_file
	_forms = {}
	var t: Variant = SV.load_text(forms_file, 10000)
	if not (t is String):
		return
	var p := SV.js_parse(t)
	if not p["ok"] or not (p["v"] is Dictionary) or not (p["v"].get("f3") is Array):
		return
	for x in p["v"]["f3"]:
		if x is String and cm.has(x):
			_forms[x] = true

# every own unit at ★★★ now (board, bench, overflow; never the enemy's) · called by render(), so every way to get one counts
func _note_forms() -> void:
	_read_forms()
	var n := _forms.size()
	for x in SH.all_units(P):
		var id := str(x["u"]["id"])
		if float(x["u"]["level"]) >= 3.0 and cm.has(id):
			_forms[id] = true
	if _forms.size() != n:
		var ids := _forms.keys()
		ids.sort()
		SV.store_text(forms_file, SV.js_json({"v": 1, "f3": ids}))

# ---------- offline Log (set 200, user A1)""", "funcs")
    s = one(s, """func render() -> void:
	if P == null:
		return
""", """func render() -> void:
	if P == null:
		return
	_note_forms() # set 339zzc: before the screens draw, so an open detail panel shows the new form at once
""", "render")
    wr(p, s)
print("OK", STEP, G)
