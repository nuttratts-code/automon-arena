# set 339zzh: name / continue pages take the mouse again, straight corner lines, no hover error, copy answers on the continue page
import io
U = 'D:/GitHub/automon-scratch/s339zzf/g/scripts/ui/'
def sub(f, old, new):
    s = io.open(U + f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    assert s.count(old) == 1, (f, s.count(old), old[:60])
    s = s.replace(old, new)
    io.open(U + f, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
for f in ('resume.gd', 'name_screen.gd'):
    sub(f, '''	back.mouse_filter = Control.MOUSE_FILTER_STOP
	back.show_behind_parent = true
	SKIN.fade(back)
''', '''	back.mouse_filter = Control.MOUSE_FILTER_IGNORE # 339zzh: a top_level node gets the mouse before its parent's children = it covered every button; the page itself stops the mouse
	back.show_behind_parent = true
	SKIN.fade(back).mouse_filter = Control.MOUSE_FILTER_IGNORE
''')
sub('plate_bake.gd', 'static var _cache := {}\n', '''# the Fight plate: its cut corner (outer edge 67 × 91 px, inner line to 85 × 101) must fit in the corner cell, or the stretched middle bends the lines (339zzh; was 70)
const FIGHT_M := 104
const FIGHT_CS := 13.9 / 70.0
static var _cache := {}
''')
sub('pop_skin.gd', 'PB.skin(f, ["fight_btn"], 70, 13.9 / 70.0)', 'PB.skin(f, ["fight_btn"], PB.FIGHT_M, PB.FIGHT_CS)')
sub('pop_skin.gd', '''	b.mouse_entered.connect(func() -> void: f.modulate = Color(1.12, 1.12, 1.12))
	b.mouse_exited.connect(func() -> void: f.modulate = Color(1, 1, 1))
''', '''	if not b.has_meta("main_hover"): # 339zzh: once per button; the frame is looked up, a re-render replaces it
		b.set_meta("main_hover", true)
		b.mouse_entered.connect(func() -> void: _glow(b, 1.12))
		b.mouse_exited.connect(func() -> void: _glow(b, 1.0))

static func _glow(b: Button, k: float) -> void:
	var f := b.get_node_or_null("MainFrame") as Control
	if f != null:
		f.modulate = Color(k, k, k)
''')
sub('battle.gd', 'fight_btn corner 70 px → 26 px @1600 = 13.9 UI)', 'fight_btn 70 px → 26 px @1600 = 13.9 UI)')
sub('battle.gd', 'PB.button(["fight_btn"], "", 15, TH.font("display_b"), R8_INK, 70, 13.9 / 70.0)', 'PB.button(["fight_btn"], "", 15, TH.font("display_b"), R8_INK, PB.FIGHT_M, PB.FIGHT_CS)')
sub('app.gd', '''		run_end.say_code(t, err)
	elif err:
''', '''		run_end.say_code(t, err)
	elif screen == "resume": # 339zzh: the shop's message plate is hidden here
		resume_scr.say(t, err)
	elif err:
''')
print('p7 ok')
