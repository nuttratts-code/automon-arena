# set 407n: owner's fixes after the second play test. python -I p19d.py <game root>   (after p19a.py + p19b.py + p19c.py)
# Every file is patched from its *.bak-s407n copy (made on the first run). Undo = put those copies back.
import os, shutil, sys

root = sys.argv[1]
done = {}


def patch(rel, edits):
    p = os.path.join(root, rel); bak = p + ".bak-s407n"
    if not os.path.exists(bak): shutil.copy2(p, bak)
    raw = open(bak, "rb").read().decode("utf-8")
    crlf = "\r\n" in raw; t = raw.replace("\r\n", "\n")
    for old, new in edits:
        assert t.count(old) == 1, (rel, t.count(old), old[:110])
        t = t.replace(old, new)
    done[p] = (t.replace("\n", "\r\n") if crlf else t).encode("utf-8")


patch("scripts/ui/battle_team.gd", [
    # ---- upper row: tags + bars 16 px lower, the front row's red line goes with them
    ("const EDGE8 := [", "const BACK_DN := 16.0          # set 407n (owner A3): tags + bars of the upper row stand this much lower, they covered the faces\nconst EDGE8 := ["),
    ("func _bar_rect(v: Dictionary) -> Variant:", """func _bar_y(v: Dictionary, low: float) -> float:   # top of the HP bar (low = front edge of the shadow) · a boss on several cells stands between the rows: not moved
	var cl: Variant = v.get("cells")
	var back := int(v["lane"]) == 0 and not (cl is Array and (cl as Array).size() > 1)
	return roundf(low - HP_H + (BACK_DN / D407 if back else 0.0))

func _bar_rect(v: Dictionary) -> Variant:"""),
    ("roundf(low.y - HP_H), BAR_W, HP_H + 3.0)", "_bar_y(v, low.y), BAR_W, HP_H + 3.0)"),
    ("\tvar y0 := roundf(low.y - HP_H)\n", "\tvar y0 := _bar_y(v, low.y)\n"),
    (").y + 19.0 / D407)   # the owner's red line:", ").y + (19.0 + BACK_DN) / D407)   # the owner's red line (407n: goes down with the upper row's bars):"),
    # ---- shield under the last tag
    ("\t\tvar sr := Rect2(x0 + BAR_W - ss * 0.35, y0 + HP_H * 0.5 - ss * 0.5, ss, ss)\n",
     "\t\tvar sr := Rect2(x0 + BAR_W - ss * 0.35, y0 - 5.0 / D407, ss, ss)   # set 407n (owner S1): starts under the stat tags (the picture has 4 empty px on top)\n"),
    # ---- shock before burn (field + page 2 of the panel)
    ("\tif float(v.get(\"burn\", 0.0)) > 0.0: out.append([\"burn\", R_num(float(v[\"burn\"]))])\n\tif float(v.get(\"shock\", 0.0)) > 0.0: out.append([\"shock\", R_num(float(v[\"shock\"]))])\n",
     "\tif float(v.get(\"shock\", 0.0)) > 0.0: out.append([\"shock\", R_num(float(v[\"shock\"]))])   # set 407n (owner B1): shock before burn\n\tif float(v.get(\"burn\", 0.0)) > 0.0: out.append([\"burn\", R_num(float(v[\"burn\"]))])\n"),
])

patch("scripts/ui/detail_panel.gd", [
    ("\t\t\tvar k: String = [\"burn\", \"shock\"][i]\n", "\t\t\tvar k: String = [\"shock\", \"burn\"][i]   # set 407n (owner B1)\n"),
])

# ---- one tribe count for shop and fight
patch("scripts/ui/app.gd", [
    ("func view_map(b: Variant) -> Dictionary:\n", """# set 407n: creatures of each tribe as the fight counts them (battle.gd, the "start" part): one per id, tribes given by foods too,
# a tribe flag adds only to a tribe that stands there. units = build_team / equip_runes output
static func tribe_counts(units: Array, more: Array) -> Dictionary:
	var counts := {}
	for t in R.mod("rules")["TRIBES"]: counts[t] = 0.0
	var seen := {}
	for u in units:
		if seen.has(u["id"]): continue
		seen[u["id"]] = true
		var ts := [u["tribe"]]
		ts.append_array(u["extraTribes"] if u.get("extraTribes") is Array else [])
		for t in ts: counts[t] = float(counts.get(t, 0.0)) + 1.0
	for x in more:
		if float(counts.get(x["tribe"], 0.0)) > 0.0: counts[x["tribe"]] += float(x["count"])
	return counts

func board_tribes(st: Dictionary) -> Dictionary:   # the shop's board, foods on it
	var ents := SH.team_entries(st)
	var ps := player_side(ents, RR.rn_compact(st), 0.0)
	return T.count_tribes(ents, cm) if ps.has("error") else tribe_counts(ps["units"], ps["opts"].get("tribeExtra", []))

func view_map(b: Variant) -> Dictionary:
"""),
    ("\tbattle.tribe_more = [ps.get(\"opts\", {}).get(\"tribeExtra\", []), fo.get(\"opts\", {}).get(\"tribeExtraB\", [])] # set 407m: foods that count as creatures of a tribe\n",
     "\tbattle.tribe_n = [{}, {}] if ps.has(\"error\") or fo.has(\"error\") else [tribe_counts(ps[\"units\"], ps[\"opts\"].get(\"tribeExtra\", [])), tribe_counts(fo[\"units\"], fo[\"opts\"].get(\"tribeExtraB\", []))] # set 407n: tribes of both sides, foods in\n"),
])

patch("scripts/ui/battle.gd", [
    ("var tribe_more := [[], []] # [own, foe]: what foods add to a tribe (app.show_result_of)", "var tribe_n := [{}, {}] # [own, foe]: creatures of each tribe, foods in (app.show_result_of)"),
    ("\t\tvar ents: Array = fight_info[\"team\"] if i == 0 and fight_info.get(\"team\") is Array else view.units.values().filter(func(v: Dictionary) -> bool: return int(v[\"side\"]) == i)\n\t\t_cols[i].fill(ents, view.cm, on[i], tribe_more[i])\n",
     "\t\t_cols[i].fill(tribe_n[i], on[i])\n"),
])

patch("scripts/ui/tribe_col.gd", [
    ("const T := preload(\"res://scripts/team.gd\")\n", ""),
    ("func fill(ents: Array, cm: Dictionary, st: Dictionary, more: Array) -> void:\n\tcounts = T.count_tribes(ents, cm)\n\tfor x in more:   # a food counts only for a tribe that stands there (battle.gd)\n\t\tif float(counts.get(x[\"tribe\"], 0.0)) > 0.0: counts[x[\"tribe\"]] += float(x[\"count\"])\n",
     "func fill(n: Dictionary, st: Dictionary) -> void:   # n = app.tribe_counts\n\tcounts = n\n"),
])

patch("scripts/ui/prep.gd", [
    ("\tvar entries := SH.team_entries(st)\n\tvar counts := T.count_tribes(entries, app.cm)\n", "\tvar entries := SH.team_entries(st)\n\tvar counts: Dictionary = app.board_tribes(st)   # set 407n (owner A1): foods that add to a tribe count here too, as in the fight\n"),
])

patch("scripts/ui/popups.gd", [
    ("\tvar counts := T.count_tribes(SH.team_entries(st), app.cm)\n\treturn [counts, T.tribe_steps(counts)]\n", "\tvar counts: Dictionary = app.board_tribes(st)   # set 407n: = the shop's tribe column\n\treturn [counts, T.tribe_steps(counts)]\n"),
])

for p, b in done.items(): open(p, "wb").write(b)
print("p19d ok:", len(done), "files")
