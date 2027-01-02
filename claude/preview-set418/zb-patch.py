# set 418zb: way 11 (arrow) in the sample game. Run: python zb-patch.py <game folder>   (after zb-bake.py; new file scripts/ui/give.gd = zb-give.gd.txt)
# Starts from the *.bak-s418zb copies each time, so it can be run again.
import sys
G = sys.argv[1].rstrip('/\\') + '/'

def patch(path, pairs):
    s = open(G + path + '.bak-s418zb', encoding='utf-8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    for old, new in pairs:
        assert s.count(old) == 1, (path, s.count(old), old[:90])
        s = s.replace(old, new)
    open(G + path, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
    print('patched', path, len(pairs))

# ---- the lock rule (combat-rules C-16.2, shop-merge-rules S-12)
patch('scripts/runrunes.gd', [
    ('# unit wearing rune id (board or bench)', '''# set 418zb SAMPLE (owner 418y A1 B1 C1): what the player gives is locked until that creature is sold; both creatures of a pair, each on its
# own. Bots still go through rn_place (they move their items every round): to be decided at the port.
static func rn_give(st: Dictionary, id: Variant, slot: Variant, rules: Dictionary, partner: bool = false) -> Dictionary:
	if rn_held(st, id) > 0.0 and rn_unit_of(st, id, partner) != null:
		return SH.fail("ใส่แล้วย้ายไม่ได้จนกว่าจะขายตัวนั้น")
	if slot == null:
		return SH.fail("เลือกตัวบนสนาม")
	var other: Variant = rn_slot_of(st, id, not partner)
	if other is Array and slot is Array and R.js_seq(other[0], slot[0]) and R.js_seq(other[1], slot[1]):
		return SH.fail("เลือกตัวคู่เป็นตัวอื่น")
	return rn_place(st, id, slot, rules, partner)

# unit wearing rune id (board or bench)'''),
    ('''			if u != null:
				box[id] = u["uid"]
			else:
				box.erase(id)
''', '''			if u != null:
				box[id] = u["uid"]
			else:
				box.erase(id)
	for id in st["rn"]["pt"].keys(): # set 418zb SAMPLE: the two of a pair merged into one = it stays the wearer, a new partner is chosen
		if st["rn"]["at"].has(id) and R.js_seq(st["rn"]["at"][id], st["rn"]["pt"][id]):
			st["rn"]["pt"].erase(id)
'''),
])

patch('scripts/ui/app.gd', [
    ('const RuneOffer := preload("res://scripts/ui/rune_offer.gd")\n', 'const RuneOffer := preload("res://scripts/ui/rune_offer.gd")\nconst Give := preload("res://scripts/ui/give.gd") # set 418zb SAMPLE\n'),
    ('var offer: Control\n', 'var offer: Control\nvar give: Control # set 418zb SAMPLE: the box and the arrow that give an item to a creature\n'),
    ('	offer = RuneOffer.new()\n', '	give = Give.new(self)\n	add_child(give)\n	offer = RuneOffer.new()\n'),
    ('''		offer.show_offer(P, cm)
	else:
		offer.visible = false
''', '''		offer.show_offer(P, cm)
	else:
		offer.visible = false
	give.refresh()
'''),
    ('return RR.rn_place(P, id, slot, R.RULES(), partner)))', 'return RR.rn_give(P, id, slot, R.RULES(), partner)))'),
    ('''	# a rune that must be worn → open it right away to pick the unit (web set 109)
	if r is Dictionary and bool(r.get("ok", false)) and id != null and RR.rn_wear(P, id) != "ok":
		popups.open("rune", id)
''', '''	# set 418zb: an item for one creature → the arrow right away; nobody to give it to = it waits in the item list (owner C1)
	if r is Dictionary and bool(r.get("ok", false)) and id != null and give.can_open(str(id)):
		give.open(str(id))
'''),
])

patch('scripts/ui/slot_cell.gd', [
    ('var drop_ok := false\n', 'var drop_ok := false\nvar give := 0 # set 418zb SAMPLE: 1 = may take the item (light blue ring) · 2 = the arrow points at it (gold ring)\n'),
    ('	if stage != null:\n		stage.tint(', '	if give > 0:\n		line = TH.c("gold") if give == 2 else DROP\n		lit = true\n	if stage != null:\n		stage.tint('),
])

patch('scripts/ui/sys_menu.gd', [
    ('	if app.popups.is_open() or app.offer.visible or', '	if app.popups.is_open() or app.offer.visible or app.give.visible or'),
    ('	if app.popups.is_open():\n		app.popups.close()\n		return true\n', '	if app.popups.is_open():\n		app.popups.close()\n		return true\n	if app.give.visible: # set 418zb SAMPLE\n		app.give.later()\n		return true\n'),
])

P = open(G + 'scripts/ui/popups.gd.bak-s418zb', encoding='utf-8').read()
a = P.index('# web slotPick: worn by a unit'); b = P.index('# set 418x: a picture of whole dots')
patch('scripts/ui/popups.gd', [
    (P[a:b], '''# set 418zb SAMPLE: who has the item, or why it does nothing yet
func _wear_line(st: Dictionary, id: String, r: Dictionary) -> Array: # [text, colour]
	var wear := RR.rn_wear(st, id)
	var a: Variant = RR.rn_unit_of(st, id)
	var b: Variant = RR.rn_unit_of(st, id, true)
	if wear == "none" and (a != null or b != null):
		return [TH.ui_text("wear_half", {"name": app.cm[(a if a != null else b)["id"]]["name"]}), "bad"]
	if wear != "ok":
		return [TH.ui_dyn("wear_" + wear), "bad"]
	if a == null:
		return [scope_label(r), "mute"]
	if b != null:
		return [TH.ui_text("give_pair", {"a": app.cm[a["id"]]["name"], "b": app.cm[b["id"]]["name"]}), "mute"]
	return [TH.ui_text("worn_by", {"name": app.cm[a["id"]]["name"]}), "mute"]

func _give(id: String) -> void:
	close()
	app.give.open(id)

'''),
    ('		b.pressed.connect(func() -> void: open("rune", id))\n', '		b.pressed.connect(func() -> void: # set 418zb: not given yet = straight to the arrow\n			if app.give.can_open(id):\n				_give(id)\n			else:\n				open("rune", id))\n'),
    ('''			var wear := RR.rn_wear(st, id)
			var on: Variant = RR.rn_unit_of(st, id)
			var sm := TH.label(TH.ui_dyn("wear_" + wear) if wear != "ok" else TH.ui_text("worn_by", {"name": app.cm[on["id"]]["name"]}) if on != null else scope_label(r), 13, "bad" if wear != "ok" else "mute")
''', '''			var wl := _wear_line(st, id, r)
			var sm := TH.label(wl[0], 13, wl[1])
'''),
    ('''	if RR.rn_needs_slot(r):
		nodes.append(_slot_pick(st, id, false, TH.ui_text("wear_label")))
	if RR.rn_needs_partner(r):
		nodes.append(_slot_pick(st, id, true, TH.ui_text("partner_label")))
''', '''	if RR.rn_needs_slot(r):
		var wl := _wear_line(st, id, r)
		nodes.append(TH.label(wl[0], 15, "ink" if wl[1] == "mute" else wl[1]))
		if app.give.missing(id).is_empty():
			nodes.append(TH.label(TH.ui_text("give_lock").replace("|", ""), 13, "mute"))
		elif app.screen == "prep":
			if not app.give.can_open(id):
				nodes.append(TH.label(TH.ui_text("give_few" if RR.rn_needs_partner(r) else "no_board"), 13, "mute"))
			extra.append(_btn(TH.ui_text("give_pick"), func() -> void: _give(id), "GivePick", not app.give.can_open(id)))
'''),
])

T = '''"give_pick": "เลือกตัว",
"give_pick2": "เลือกตัวคู่",
"give_to": "ใส่ให้ {name}",
"give_pair": "ใส่ให้ {a} คู่ {b}",
"give_later": "ไว้ทีหลัง",
"give_lock": "ใส่แล้วย้ายไม่ได้|จนกว่าจะขายตัวนั้น",
"give_few": "ต้องมีตัวบนสนาม 2 ตัว",
"wear_half": "มี {name} แล้ว ยังขาดอีกตัว ไม่ทำงาน",
'''
patch('data/ui_th.json', [('"wear_label": "ใส่ให้",\n', T + '"wear_label": "ใส่ให้",\n')])
