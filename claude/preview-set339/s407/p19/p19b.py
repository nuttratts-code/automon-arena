# set 407l step 2: the detail panel in a fight (two pages), the food button (shop + fight), upper part 18 px up. python -I p19b.py <game root>   (after p19a.py)
# Every file is patched from its *.bak-s407b copy (made on the first run after p19a.py). Undo = put those copies back.
import json, os, re, shutil, sys

root = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
done = {}


def src(rel):
    p = os.path.join(root, rel); bak = p + ".bak-s407b"
    if not os.path.exists(bak): shutil.copy2(p, bak)
    raw = open(bak, "rb").read().decode("utf-8")
    return p, "\r\n" in raw, raw.replace("\r\n", "\n")


def patch(rel, edits):
    p, crlf, t = src(rel)
    for old, new, *n in edits:
        n = n[0] if n else 1
        assert t.count(old) == n, (rel, t.count(old), old[:110])
        t = t.replace(old, new)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")


NEW = open(os.path.join(here, "panel407.gd"), encoding="utf-8").read().replace("\r\n", "\n")
_, _, DP = src("scripts/ui/detail_panel.gd")
SELF_N = DP.count("_at(self, "); DP = DP.replace("_at(self, ", "_at(_up, ")   # = the text after the first edit below


def cut(a, b):   # the text from a up to b, both unique starts
    i = DP.index(a); return DP[i:DP.index(b, i)]


patch("scripts/ui/detail_panel.gd", [
    ("func close() -> void:\n\t_key = \"\"\n", "func close() -> void:\n\t_who = \"\"   # set 407: opened again = page 1, food list closed\n\t_key = \"\"\n"),
    ("_at(self, ", "_at(_up, ", SELF_N),
    ("func _at(par: Control, n: Control, x: float, y: float) -> Control:", "func _at(par: Node, n: Control, x: float, y: float) -> Control:"),
    ("\tmouse_filter = Control.MOUSE_FILTER_STOP\n\t_warm.call_deferred()\n",
     "\tmouse_filter = Control.MOUSE_FILTER_STOP\n\t_up = Node2D.new()   # set 407\n\t_up.name = \"Up\"\n\tadd_child(_up)\n\tset_process(fight)\n\tif not fight: _warm.call_deferred()   # the shop's panel warmed the rigs for both\n"),
    ("\treturn JSON.stringify([id, ctx[\"level\"],", "\treturn JSON.stringify([id, ctx.get(\"v\", {}).get(\"uid\", -1), ctx[\"level\"],"),
    ("func _sil(ctx: Dictionary, vl: int) -> bool:\n", "func _sil(ctx: Dictionary, vl: int) -> bool:\n\tif fight and vl == int(ctx[\"level\"]): return false   # set 407: it stands on the field in this form\n"),
    ("\tvar runes: Array = app.runes_on(ctx[\"u\"]) if ctx.has(\"u\") else []\n\tvar kb := ",
     "\tvar who := str(ctx.get(\"v\", ctx.get(\"u\", {})).get(\"uid\", \"shop\"), \":\", c[\"id\"])\n\tif who != _who:   # another creature starts on page 1, its food list closed\n\t\t_who = who\n\t\t_page = 1\n\t\t_foodon = false\n"
     "\tvar runes: Array = _foods_of(ctx)\n\tvar kb := "),
    ("\t\tawait _switch_vl(ctx, vl, my)\n\t\treturn\n", "\t\t_ctx = ctx\n\t\t_vl = vl\n\t\t_busy = true\n\t\tawait _switch_vl(ctx, vl, my)\n\t\tif my == _serial:\n\t\t\t_busy = false\n\t\t\t_lay()\n\t\treturn\n"),
    ("\t_kbase = kb\n\t_built = false\n", "\t_kbase = kb\n\t_built = false\n\t_busy = false\n\t_ctx = ctx\n\t_vl = vl\n"),
    ("\tawait _build(ctx, vl, my)\n\tif my != _serial:\n\t\treturn\n\tmodulate.a = 1.0\n\t_built = true\n\t_hud_off(prect)\n",
     "\tawait _build(ctx, vl, my)\n\tif my != _serial:\n\t\treturn\n\tmodulate.a = 1.0\n\t_built = true\n\tif not fight: _hud_off(prect)\n"),
    (cut("\tfor ch in get_children():\n\t\tif ch == _keep:   # r4r D1: kept for the next open", "\t\tremove_child(ch)\n\t\tch.queue_free()\n") + "\t\tremove_child(ch)\n\t\tch.queue_free()\n",
     "\tif is_instance_valid(_keep):   # r4r D1: kept for the next open, frozen while closed\n\t\t_keep.visible = false\n\t\t(_keep.get_node(\"Card3D\") as Control).call(\"set_live\", false)\n\t_clean()\n"),
    ("func _panel_rect() -> Rect2:", "func _panel_rect() -> Rect2:\n\treturn _fight_rect() if fight else _shop_rect()\n\nfunc _shop_rect() -> Rect2:"),
    ("func _card_size() -> void:\n", "func _card_size() -> void:\n\tif fight:   # set 407: as large as the shop's cards were\n\t\tif shop_box.has(\"card\"): card_sz = shop_box[\"card\"]\n\t\treturn\n"),
    ("\tr.modulate.a = fade\n\tadd_child(r)\n", "\tr.modulate.a = fade\n\t_up.add_child(r)\n"),
    (cut("func _val(v: Array, x: float, y: float, fs: int) -> void:", "func _star_tex("), ""),
    ("_keep.get_parent() == self and _keep_k == kk", "_keep.get_parent() == _up and _keep_k == kk"),
    ("\t\tif _keep.get_parent() == self: remove_child(_keep)\n", "\t\tif _keep.get_parent() == _up: _up.remove_child(_keep)\n"),
    ("\tmove_child(hold, get_child_count() - 1)\n", "\t_up.move_child(hold, _up.get_child_count() - 1)\n"),
    # values: in a fight = what the unit has now against its own innate value
    ("\tvar out2 := {}\n\tfor k in ORDER8:\n", "\tvar fv: Variant = ctx.get(\"v\")\n\tvar now: Variant = fv[\"stat\"] if fv is Dictionary and vl == int(ctx[\"level\"]) else null\n\tvar out2 := {}\n\tfor k in ORDER8:\n"),
    ("\t\tvar b := \"\"\n\t\tif k == \"cd\": b =",
     "\t\tif now is Dictionary: d = snappedf((float(fv[\"maxHp\"]) if k == \"hp\" else float(now.get(\"cd\" if k == \"cd\" else key, withp[key]))) - float(base[key]), 1.0 if k == \"cd\" else 0.1)   # set 407\n"
     "\t\tvar b := \"\"\n\t\tif k == \"cd\": b ="),
    ("\t\tout2[k] = [b, bs] if b != \"\" else null\n", "\t\tout2[k] = [b, bs, d > 0.0 if k == \"cd\" else d < 0.0] if b != \"\" else null   # set 407: 3rd = worse than innate (red)\n"),
    # build
    ("func _build(ctx: Dictionary, vl: int, my: int) -> void:\n\tfor ch in get_children():\n\t\tif ch == _keep: continue   # r4r D1: _card_i re-fills it\n\t\tremove_child(ch)\n\t\tch.queue_free()\n",
     "func _build(ctx: Dictionary, vl: int, my: int) -> void:\n\t_clean()   # r4r D1: the kept card stays, _card_i re-fills it\n\t_foods = _foods_of(ctx)\n"),
    ("\top.set_anchors_preset(Control.PRESET_FULL_RECT)\n\tadd_child(op)\n",
     "\top.set_anchors_preset(Control.PRESET_FULL_RECT)\n\tadd_child(op)\n\tmove_child(_up, -1)   # set 407: the content over the fill, under the frame; the upper part 18 px higher (owner round 15)\n\t_up.position = Vector2(0.0, -_lift())\n"),
    ("\t_price_vis(hold3, boss == null)\n", "\t_price_vis(hold3, boss == null and not fight)\n\t_dark(fight and _fallen())\n"),
    ("\tadd_child(sh)\n\t_g[\"shift\"] = sh\n", "\t_up.add_child(sh)\n\t_g[\"shift\"] = sh\n"),
    ("\tvar th := _lh(9) + 2.0 if boss == null else -4.0", "\tvar tabs := Node2D.new()\n\ttabs.name = \"Tabs\"\n\t_up.add_child(tabs)\n\tvar th := _lh(9) + 2.0 if boss == null or fight else -4.0"),
    ("\t\t_at(_up, tp, tx, ty)\n", "\t\t_at(tabs, tp, tx, ty)\n"),
    ("\t\tsl.text = \"★\".repeat(L)\n", "\t\tsl.text = \"★\".repeat(L)\n\t\tsl.add_theme_font_override(\"font\", get_theme_font(\"font\", \"Label\"))   # a Node2D parent cuts the theme chain\n"),
    ("\t\tadd_child(sl)\n\t\tstars_tab.append(sl)\n", "\t\ttabs.add_child(sl)\n\t\tstars_tab.append(sl)\n"),
    (cut("\t# rune box at the bottom: own unit with runes only", "\tvar lh8 := _lh(8)\n"), ""),
    (cut("\tvar rtop := H - 7.0 + 4.0", "\t# skill box between the tabs"), ""),
    ("\tvar sk_bot := rtop - 4.0\n", "\tvar sk_bot := H - 7.0 + _lift()   # set 407: the box keeps its bottom, so it is 18 px taller; worn food = the button in it\n"),
    ("\t_g.merge({\"IW\": IW, \"sk_top\": sk_top, \"sk_bot\": sk_bot, \"trow\": lh8 + 2.0, \"boss\": boss})",
     "\tvar skg := Node2D.new()   # set 407: tribe line + skill text, hidden while a list shows\n\tskg.name = \"Skill\"\n\t_up.add_child(skg)\n\t_g.merge({\"skg\": skg, \"tabs\": tabs, \"plate\": sb, \"ty\": ty})\n\t_g.merge({\"IW\": IW, \"sk_top\": sk_top, \"sk_bot\": sk_bot, \"trow\": lh8 + 2.0, \"boss\": boss})"),
    ("\tss.position = Vector2(0.0, tdrop)\n\tadd_child(ss)\n", "\tss.position = Vector2(0.0, tdrop)\n\tskg.add_child(ss)\n"),
    ("\t_g[\"skill\"] = sn\n\t# D4 frame", "\t_g[\"skill\"] = sn\n\t_extras()\n\t# D4 frame"),
    ("\th.position = Vector2(0.0, dy_px / px_s)\n\tadd_child(h)\n", "\th.position = Vector2(0.0, dy_px / px_s)\n\t(_g[\"skg\"] as Node).add_child(h)\n"),
    ("\t\t\tdh.position = (Vector2(cx, ya) - o) / px_s\n\t\t\tadd_child(dh)\n", "\t\t\tdh.position = (Vector2(cx, ya) - o) / px_s\n\t\t\t(_g[\"skg\"] as Node).add_child(dh)\n"),
    ("\t\t(ss if ss != null and is_instance_valid(ss) else self).add_child(rt)\n", "\t\t(ss if ss != null and is_instance_valid(ss) else _g[\"skg\"] as Node2D).add_child(rt)\n"),
    ("\treturn _at(_up, nl, 8, sk_top)\n", "\treturn _at(_g[\"skg\"], nl, 8, sk_top)\n"),
    ("if rt.get_content_height() + 6.0 <= avail + 0.5: break\n\treturn true\n", "if rt.get_content_height() + 6.0 <= avail + 0.5: break\n\tawait _long_text(rt, avail)   # set 407: boss rules in a fight scroll\n\treturn my == _serial\n"),
    ("- float(_g.get(\"tdrop\", 0.0))   # r4r cont.", "- float(_g.get(\"tdrop\", 0.0)) - (_u(44.0) if fight or not _foods.is_empty() else 0.0)   # set 407: a button stands in the corner · r4r cont."),
    ("\t\tvar h: Node2D = sl.get_parent() as Node2D\n\t\tif h == null:\n\t\t\tsl.add_theme_font_override(\"font\", sl.get_theme_font(\"font\"))   # a Node2D parent cuts the theme chain → keep the font it had\n",
     "\t\tvar h: Node2D = sl.get_meta(\"hold\") if sl.has_meta(\"hold\") else null\n\t\tif h == null:\n\t\t\tvar par := sl.get_parent()\n"),
    ("\t\t\tvar i := sl.get_index()\n\t\t\tremove_child(sl)\n\t\t\tadd_child(h)\n\t\t\tmove_child(h, i)\n\t\t\th.add_child(sl)\n",
     "\t\t\tsl.set_meta(\"hold\", h)\n\t\t\tvar i := sl.get_index()\n\t\t\tpar.remove_child(sl)\n\t\t\tpar.add_child(h)\n\t\t\tpar.move_child(h, i)\n\t\t\th.add_child(sl)\n"),
    ("\t\th.position = SC.px_xform(self).affine_inverse() * p\n", "\t\th.position = SC.px_xform(h.get_parent() as CanvasItem).affine_inverse() * p\n"),
    ("\tvar n0 := get_child_count()\n", "\tvar n0 := _up.get_child_count()\n"),
    ("\tvar kids := get_children().slice(n0)\n\tadd_child(box)\n\tmove_child(box, n0)\n\tfor ch in kids:\n\t\tremove_child(ch)\n",
     "\tvar kids := _up.get_children().slice(n0)\n\t_up.add_child(box)\n\t_up.move_child(box, n0)\n\tfor ch in kids:\n\t\t_up.remove_child(ch)\n"),
    ("\t\tremove_child(box)\n\t\tsh.add_child(box)\n", "\t\t_up.remove_child(box)\n\t\tsh.add_child(box)\n"),
    ("\telif sk.get_parent() == self:\n\t\tmove_child(sk, (old_sk.get_parent() as Node).get_index() if old_sk.get_parent() != self else old_sk.get_index())\n",
     "\telif sk.get_parent() == _g[\"skg\"]:\n\t\tsk.get_parent().move_child(sk, (old_sk.get_parent() as Node).get_index() if old_sk.get_parent() != _g[\"skg\"] else old_sk.get_index())\n"),
    ("\t\taccept_event()\n\t\tprep.card.vl = L\n\t\tprep._refresh_card()\n",
     "\t\taccept_event()\n\t\tif _foodon:   # set 407: a star shows that star's skill\n\t\t\t_foodon = false\n\t\t\t_lay()\n\t\tif fight:\n\t\t\topen(_ctx, L)\n\t\t\treturn\n\t\tprep.card.vl = L\n\t\tprep._refresh_card()\n"),
    ("# ---------- open / close ----------\n", NEW + "\n# ---------- open / close ----------\n"),
])
left = re.findall(r"^\t+(?:add_child|remove_child|move_child)\(.*", done[os.path.join(root, "scripts/ui/detail_panel.gd")].decode("utf-8"), re.M)
print("on the panel itself:", [x.strip() for x in left])

patch("scripts/ui/app.gd", [
    ("[_rn_battle(runes), [] if rb != null else _rn_battle(fr)], false)", "[_rn_battle(runes), [] if rb != null else _rn_battle(fr)], false, {\"team\": team_a, \"boss\": rb})"),
    ("[_rn_battle(n), _rn_battle(fn) if x[\"b\"] is Array else []], true)",
     "[_rn_battle(n), _rn_battle(fn) if x[\"b\"] is Array else []], true,\n\t\t{\"team\": x[\"a\"], \"boss\": {\"boss\": RB.run_boss_by_id(x[\"b\"][\"boss\"]), \"k\": x[\"b\"][\"k\"]} if x[\"b\"] is Dictionary else null})"),
    ("\tvar team := []\n\tvar slot := {}\n\tfor e in RR.rn_from_compact(list):\n", "\tvar team := []\n\tvar slot := {}\n\tvar ids := {} # set 407: \"row:lane\" -> [[food id, name]] for the panel's food list\n\tfor e in RR.rn_from_compact(list):\n"),
    ("\t\t\tslot[k] = (slot.get(k, []) as Array) + [nm]\n", "\t\t\tslot[k] = (slot.get(k, []) as Array) + [nm]\n\t\t\tids[k] = (ids.get(k, []) as Array) + [[str(r[\"id\"]), nm]]\n"),
    ("\t\t\tslot[k2] = (slot.get(k2, []) as Array) + [nm + \" (คู่)\"]\n\treturn {\"team\": team, \"slot\": slot}\n",
     "\t\t\tslot[k2] = (slot.get(k2, []) as Array) + [nm + \" (คู่)\"]\n\t\t\tids[k2] = (ids.get(k2, []) as Array) + [[str(r[\"id\"]), nm + TH.ui_text(\"food_pair\")]]\n\treturn {\"team\": team, \"slot\": slot, \"ids\": ids}\n"),
    ("runes: Array, as_replay: bool) -> void:\n\tvar move := screen == \"prep\" and _can_move()",
     "runes: Array, as_replay: bool, info := {}) -> void:\n\tbattle.remember_panel() # set 407: the fight's panel stands where the shop's stands; read it before anything moves\n\tbattle.fight_info = info\n\tvar move := screen == \"prep\" and _can_move()"),
    ("\t\tfull.append({\"team\": d[\"team\"], \"slot\": sl})\n",
     "\t\tvar il := {}\n\t\tfor k in d.get(\"ids\", {}):\n\t\t\til[\"%d:%s\" % [i, k]] = d[\"ids\"][k]\n\t\tfull.append({\"team\": d[\"team\"], \"slot\": sl, \"ids\": il})\n"),
    ("# ---------- the win rune offer (7a) ----------\n",
     "func foods_on(u: Dictionary) -> Array: # set 407: = runes_on with the ids: [[food id, name]]\n\tvar out := []\n\tfor id in P[\"rn\"][\"bag\"]:\n\t\tfor pr in [[RR.rn_unit_of(P, id), \"\"], [RR.rn_unit_of(P, id, true), TH.ui_text(\"food_pair\")]]:\n\t\t\tif pr[0] != null and is_same(pr[0], u):\n"
     "\t\t\t\tvar rec: Variant = RR.rn_rec(id)\n\t\t\t\tout.append([str(id), (str(rec[\"name\"]) if rec is Dictionary else str(id)) + pr[1]])\n\treturn out\n\n# ---------- the win rune offer (7a) ----------\n"),
])

patch("scripts/ui/battle.gd", [
    ("\t\tview.team_board = _team\n\t\tview.place_cells()\n", "\t\tview.team_board = _team\n\t\tview.place_cells()\n\t_follow_pick()\n"),
    ("func _cycle_speed() -> void:\n", '''# ---------- set 407: the tapped unit's details = the shop's panel (detail_panel.gd, fight mode): own right, foe left ----------
var fight_info := {} # {"team": your entries at the start (perm), "boss": {"boss", "k"} | null} (app._show_battle)
var slot_foods := {} # "side:row:lane" -> [[food id, name]]
var _first := {}     # uids that stood there at the start (a summoned one wears nothing)
var _fp: Control = null

func remember_panel() -> void:
	_panel().remember()

func _panel() -> Control:
	if _fp == null:
		_fp = load("res://scripts/ui/detail_panel.gd").new()
		_fp.fight = true
		_fp.setup(app.prep)
		_fp.name = "FightPanel"
		add_child(_fp)
		move_child(_fp, live.get_index()) # over the marks, under the result card
	return _fp

func _boss_of(v: Dictionary) -> Variant: # {"boss", "k"} when this unit is the round's boss (the unit itself carries no mark)
	var b: Variant = fight_info.get("boss")
	return b if b is Dictionary and int(v["side"]) == 1 and b.get("boss") is Dictionary and str(b["boss"].get("id")) == str(v["id"]) else null

func _follow_pick() -> void:
	var fp := _panel()
	var uid: int = _team.picked
	if uid >= 0 and (result_box.visible or not view.units.has(uid)):
		_team.picked = -1
		uid = -1
	if uid < 0:
		if view.picked != null:
			view.set_picked(null) # else the next tap on the same unit would only clear this
		if fp.visible:
			fp.close()
	elif not fp.visible or fp.uid() != uid:
		var v: Dictionary = view.units[uid]
		var at := "%d:%d:%d" % [v["side"], v["row"], v["lane"]]
		var own: bool = int(v["side"]) == 0 and _first.has(uid)
		var perm := {}
		for e in (fight_info.get("team") if own and fight_info.get("team") is Array else []):
			if e is Dictionary and int(e.get("row", -1)) == int(v["row"]) and int(e.get("lane", -1)) == int(v["lane"]) and e.get("perm") is Dictionary:
				perm = e["perm"]
		fp.show_unit(v, view.cm[v["id"]], slot_foods.get(at, []) if own else [], perm, _boss_of(v), _team)
	if uid >= 0 and (view.picked == null or int(view.picked) != uid):
		view.set_picked(uid) # a tap on the body beside its slot: the ring goes to the unit of the panel
	var r: Rect2 = fp.get_global_rect() if fp.visible else Rect2()
	_team.block = r
	_team.set_hole(r if fp.modulate.a > 0.0 else Rect2())

func _cycle_speed() -> void:
'''),
    ("\tview.load_result(res, charmap)\n", "\tview.load_result(res, charmap)\n\t_first = {}\n\tfor k in view.units:\n\t\t_first[int(k)] = true\n"),
    ("\tslot_runes = {}\n", "\tslot_runes = {}\n\tslot_foods = {}\n"),
    ("\t\tfor key in d[\"slot\"]:\n", "\t\tslot_foods.merge(d.get(\"ids\", {}))\n\t\tfor key in d[\"slot\"]:\n"),
    ("func show_result(d: Dictionary) -> void:\n", "func show_result(d: Dictionary) -> void:\n\tunpick() # set 407: the panel closes, taps on the result card no longer reach the board\n"),
])

WORDS = [("fallen", "ล้มแล้ว", "Fallen"), ("food_pair", " (คู่)", " (pair)"),
         ("st_burnon", "โดนดาเมจ {n} / วิ", "Takes {n} damage / s"), ("st_shockon", "โดนดาเมจไม่สนเกราะ {n}", "Takes {n} damage, ignores armor"),
         ("st_stun", "มึนงง เหลือ {t} วิ", "Stunned, {t} s left"),
         ("st_hitAmp", "พลังโจมตีแรงขึ้น {n}%", "Attack damage +{n}%"), ("st_burnAmp", "ไฟแรงขึ้น {n}%", "Burn damage +{n}%"), ("st_shockAmp", "สายฟ้าแรงขึ้น {n}%", "Shock damage +{n}%"),
         ("st_armorAmp", "เกราะที่ได้รับเพิ่ม {n}%", "Armor gained +{n}%"), ("st_healAmp", "ฮีลที่ได้รับเพิ่ม {n}%", "Healing received +{n}%"), ("st_cdAmp", "ผลลดคูลดาวน์เพิ่ม {n}%", "Cooldown cuts +{n}%"),
         ("st_healToAtk", "ฮีลแปลงเป็นพลังโจมตี {n}%", "{n}% of healing turns into attack"),
         ("st_dmgTaken", "โดนดาเมจตีแรงขึ้น {n}%", "Takes {n}% more attack damage"), ("st_burnTaken", "โดนไฟแรงขึ้น {n}%", "Takes {n}% more burn damage"), ("st_shockTaken", "โดนสายฟ้าแรงขึ้น {n}%", "Takes {n}% more shock damage")]
for f, col, extra in (("ui_th", 1, []), ("ui_en", 2, [("cd", "", "Cooldown")])):
    p, crlf, t = src("data/%s.json" % f); have = json.loads(t)
    add = [(w[0], w[col]) for w in WORDS + extra]; assert not [k for k, _ in add if k in have], [k for k, _ in add if k in have]
    i = t.rindex("\n}"); t = t[:i] + "".join(',\n%s: %s' % (json.dumps(k), json.dumps(v, ensure_ascii=False)) for k, v in add) + t[i:]; json.loads(t)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")

for p, b in done.items():
    open(p, "wb").write(b)
print("patched", len(done))
