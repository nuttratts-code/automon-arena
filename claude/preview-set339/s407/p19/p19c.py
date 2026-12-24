# set 407m: owner's fixes after the play test. python -I p19c.py <game root>   (after p19a.py + p19b.py)
# Every file is patched from its *.bak-s407m copy (made on the first run). Undo = put those copies back, delete tribe_col.gd.
import os, shutil, sys

root = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
done = {}


def patch(rel, edits):
    p = os.path.join(root, rel); bak = p + ".bak-s407m"
    if not os.path.exists(bak): shutil.copy2(p, bak)
    raw = open(bak, "rb").read().decode("utf-8")
    crlf = "\r\n" in raw; t = raw.replace("\r\n", "\n")
    for old, new in edits:
        assert t.count(old) == 1, (rel, t.count(old), old[:110])
        t = t.replace(old, new)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")


# ---- fallen = dark and still
patch("scripts/ui/stage3d.gd", [
    ("\t\tif is_instance_valid(s) and s.has_meta(\"idle\"):\n\t\t\tvar a: Array = s.get_meta(\"idle\")",
     "\t\tif is_instance_valid(s) and s.has_meta(\"idle\") and g[id].get(\"down\") != true:   # set 407m (owner): a fallen one stays in the picture it fell in\n\t\t\tvar a: Array = s.get_meta(\"idle\")"),
    ("\t# alpha-cut sprites vanish below half alpha: a fallen unit is darkened instead of faded\n",
     "\tv[\"down\"] = down\n\tif down and v.get(\"flash\") is Tween:   # set 407m: a skill flash still running ended in LIT, the fallen one stayed bright\n\t\t(v[\"flash\"] as Tween).kill()\n\t\tv.erase(\"flash\")\n\t# alpha-cut sprites vanish below half alpha: a fallen unit is darkened instead of faded\n"),
    ("\tvar s: Sprite3D = v[\"spr\"]\n\tif s.modulate != LIT:\n\t\treturn\n\tvar tw := s.create_tween()\n",
     "\tvar s: Sprite3D = v[\"spr\"]\n\tif s.modulate != LIT or v.get(\"down\") == true:\n\t\treturn\n\tif v.get(\"flash\") is Tween: (v[\"flash\"] as Tween).kill()   # two skills in one picture = two flashes, only one was known to set_down\n\tvar tw := s.create_tween()\n\tv[\"flash\"] = tw\n"),
])

# ---- marks: buffs on top, one edge for symbols and numbers, numbers centred by their own ink, no buffs that come from a tribe
patch("scripts/ui/battle_team.gd", [
    ("const SHIELD_DOT := 5.0 ", "const DIG_MID := 0.349         # middle of a digit above its baseline / font size (IBM Plex Mono); the font's ascent - descent holds the Thai fallback's\nconst EDGE8 := [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2(-0.7, 0.7), Vector2(0.7, 0.7)]   # 1 px edge of symbols and numbers\nconst SHIELD_DOT := 5.0 "),
    ("\tvar end := box.position.y + line * num.size() + (_px407(22.0) if not ef.is_empty() else 0.0)\n",
     "\tvar top := 0 if ef.is_empty() else 1   # set 407m (owner): buffs / debuffs = the first line, burn and shock under them\n\tvar end := box.position.y + line * (num.size() + top) - _px407(2.0)\n"),
    ("\t\tvar cy := y0 + _px407(11.0) + line * i\n", "\t\tvar cy := y0 + _px407(11.0) + line * (i + top)\n"),
    ("\tvar cy0 := y0 + _px407(1.0) + line * num.size()\n", "\tvar cy0 := y0 + _px407(1.0)\n"),
    ("\tfor dv in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2(-0.7, 0.7), Vector2(0.7, 0.7)]:\n\t\tci.draw_texture_rect(tx, Rect2(r.position + dv * w, r.size), false, MK_DARK)\n",
     "\tfor dv in EDGE8: ci.draw_texture_rect(tx, Rect2(r.position + dv * w, r.size), false, MK_DARK)\n"),
    ("\tvar p := Vector2(_sn407(at.x), _sn407(at.y + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5))\n\tci.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 2, MK_DARK)\n",
     "\tvar p := Vector2(_sn407(at.x), _sn407(at.y + DIG_MID * fs))\n\tvar w := _px407(1.0)\n\tfor dv in EDGE8: ci.draw_string(f, p + dv * w, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MK_DARK)   # set 407m: the edge of the symbols (the font's own outline was half hidden under the digit)\n"),
    ("\t_outlined(\"armor\", Rect2(_sn407(sr.position.x), _sn407(sr.position.y), _px407(27.0), _px407(27.0)), Color(\"#a9c8ee\"), _ic_layer)\n",
     "\tvar box := Rect2(_sn407(sr.position.x), _sn407(sr.position.y), _px407(27.0), _px407(27.0))   # the drawn shield: the number is centred on it\n\t_outlined(\"armor\", box, Color(\"#a9c8ee\"), _ic_layer)\n\tvar w1 := _px407(1.0)\n"),
    ("\t\tvar x := sr.get_center().x - head * 0.5\n", "\t\tvar x := box.get_center().x - head * 0.5\n"),
    ("_sn407(sr.get_center().y + (f.get_ascent(8) - f.get_descent(8)) * 0.5))\n\t\t\tif pass_ == 0: _ic_layer.draw_string_outline(f, p, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, MK_DARK)\n",
     "_sn407(box.get_center().y + DIG_MID * 8.0))\n\t\t\tif pass_ == 0:\n\t\t\t\tfor dv in EDGE8: _ic_layer.draw_string(f, p + dv * w1, t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, MK_DARK)\n"),
    ("\tif block.has_point(p): return   # set 407: the open detail panel takes its own taps\n",
     "\tif block.has_point(p): return   # set 407: the open detail panel takes its own taps\n\tfor r in keep_out:   # set 407m: the tribe columns too\n\t\tif (r as Rect2).has_point(p): return\n"),
    ("func set_hole(r: Rect2) -> void:", "var keep_out: Array = []   # set 407m: more places with their own taps\nfunc set_hole(r: Rect2) -> void:"),
    ("func _effects(v: Dictionary) -> Array:   # buffs + debuffs in arrival order: [key, icon, buff?, ring, tip, plus?]\n",
     "var _tbres: Variant = null\nvar _tbamp := {}   # uid -> {stat key: the part a tribe gives}\nfunc _tribe_part(v: Dictionary, key: String) -> float:   # set 407m (owner): the tribe column shows the tribe's buffs, the creatures only their other ones\n\tif not is_same(_tbres, view.result):\n\t\t_tbres = view.result\n\t\t_tbamp = {}\n\t\tvar RL: Dictionary = (load(\"res://scripts/rules.gd\") as GDScript).RULES()\n\t\tfor e in view.events:\n\t\t\tif e[\"k\"] != \"start\": continue\n\t\t\tfor u in e[\"units\"]:   # whoever comes in later gets no tribe buff (battle.gd)\n\t\t\t\tvar on: Dictionary = e[\"tribes\"][int(u[\"side\"])]\n\t\t\t\tvar amp := {}\n\t\t\t\tfor q in [[\"วายุ\", \"dmgPct\", \"hitAmp\"], [\"สายฟ้า\", \"shockDmgPct\", \"shockAmp\"]]:\n\t\t\t\t\tvar at: int = RL[\"tribeSteps\"].map(func(n): return float(n)).find(float(on.get(q[0], 0.0)))\n\t\t\t\t\tvar li: Variant = RL[\"tribeBonus\"].get(q[0], {}).get(q[1])\n\t\t\t\t\tif at >= 0 and li is Array and at < li.size(): amp[q[2]] = float(li[at])\n\t\t\t\t_tbamp[int(u[\"uid\"])] = amp\n\t\t\tbreak\n\treturn float(_tbamp.get(int(v[\"uid\"]), {}).get(key, 0.0))\n\nfunc _effects(v: Dictionary) -> Array:   # buffs + debuffs in arrival order: [key, icon, buff?, ring, tip, plus?]\n"),
    ("\t\t\tvar val := float(st.get(bk[0], 0.0)) if st.get(bk[0]) is float or st.get(bk[0]) is int else 0.0\n\t\t\tif val > 0.0: now.append([bk[0], bk[1], true,",
     "\t\t\tvar val := float(st.get(bk[0], 0.0)) if st.get(bk[0]) is float or st.get(bk[0]) is int else 0.0\n\t\t\tval -= _tribe_part(v, bk[0])\n\t\t\tif val > 0.001: now.append([bk[0], bk[1], true,"),
])

# ---- the panel: page 2 and its button in the same order
patch("scripts/ui/detail_panel.gd", [
    ("\t\t\tfor q in _nums(): _rowsd.append({\"y\": y, \"num\": q}); y += _u(32.0)\n\t\t\tfor e in _effs(): _rowsd.append({\"y\": y, \"eff\": e}); y += _u(32.0)\n",
     "\t\t\tfor e in _effs(): _rowsd.append({\"y\": y, \"eff\": e}); y += _u(32.0)   # set 407m (owner D1): buffs first, as on the field\n\t\t\tfor q in _nums(): _rowsd.append({\"y\": y, \"num\": q}); y += _u(32.0)\n"),
    ("\t\tvar on := _nums().map(func(q: Array) -> String: return q[0])\n\t\tfor i in 2:\n",
     "\t\tvar on := _nums().map(func(q: Array) -> String: return q[0])\n\t\tvar ef := _effs()\n\t\tvar bx := _u(10.0) if ef.is_empty() else _u(35.0)\n\t\tfor i in 2:\n"),
    ("Rect2(r.position.x + _u(10.0) + _u(24.0) * i, cy - _u(10.0), _u(20.0), _u(20.0)), BTM.MK_COL[k]", "Rect2(r.position.x + bx + _u(24.0) * i, cy - _u(10.0), _u(20.0), _u(20.0)), BTM.MK_COL[k]"),
    ("\t\tvar ef := _effs()\n\t\tif not ef.is_empty(): _bt._mkchip(Rect2(r.position.x + _u(59.0),", "\t\tif not ef.is_empty(): _bt._mkchip(Rect2(r.position.x + _u(11.0),"),
])

# ---- the tribe columns
patch("scripts/ui/battle.gd", [
    ("func remember_panel() -> void:\n", """# ---------- set 407m (owner A2 B1): the shop's tribe column, own side left, foe right (tribe_col.gd) ----------
var _cols := []            # [own, foe]
var tribe_more := [[], []] # [own, foe]: what foods add to a tribe (app.show_result_of)
var _col_y := 136.0        # = the shop's column (read before the arena moves)
var _away := 0.0           # 0 in place … 1 past the screen edge (slide)

func _tribe_cols() -> void:   # a new match
	if _cols.is_empty():
		for i in 2:
			var c: Button = load("res://scripts/ui/tribe_col.gd").new()
			c.setup(app.prep, i == 1)
			c.pick_tribe.connect(func(t: String) -> void: app.popups.open_fight_tribe(t, c.counts, c.steps))
			add_child(c)
			move_child(c, live.get_index()) # over the field, under the result card
			_cols.append(c)
	var on: Array = [{}, {}]
	for e in view.events:
		if e["k"] == "start":
			on = e["tribes"]
			break
	for i in 2:
		var ents: Array = fight_info["team"] if i == 0 and fight_info.get("team") is Array else view.units.values().filter(func(v: Dictionary) -> bool: return int(v["side"]) == i)
		_cols[i].fill(ents, view.cm, on[i], tribe_more[i])
	_place_cols()

func _place_cols() -> void:   # the panel stands on a part of the column of its side: that column is off as long as it is open
	var fp := _panel()
	var side := -1
	if fp.visible and _team != null and view.units.has(_team.picked): side = int(view.units[_team.picked]["side"])
	var out: Array = []
	for i in _cols.size():
		var c: Button = _cols[i]
		c.visible = c._list.get_child_count() > 0 and side != 1 - i
		c.global_position = Vector2((get_viewport_rect().size.x - c.size.x + _away * 40.0) if i == 1 else -_away * 40.0, _col_y)
		if c.visible: out.append(c.area())
	if _team != null: _team.keep_out = out

func remember_panel() -> void:
	if app.prep.is_visible_in_tree() and app.prep.tribe_btn != null: _col_y = app.prep.tribe_btn.global_position.y
"""),
    ("\tARENA.slide(tray_hold, p * (tray_hold.size.y + 16.0))\n", "\tARENA.slide(tray_hold, p * (tray_hold.size.y + 16.0))\n\t_away = p\n"),
    ("\t\tview.place_cells()\n\t_follow_pick()\n", "\t\tview.place_cells()\n\t_follow_pick()\n\t_place_cols()\n"),
    ("\t\t_first[int(k)] = true\n\t_place_runes(runes)\n", "\t\t_first[int(k)] = true\n\t_tribe_cols()\n\t_place_runes(runes)\n"),
])

patch("scripts/ui/app.gd", [
    ("\tif ps.has(\"error\") or fo.has(\"error\"):\n\t\treturn result\n", "\tbattle.tribe_more = [ps.get(\"opts\", {}).get(\"tribeExtra\", []), fo.get(\"opts\", {}).get(\"tribeExtraB\", [])] # set 407m: foods that count as creatures of a tribe\n\tif ps.has(\"error\") or fo.has(\"error\"):\n\t\treturn result\n"),
])

patch("scripts/ui/popups.gd", [
    ("func open(k: String, a: Variant = null) -> void:\n", "var fight_now: Variant = null # set 407m: [counts, steps] of the side whose tribe was tapped in the fight, null = the shop's board\nfunc open_fight_tribe(t: String, counts: Dictionary, steps: Dictionary) -> void:\n\tfight_now = [counts, steps]\n\topen(\"tribe\", t)\n\nfunc open(k: String, a: Variant = null) -> void:\n"),
    ("\t\tkind = \"\"\n\t\targ = null)\n", "\t\tkind = \"\"\n\t\tfight_now = null\n\t\targ = null)\n"),
    ("func _tribe_now(st: Dictionary) -> Array:\n", "func _tribe_now(st: Dictionary) -> Array:\n\tif fight_now != null: return fight_now\n"),
    ("\textra.append(_btn(TH.ui_text(\"back\"), func() -> void: open(\"tribes\"), \"PopBack\"))\n\textra.append(_btn(TH.ui_text(\"highlight\"),", "\tif fight_now == null: extra.append(_btn(TH.ui_text(\"back\"), func() -> void: open(\"tribes\"), \"PopBack\")) # set 407m: a fight has no list and no board to mark\n\tif fight_now == null: extra.append(_btn(TH.ui_text(\"highlight\"),"),
])

done[os.path.join(root, "scripts/ui/tribe_col.gd")] = open(os.path.join(here, "tribe_col.gd"), "rb").read()
for p, b in done.items(): open(p, "wb").write(b)
print("p19c ok:", len(done), "files")
