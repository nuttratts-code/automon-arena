# set 418u: the picked item card into the sample game. Run once after q-patch.py and s-patch.py: python u-patch.py <game folder>
# Owner (2 Jan): A1 plate on the top edge, B1 boss cards centred, no pick button · one press takes it (A1), the tribe flag opens
# its list at once (B1), frame in the colour of the rarity (C1). Every changed file is kept as <file>.bak-s418u.
import os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
G = sys.argv[1].rstrip('/\\')

def edit(rel, pairs):
    p = f'{G}/{rel}'
    s = open(p, encoding='utf8', newline='').read()
    assert '\r\n' not in s, rel
    for a, b in pairs:
        assert s.count(a) == 1, (rel, s.count(a), a[:70])
        s = s.replace(a, b)
    if not os.path.exists(p + '.bak-s418u'): shutil.copy2(p, p + '.bak-s418u')
    open(p, 'w', encoding='utf8', newline='').write(s)

def tabs(t): return re.sub(r'^( {4})+', lambda m: '\t' * (len(m.group(0)) // 4), t, flags=re.M)

subprocess.run([sys.executable, HERE + 'u-bake.py', G], check=True)
shutil.copy2(HERE + 'u-item_face.gd.txt', f'{G}/scripts/ui/item_face.gd')

p = f'{G}/scripts/ui/rune_offer.gd'
s = open(p, encoding='utf8', newline='').read()
i, j = s.index('func _card(st: Dictionary'), s.index('func _hint(t: String)')
NEW = tabs('''func _card(st: Dictionary, id: Variant, i: int, cols: int) -> Control: # 418u: the whole card is the button; look = item_face.gd
    var card := PanelContainer.new()
    card.name = "ItemCard%d" % i
    card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    card.custom_minimum_size.x = floorf((minf(600.0, size.x - 24.0) - 28.0 - 6.0 * (cols - 1)) / cols) # 339zv: 186.67 rounded up to 187 → the last card's right line was cut off
    var r: Variant = RR.rn_rec(id)
    if not (r is Dictionary):
        card.add_child(TH.label(str(id), TH.SIZE["body"], "mute"))
        return card
    var k := FACE.K
    var rar := str(r.get("rarity", "common"))
    var face := FACE.new()
    face.setup(rar, FACE.KEYS.keys().map(_rarity_th))
    card.add_child(face)
    var word := TH.label(_rarity_th(rar), TH.SIZE["hint"], RAR_COL.get(rar, "mute"), "body_b")
    _place(word, Control.PRESET_TOP_WIDE, -FACE.PLATE_UP, FACE.PLATE_H - FACE.PLATE_UP)
    face.add_child(word)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 0)
    card.add_child(v)
    var top := Control.new()
    top.custom_minimum_size.y = roundf((FACE.LINE_Y + FACE.BAND_H) * k)
    v.add_child(top)
    var tex := TH.item_tex(str(id), true) # 418q: the picture of the owner, 5 screen px per dot at 1080p (418f)
    var pic: Control = null
    if tex != null:
        pic = ITEM_PIC.new(tex, 38.0 * 5.0 * 854.0 / 1920.0)
        pic.name = "ItemPic"
        pic.set_anchors_preset(Control.PRESET_CENTER_TOP)
        pic.offset_top = 212.0 * k # feet at 202: the picture has two empty rows below them
        pic.offset_bottom = 212.0 * k
        pic.grow_horizontal = Control.GROW_DIRECTION_BOTH
        pic.grow_vertical = Control.GROW_DIRECTION_BEGIN
        top.add_child(pic)
    var nm := TH.label(str(r.get("name", id)), TH.SIZE["body"], "ink", "body_b")
    nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    _place(nm, Control.PRESET_TOP_WIDE, FACE.LINE_Y + 2.0, FACE.LINE_Y + FACE.BAND_H + 2.0) # + 2: the consonants stand in the middle of the band, the font box does not
    nm.offset_left = 6.0
    nm.offset_right = -6.0
    top.add_child(nm)
    var pad := MarginContainer.new()
    for e in [["left", 9], ["right", 9], ["top", 3], ["bottom", 10]]:
        pad.add_theme_constant_override("margin_" + e[0], e[1])
    v.add_child(pad)
    var tv := VBoxContainer.new()
    tv.add_theme_constant_override("separation", 4)
    pad.add_child(tv)
    tv.add_child(_hint(TH.food_text(str(id))))
    var held := RR.rn_held(st, id)
    if held > 0.0:
        tv.add_child(_hint(TH.ui_text("rune_held", {"n": _n(held), "max": _n(r.get("max", 1))})))
        if r.get("eff") == "flag":
            tv.add_child(_hint(TH.ui_text("rune_flag_tribes", {"list": _tribes(RN.rn_flag_tribes(r, held, RR.rn_flag_picks(st, id)))})))
        if held > 1.0 and r.get("eff") == "growth":
            tv.add_child(_hint(TH.ui_text("rune_growth", {"n": _n(held), "a": _n(float(r["stepPct"]) * held), "b": _n(float(r["maxPct"]) * held)})))
    var b := Button.new()
    b.name = "Take"
    b.flat = true # no plate of its own (SKIN.buttons skips flat ones)
    for st_ in SKIN.BTN_STATES:
        b.add_theme_stylebox_override(st_, StyleBoxEmpty.new())
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    var look := func() -> void: # same gains as the popup buttons; the texts stay as they are
        var g := 0.9 if b.is_pressed() else 1.12 if b.is_hovered() or b.has_focus(true) else 1.0
        face.self_modulate = Color(g, g, g)
        if pic != null:
            pic.modulate = Color(g, g, g)
    b.draw.connect(look) # a button redraws after every change of its state
    _guarded(b, func() -> void:
        if r.get("eff") == "flag":
            flag_pick = i
            take.emit(-1, null) # app re-renders → tribe picker
        else:
            take.emit(i, null))
    card.add_child(b)
    return card

# a centred label between two heights of the card (px of the mock)
static func _place(l: Label, preset: Control.LayoutPreset, y0: float, y1: float) -> void:
    l.set_anchors_preset(preset)
    l.offset_top = y0 * FACE.K
    l.offset_bottom = y1 * FACE.K
    l.grow_vertical = Control.GROW_DIRECTION_BOTH
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

# 418u (owner A1): one press takes the item for good → a press that starts in the first 0.3 s of a page does nothing
# (the last click of the fight, or the second click of a double click that lands on the tribe list)
func _guarded(b: Button, fn: Callable) -> void:
    b.button_down.connect(func() -> void: b.set_meta("early", Time.get_ticks_msec() - _page_at < GUARD_MS))
    b.pressed.connect(func() -> void:
        if not b.get_meta("early", false):
            fn.call())

''')
s2 = s[:i] + NEW + s[j:]
if not os.path.exists(p + '.bak-s418u'): shutil.copy2(p, p + '.bak-s418u')
open(p, 'w', encoding='utf8', newline='').write(s2)
edit('scripts/ui/rune_offer.gd', [
    ('const ITEM_PIC := preload("res://scripts/ui/item_pic.gd")\n', 'const ITEM_PIC := preload("res://scripts/ui/item_pic.gd")\nconst FACE := preload("res://scripts/ui/item_face.gd")\nconst GUARD_MS := 300\n'),
    ('var _panel: PanelContainer\n', 'var _page := "" # what the window shows now: a new page starts the 0.3 s of _guarded()\nvar _page_at := 0\nvar _panel: PanelContainer\n'),
    ('\t\tvisible = false\n\t\tflag_pick = null\n', '\t\tvisible = false\n\t\tflag_pick = null\n\t\t_page = ""\n'),
    ('\t\tgrid.columns = clampi(int((minf(600.0, size.x - 24.0) - 28.0) / 156.0), 1, 3)\n',
     '\t\tvar fit := clampi(int((minf(600.0, size.x - 24.0) - 28.0) / 156.0), 1, 3)\n\t\tgrid.columns = clampi(ids.size(), 1, fit)\n'
     '\t\tif ids.size() < fit: # 418u (owner B1): the two cards of a boss win stand in the middle, as wide as in a row of three\n\t\t\tgrid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER\n'),
    ('\t\tgrid.add_theme_constant_override("v_separation", 6)\n\t\tfor i in ids.size():\n\t\t\tgrid.add_child(_card(st, ids[i], i, grid.columns))\n',
     '\t\tgrid.add_theme_constant_override("v_separation", 16) # the word plate stands 9 over the card\n\t\tfor i in ids.size():\n\t\t\tgrid.add_child(_card(st, ids[i], i, fit))\n'),
    ('\tSKIN.buttons(_body)\n\tvisible = true\n',
     '\tSKIN.buttons(_body)\n\tvar page := str([kind, ids, flag_pick])\n\tif page != _page:\n\t\t_page = page\n\t\t_page_at = Time.get_ticks_msec()\n\tvisible = true\n'),
    ('\t\tb.pressed.connect(func() -> void:\n\t\t\tflag_pick = null\n\t\t\ttake.emit(i, t))\n', '\t\t_guarded(b, func() -> void:\n\t\t\tflag_pick = null\n\t\t\ttake.emit(i, t))\n'),
])
edit('scripts/ui/theme.gd', [
    ('\treturn str(texts()["foods"].get(id, labels().get("runeDesc", {}).get(id, "")))\n',
     '\treturn str(texts()["foods"].get(id, labels().get("runeDesc", {}).get(id, ""))).replace("คูลดาวน์", "คูล\\u2060ดา\\u2060วน์") # 418u: U+2060 = no line break inside the word\n'),
])
edit('data/ui_th.json', [('"offer_pick": "เลือก",\n', ''), ('"offer_pick_flag": "เลือก แล้วเลือกเผ่า",\n', '')])
edit('data/ui_en.json', [('"offer_pick": "Pick this",\n', ''), ('"offer_pick_flag": "Pick, then choose a tribe",\n', '')])
print('patched')
