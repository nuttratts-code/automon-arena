# set 407t (round 24, owner A1 B1 C2 D1): the fight panel opens on the states, the skill is on page 2.
#   python -I p21.py <game root>   (after p20)
# Page 1 = HP + cooldown bars, burn / shock / buffs ("no effects" when there are none) · page 2 = star tabs + skill.
# Corner button = the arrow alone on both pages · food button on both pages. The shop's panel has no pages: unchanged.
# Patched from its *.bak-s407t copy (made on the first run). Undo = put that copy back.
import os, shutil, sys

p = os.path.join(sys.argv[1], "scripts/ui/detail_panel.gd")
bak = p + ".bak-s407t"
if not os.path.exists(bak): shutil.copy2(p, bak)
t = open(bak, "rb").read().decode("utf-8")
assert "\r\n" not in t

EDITS = [
    ("var _page := 1               # fight: 1 = HP, cooldown, skill · 2 = star tabs, states\n",
     "var _page := 1               # fight (set 407t): 1 = HP, cooldown, states · 2 = star tabs, skill\n"
     "var _none: Label = null      # \"no effects\" on page 1\n"),
    ('	if fight and _page == 2 and _vl == int(_ctx["level"]) and not (_nums().is_empty() and _effs().is_empty()): return "states"\n',
     '	if fight and _page == 1: return "states"\n'),
    ('	elif _page == 1: w = _u(88.0 if _effs().is_empty() else 112.0)\n', ''),
    ('	for k in ["food", "page"]:\n		var h := Control.new()\n',
     '	_none = _lb(TH.ui_text("g_b_none"), 9, Color(MUTE, 0.45))   # stands and looks like "no skill"\n'
     '	_none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER\n'
     '	_none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER\n'
     '	_none.size = Vector2(_g["IW"], float(_g["sk_bot"]) - float(_g["sk_top"]))\n'
     '	_at(_up, _none, 8, _g["sk_top"])\n'
     '	for k in ["food", "page"]:\n		var h := Control.new()\n'),
    ('	_hits["food"].visible = not _foods.is_empty() and m != "states"\n',
     '	_hits["food"].visible = not _foods.is_empty()\n'),
    ('	elif lg: _long_rows()\n	_ov.queue_redraw()\n',
     '	elif lg: _long_rows()\n	_none.visible = m == "states" and _rowsd.is_empty()\n	_ov.queue_redraw()\n'),
    # set 407u (owner): 30 instead of 32 px a line when the food button stands below, so 6 lines end 12 px above it
    ('			y = _u(23.0)\n			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += _u(32.0)',
     '			y = _u(23.0)\n			var step := _u(32.0 if _foods.is_empty() else 30.0)   # set 407u: clear of the food button\n'
     '			for e in _effs(): _rowsd.append({"y": y, "eff": e}); y += step'),
    ('			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += _u(32.0)\n',
     '			for q in _nums(): _rowsd.append({"y": y, "num": q}); y += step\n'),
    ('			_total = y - _u(22.0)\n', '			_total = y - step + _u(10.0)\n'),
]
for old, new in EDITS:
    assert t.count(old) == 1, (t.count(old), old[:90])
    t = t.replace(old, new)

# the corner button: arrow alone, forward on page 1, back on page 2
a = t.index("		if _page == 2:\n			_arrow(")
end = "		_arrow(Rect2(r.end.x - _u(21.0), cy - _u(7.0), _u(9.0), _u(14.0)), true)\n"
b = t.index(end, a) + len(end)
t = t[:a] + "		_arrow(Rect2(r.position.x + _u(12.0), cy - _u(7.0), _u(9.0), _u(14.0)), _page == 1)\n" + t[b:]

open(p, "wb").write(t.encode("utf-8"))
print("ok", p)
