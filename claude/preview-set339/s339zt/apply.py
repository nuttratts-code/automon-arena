"""set 339zt: shop page words. One Thai word "สุ่มใหม่" for the shop button (owner D1) + the English words of the shop page
(owner G1 H1 I1 J1 E1). usage: python -I apply.py <game root>   (first the test copy s339zp/g, later s342h/g itself)
Every old string must exist exactly n times; nothing is written when one is missing. Line endings of each file are kept.
Not touched: scenes/prep_layout.tscn (the words are set by code), tests/golden (built from the JS side, see notes.md)."""
import json, shutil, sys
from pathlib import Path

G = Path(sys.argv[1])
TAG = ".bak-s339zt"
PREP, POPS, RBOX, DPAN, SHOP = "scripts/ui/prep.gd", "scripts/ui/popups.gd", "scripts/ui/round_box.gd", "scripts/ui/detail_panel.gd", "scripts/shop.gd"
UTH, UEN = "data/ui_th.json", "data/ui_en.json"
FILES = (PREP, POPS, RBOX, DPAN, SHOP, UTH, UEN)
crlf = {}


def rd(p):
    b = (G / p).read_bytes()
    crlf[p] = b"\r\n" in b
    return b.decode("utf-8").replace("\r\n", "\n")


def sub(s, old, new, n=1):
    assert s.count(old) == n, (s.count(old), old[:110])
    return s.replace(old, new)


prep, pops, rbox, dpan, shop, uth, uen = [rd(p) for p in FILES]

# ---- D1: "สุ่มใหม่" on the shop page (the rune text, the log and the Balance Room keep "สุ่มร้าน")
uth = sub(uth, '"shop_help": "รีโรล {c} เงิน', '"shop_help": "สุ่มใหม่ {c} เงิน')
shop = sub(shop, '"สุ่มร้านฟรี (เหลือ %s)"', '"สุ่มใหม่ฟรี (เหลือ %s)"')
shop = sub(shop, '"เงินไม่พอ (รีโรลใช้ %s)"', '"เงินไม่พอ (สุ่มใหม่ใช้ %s)"')

# ---- new keys: words that only lived in the scene or in code (Thai unchanged)
NEW_TH = {"xs_slot": "ช่องพัก", "tip_odds": "โอกาสเจอ:", "tip_food": "อาหาร", "tip_boss": "บอส", "tip_replay": "รีเพลย์", "tip_tribe": "เผ่า", "shop_close": "ปิด"}
NEW_EN = {
    "g_bench_n": "Bench {n}/{m}", "xs_slot": "Extra", "g_reroll_free": "Free {n}",
    "g_next_gold_tip": "Next round +{g} · win +{b} · unspent gold is lost",
    "tip_odds": "Odds", "tip_food": "Food", "tip_boss": "Boss", "tip_replay": "Replays", "tip_tribe": "Tribes",
    "shop_title": "Shop", "shop_lv_long": "Shop Lv {lv}/{max}", "shop_next_lv": " · next round Lv {n}",
    "shop_next_gold": " · next round gold {g}", "shop_win_bonus": " (win +{b})", "odds": "Odds:",
    "shop_help": "Reroll costs {c} gold · The shop levels up by itself as rounds pass · Drag a shop unit onto the board or bench = buy · Drop it on the same unit (2 copies at level 1) = buy and merge at once, even with a full bench · Drag your own unit to the shop bar = sell",
    "shop_close": "Close",
}


def add(s, new):
    have = json.loads(s)
    assert not [k for k in new if k in have], [k for k in new if k in have]
    assert s.rstrip().endswith("\n}"), s[-20:]
    s = s.rstrip()[:-2] + "".join(",\n%s: %s" % (json.dumps(k), json.dumps(v, ensure_ascii=False)) for k, v in new.items()) + "\n}\n"
    assert len(json.loads(s)) == len(have) + len(new)
    return s


uth, uen = add(uth, NEW_TH), add(uen, NEW_EN)

# ---- prep.gd: words follow the language
prep = sub(prep, '	xs_label.text = "ช่องพัก"\n', '	xs_label.text = TH.ui_text("xs_slot") # 339zt\n')
prep = sub(prep, '	btn_reroll.tooltip_text = TH.ui_text("reroll")\n', '''	btn_reroll.tooltip_text = TH.ui_text("reroll")
	for tp in [[odds_btn, "tip_odds"], [side_rune, "tip_food"], [side_boss, "tip_boss"], [side_replay, "tip_replay"], [tribe_btn, "tip_tribe"]]: # 339zt: the scene's tooltips follow the language too
		if tp[0] != null:
			(tp[0] as Control).tooltip_text = TH.ui_text(tp[1])
''')
prep = sub(prep, '			nm.text = str(t)\n', '			nm.text = _tribe_nm(t)\n')
prep = sub(prep, 'TH.ui_text("hi_on", {"t": str(hi_tribe)})', 'TH.ui_text("hi_on", {"t": _tribe_nm(hi_tribe)})')
prep = sub(prep, 'func _lock_look() -> void:\n', '''# 339zt (owner J1): the tribe's name in the game language, same words as the detail panel
static func _tribe_nm(t: Variant) -> String:
	return str(DETAIL.TRIBE_EN.get(str(t), t)) if DETAIL._en() else str(t)

func _lock_look() -> void:
''')
prep = sub(prep, '		lt.text = TH.ui_text("unlock" if on else "lock") # s339t A1 = set 325 C1 words\n', '''		lt.text = TH.ui_text("unlock" if on else "lock") # s339t A1 = set 325 C1 words
	btn_lock.tooltip_text = TH.ui_text("unlock" if on else "lock") # 339zt: same word as the button
''')
prep = sub(prep, '		round_box.set("tip_lang", "en" if TH.lang == "en" else "th")\n', '''		round_box.set("tip_lang", "en" if TH.lang == "en" else "th")
		round_box.set("lang", "en" if TH.lang == "en" else "th") # 339zt: the word over the round number
''')
rbox = sub(rbox, '"en": {"round": "ROUND"', '"en": {"round": "Round"')
dpan = sub(dpan, 'r4r cont. (owner A1): made-up EN placeholders, sample only', "picked by the owner in 339zt (J1); prep.gd's tribe column reads this list too")

# ---- popups.gd: the shop window (rarity names + its close button; the other windows wait for their own page)
pops = sub(pops, '# ---------- shop ----------\n', '''# ---------- shop ----------
const RAR_EN := {"ธรรมดา": "Common", "ไม่ธรรมดา": "Uncommon", "หายาก": "Rare", "หายากมาก": "Epic", "ตำนาน": "Legendary"} # 339zt (owner E1)
''')
pops = sub(pops, '"%s %s%%" % [r, _n(odds[r])]', '"%s %s%%" % [RAR_EN.get(r, r) if TH.lang == "en" else r, _n(odds[r])]')
pops = sub(pops, '	pop.show_nodes(nodes, extra)\n', '''	pop.show_nodes(nodes, extra)
	if kind == "shop": # 339zt: only this window has English words so far
		var x := pop.find_child("PopClose", true, false) as Button
		if x != null:
			x.text = TH.ui_text("shop_close")
''')

for p, s in zip(FILES, (prep, pops, rbox, dpan, shop, uth, uen)):
    shutil.copy2(G / p, str(G / p) + TAG)
    (G / p).write_bytes((s.replace("\n", "\r\n") if crlf[p] else s).encode("utf-8"))
    print("written", p)
