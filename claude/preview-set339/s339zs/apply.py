"""set 339zs: shop spots 3-8 (owner picks 339y-339zc + this round's answers A1 B1) into the newest sample game.
usage: python -I apply.py <game root> <baked pictures dir>   (first the test copy s339zp/g, later s342h/g itself)
3 shield A in the tribe column · 4 swords + text centred as one group · 5 EN Fight texts + Reroll / Next round
6 empty board: full colour, warning only after the press · 7 message plate over Fight · 8 wins / lives hover box = silver plate
Every old string must exist exactly once; nothing is written when one is missing. Line endings of each file are kept."""
import shutil, sys
from pathlib import Path

G, BAKE = Path(sys.argv[1]), Path(sys.argv[2])
HERE = Path(__file__).resolve().parent
TAG = ".bak-s339zs"
PREP, APP, RBOX = "scripts/ui/prep.gd", "scripts/ui/app.gd", "scripts/ui/round_box.gd"
SCENE, UTH, UEN, TEST = "scenes/prep_layout.tscn", "data/ui_th.json", "data/ui_en.json", "tests/test_ui.gd"
FILES = (PREP, APP, RBOX, SCENE, UTH, UEN, TEST)
crlf = {}


def rd(p):
    b = (G / p).read_bytes()
    crlf[p] = b"\r\n" in b
    return b.decode("utf-8").replace("\r\n", "\n")


def sub(s, old, new, n=1):
    assert s.count(old) == n, (s.count(old), old[:110])
    return s.replace(old, new)


prep, app, rbox, scene, uth, uen, test = [rd(p) for p in FILES]

# ---- 4 + 6 + 7: the Fight button and its message (prep.gd)
prep = sub(prep, 'const FIGHT_WARN_XS := "ย้ายตัวออกจากช่องพักก่อน"\n', '''const FIGHT_GAP := 8.8 # 339zs (owner 339z A1): swords box -> text; swords + text are centred in the button as one group
const FIGHT_MSG_GAP := 4.52 # message plate -> Fight button (10 px at 1920)
const FIGHT_MSG_S := 2.4 # rest-slot message on screen, then it fades (owner 339zs B1); the empty-board one stays as long as "ยืนยันสู้"
const TIP_PLATE := preload("res://scripts/ui/tip_plate.gd")
const T_WARN := preload("res://data/ui_shop/s339zs_warn.png")
''')
i = prep.index("var fight_warn: Label #")
prep = prep[:i] + "var fight_warn: Control # 339zs: the silver message plate over the Fight button (tip_plate.gd), only after a press\nvar _fight_tw: Tween # runs while the rest-slot message is up" + prep[prep.index("\n", i):]
prep = sub(prep, '''	fight_warn = (col_labels[2] as Label).duplicate()
	fight_warn.name = "FightWarn"
	fight_warn.text = FIGHT_WARN_XS
	fight_warn.top_level = true
	fight_warn.visible = false
	btn_fight.add_child(fight_warn)
''', '''	fight_warn = TIP_PLATE.new()
	fight_warn.name = "FightWarn"
	fight_warn.visible = false
	btn_fight.get_parent().add_child(fight_warn) # beside the button: the button's dark look never tints it
	btn_fight.resized.connect(_fit_fight)
	var rl := btn_reroll.get_node_or_null("Row/Name") as Label # 339zs: the scene's word follows the language, like the lock button
	if rl != null:
		rl.text = TH.ui_text("reroll")
	btn_reroll.tooltip_text = TH.ui_text("reroll")
''')
prep = sub(prep, '''	btn_fight.disabled = bool(st["over"]) or xs_on
''', '''	_fit_fight()
	btn_fight.disabled = bool(st["over"]) # 339zs: a unit on the rest slot only looks off, the press must come through (message)
	var ff := btn_fight.get_node_or_null("Frame")
	if ff != null:
		if not ff.has_meta("hover0"):
			ff.set_meta("hover0", ff.get("hover_gain"))
		ff.set("tint", ff.get("disabled_tint") if xs_on else Color.WHITE)
		ff.set("hover_gain", 1.0 if xs_on else ff.get_meta("hover0"))
''')
prep = sub(prep, "Color(0.55, 0.55, 0.55, 1) if xs_on else Color(1, 1, 1, 0.7) if entries.is_empty() else Color.WHITE", "Color(0.55, 0.55, 0.55, 1) if xs_on else Color.WHITE")
prep = sub(prep, '''	var empty_on: bool = entries.is_empty() and not xs_on and not bool(st["over"]) # s339x F1 (owner)
	fight_warn.text = FIGHT_WARN_XS if xs_on else TH.ui_text("fight_warn_empty")
	fight_warn.visible = xs_on or empty_on
	if xs_on or empty_on:
		_place_fight_warn.call_deferred()
''', '''	if app.confirm_empty and entries.is_empty() and not xs_on: # 339zs (owner B1): up as long as the button says "ยืนยันสู้"
		_fight_msg("fight_warn_empty", 0.0)
	elif not xs_on or _fight_tw == null: # the rest slot is free again, or its time is over
		_fight_msg_off()
''')
prep = sub(prep, '''		if not held.is_empty():
			return
		for ch in b.get_children():
			if ch is Control and ch != fight_warn:
''', '''		if not held.is_empty() or (b == btn_fight and app.P.get("xs") != null): # the black button stays still (339zs)
			return
		for ch in b.get_children():
			if ch is Control:
''')
a = prep.index("func _place_fight_warn() -> void:")
b = prep.index("# set 206: the board units as sprites on the stage", a)
prep = prep[:a] + '''# 339zs (owner 339z A1): swords + gap + text = one group in the middle of the button, for every text and language
func _fit_fight() -> void:
	var sw := btn_fight.get_node_or_null("Swords") as Control
	if sw == null or not is_inside_tree(): # outside the tree the theme font is not there yet: wrong widths (resized / render call again)
		return
	var x := (btn_fight.size.x - (sw.size.x + FIGHT_GAP + _txt_w(fight_t, fight_t.text))) / 2.0
	sw.position.x = x
	fight_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	fight_t.autowrap_mode = TextServer.AUTOWRAP_OFF
	fight_t.offset_left = x + sw.size.x + FIGHT_GAP
	fight_t.offset_right = 0.0

# 339zs: the message over the Fight button. secs 0 = stays until render() takes it away
func _fight_msg(key: String, secs: float) -> void:
	_fight_msg_off()
	fight_warn.call("fill", T_WARN, TH.ui_text(key))
	fight_warn.visible = true
	_place_fight_msg.call_deferred()
	if secs > 0.0:
		_fight_tw = create_tween()
		_fight_tw.tween_interval(secs)
		_fight_tw.tween_property(fight_warn, "modulate:a", 0.0, 0.25)
		_fight_tw.tween_callback(_fight_msg_off)

func _fight_msg_off() -> void:
	if _fight_tw != null:
		_fight_tw.kill()
		_fight_tw = null
	fight_warn.visible = false
	fight_warn.modulate.a = 1.0

func fight_msg_xs() -> void: # app._on_fight: pressed while a unit waits on the rest slot
	_fight_msg("fight_warn_xs", FIGHT_MSG_S)

func _place_fight_msg() -> void: # centred on the Fight button, never closer than 4 units to the screen's right edge
	if not is_inside_tree():
		return
	var gr := btn_fight.get_global_rect()
	var x := minf(gr.get_center().x - fight_warn.size.x / 2.0, get_viewport_rect().size.x - 4.0 - fight_warn.size.x)
	fight_warn.call("place", Vector2(x, gr.position.y - FIGHT_MSG_GAP - fight_warn.size.y))

''' + prep[b:]
prep = sub(prep, '''		round_box.set("wins_max", maxi(''', '''		round_box.set("tip_lang", "en" if TH.lang == "en" else "th")
		round_box.set("wins_max", maxi(''')

# ---- 6 + 7: no red bar any more for these two (app.gd)
app = sub(app, '''		say_err("ย้ายตัวออกจากช่องพักก่อน")
		render()
''', '''		render()
		prep.fight_msg_xs() # 339zs: the message plate over the button, not the red bar
''')
app = sub(app, '''		confirm_empty = true
		say_err(TH.ui_text("m_empty"))
''', '''		confirm_empty = true # 339zs: render() shows the message plate over the button
''')

# ---- 8: hover box (round_box.gd + scene)
rbox = sub(rbox, '''@export_group("Layout")''', '''@export_enum("th", "en") var tip_lang := "th" # 339zs: words of the hover box (prep.gd sets it)
@export_group("Layout")''')
rbox = sub(rbox, '''"wins": "ชนะ", "lives": "ชีวิต"},''', '''"wins": "ชนะ", "lives": "ชีวิต", "lost": "แพ้หนึ่งรอบ เสีย 1 ดวง", "back": "หมดครั้งแรก ได้คืน 1 ดวง"},''')
rbox = sub(rbox, '''"wins": "Wins", "lives": "Lives"}}''', '''"wins": "Wins", "lives": "Lives", "lost": "A lost round costs 1 life", "back": "First time at 0: get 1 back"}}
const T_HEART := preload("res://data/ui_shop/s339zs_heart.png")
const T_TROPHY := preload("res://data/ui_shop/s339zs_trophy.png")
const TIP_GAP := 4.52 # 10 px at 1920: box -> icon, box -> first bench card
const TIP_LEFT := 10.86 # 24 px at 1920: box -> screen edge
const CARD_INSET := 4.07 # a bench card's painted edge inside its cell''')
a = rbox.index("	var t: Dictionary = TXT.get(lang, TXT.th)\n	var lbl := tip.get_node_or_null")
rbox = rbox[:a] + '''	var t: Dictionary = TXT.get(tip_lang, TXT.th) # 339zs (owner 339zc): silver plate, icon left
	if which == "Wins":
		tip.call("fill", T_TROPHY, "%s %d/%d" % [t.wins, wins, wins_max])
	else:
		tip.call("fill", T_HEART, "%s %d/%d" % [t.lives, lives, lives_max], [t.lost, t.back])
	var ir := (get_node(which) as Control).get_global_rect()
	var x := ir.get_center().x - tip.size.x / 2.0
	var hand := get_node_or_null("../BenchHand")
	var cards: Array = hand.call("cards") if hand != null and hand.has_method("cards") else []
	if not cards.is_empty(): # never over the first bench card
		x = minf(x, (cards[0] as Control).get_global_rect().position.x + CARD_INSET - TIP_GAP - tip.size.x)
	tip.call("place", Vector2(maxf(x, TIP_LEFT), ir.position.y - TIP_GAP - tip.size.y))
	tip.visible = true
'''

def block(s, head):  # one "[...]" block with its trailing blank line
    assert s.count(head) == 1, (s.count(head), head)
    i = s.index(head); j = s.find("\n[", i + 5)
    return i, (len(s) if j < 0 else j + 1)

i, j = block(scene, '[node name="TipText" type="Label" parent="Tray/RoundBox/Tip"]'); scene = scene[:i] + scene[j:]
i, j = block(scene, '[node name="Tip" type="PanelContainer" parent="Tray/RoundBox"]')
scene = scene[:i] + '''[node name="Tip" type="Control" parent="Tray/RoundBox"]
visible = false
layout_mode = 3
anchors_preset = 0
mouse_filter = 2
script = ExtResource("339_tip")

''' + scene[j:]
i, j = block(scene, '[sub_resource type="StyleBoxFlat" id="Style339_tip"]'); scene = scene[:i] + scene[j:]
assert "Style339_tip" not in scene
i, j = block(scene, '[ext_resource type="Script" path="res://scripts/ui/round_box.gd" id="339_rbox"]')
scene = scene[:j] + '[ext_resource type="Script" path="res://scripts/ui/tip_plate.gd" id="339_tip"]\n' + scene[j:]
# 4 in the editor: the same places the game gives "เริ่มสู้"
i, j = block(scene, '[node name="Swords" type="Control" parent="Tray/Fight"]')
scene = scene[:i] + sub(sub(scene[i:j], "offset_left = 40.18", "offset_left = 38.22"), "offset_right = 69.94", "offset_right = 67.98") + scene[j:]
i, j = block(scene, '[node name="FightTitle" type="Label" parent="Tray/Fight"]')
t = sub(sub(scene[i:j], "offset_left = 36.6", "offset_left = 76.78"), "offset_right = 5.8\n", "")
scene = scene[:i] + sub(sub(t, "horizontal_alignment = 1\n", ""), "autowrap_mode = 3\n", "") + scene[j:]

# ---- 5: texts
uth = sub(uth, '"fight_warn_empty": "บอร์ดว่าง จะแพ้ทันที",\n', '"fight_warn_empty": "บอร์ดว่าง จะแพ้ทันที",\n"fight_warn_xs": "ย้ายตัวออกจากช่องพักก่อน",\n')
uen = sub(uen, '"fight_warn_empty": "Empty board = loss"\n', '''"fight_warn_empty": "Empty board = loss",
"fight_warn_xs": "Move the extra unit first",
"fight": "Fight",
"fight_boss": "Fight boss",
"fight_confirm": "Confirm",
"reroll": "Reroll",
"g_next_gold": " Next round +{g}"
''')

# the test that code never moves a scene part: the Fight text is now placed by its width (owner 339z A1), so it leaves that list
test = sub(test, '"Tray/Fight", "Tray/Fight/FightTitle"]: # TribeRow grows with the tribe count', '"Tray/Fight"]: # TribeRow grows with the tribe count · FightTitle + Swords are centred by the text width (339zs, prep.gd _fit_fight)')

pics = sorted(BAKE.glob("s339zs_*.png"))
assert len(pics) == 5, pics
emb = [HERE.parent / f"s339z/emb/tribe_emb_steel_{k}_A.png" for k in range(4)]
assert all(e.exists() for e in emb)
for p, s in zip(FILES, (prep, app, rbox, scene, uth, uen, test)):
    shutil.copy2(G / p, str(G / p) + TAG)
    (G / p).write_bytes((s.replace("\n", "\r\n") if crlf[p] else s).encode("utf-8"))
    print("written", p)
shutil.copyfile(HERE / "tip_plate.gd.txt", G / "scripts/ui/tip_plate.gd")
for p in pics:
    shutil.copyfile(p, G / "data/ui_shop" / p.name)
    shutil.copyfile(str(p) + ".import", G / "data/ui_shop" / (p.name + ".import"))
# ---- 3: shield A, 4 tiers (same 90 px pictures, only the glyph changes)
for k, e in enumerate(emb):
    d = G / f"data/ui_shop/tribe_emb_steel_{k}.png"
    shutil.copy2(d, str(d) + TAG)
    shutil.copyfile(e, d)
print("pictures", len(pics) + len(emb))
