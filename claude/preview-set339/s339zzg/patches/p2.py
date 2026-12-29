# set 339zzg step 2: credits, name, continue, run end (findings 3, 4, 5)
from lib import *

# --- pop_skin.gd: shared pieces for full pages
s = rd('scripts/ui/pop_skin.gd')
s = sub(s, 'const NF := preload("res://scripts/ui/nine_frame.gd")\n', 'const NF := preload("res://scripts/ui/nine_frame.gd")\nconst PB := preload("res://scripts/ui/plate_bake.gd")\n')
s = s.rstrip('\n') + tabs('''

# 339zzg: full pages (name, continue, run end) = our arena behind, a dark fade over it, one painted plate, one Fight-plate button
static func fade(parent: Control, edge: float = 0.35, mid: float = 0.72) -> TextureRect:
    var g := Gradient.new()
    g.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
    g.colors = PackedColorArray([Color(0.02, 0.05, 0.08, edge), Color(0.02, 0.05, 0.08, mid), Color(0.02, 0.05, 0.08, mid), Color(0.02, 0.05, 0.08, edge)])
    var t := GradientTexture2D.new()
    t.gradient = g
    t.width = 256
    t.height = 4
    var r := TextureRect.new()
    r.name = "Fade"
    r.texture = t
    r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode = TextureRect.STRETCH_SCALE
    r.set_anchors_preset(Control.PRESET_FULL_RECT)
    parent.add_child(r)
    return r

static func no_box(b: Control, x: float, y: float, states: Array) -> void:
    var e := StyleBoxEmpty.new()
    e.content_margin_left = x
    e.content_margin_right = x
    e.content_margin_top = y
    e.content_margin_bottom = y
    for st in states:
        b.add_theme_stylebox_override(st, e)

const BTN_STATES := ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]

# the one main button of a page: the Fight plate behind the button's own text
static func main_btn(b: Button, h: float = 52.0) -> void:
    un_skin(b)
    no_box(b, 22, 6, BTN_STATES)
    b.custom_minimum_size.y = h
    for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
        b.add_theme_color_override(k, INK)
    b.add_theme_font_override("font", TH.font("display_b"))
    b.add_theme_font_size_override("font_size", 18)
    var f := Control.new()
    f.name = "MainFrame"
    f.mouse_filter = Control.MOUSE_FILTER_IGNORE
    f.show_behind_parent = true
    f.set_anchors_preset(Control.PRESET_FULL_RECT)
    PB.skin(f, ["fight_btn"], 70, 13.9 / 70.0)
    b.add_child(f)
    b.mouse_entered.connect(func() -> void: f.modulate = Color(1.12, 1.12, 1.12))
    b.mouse_exited.connect(func() -> void: f.modulate = Color(1, 1, 1))

static func un_skin(b: Button) -> void:
    for nm in ["BtnFrame", "MainFrame"]:
        var o := b.get_node_or_null(nm)
        if o != null:
            b.remove_child(o)
            o.queue_free()
    for st in BTN_STATES:
        b.remove_theme_stylebox_override(st)
    b.remove_theme_font_override("font")
    b.remove_theme_font_size_override("font_size")

# a text field: the button plate, quiet until it has the focus
static func field(e: LineEdit) -> void:
    no_box(e, 14, 6, ["normal", "focus", "read_only"])
    var f: Control = NF.new()
    f.name = "FieldFrame"
    f.texture = BTN
    f.margin_px = 60.0
    f.corner_scale = 1.0 / PX
    f.open_seams = true
    f.show_behind_parent = true
    f.set_anchors_preset(Control.PRESET_FULL_RECT)
    e.add_child(f)

# title + tagline of the name and continue pages
static func hero() -> VBoxContainer:
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 0)
    for x in [["title", TH.SIZE["title"], "ink", "display_b"], ["tagline", 17, "ink", "body"]]:
        var l := TH.label(TH.ui_text(x[0]), x[1], x[2], x[3])
        l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        l.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.06, 0.8))
        l.add_theme_constant_override("shadow_offset_x", 0)
        l.add_theme_constant_override("shadow_offset_y", 2)
        v.add_child(l)
    return v
''')
wr('scripts/ui/pop_skin.gd', s)

# --- name + continue
HERO_A = '    # hero\n'
for f, w in [('scripts/ui/name_screen.gd', 420), ('scripts/ui/resume.gd', 440)]:
    s = rd(f)
    s = sub(s, 'const SHAPE := preload("res://scripts/ui/shape.gd")\n', 'const SKIN := preload("res://scripts/ui/pop_skin.gd")\n')
    s = sub(s, 'func _init() -> void:\n', 'func _init() -> void:\n    TH.as_dark(_build) # 339zzg: dark plate in both themes\n\nfunc _build() -> void:\n')
    s = sub(s, '    horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED\n', '''    horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    theme = TH.build()
    z_index = SKIN.Z # over the 3D shop / bench cards (rename from the pause menu)
    var back := Control.new() # not a direct child: a scroll box lays out its own children
    back.name = "Back"
    back.top_level = true
    back.mouse_filter = Control.MOUSE_FILTER_STOP
    back.show_behind_parent = true
    SKIN.fade(back)
    add_child(back, false, Node.INTERNAL_MODE_FRONT)
    var fit := func() -> void:
        back.global_position = global_position
        back.size = size
    resized.connect(fit)
    visibility_changed.connect(func() -> void: back.visible = visible)
''')
    a = s.index('\tvar hero := VBoxContainer.new()\n'); b = s.index('\tcol.add_child(hero)\n')
    s = s[:a] + s[b:]
    s = sub(s, '    col.add_child(hero)\n', '    col.add_child(SKIN.hero())\n')
    s = sub(s, '    var card := PanelContainer.new()\n    card.custom_minimum_size.x = %d\n' % w, '    var card := SKIN.PB.panel(SKIN.PB.info_parts(), Vector4(24, 20, 24, 20), 46)\n    card.name = "Card"\n    card.custom_minimum_size.x = %d\n' % w)
    s = s.replace('\t# hero\n', '')
    wr(f, s)
s = rd('scripts/ui/name_screen.gd')
s = sub(s, '    form.add_child(input)\n', '    SKIN.field(input)\n    form.add_child(input)\n')
s = sub(s, '    TH.primary(go, true)\n', '    SKIN.main_btn(go)\n')
wr('scripts/ui/name_screen.gd', s)
s = rd('scripts/ui/resume.gd')
s = sub(s, '    TH.primary(b, true)\n', '    SKIN.main_btn(b)\n')
s = sub(s, '''    v.add_child(b)
    info = _hint("")
    info.name = "ResumeInfo"
    v.add_child(info)
    v.add_child(_hint(TH.ui_text("rs_note")))
''', '''    info = _hint("", "ink")
    info.add_theme_font_size_override("font_size", 15)
    info.name = "ResumeInfo"
    v.add_child(info)
    v.add_child(b)
''')
s = sub(s, '    col.add_child(card)\n', '    col.add_child(card)\n    SKIN.buttons(card)\n')
s = sub(s, '    msg.add_theme_color_override("font_color", TH.c("bad" if err else "ok"))', '    msg.add_theme_color_override("font_color", TH.as_dark(func() -> Color: return TH.c("bad" if err else "ok")))')
wr('scripts/ui/resume.gd', s)
# main_btn must win over buttons(): skip buttons that already carry the main plate
s = rd('scripts/ui/pop_skin.gd')
s = sub(s, '        if b.flat or b.has_node("BtnFrame"):', '        if b.flat or b.has_node("BtnFrame") or b.has_node("MainFrame"):')
wr('scripts/ui/pop_skin.gd', s)

# --- app.gd: the arena stays on behind these two pages
s = rd('scripts/ui/app.gd')
s = sub(s, '    var on := prep.visible or battle.visible or run_end.visible\n', '    if stage == null:\n        return\n    var on: bool = prep.visible or battle.visible or run_end.visible or name_scr.visible or resume_scr.visible # 339zzg: the world behind every page\n')
s = sub(s, '    name_scr.submitted.connect(_on_name)\n', '    name_scr.submitted.connect(_on_name)\n    name_scr.visibility_changed.connect(_sync_stage)\n    resume_scr.visibility_changed.connect(_sync_stage)\n')
wr('scripts/ui/app.gd', s)

# --- credits
s = rd('scripts/ui/credits.gd')
s = sub(s, 'const TH := preload("res://scripts/ui/theme.gd")\n', 'const TH := preload("res://scripts/ui/theme.gd")\nconst SKIN := preload("res://scripts/ui/pop_skin.gd")\n')
s = sub(s, 'func _init() -> void:\n', 'func _init() -> void:\n    TH.as_dark(_build) # 339zzg: dark plate in both themes\n\nfunc _build() -> void:\n')
s = sub(s, '    mouse_filter = Control.MOUSE_FILTER_STOP\n    data = load_data()\n', '    mouse_filter = Control.MOUSE_FILTER_STOP\n    z_index = SKIN.Z # 339zzg: the shop / bench cards (z 1-2) lay over the page\n    theme = TH.build()\n    data = load_data()\n')
s = sub(s, '    bg.color = TH.c("bg")\n', '    bg.color = Color(0.02, 0.05, 0.08, 0.82)\n')
s = sub(s, '    _panel.add_theme_stylebox_override("panel", TH.box(TH.c("panel"), TH.c("line"), 14, 1, 14, 12))\n', '')
s = sub(s, '    _panel.add_child(col)\n', '    _panel.add_child(col)\n    SKIN.frame(_panel, 16.0, 14.0)\n')
s = sub(s, '    col.add_child(scroll)\n', '    SKIN.scrollbar(scroll)\n    col.add_child(scroll)\n')
s = sub(s, '    resized.connect(_fit)\n', '    SKIN.buttons(_panel)\n    resized.connect(_fit)\n')
wr('scripts/ui/credits.gd', s)

# --- run end
s = rd('scripts/ui/run_end.gd')
s = sub(s, 'const UV := preload("res://scripts/ui/unit_view.gd")\n', 'const UV := preload("res://scripts/ui/unit_view.gd")\nconst SKIN := preload("res://scripts/ui/pop_skin.gd")\n')
a = s.index('# a sheet hanging from the left'); b = s.index('func setup(a: Control)')
s = s[:a] + tabs('''# 339zzg: both sheets = the painted plate of the match result card
func _sheet(c: Control) -> void:
    SKIN.no_box(c, 24, 20, ["panel"])
    SKIN.PB.skin(c, SKIN.PB.info_parts(), 46)

''') + s[b:]
s = sub(s, 'func setup(a: Control) -> void:\n', 'func setup(a: Control) -> void:\n    TH.as_dark(_build.bind(a))\n\nfunc render() -> void:\n    TH.as_dark(_render)\n\nfunc _build(a: Control) -> void:\n    theme = TH.build()\n')
s = sub(s, 'func render() -> void:\n    var P: Dictionary = app.P\n', 'func _render() -> void:\n    var P: Dictionary = app.P\n')
s = sub(s, '''    sheet.anchor_right = 0.56
    sheet.anchor_bottom = 1.0
    sheet.add_theme_stylebox_override("panel", _sheet_box(false))
''', '''    sheet.anchor_right = 0.44
    sheet.anchor_bottom = 1.0
    sheet.offset_left = 20
    sheet.offset_top = 20
    sheet.offset_bottom = -20
    _sheet(sheet)
''')
s = sub(s, '    left.add_theme_constant_override("separation", 6)\n', '    left.add_theme_constant_override("separation", 10)\n')
s = sub(s, '    extra_hint = _wrap("", "bad")\n', '''    team_row = HBoxContainer.new() # the team that finished the run
    team_row.name = "EndTeam"
    team_row.add_theme_constant_override("separation", 6)
    left.add_child(team_row)
    extra_hint = _wrap("", "mute")
''')
s = sub(s, 'var mvp_row: HBoxContainer\n', 'var mvp_row: HBoxContainer\nvar team_row: HBoxContainer\n')
s = sub(s, '    _line_btn(btn_code, 40)\n', ''); s = sub(s, '    _line_btn(btn_more, 40)\n', '')
s = sub(s, '    rn.flat = true\n    rn.add_theme_font_size_override("font_size", 13)\n    rn.add_theme_color_override("font_color", TH.c("accent"))\n', '')
s = sub(s, '    left.add_child(prow)\n', '    left.add_child(prow)\n    SKIN.buttons(sheet)\n')
s = sub(s, '    acts.offset_right = -16\n    acts.offset_top = -120\n    acts.offset_bottom = -14\n', '    acts.offset_right = -20\n    acts.offset_top = -120\n    acts.offset_bottom = -20\n')
s = sub(s, '    _main_btn(btn_extra)\n', '    SKIN.main_btn(btn_extra)\n')
s = sub(s, '''    details.anchor_left = 0.48
    details.anchor_right = 1.0
    details.anchor_bottom = 1.0
    details.offset_bottom = -140
''', '''    details.anchor_left = 0.46
    details.anchor_right = 1.0
    details.anchor_bottom = 1.0
    details.offset_top = 20
    details.offset_right = -20
    details.offset_bottom = -136
''')
s = sub(s, '    details.add_theme_stylebox_override("panel", _sheet_box(true))\n', '    _sheet(details)\n    SKIN.scrollbar(details)\n')
a = s.index('\tfor k in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:\n\t\tbtn_new.remove'); b = s.index('\tcode_msg.text = TH.ui_text("end_code_hint")\n')
s = s[:a] + tabs('''    if can_extra:
        SKIN.un_skin(btn_new)
        btn_new.custom_minimum_size.y = 0
        SKIN.buttons(btn_new.get_parent())
    else:
        SKIN.main_btn(btn_new)
''') + s[b:]
s = sub(s, '    return "%s %s" % [id, c["name"]] if c is Dictionary else str(id)', '    return str(c["name"]) if c is Dictionary else str(id) # 339zzg: no ids on screen (353d C1)')
s = sub(s, '            tm.append("%s★%s" % [u["id"], _n(u["level"])])', '            tm.append("%s ★%s" % [_name_of(u["id"]), _n(u["level"])])')
s = sub(s, '" ".join(PackedStringArray(tm))', '", ".join(PackedStringArray(tm))')
s = sub(s, '{"n": str(hh["top"])}', '{"n": _name_of(hh["top"])}')
s = sub(s, '    # run stats\n', '''    _clear(team_row)
    for row in P["board"]:
        for u in row:
            var tc: Variant = app.cm.get(u["id"]) if u is Dictionary else null
            if tc is Dictionary:
                team_row.add_child(UV.make(tc, int(u["level"]), 44, false))
    # run stats
''')
s = sub(s, '        rep_box.add_child(h)\n', '        rep_box.add_child(h)\n    SKIN.buttons(rep_box)\n')
s = sub(s, '        b.custom_minimum_size.y = 32\n', '')
wr('scripts/ui/run_end.gd', s)

texts({
    'g_end_extra_warn': ('แมตช์พิเศษ: ศัตรูแรงขึ้น {p}% ต่อรอบ ถึงรอบ {l}', 'Bonus matches: enemies +{p}% per round, up to round {l}'),
    'end_extra': ('เล่นต่อ', 'Play on'), 'end_new': (None, 'New run'), 'g_end_won': (None, 'Won {n} matches'), 'g_end_lost': ('จบ run', 'Run over'), 'g_end_sum': (None, 'Hearts left {h}/{m} · {r} rounds'),
    'end_all': ('จบ run · เล่นครบ {n} รอบ', 'Run over · all {n} rounds'), 'end_extra_done': ('จบแมตช์พิเศษ · ชนะรวม {n} ครั้ง', 'Bonus matches over · {n} wins'),
    'g_end_more': (None, 'Stats · Replays'), 'g_end_less': (None, 'Hide stats'), 'g_end_n_w': (None, 'Wins'), 'g_end_n_l': (None, 'Losses'), 'g_end_n_best': (None, 'Best streak'),
    'g_end_mvp': (None, 'Star of the run'), 'g_end_mvp_v': (None, '{n} · {v} damage'), 'end_stats': (None, 'Run stats'), 'end_st1': (None, '{m} matches · {w} won · {d} drawn · {l} lost'),
    'end_st2': (None, 'Best streak {b} · average match {a} s'), 'end_nodmg': (None, 'No damage yet'), 'end_top': (None, 'Most damage: {n} ({v})'), 'end_rank': (None, 'No. {i}: {n} ({v})'),
    'end_hist': (None, 'Runs on this device'), 'end_hist_none': (None, 'No runs yet'), 'end_hrow': (None, '{d} · {res} · {w} wins · {r} rounds · {t}'), 'end_htop': (None, ' · top damage {n}'),
    'end_h_won': (None, 'All won'), 'end_h_lost': (None, 'Out of hearts'), 'end_code_hint': (None, 'Copied. Send this code to the game owner so they can see your run'), 'r_dummy': (None, ' · dummy damage {n}'),
    'player': (None, 'Player: {n}'), 'no_name': (None, '(no name)'), 'rename': (None, 'Rename'),
    'tagline': (None, 'Build a team. Combine tribes. Let them fight.'), 'name_label': (None, 'Player name'), 'name_ph': (None, 'Your name'), 'name_go': (None, 'Play'), 'name_err': (None, 'Type a name first (up to 20 letters)'),
    'name_note': (None, 'The game keeps a log of your play (buying, selling, team, results) with this name for the game maker to tune the game. This device remembers the name.'),
    'rs_title': ('run ที่เล่นค้างไว้', 'Your saved run'), 'rs_go': (None, 'Continue'),
    'rs_info_open': (None, 'Round {r} · Wins {w}/{t} · Hearts {h} · Gold {g} · Shop Lv {l}'),
    'rs_info_closed': ('รอบ {r} · ชนะ {w}/{t} · หัวใจ {h} · เงิน {g} · ร้าน Lv {l}', 'Round {r} · Wins {w}/{t} · Hearts {h} · Gold {g} · Shop Lv {l}'),
})
print('p2 ok')
