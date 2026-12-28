# set 415g: puts the fight log K3 + nfmt into a sample. usage: python -I k3_build.py <game root>   (fight_log.gd beside this file is copied too)
import os, shutil, sys
G = sys.argv[1] + '/scripts/ui/'; HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
def edit(f, pairs):
    s = open(G + f, encoding='utf-8', newline='').read()
    for a, b in pairs:
        assert s.count(a) == 1, (f, a, s.count(a)); s = s.replace(a, b)
    return f, s
out = [edit('battle_view.gd', [
    ('\t\told["n"].text = fmt(old["sum"])', '\t\told["n"].text = nfmt(old["sum"])'),
    ('nums.pop("battle", id, fmt(amount), why,', 'nums.pop("battle", id, nfmt(amount), why,'),
    ('\t\tsteps.append(fmt(sum))', '\t\tsteps.append(nfmt(sum))'),
    ('static func fmt(x: float) -> String:', '''# 415e (owner D1): a fight number is written in full up to 9999, from 10000 on 15K / 1.2M / 90M (px_num has 0-9 K M . and ×)
static func nfmt(x: float) -> String:
	if x < 10000.0: return fmt(x)
	if x < 1000000.0: return "%dK" % int(x / 1000.0)
	if x < 10000000.0: return ("%.1fM" % (floorf(x / 100000.0) / 10.0)).replace(".0M", "M")
	return "%dM" % int(x / 1000000.0)

static func fmt(x: float) -> String:'''),
    ('var nums: Control = null\n', 'var nums: Control = null\nvar flog: Control = null # set 415g: fight_log.gd (made by battle.gd)\n'),
    ('\tver += 1\n\tif e["k"] in ["armor"', '\tver += 1\n\tif flog != null and not fast: # set 415g\n\t\tif e["k"] == "dmg": flog.hit(e)\n\t\telif e["k"] == "down": flog.fall(e)\n\tif e["k"] in ["armor"'),
    ('\t\tapply(events[idx])\n\t\tidx += 1\n\ttime_changed.emit(minf(', '\t\tapply(events[idx])\n\t\tidx += 1\n\tif flog != null: flog.flush() # set 415g: one attack = one row\n\ttime_changed.emit(minf('),
    ('func skip() -> void:\n', 'func skip() -> void:\n\tif flog != null:\n\t\tflog.clear()\n'),
]), edit('battle.gd', [
    ('\tlive = Live.new()\n', '\tflog = load("res://scripts/ui/fight_log.gd").new() # set 415g (owner K3): who hits whom, under the panels and the result card\n\tflog.view = view\n\tview.flog = flog\n\tadd_child(flog)\n\tflog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)\n\tlive = Live.new()\n'),
    ('\t_away = p\n', '\t_away = p\n\tflog.modulate.a = 1.0 - p\n'),
    ('var slot_foods := {}', 'var flog: Control = null # set 415g: the fight log\nvar slot_foods := {}'),
    ('\tview.load_result(res, charmap)\n', '\tflog.clear()\n\tview.load_result(res, charmap)\n\tflog.prepare()\n'),
])]
for f, s in out: open(G + f, 'w', encoding='utf-8', newline='').write(s)
shutil.copy(HERE + 'fight_log.gd', G + 'fight_log.gd'); print('ok', G)
