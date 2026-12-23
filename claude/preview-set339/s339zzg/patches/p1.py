# set 339zzg step 1: windows + words
import io, re, json, collections
from lib import *

# --- pop.gd
s = rd('scripts/ui/pop.gd')
s = sub(s, 'const TH := preload("res://scripts/ui/theme.gd")\n', 'const TH := preload("res://scripts/ui/theme.gd")\nconst SKIN := preload("res://scripts/ui/pop_skin.gd")\n')
s = sub(s, 'var _body: VBoxContainer\n', 'var _body: VBoxContainer\nvar _frame: Control # set 339zo: painted plate (pop_skin.gd)\n')
s = sub(s, '    mouse_filter = Control.MOUSE_FILTER_STOP\n    var dim', '    mouse_filter = Control.MOUSE_FILTER_STOP\n    z_index = SKIN.Z # over the 3D shop / bench cards (z 1-2)\n    theme = TH.as_dark(TH.build) # dark plate in both themes (owner A1)\n    var dim')
s = sub(s, '''    var st := TH.box(TH.c("panel"), TH.c("line"), 14, 1, 14, 12)
    st.shadow_color = Color(0, 0, 0, 0.35)
    st.shadow_size = 16
    _panel.add_theme_stylebox_override("panel", st)
''', '')
s = sub(s, '    _panel.add_child(_scroll)\n', '''    _panel.add_child(_scroll)
    SKIN.scrollbar(_scroll)
    _frame = SKIN.frame(_panel, 14.0, 12.0)
''')
s = sub(s, '    _panel.custom_minimum_size = Vector2(w, h)\n', '    _frame.texture = SKIN.POP_780 if wide else SKIN.POP_560\n    _panel.custom_minimum_size = Vector2(w, h)\n')
s = sub(s, '    _body.add_child(acts)\n', '    _body.add_child(acts)\n    SKIN.buttons(_body)\n')
s = sub(s, 'static func head(title: String, sub: String = "", icon: Control = null) -> Control:', '# tag = a control right after the title (the food page: the rarity word in its colour)\nstatic func head(title: String, sub: String = "", icon: Control = null, tag: Control = null) -> Control:')
s = sub(s, '    v.add_child(TH.label(title, 18, "ink", "display_b"))\n', '''    var tl := TH.label(title, 18, "ink", "display_b")
    if tag == null:
        v.add_child(tl)
    else:
        var th := HBoxContainer.new()
        th.add_theme_constant_override("separation", 8)
        th.add_child(tl)
        tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        th.add_child(tag)
        v.add_child(th)
''')
wr('scripts/ui/pop.gd', s)

# --- pop_skin.gd: thin scrollbar
s = rd('scripts/ui/pop_skin.gd').rstrip('\n') + tabs('''

# 339zzg: a thin light thumb without a track (the grey default bar was the widest thing in a window)
static func scrollbar(sc: ScrollContainer) -> void:
    var bar := sc.get_v_scroll_bar()
    bar.custom_minimum_size.x = 4
    for k in ["scroll", "scroll_focus"]:
        bar.add_theme_stylebox_override(k, StyleBoxEmpty.new())
    for k in [["grabber", 0.28], ["grabber_highlight", 0.5], ["grabber_pressed", 0.6]]:
        var st := StyleBoxFlat.new()
        st.bg_color = Color(INK, k[1])
        st.content_margin_left = 2
        st.content_margin_right = 2
        bar.add_theme_stylebox_override(k[0], st)
''')
wr('scripts/ui/pop_skin.gd', s)

# --- theme.gd: food word
s = rd('scripts/ui/theme.gd')
s = sub(s, '        var d: Variant = _json("res://data/labels.json")\n', '        var d: Variant = _json("res://data/labels.json", true)\n')
s = sub(s, 'static func _json(path: String) -> Variant:', '''# 339zzg (owner C1): the player reads "food", never "rune". Game texts (labels.json, scripts/runrunes.gd, scripts/shop.gd) keep
# the old word until the port changes both cores at once: it is swapped where a text reaches the screen.
static func food(t: String) -> String:
    return t.replace("รูน", "อาหาร")

static func _json(path: String, as_food: bool = false) -> Variant:''')
s = sub(s, '    return JSON.parse_string(f.get_as_text())', '    return JSON.parse_string(food(f.get_as_text()) if as_food else f.get_as_text())')
wr('scripts/ui/theme.gd', s)

# --- unit_view.gd: card tribe icon, top left
s = rd('scripts/ui/unit_view.gd')
m = re.search(r'\t\t\tvar b := SHAPE\.make\(sp\[0\], sp\[1\], maxf\(10\.0, px \* 0\.3\)\)\r?\n(\t\t\tb\.[^\n]*\n)+', s)
assert m
s = s[:m.start()] + tabs('''            var h := maxf(14.0, px * 0.375) # set 339zo C1: card icon, top left as on the shop card
            var b := SC.tribe_icon(str(c.get("tribe")), h)
            b.position = Vector2(1, 1)
            b.size = Vector2(h, h)
''') + s[m.end():]
wr('scripts/ui/unit_view.gd', s)

# --- popups.gd
s = rd('scripts/ui/popups.gd')
s = sub(s, 'const SHAPE := preload("res://scripts/ui/shape.gd")\n', 'const SC := preload("res://scripts/ui/shop_card.gd")\nconst CARD := preload("res://scenes/shop_card.tscn")\nconst TRIBE_EN := preload("res://scripts/ui/detail_panel.gd").TRIBE_EN\n')
s = sub(s, 'func refresh() -> void:\n', 'func refresh() -> void:\n    TH.as_dark(_refresh) # set 339zo A1: dark plate in both themes\n\nfunc _refresh() -> void:\n')
s = sub(s, '''    if kind == "shop": # 339zt: only this window has English words so far
        var x := pop.find_child("PopClose", true, false) as Button
        if x != null:
            x.text = TH.ui_text("shop_close")
''', '')
a = s.index('const RAR_EN := '); b = s.index('# ---------- runes ----------')
s = s[:a] + tabs('''const RAR_EN := {"ธรรมดา": "Common", "ไม่ธรรมดา": "Uncommon", "หายาก": "Rare", "หายากมาก": "Epic", "ตำนาน": "Legendary"} # 339zt (owner E1)
const RAR_TOK := {"ธรรมดา": "mute", "ไม่ธรรมดา": "r-unc", "หายาก": "r-rare", "หายากมาก": "r-epic", "ตำนาน": "r-legend"}

static func rar_name(r: String) -> String:
    return str(RAR_EN.get(r, r)) if TH.lang == "en" else r

static func tribe_name(t: Variant) -> String:
    return str(TRIBE_EN.get(str(t), t)) if TH.lang == "en" else str(t)

# a cell of a number table: fixed width, centred
func _cell(t: String, col: String, w: float, key: String = "body") -> Label:
    var l := TH.label(t, 14, col, key)
    l.custom_minimum_size.x = w
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    return l

# 339zzg: the odds as a table (TFT): this level and the next three, the current row lit
func _shop() -> Array:
    var lv := SH.shop_lv_of(app.P)
    var top := SH.shop_levels()
    var from := maxf(1.0, minf(lv, top - 3.0))
    var box := VBoxContainer.new()
    box.name = "ShopOdds"
    box.add_theme_constant_override("separation", 2)
    var hd := HBoxContainer.new()
    hd.add_theme_constant_override("separation", 0)
    hd.add_child(_cell("Lv", "mute", 52, "body_b"))
    hd.add_child(_cell(TH.ui_text("g_from_round"), "mute", 80, "body_b"))
    for r in SH.odds_at(lv):
        hd.add_child(_cell(rar_name(r), RAR_TOK.get(r, "mute"), 80, "body_b"))
    box.add_child(hd)
    for i in 4:
        var l := from + i
        if l > top:
            break
        var on := l == lv
        var pc := PanelContainer.new()
        pc.name = "OddsLv%d" % int(l)
        var st := StyleBoxFlat.new()
        st.bg_color = Color(1, 1, 1, 0.09 if on else 0.0)
        st.content_margin_top = 4
        st.content_margin_bottom = 4
        pc.add_theme_stylebox_override("panel", st)
        var h := HBoxContainer.new()
        h.add_theme_constant_override("separation", 0)
        h.add_child(_cell(_n(l), "ink" if on else "mute", 52, "body_b"))
        var rd := 1.0
        while rd < 99.0 and SH.lv_for_round(rd) < l:
            rd += 1.0
        h.add_child(_cell(_n(rd), "ink" if on else "mute", 80))
        var odds := SH.odds_at(l)
        for r in odds:
            var v := float(odds[r])
            h.add_child(_cell(_n(v) + "%" if v > 0.0 else "–", ("ink" if r == "ธรรมดา" else str(RAR_TOK.get(r, "ink"))) if on and v > 0.0 else "mute", 80, "body_b" if on else "body"))
        pc.add_child(h)
        box.add_child(pc)
    return [Pop.head(TH.ui_text("g_odds_title")), box]

''') + s[b:]
s = func(s, '_rar_th', '''
func _rar_th(r: String) -> String:
    for p in R.mod("stage")["RUNE_RARITY"]:
        if p[0] == r:
            return rar_name(str(p[1]))
    return r

static func _rar_tok(r: String) -> String:
    return "r-legend" if r == "legend" else "r-rare" if r == "rare" else "mute"
''')
s = sub(s, '        return "เผ่า" + str(r.get("tribe"))', '        return TH.ui_text("tribe_name", {"t": tribe_name(r.get("tribe"))})')
s = sub(s, '''            var nm := TH.label("%s%s %s" % [r["name"], " ×%s" % _n(e[1]) if e[1] > 1.0 else "", _rar_th(str(r["rarity"]))], 14, "ink", "body_b")
            nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
            v.add_child(nm)
''', '''            var nl := HBoxContainer.new() # set 402 spot 4 A1: the rarity word in its own colour, as on the food card
            nl.name = "RuneName"
            nl.add_theme_constant_override("separation", 8)
            nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
            nl.add_child(TH.label("%s%s" % [r["name"], " ×%s" % _n(e[1]) if e[1] > 1.0 else ""], 14, "ink", "body_b"))
            nl.add_child(TH.label(_rar_th(str(r["rarity"])), 13, _rar_tok(str(r["rarity"]))))
            for x in nl.get_children():
                (x as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE
            v.add_child(nl)
''')
s = sub(s, 'TH.ui_text("runes_title", {"n": str(bag.size())}), TH.ui_text("runes_hint"))', 'TH.ui_text("runes_title", {"n": str(bag.size())}))')
a = s.index('func _rune_card('); b = s.index('func _slot_th(')
s = s[:a] + tabs('''# 339zzg: one title (icon · name · rarity in its colour), then the text on the plate itself: no inner box, no name twice
func _rune_text(st: Dictionary, id: String) -> Control:
    var r: Dictionary = RR.rn_rec(id)
    var v := VBoxContainer.new()
    v.name = "RuneText"
    v.add_theme_constant_override("separation", 4)
    var d := TH.label(str(TH.labels().get("runeDesc", {}).get(id, "")), 15, "ink")
    d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(d)
    var held := RR.rn_held(st, id)
    if held > 0.0:
        if float(r.get("max", 1)) > 1.0:
            v.add_child(_hint(TH.ui_text("rune_held", {"n": _n(held), "max": _n(r.get("max", 1))})))
        if r.get("eff") == "flag":
            v.add_child(_hint(TH.ui_text("rune_flag_tribes", {"list": ", ".join(PackedStringArray(RN.rn_flag_tribes(r, held, RR.rn_flag_picks(st, id)).map(tribe_name)))})))
        if held > 1.0 and r.get("eff") == "growth":
            v.add_child(_hint(TH.ui_text("rune_growth", {"n": _n(held), "a": _n(float(r["stepPct"]) * held), "b": _n(float(r["maxPct"]) * held)})))
    return v

''') + s[b:]
s = sub(s, '    return ["หน้า", "กลาง", "หลัง"][row] + ["บน", "ล่าง"][lane]', '    return TH.ui_text(["fm_front", "col_mid", "col_back"][row]) + TH.ui_text(["g_lane_top", "g_lane_bot"][lane])')
s = sub(s, 'Pop.head(TH.ui_text("rune_title", {"name": r["name"]}) + (" ×%s" % _n(n) if n > 1.0 else ""), scope_label(r)), _rune_card(st, id)]', 'Pop.head(str(r["name"]) + (" ×%s" % _n(n) if n > 1.0 else ""), scope_label(r), _icon(id, 36), TH.label(_rar_th(str(r["rarity"])), 14, _rar_tok(str(r["rarity"])), "body_b")), _rune_text(st, id)]')
s = func(s, '_tribe_ico', '''
func _tribe_ico(t: String, px: float = 20.0, tight: bool = false) -> Control:
    var s := SC.tribe_icon(t, px, tight)
    s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    return s
''')
a = s.index('\t\tvar nxt: Variant = null\n'); b = s.index('\t\tvar b := Button.new()\n\t\tb.name = "Tribe_"')
s = s[:a] + s[b:]
a = s.index('\t\tvar v := VBoxContainer.new()\n', s.index('h.add_child(_tribe_ico(t))')); b = s.index('\t\tb.add_child(h)\n\t\tlist.add_child(b)\n\tvar steps_txt')
s = s[:a] + tabs('''        var l1 := TH.label(tribe_name(t), 15, "ink" if step > 0.0 else "mute", "body_b")
        l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        h.add_child(l1)
        h.add_child(TH.label(_n(n), 15, "ink", "body_b"))
        var sp := HBoxContainer.new() # 339zzg: 2 / 4 / 6, only the reached number is bright (as in the tribe column)
        sp.name = "Steps"
        sp.custom_minimum_size.x = 84
        sp.alignment = BoxContainer.ALIGNMENT_END
        sp.add_theme_constant_override("separation", 5)
        for i in tsteps.size():
            if i > 0:
                sp.add_child(TH.label("/", 14, "mute"))
            var hit := float(tsteps[i]) == step
            sp.add_child(TH.label(_n(tsteps[i]), 14, "gold" if hit else "mute", "body_b" if hit else "body"))
        h.add_child(sp)
        for x in h.get_children() + sp.get_children():
            (x as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
            (x as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
''') + s[b:]
s = sub(s, '''    var steps_txt := " / ".join(PackedStringArray(tsteps.map(func(x): return _n(x))))
    return [Pop.head(TH.ui_text("tribes_title"), TH.ui_text("tribes_hint", {"steps": steps_txt})), list]''', '    return [Pop.head(TH.ui_text("tribes_title")), list]')
s = sub(s, '    var top := float(tsteps[tsteps.size() - 1])\n', '')
s = s.replace('"accent" if float(s) == step else "mute"', '"gold" if float(s) == step else "mute"').replace('"accent" if float(tsteps[i]) == step else "ink"', '"gold" if float(tsteps[i]) == step else "ink"')
s = sub(s, 'Pop.head(TH.ui_text("tribe_name", {"t": t}), TH.ui_text("tribe_sub", {"n": _n(counts.get(t, 0))}) + (TH.ui_text("tribe_on", {"s": _n(step)}) if step > 0.0 else TH.ui_text("tribe_off")), _tribe_ico(t, 28))', 'Pop.head(TH.ui_text("tribe_name", {"t": tribe_name(t)}), TH.ui_text("g_on_board", {"n": _n(counts.get(t, 0))}), _tribe_ico(t, 32))')
# enemy window
s = sub(s, 'func _off_th(kind: String) -> String:', 'func _off_row(kind: String) -> Control:')
s = sub(s, '''    var out := []
    for p in R.mod("stage")["RUNE_RARITY"]:
        var n: float =''', '''    var row := HBoxContainer.new()
    row.name = "OfferOdds"
    row.add_theme_constant_override("separation", 12)
    for p in R.mod("stage")["RUNE_RARITY"]:
        var n: float =''')
s = sub(s, '''            out.append("%s %s" % [p[1], _n(n)] if boss else "%s %s%%" % [p[1], _n(n)])
    return " · ".join(PackedStringArray(out))''', '''            row.add_child(TH.label("%s %s%s" % [rar_name(str(p[1])), _n(n), "" if boss else "%"], 14, "ink" if p[0] == "common" else _rar_tok(str(p[0])), "body_b"))
    return row''')
s = func(s, '_diff', '''
func _diff(st: Dictionary) -> Array:
    var rb: Variant = app.run_boss_at()
    var S: Dictionary = RB.RUN_STAGE()["settings"]
    var nodes: Array = [Pop.head(TH.ui_text("scout_boss", {"b": str(rb["boss"]["name"])}) if rb != null else TH.ui_text("diff_t_foe"))]
    if rb != null and RB.is_dummy(rb["boss"]):
        nodes.append(_hint(TH.ui_text("diff_dummy", {"s": _n(S["dummySec"])}), "ink"))
        return nodes
    # 339zzg: short lines instead of two paragraphs
    var g := GridContainer.new()
    g.name = "FoeFacts"
    g.columns = 2
    g.add_theme_constant_override("h_separation", 18)
    g.add_theme_constant_override("v_separation", 6)
    var line := func(k: String, v: Control) -> void:
        g.add_child(TH.label(TH.ui_text(k), 14, "mute"))
        g.add_child(v)
    if rb == null:
        line.call("g_foe_power", TH.label("%s%%" % _n(BT.foe_want_pct(bool(st["extra"]))), 14, "bad" if bool(st["extra"]) else "ink", "body_b"))
    line.call("g_foe_win", TH.label(TH.ui_text("g_foe_win_boss") if rb != null else TH.ui_text("g_foe_win_v", {"c": _n(S["offCards"])}), 14, "ink"))
    line.call("g_foe_odds", _off_row("boss" if rb != null else "win"))
    line.call("g_foe_lose", TH.label(TH.ui_text("g_foe_lose_v"), 14, "ink"))
    nodes.append(g)
    if rb == null and RR.rn_fx(st).get("scout", false):
        nodes.append(foe_mini(st)) # set 128: rune ทำนาย → the enemy mini board (web foeMini)
    return nodes

''')
s = sub(s, 'h.add_child(UV.make(c, int(e["level"]), 30))', 'h.add_child(UV.make(c, int(e["level"]), 36))')
# symbols
s = sub(s, '        tribes.append([_tribe_ico(t, 22), t])\n    var rars := []\n    for r in UV.RING:\n', '''        tribes.append([_tribe_ico(t, 22, true), tribe_name(t)])
    var rars := HFlowContainer.new() # set 402 spot 5 A1: the real shop card per rarity (frame = rarity), rarity name under it
    rars.name = "LegendRarity"
    rars.add_theme_constant_override("h_separation", 10)
    rars.add_theme_constant_override("v_separation", 6)
    for r in SC.RAR_FILE:
''')
s = sub(s, '        rars.append([UV.make(c, 1, 40), r])\n', '''        var vb := VBoxContainer.new()
        vb.add_theme_constant_override("separation", 1)
        var cd := CARD.instantiate() as Control
        cd.custom_minimum_size = Vector2(98, 84) # the card's own size: frame 92 × 80
        cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
        vb.add_child(cd)
        cd.call("fill", c, {}, false, false, false)
        for h in ["Coin", "Price", "Name", "Chips"]:
            (cd.get_node("Card/" + h) as CanvasItem).visible = false
        var mc := MarginContainer.new() # the name starts at the frame's left edge, not at the card box
        mc.add_theme_constant_override("margin_left", 5)
        mc.add_child(TH.label(rar_name(r), 13, "ink"))
        vb.add_child(mc)
        rars.add_child(vb)
    var rm := MarginContainer.new() # first frame's left edge = the text's left edge
    rm.add_theme_constant_override("margin_left", -4)
    rm.add_child(rars)
''')
a = s.index('\t\t_hint(TH.ui_text("lg_tribe"))'); b = s.index('# ---------- glossary')
s = s[:a] + tabs('''        _hint(TH.ui_text("g_lg_tribe")), grid.call("LegendTribes", tribes),
        _hint(TH.ui_text("g_lg_rar")), rm,
        _hint(TH.ui_text("g_lg_star")),
        _hint(TH.ui_text("g_lg_merge", {"n": _n(R.RULES()["shop"]["mergeCount"])}))]

''') + s[b:]
s = sub(s, 'Pop.head(TH.ui_text("gl_t"), TH.ui_text("gl_sub"))', 'Pop.head(TH.ui_text("gl_t"))')
s = sub(s, 'Pop.head(TH.ui_text("rep_title", {"n": str(app.replays.size())}), TH.ui_text("rep_sub"))', 'Pop.head(TH.ui_text("rep_title", {"n": str(app.replays.size())}))')
wr('scripts/ui/popups.gd', s)

# --- match_pop.gd
s = rd('scripts/ui/match_pop.gd')
s = sub(s, 'const R := preload("res://scripts/rules.gd")\n', 'const R := preload("res://scripts/rules.gd")\nconst UV := preload("res://scripts/ui/unit_view.gd")\n')
a = s.index('static func _chip('); b = s.index('static func _dot(')
s = s[:a] + s[b:]
a = s.index('# one unit row: name'); b = s.index('static func _src_parts(')
s = s[:a] + tabs('''# one unit row (339zzg, TFT damage list): picture · name + note + number at the right edge · bar under them
static func _row(c: Variant, u: Dictionary, val: String, note: String, frac: float, parts: Array) -> Control:
    var row := HBoxContainer.new()
    row.name = "MxRow"
    row.set_meta("tag", "MxRow")
    row.add_theme_constant_override("separation", 8)
    if c is Dictionary:
        var pic: Control = UV.make(c, int(R.js_or0(u.get("level"))), 32, false)
        pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        row.add_child(pic)
    var v := VBoxContainer.new()
    v.name = "Txt"
    v.alignment = BoxContainer.ALIGNMENT_CENTER
    v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    v.add_theme_constant_override("separation", 1)
    var h := HBoxContainer.new()
    h.add_theme_constant_override("separation", 6)
    h.add_child(TH.label(str(c["name"]) if c is Dictionary else str(u.get("name", u["id"])), 13, "ink", "body_b"))
    var nt := TH.label(note, 13, "mute")
    nt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    nt.clip_text = true
    nt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    h.add_child(nt)
    var vl := TH.label(val, 14, "ink", "body_b")
    vl.name = "MxVal"
    h.add_child(vl)
    v.add_child(h)
    var bar := BattleScr.Bar.new()
    bar.frac = clampf(frac, 0.0, 1.0)
    bar.parts = parts
    bar.under = Color(1, 1, 1, 0.08)
    bar.custom_minimum_size = Vector2(0, 6)
    v.add_child(bar)
    row.add_child(v)
    return row

''') + s[b:]
a = s.index('\tvar w: Variant = res.get("winner")\n'); b = s.index('\t# tabs\n')
s = s[:a] + tabs('''    var w: Variant = res.get("winner")
    var sum := HBoxContainer.new()
    sum.name = "MxHead"
    sum.add_theme_constant_override("separation", 10)
    sum.add_child(TH.label(TH.ui_text("res_w" if R.js_seq(w, 0.0) else "res_l" if R.js_seq(w, 1.0) else "r_draw"), 16, "bad" if R.js_seq(w, 1.0) else "ok", "display_b"))
    sum.add_child(TH.label(TH.ui_text("t_sec", {"t": "%.1f" % (float(res["timeMs"]) / 1000.0)}), 15, "ink", "body_b"))
    nodes.append(sum)
''') + s[b:]
s = sub(s, '''    var units := VBoxContainer.new()
    units.name = "MxUnits"
    units.add_theme_constant_override("separation", 6)
    for sd in 2:
        units.add_child(TH.label(TH.ui_text("side_you" if sd == 0 else "side_foe"), 13, "accent", "body_b"))
''', '''    var both := HBoxContainer.new() # 339zzg: your team left, the other right, as they stood in the arena
    both.name = "MxUnits"
    both.add_theme_constant_override("separation", 28)
    for sd in 2:
        var units := VBoxContainer.new()
        units.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        units.custom_minimum_size.x = 1
        units.add_theme_constant_override("separation", 6)
        both.add_child(units)
        var hd := HBoxContainer.new()
        hd.add_theme_constant_override("separation", 10)
        hd.add_child(TH.label(TH.ui_text("side_you" if sd == 0 else "side_foe"), 14, "ink", "body_b"))
        hd.add_child(TH.label(TH.ui_text("g_mx_alive", {"n": str(m["alive"][sd])}), 13, "mute"))
        var sp := Control.new()
        sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        hd.add_child(sp)
        if tab == 0:
            hd.add_child(TH.label(nf(m["tot"][sd]), 14, "gold", "body_b"))
        units.add_child(hd)
''')
s = sub(s, '            var nm := _unit_name(u, cm)\n            match tab:', '            var c: Variant = cm.get(u["id"])\n            match tab:')
s = re.sub(r'_row\(nm, TH\.ui_text\("(mx_did|mx_took|mx_hp_end)"\), ', '_row(c, u, ', s)
s = sub(s, 'TH.ui_text("li_down") if x.get("down") == true else TH.ui_text("mx_alive")', 'TH.ui_text("li_down") if x.get("down") == true else ""')
s = sub(s, '                        row.add_child(l)', '                        row.get_node("Txt").add_child(l)')
s = sub(s, '    nodes.append(units)\n', '    nodes.append(both)\n')
s = sub(s, '''    lb.alignment = HORIZONTAL_ALIGNMENT_LEFT
    lb.custom_minimum_size.y = 36
''', '    lb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN\n')
wr('scripts/ui/match_pop.gd', s)

# --- texts (None = keep the Thai text as it is)
th = js('data/ui_th.json')
for k in th:
    if isinstance(th[k], str):
        th[k] = th[k].replace('รูน', 'อาหาร')
save_js('data/ui_th.json', th)
r38 = json.load(io.open('D:/GitHub/automon-scratch/r38port/godot/data/ui_th.json', encoding='utf-8'))
texts({
    'runes_title': ('อาหาร ({n})', 'Food ({n})'), 'runes_empty': ('ยังไม่มีอาหาร', 'No food yet'),
    'm_unworn': ('อาหาร {n} อย่างยังไม่มีตัวใส่ ({names}) จะไม่ทำงาน · กดปุ่มอาหารเพื่อเลือกตัว หรือกดสู้อีกครั้ง', '{n} food not given to a unit ({names}), so it will not work. Press Food to choose, or Fight again'),
    'tribe_name': (None, '{t}'), 'tribes_title': (None, 'Tribes'), 'board_empty': (None, 'The board is empty'),
    'bonus_col': (None, 'Bonus'), 'n_col': (None, '{n} units'), 'highlight': (None, 'Show on board'), 'back': (None, '← Back'), 'close': (None, 'Close'),
    'g_from_round': ('ตั้งแต่รอบ', 'From round'), 'g_odds_title': ('โอกาสเจอตัวในร้าน', 'Shop odds'),
    'g_on_board': ('บนบอร์ด {n} ตัว', '{n} on the board'), 'g_lane_top': ('บน', ' top'), 'g_lane_bot': ('ล่าง', ' bottom'),
    'fm_front': (None, 'Front'), 'col_mid': (None, 'Middle'), 'col_back': (None, 'Back'),
    'diff_t_foe': (None, 'Enemy this round'), 'scout_boss': ('บอส {b}', 'Boss {b}'),
    'g_foe_power': ('แรงเทียบทีมคุณ', 'Power vs yours'), 'g_foe_win': ('ชนะ', 'Win'), 'g_foe_win_v': ('อาหารฟรี เลือก 1 จาก {c}', 'Free food, pick 1 of {c}'), 'g_foe_win_boss': ('อาหารฟรี เลือก 1 อย่าง', 'Free food, pick 1'),
    'g_foe_odds': ('โอกาสได้อาหาร', 'Food odds'), 'g_foe_lose': ('แพ้', 'Lose'), 'g_foe_lose_v': ('เสียหัวใจ', 'Lose a heart'),
    'g_lg_tribe': (r38['g_lg_tribe'], 'Icon at the top left of a card = tribe'), 'g_lg_rar': (r38['g_lg_rar'], 'Frame colour = rarity'),
    'g_lg_star': (r38['g_lg_star'], 'Stars = level (no stars = level 1)'), 'g_lg_merge': (r38['g_lg_merge'], '{n} of the same unit merge into the next level'),
    'g_mx_alive': ('รอด {n}', '{n} alive'), 'r_details': (None, 'Match details'), 'side_you': (None, 'Your team'), 'side_foe': (None, 'Opponent'),
    'res_w': (None, 'Won'), 'res_l': (None, 'Lost'), 'r_draw': (None, 'Draw'), 't_sec': (None, '{t} s'),
    'mx_tab_out': (None, 'Damage dealt'), 'mx_tab_in': (None, 'Damage taken'), 'mx_tab_fx': ('ฮีล · เกราะ', 'Heal · Armor'), 'mx_tab_stat': (None, 'Stats'),
    'mx_hits': (None, '{n} hits'), 'mx_shock_u': (None, 'shock {n}'), 'mx_burn_u': (None, 'burn {n}'), 'mx_in_note': (None, 'from {a} · {n} hits'), 'mx_in_none': ('', ''),
    'mx_heals': (None, 'heals {n}'), 'mx_armors': (None, 'armor {n}'), 'mx_skills': (None, 'skills {n}'), 'mx_heal': (None, 'Heal'), 'mx_armor': (None, 'Armor'), 'mx_src_skill': (None, 'Skill'),
    'mx_log': (None, 'Battle log'), 'mx_log_who': (None, 'Only '), 'mx_log_all': (None, 'Everyone'), 'li_down': (None, 'down'),
    'rep_title': ('รีเพลย์ ({n})', 'Replays ({n})'), 'rep_none': (None, 'No matches yet'), 'rep_row': (None, 'Round {r} · {res} · {t} s'), 'rep_watch': ('ดู', 'Watch'),
    'code_copy': (None, 'Copy run code'),
    'wear_label': ('ใส่ให้', 'Given to'), 'worn_by': ('ใส่ให้ {name}', 'Given to {name}'), 'not_worn': ('ยังไม่เลือก', 'Nobody'), 'no_board': (None, 'No units on the board'), 'partner_label': (None, 'Pair'),
    'wear_none': ('ยังไม่มีตัวใส่ · ไม่ทำงาน', 'Given to nobody · not working'), 'wear_bench': ('ตัวที่ใส่อยู่ม้านั่ง · ไม่ทำงาน', 'Its unit is on the bench · not working'), 'bench_off': (None, 'on the bench · not working'),
    'lg_t': (None, 'Symbols'), 'gl_t': (None, 'Words'), 'log_t': (None, 'Play log'),
})
print('p1 ok')
