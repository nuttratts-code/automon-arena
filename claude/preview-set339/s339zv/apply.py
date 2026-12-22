# set 339zv: rune / food offer page = look B1 (339zo, built in r38port 7776ba4e) + window height fix (339zt L1) + English words.
# python -I apply.py <game root> <r38port godot root>   Writes *.bak-s339zv beside each changed file. Other pages: not touched.
import shutil, sys, json
from pathlib import Path
G, R = Path(sys.argv[1]), Path(sys.argv[2])
TAG = ".bak-s339zv"

def rd(p): return p.read_bytes().decode("utf8")
def wr(p, s):
    b = p.with_name(p.name + TAG)
    if p.exists() and not b.exists(): shutil.copy2(p, b)
    p.write_bytes(s.encode("utf8"))
def one(s, a, b, what):
    assert s.count(a) == 1, (what, s.count(a))
    return s.replace(a, b)

# 1 theme.gd: as_dark
p = G / "scripts/ui/theme.gd"; s = rd(p); nl = "\r\n" if "\r\n" in s else "\n"
if "static func as_dark" not in s:
    src = rd(R / "scripts/ui/theme.gd").replace("\r\n", "\n")
    i = src.index("static func as_dark"); j = src.index("\nstatic func font(", i)
    s = one(s, "static func font(key: String) -> Font:", src[i:j].rstrip().replace("\n", nl) + nl + nl + "static func font(key: String) -> Font:", "font")
    wr(p, s)
# 2 shop_card.gd: tribe_icon (a new helper, the cards themselves stay as they are)
p = G / "scripts/ui/shop_card.gd"; s = rd(p); nl = "\r\n" if "\r\n" in s else "\n"
if "static func tribe_icon" not in s:
    src = rd(R / "scripts/ui/shop_card.gd").replace("\r\n", "\n")
    i = src.index("# set 339zo (owner C1): the tribe icon"); j = src.index("\nstatic func mirror_of(", i)
    a = "static func mirror_of("
    s = one(s, a, src[i:j].rstrip().replace("\n", nl) + nl + nl + a, "mirror_of")
    wr(p, s)
# 2b nine_frame.gd: pressed_gain + toggle_off (defaults 1.0 = every old frame draws as before)
p = G / "scripts/ui/nine_frame.gd"; s = rd(p); nl = "\r\n" if "\r\n" in s else "\n"
if "pressed_gain" not in s:
    s = s.replace("\r\n", "\n")
    src = rd(R / "scripts/ui/nine_frame.gd").replace("\r\n", "\n")
    i = src.index("@export var pressed_gain"); j = src.index("\n", src.index("toggle_off = v", i)); j = src.index("\n", j + 1) + 1
    block = src[i:j]
    k = s.index("@export var hover_gain"); k = s.index("\n@export", k) + 1 if "\n@export" in s[k:] else s.index("\n\n", k) + 1
    s = s[:k] + block + s[k:]
    old = "		elif _btn.is_hovered() and hover_gain != 1.0:\n			c = Color(c.r * hover_gain, c.g * hover_gain, c.b * hover_gain, c.a)\n"
    i = src.index("		else:\n			var g := 1.0"); j = src.index("				c = Color(c.r * g, c.g * g, c.b * g, c.a)\n", i) + len("				c = Color(c.r * g, c.g * g, c.b * g, c.a)\n")
    s = one(s, old, src[i:j], "tint")
    wr(p, s.replace("\n", nl))
# 3 pop_skin.gd + its pictures (new files)
sk = rd(R / "scripts/ui/pop_skin.gd").replace("\r\n", "\n")
sk = one(sk, "		f.toggle_off = 0.55", "		f.open_seams = true # 339zr: no dark dots at the seams\n		f.toggle_off = 0.55", "seams")
(G / "scripts/ui/pop_skin.gd").write_bytes(sk.encode("utf8"))
for n in ["s339zm_pop_560", "s339zm_pop_780", "s339zm_btn", "s339zm_btn_s"]:
    shutil.copy2(R / f"data/ui_shop/{n}.png", G / f"data/ui_shop/{n}.png")
# 4 rune_offer.gd
s = rd(R / "scripts/ui/rune_offer.gd").replace("\r\n", "\n")
s = one(s, "	resized.connect(_fit)\n", "	resized.connect(_fit)\n	_body.minimum_size_changed.connect(_fit) # 339zt L1: the texts wrap after the first layout → measure again\n", "resized")
s = one(s, "	var h := minf(_body.get_combined_minimum_size().y + 28.0, size.y - 24.0)\n",
        "	_body.custom_minimum_size.x = w - 28.0 # width first: the height depends on it\n	var h := minf(_body.get_combined_minimum_size().y + 28.0, size.y - 24.0)\n", "h")
s = one(s, 'const RAR_COL :=', 'const RAR_EN := {"common": "Common", "rare": "Rare", "legend": "Legendary"} # 339zv: same words as the shop window\nconst TRIBE_EN := preload("res://scripts/ui/detail_panel.gd").TRIBE_EN # 339zt J1, one list\nconst RAR_COL :=', "rar_col")
s = one(s, "static func _rarity_th(r: String) -> String:\n", 'static func _tribe(t: Variant) -> String:\n	return str(TRIBE_EN.get(str(t), t)) if TH.lang == "en" else str(t)\n\nstatic func _tribes(a: Array) -> String:\n	return ", ".join(PackedStringArray(a.map(_tribe)))\n\nstatic func _rarity_th(r: String) -> String:\n	if TH.lang == "en":\n		return RAR_EN.get(r, r)\n', "rarity_th")
s = one(s, '", ".join(PackedStringArray(RN.rn_flag_tribes(r, held, RR.rn_flag_picks(st, id))))', '_tribes(RN.rn_flag_tribes(r, held, RR.rn_flag_picks(st, id)))', "flag tribes")
s = one(s, '", ".join(PackedStringArray(have))', '_tribes(have)', "have")
s = one(s, 'TH.label(str(t), TH.SIZE["body"], "ink", "body_b")', 'TH.label(_tribe(t), TH.SIZE["body"], "ink", "body_b")', "tribe name")
s = one(s, "	v.add_child(b)\n	return card\n", "	b.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END # 339zv: the pick buttons of all cards on one line\n	v.add_child(b)\n	return card\n", "pick")
s = one(s, "	card.custom_minimum_size.x = (minf(600.0, size.x - 24.0) - 28.0 - 6.0 * (cols - 1)) / cols\n", "	card.custom_minimum_size.x = floorf((minf(600.0, size.x - 24.0) - 28.0 - 6.0 * (cols - 1)) / cols) # 339zv: 186.67 rounded up to 187 → the last card's right line was cut off\n", "card width")
s = one(s, "		b.custom_minimum_size = Vector2(170, 44)\n", "		b.custom_minimum_size = Vector2(170, 54) # 339zv: two text rows need 44 alone, they touched the frame\n", "flag size")
s = one(s, '		tv.add_theme_constant_override("separation", 0)\n', '		tv.add_theme_constant_override("separation", 0)\n		tv.alignment = BoxContainer.ALIGNMENT_CENTER\n', "flag align")
s = one(s, "			fr.add_child(ic)\n", "			fr.size_flags_vertical = Control.SIZE_SHRINK_BEGIN # 339zv: a two-line name stretched the icon frame\n			fr.add_child(ic)\n", "icon frame")
s = one(s, "		ic.custom_minimum_size = Vector2(24, 24)\n", "		ic.custom_minimum_size = Vector2(24, 24)\n		ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN\n", "icon")
wr(G / "scripts/ui/rune_offer.gd", s)
# 5 English words (missing keys fall back to Thai)
EN = {
 "offer_win": "Victory! Pick 1 free food",
 "offer_boss": "Boss defeated! Pick 1 free food",
 "offer_sc": "Last chance! Pick 1 free Legendary food",
 "offer_pick": "Pick this",
 "offer_pick_flag": "Pick, then choose a tribe",
 "offer_back": "← Back to the food",
 "offer_reroll_free": "Reroll (free)",
 "offer_reroll_cost": "Reroll ({cost} gold · you have {gold})",
 "offer_skip": "Take none",
 "rune_held": "Owned {n}/{max}",
 "rune_flag_tribes": "Tribes chosen: {list}",
 "rune_growth": "{n} owned = +{a}% per stage, up to {b}%",
 "flag_head": "{name}: choose the tribe that counts +{count} (cannot be changed later)",
 "flag_have": " · you have: {list}",
 "flag_on_board": "{n} on the board",
 "flag_none": "None on the board",
}
p = G / "data/ui_en.json"; s = rd(p); d = json.loads(s)
new = {k: v for k, v in EN.items() if k not in d}
if new:
    nl = "\r\n" if "\r\n" in s else "\n"
    b = s.rstrip(); assert b.endswith("}"); b = b[:-1].rstrip()
    s2 = b + "," + nl + ("," + nl).join(f"{json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}" for k, v in new.items()) + nl + "}" + nl
    assert len(json.loads(s2)) == len(d) + len(new)
    wr(p, s2)
print("OK", G, "new EN keys", len(new))
