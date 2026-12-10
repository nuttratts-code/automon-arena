# set 347 r4 (10 Dec 2026, chat 5) — build the agreed system menus into the sample automon-scratch/s342h/g (plan step 6).
# Owner chat 4 F1 G1 H1 + chat 5 A1 (language: saved, applies at the next start) · B2 (reduce flashing: saved, no effect yet) ·
# C1 (Esc closes the topmost thing first) · D1 (shop screen only) · E1 (give up → "จบ run · ยอมแพ้" + history "ยอมแพ้").
# Gear top-right ("⋯" removed) · pause menu centred + dimmed scene · settings · give-up confirm · quit + "auto-saved" line ·
# 4 GPT icons r3/gpt/gpt1 (cloche · skull · notepad · gear; r2 port notes) · hotkeys R F Space Esc, no badges (r2 A1).
# Run: python -I r4-patch.py   (originals first copied to automon-scratch/s342h/bak347r4/, never overwritten)
import os, shutil, sys

G = os.environ.get("S347_G", "D:/GitHub/automon-scratch/s342h/g") # S347_G = a dry-run copy
HERE = os.path.dirname(os.path.abspath(__file__))
ICONS = os.path.join(HERE, "..", "r3", "gpt", "gpt1")
BAK = os.environ.get("S347_BAK", "D:/GitHub/automon-scratch/s342h/bak347r4")

FILES = ["scripts/ui/prep.gd", "scripts/ui/app.gd", "scripts/ui/run_end.gd", "scripts/save.gd",
         "scenes/prep_layout.tscn", "data/ui_th.json", "data/ui_en.json"]

def tabs(s):  # GDScript snippets are written with 4 spaces → tabs
    out = []
    for line in s.split("\n"):
        n = len(line) - len(line.lstrip(" "))
        out.append("\t" * (n // 4) + " " * (n % 4) + line[n:])
    return "\n".join(out)

CRLF = {}  # app.gd + save.gd are CRLF, the rest LF: patch on \n, write back in the file's own style
def rd(p):
    s = open(os.path.join(G, p), encoding="utf-8", newline="").read()
    CRLF[p] = "\r\n" in s
    return s.replace("\r\n", "\n")
def wr(p, s): open(os.path.join(G, p), "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if CRLF.get(p) else s)

def sub(s, old, new, p, count=1):
    n = s.count(old)
    assert n == count, "%s: expected %d of %r, found %d" % (p, count, old[:70], n)
    return s.replace(old, new)


# 0. backup
os.makedirs(BAK, exist_ok=True)
for p in FILES:
    d = os.path.join(BAK, p.replace("/", "__"))
    if not os.path.exists(d):
        shutil.copy2(os.path.join(G, p), d)

# 1. icons + the new script
os.makedirs(G + "/data/ui_shop/s347", exist_ok=True)
for n in ("rune", "enemy", "legend", "gear"):
    shutil.copy2(os.path.join(ICONS, n + ".png"), G + "/data/ui_shop/s347/%s.png" % n)
open(G + "/data/ui_shop/s347/PROVENANCE.txt", "w", encoding="utf-8").write(
    "set 347 r3 GPT icons (gpt-6.2-sol via Codex, 10 Dec 2026) — AI (owner accepted risk, set 219 D). rune.png = cloche (food), "
    "enemy = skull, legend = notepad, gear = gear. Source: claude/preview-set347/r3/gpt/gpt1.\n")
sm = open(os.path.join(HERE, "r4-sys_menu.gd.txt"), encoding="utf-8").read()
open(G + "/scripts/ui/sys_menu.gd", "w", encoding="utf-8", newline="\n").write(tabs(sm))
os.makedirs(G + "/tools/s347", exist_ok=True)  # the r4 shot + key-check script (tools only, not part of the game)
open(G + "/tools/s347/s347r4_shot.gd", "w", encoding="utf-8", newline="\n").write(tabs(open(os.path.join(HERE, "r4-shot.gd.txt"), encoding="utf-8").read()))

if "s347 r4" in rd("scripts/ui/app.gd"):  # files below already patched: step 1 (icons + the 2 scripts) was refreshed, stop here
    sys.exit("already patched — icons, sys_menu.gd and s347r4_shot.gd refreshed; restore from %s to patch again" % BAK)

# 2. scene: 4 icon textures · HUD icons · gear button replaces MenuBtn ("⋯")
p = "scenes/prep_layout.tscn"; s = rd(p)
last = s.rfind("\n[ext_resource ")
end = s.index("\n", last + 1)
s = s[:end + 1] + "".join('[ext_resource type="Texture2D" path="res://data/ui_shop/s347/%s.png" id="347_%s"]\n' % (n, n)
                          for n in ("rune", "enemy", "legend", "gear")) + s[end + 1:]
for node, ic in (("RuneBtn", "rune"), ("DiffBtn", "enemy")):
    s = sub(s, '[node name="%s" type="Button" parent="Top/HudButtons"]\ncustom_minimum_size = Vector2(0, 36)\nlayout_mode = 2\n' % node,
            '[node name="%s" type="Button" parent="Top/HudButtons"]\ncustom_minimum_size = Vector2(0, 36)\nlayout_mode = 2\nicon = ExtResource("347_%s")\n' % (node, ic), p)
s = sub(s, '[node name="LegendBtn" type="Button" parent="Top/HudButtons"]\ncustom_minimum_size = Vector2(36, 36)\nlayout_mode = 2\ntext = "?"\n',
        '[node name="LegendBtn" type="Button" parent="Top/HudButtons"]\ncustom_minimum_size = Vector2(36, 36)\nlayout_mode = 2\ntext = "?"\nicon = ExtResource("347_legend")\n', p)
GEAR = '''[node name="GearBtn" type="Button" parent="Top"]
layout_mode = 1
anchor_left = 0.75
anchor_right = 0.75
offset_left = 179.99
offset_top = -2.2
offset_right = 209.09
offset_bottom = 26.9
tooltip_text = "เมนู"
focus_mode = 0

[node name="FrameFill" type="Control" parent="Top/GearBtn"]
texture_filter = 4
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
script = ExtResource("2_nine")
texture = ExtResource("26_lkf")
margin_px = 40.0
corner_scale = 0.222222
hover_gain = 1.12

[node name="Frame" type="Control" parent="Top/GearBtn"]
texture_filter = 4
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
script = ExtResource("2_nine")
texture = ExtResource("27_lkb")
margin_px = 40.0
corner_scale = 0.222222
hover_gain = 1.12

[node name="GearShadow" type="TextureRect" parent="Top/GearBtn"]
self_modulate = Color(0, 0.02, 0.06, 0.85)
texture_filter = 4
layout_mode = 0
offset_left = 6.55
offset_top = 7.55
offset_right = 22.55
offset_bottom = 23.55
mouse_filter = 2
texture = ExtResource("347_gear")
expand_mode = 1
stretch_mode = 5

[node name="GearIcon" type="TextureRect" parent="Top/GearBtn"]
texture_filter = 4
layout_mode = 0
offset_left = 6.55
offset_top = 6.55
offset_right = 22.55
offset_bottom = 22.55
mouse_filter = 2
texture = ExtResource("347_gear")
expand_mode = 1
stretch_mode = 5
'''
s = sub(s, '[node name="MenuBtn" type="Button" parent="Top/HudButtons"]\ncustom_minimum_size = Vector2(36, 36)\nlayout_mode = 2\ntext = "⋯"\n', GEAR, p)
wr(p, s)

# 3. prep.gd
p = "scripts/ui/prep.gd"; s = rd(p)
s = sub(s, '\tbtn_menu = _part(lay, "MenuBtn", "Button")', '\tbtn_menu = _part(lay, "GearBtn", "Button") # s347 r4 SAMPLE (owner B1): the gear top-right replaces "⋯"', p)
s = sub(s, '\tbtn_menu.pressed.connect(func() -> void: show_menu(not menu.visible))\n',
        '\tbtn_menu.pressed.connect(func() -> void: app.sysm.toggle()) # s347 r4: the pause menu (sys_menu.gd)\n\tbtn_menu.tooltip_text = TH.ui_text("s347_menu_tip")\n', p)
s = sub(s, '''		bb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color"]:
			bb.add_theme_color_override(k, TH.c("ink"))
''', tabs('''        var gpt := bb.icon != null and bb.icon.resource_path.contains("/s347/") # s347 r4 SAMPLE (r2 port notes): GPT icons keep their own 2 tones
        bb.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if gpt else CanvasItem.TEXTURE_FILTER_NEAREST
        for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color"]:
            bb.add_theme_color_override(k, Color.WHITE if gpt else TH.c("ink"))
        if gpt:
            bb.add_theme_constant_override("icon_max_width", roundi(bb.icon.get_width() / 3.75))
'''), p)
i = s.index("func _build_menu() -> void:\n")
j = s.index("\tadd_child(menu)\n", i) + len("\tadd_child(menu)\n")
s = s[:i] + tabs('''func _build_menu() -> void: # s347 r4 SAMPLE: the "⋯" dropdown is gone — the gear opens the pause menu (scripts/ui/sys_menu.gd, built by app)
    pass
''') + s[j:]
i = s.index("func show_menu(on: bool) -> void:\n")
j = s.index("\nfunc _pick(", i)
s = s[:i] + tabs('''func show_menu(on: bool) -> void: # s347 r4: kept for tests/shots.gd — opens / closes the pause menu
    if app == null or app.get("sysm") == null:
        return
    if on:
        app.sysm.open_pause()
    else:
        app.sysm.close_all()
''') + s[j:]
s = sub(s, '''	if menu != null and menu.visible: # click outside / Esc closes the menu (web)
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
			show_menu(false)
		elif e is InputEventMouseButton and e.pressed and not menu.get_global_rect().has_point(e.global_position) and not btn_menu.get_global_rect().has_point(e.global_position):
			show_menu(false)
''', '\t# s347 r4: Esc, the hotkeys and the pause menu live in sys_menu.gd (its _input runs before this one)\n', p)
wr(p, s)

# 4. app.gd
p = "scripts/ui/app.gd"; s = rd(p)
s = sub(s, 'const Popups := preload("res://scripts/ui/popups.gd")\n',
        'const Popups := preload("res://scripts/ui/popups.gd")\nconst SysMenu := preload("res://scripts/ui/sys_menu.gd") # s347 r4 SAMPLE: pause menu · settings · give up · hotkeys\n', p)
s = sub(s, 'var speed := 4 # battle speed 1/2/4/8/16 · web default 4× · remembered in prefs.json\n',
        'var speed := 4 # battle speed 1/2/4/8/16 · web default 4× · remembered in prefs.json\n' + tabs('''var pref_full := false # s347 r4 SAMPLE settings: fullscreen (prefs.json "full")
var pref_lang := "" # s347 r4 (A1): "th" | "en", used when the game opens (prefs.json "lang")
var pref_calm := false # s347 r4 (B2): reduce flashing / shake — kept and shown, no effect yet (prefs.json "calm")
var sysm: Control # s347 r4: sys_menu.gd
var gave_up := false # s347 r4 (E1): this run ended by giving up → run end title + history "ยอมแพ้"
'''), p)
s = sub(s, '\ttheme = TH.build()\n', '\t_early_lang() # s347 r4 (A1): the saved language, before the first text is read\n\ttheme = TH.build()\n', p)
s = sub(s, '\trotate_box = _rotate_notice()\n\tadd_child(rotate_box)\n',
        '\trotate_box = _rotate_notice()\n\tadd_child(rotate_box)\n' + tabs('''    sysm = SysMenu.new() # s347 r4 SAMPLE: over every screen; it opens on the shop screen only (D1)
    add_child(sysm)
    sysm.setup(self)
    sysm.pick.connect(_on_menu)
'''), p)
s = sub(s, '''			if [1, 2, 4, 8, 16].has(int(sp)):
				speed = int(sp)

func _save_prefs() -> void:
	SV.store_text(prefs_file, JSON.stringify({"name": player_name, "speed": speed}))
''', '''			if [1, 2, 4, 8, 16].has(int(sp)):
				speed = int(sp)
''' + tabs('''        var fl: Variant = d.get("full") # s347 r4 SAMPLE: settings
        pref_full = fl is bool and fl
        var lg: Variant = d.get("lang")
        pref_lang = str(lg) if lg is String and ["th", "en"].has(lg) else ""
        var cl: Variant = d.get("calm")
        pref_calm = cl is bool and cl
    if pref_full and not has_meta("no_boot") and DisplayServer.get_name() != "headless":
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _save_prefs() -> void: # s347 r4: + full · lang · calm
    SV.store_text(prefs_file, JSON.stringify({"name": player_name, "speed": speed, "full": pref_full, "lang": pref_lang, "calm": pref_calm}))

# s347 r4 (A1): the saved language is read once, before any text (screens build their texts once → a change applies at the next start)
func _early_lang() -> void:
    var t: Variant = SV.load_text(prefs_file, 10000)
    var d: Variant = JSON.parse_string(t) if t is String else null
    if d is Dictionary and d.get("lang") is String and ["th", "en"].has(d["lang"]):
        TH.lang = str(d["lang"])
        TH._ui = {}

func set_fullscreen(on: bool) -> void: # s347 r4: settings "หน้าจอ"
    pref_full = on
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
    _save_prefs()
'''), p)
s = sub(s, '''		"credits":
			_open_credits()
''', '''		"credits":
			_open_credits()
''' + tabs('''        "giveup": # s347 r4 SAMPLE (C1 E1)
            give_up()
        "quit": # s347 r4: every action is saved already — save once more and close
            save_run()
            get_tree().quit()

# s347 r4 SAMPLE (owner C1 + E1): give up = the run ends now → run end screen "จบ run · ยอมแพ้" + device history "ยอมแพ้"
# (like a lost run: history entry, save removed; the run journal gets no entry — port question, notes.md r4)
func give_up() -> void:
    if P == null or bool(P.get("over", false)) or screen != "prep":
        return
    popups.close()
    prep.card.visible = false
    prep.sel = null
    P["over"] = true
    gave_up = true
    clear_at = 0.0
    var h := SV.history_entry(P, stats, floorf(Time.get_unix_time_from_system() * 1000.0))
    h["gu"] = true
    SV.store_text(history_file, SV.js_json(SV.push_history(SV.read_history(SV.load_text(history_file)), h)))
    DirAccess.remove_absolute(save_file)
    save_run()
    screen = "runEnd"
    render()
'''), p)
s = sub(s, 'func start_new_run(seed: int) -> void:\n', 'func start_new_run(seed: int) -> void:\n\tgave_up = false # s347 r4\n', p)
s = sub(s, '\tvar c: Control = load(CREDITS).new()\n\tadd_child(c)\n',
        '\tvar c: Control = load(CREDITS).new()\n\tc.name = "Credits" # s347 r4: Esc (sys_menu.gd) finds it\n\tadd_child(c)\n', p)
wr(p, s)

# 5. run_end.gd: give-up title + history row
p = "scripts/ui/run_end.gd"; s = rd(p)
s = sub(s, '\ttitle.add_theme_color_override("font_color", TH.c("ok" if won or all_rounds else "bad"))\n',
        '\ttitle.add_theme_color_override("font_color", TH.c("ok" if won or all_rounds else "bad"))\n' + tabs('''    if bool(app.get("gave_up")): # s347 r4 SAMPLE (owner E1): ended by giving up
        title.text = TH.ui_text("g_end_gaveup")
        title.add_theme_color_override("font_color", TH.c("bad"))
'''), p)
s = sub(s, '"res": TH.ui_text("end_h_won" if bool(hh["won"]) else "end_h_lost"),',
        '"res": TH.ui_text("end_h_gaveup" if bool(hh.get("gu", false)) else "end_h_won" if bool(hh["won"]) else "end_h_lost"), # s347 r4: + gave up', p)
wr(p, s)

# 6. save.gd: history entries may carry "gu" (gave up, bool)
p = "scripts/save.gd"; s = rd(p)
s = sub(s, 'const _H_KEYS := ["at", "won", "wins", "hearts", "rounds", "team", "top", "topDmg", "matches"]',
        'const _H_KEYS := ["at", "won", "wins", "hearts", "rounds", "team", "top", "topDmg", "matches", "gu"] # s347 r4 SAMPLE: + gu (gave up)', p)
s = sub(s, 'if not (sv_int_in(h.get("at"), 0, 1e15) and h.get("won") is bool and ',
        'if not (sv_int_in(h.get("at"), 0, 1e15) and h.get("won") is bool and (not h.has("gu") or h["gu"] is bool) and ', p)
wr(p, s)

# 7. texts
TXT = [  # key, Thai, English
    ("s347_menu_tip", "เมนู", "Menu"), ("s347_pause", "หยุดเกม", "Paused"), ("s347_resume", "เล่นต่อ", "Resume"),
    ("s347_settings", "ตั้งค่า", "Settings"), ("s347_howto", "วิธีเล่น", "How to play"), ("s347_log", "Log การเล่น", "Play log"),
    ("s347_rename", "เปลี่ยนชื่อ", "Rename"), ("s347_credits", "เครดิต", "Credits"), ("s347_giveup", "ยอมแพ้ run นี้", "Give up this run"),
    ("s347_quit", "ออกจากเกม", "Quit game"), ("s347_saved", "บันทึกอัตโนมัติแล้ว · เปิดเกมใหม่เล่นต่อได้", "Auto-saved · continue next time"),
    ("s347_set_screen", "หน้าจอ", "Screen"), ("s347_full", "เต็มจอ", "Fullscreen"), ("s347_window", "หน้าต่าง", "Window"),
    ("s347_set_lang", "ภาษา · Language", "ภาษา · Language"), ("s347_th", "ไทย", "ไทย"), ("s347_en", "English", "English"),
    ("s347_lang_note", "มีผลเมื่อเปิดเกมใหม่", "Applies when the game opens again"),
    ("s347_set_speed", "ความเร็วการต่อสู้ตอนเริ่ม", "Battle speed at start"), ("s347_set_calm", "ลดแสงกะพริบ · จอสั่น", "Reduce flashing · shake"),
    ("s347_off", "ปิด", "Off"), ("s347_on", "เปิด", "On"), ("s347_set_saved", "บันทึกการตั้งค่าอัตโนมัติ", "Settings save automatically"),
    ("s347_back", "กลับ", "Back"), ("s347_gu_title", "ยอมแพ้ run นี้?", "Give up this run?"),
    ("s347_gu_l1", "run จะจบทันที แล้วไปหน้าสรุปผล", "The run ends now and goes to the results"),
    ("s347_gu_l2", "ย้อนกลับไม่ได้", "This can't be undone"), ("s347_gu_yes", "ยอมแพ้", "Give up"), ("s347_gu_no", "ยกเลิก", "Cancel"),
    ("g_end_gaveup", "จบ run · ยอมแพ้", "Run over · gave up"), ("end_h_gaveup", "ยอมแพ้", "Gave up"),
]
import json
for p, col in (("data/ui_th.json", 1), ("data/ui_en.json", 2)):
    s = rd(p)
    assert s.startswith("{\n") and '"s347_pause"' not in s, p
    add = "".join("%s: %s,\n" % (json.dumps(t[0]), json.dumps(t[col], ensure_ascii=False)) for t in TXT)
    s = "{\n" + add + s[2:]
    json.loads(s)
    wr(p, s)
print("r4 patch OK")
