# set 321 (set 307 cont.): bench = GPT painted socket A + tray B as 9-slices (owner pick), plus smaller + dimmer (D1).
# usage: python s321bench-patch.py <g286>   (after s321coin; backup r43.gd.s321bench; S321BENCH=0 = r47 code-drawn bench)
import shutil, sys
from PIL import Image
g = sys.argv[1]; here = __file__.rsplit('/', 1)[0] if '/' in __file__ else '.'
s = Image.open(f'{here}/S321-socket-a.png').convert('RGBA'); s.resize((300, round(300 * s.size[1] / s.size[0])), Image.LANCZOS).save(f'{g}/ui_r48/bench_socket.png')
t = Image.open(f'{here}/S321-tray-b.png').convert('RGBA'); t.resize((1924, round(1924 * t.size[1] / t.size[0])), Image.LANCZOS).save(f'{g}/ui_r48/bench_tray.png')
p = f'{g}/scripts/ui/r43.gd'; src = open(p, encoding='utf-8').read(); shutil.copy(p, p + '.s321bench')
def rep(old, new):
    global src
    assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
rep('''		shadow(ci, _cut, tr, K, 0.75)
		_grad(ci, _cut(tr, K), Color(Color("#242824"), 0.70), Color(Color("#151A19"), 0.70), tr)   # r47 GPT tray
		_ring(ci, _cut(tr.grow(-1.0), K), Color("#665C45"), 2.0)
		ci.draw_line(tr.position + Vector2(K, 1.5), Vector2(tr.end.x - 2, tr.position.y + 1.5), Color("#A1926E"), 1.0)
''', '''		if _b321(): _nine(ci, _tex("bench_tray"), tr, 64.0, 0.139, Color.WHITE)   # set 321: GPT tray B (grey rim), owner pick
		else:
			shadow(ci, _cut, tr, K, 0.75)
			_grad(ci, _cut(tr, K), Color(Color("#242824"), 0.70), Color(Color("#151A19"), 0.70), tr)   # r47 GPT tray
			_ring(ci, _cut(tr.grow(-1.0), K), Color("#665C45"), 2.0)
			ci.draw_line(tr.position + Vector2(K, 1.5), Vector2(tr.end.x - 2, tr.position.y + 1.5), Color("#A1926E"), 1.0)
''')
rep('''	var p := _cut(r, 6.0)
	_grad(ci, p, Color("#253034"), Color("#171F21"), r)   # r47 GPT
	_ring(ci, _cut(r.grow(1.0), 6.4), Color(Color(RIM), 0.9), 1.5)
	if line == null or not filled: _bevel(ci, _cut(r.grow(-0.5), 5.8), [4, 5, 0, 1], 1.2, 0.75)   # r46: dimmer gold on secondary
	else: _ring(ci, _cut(r.grow(-0.5), 5.8), line, 1.2)
	for i in 3:   # sunk: inner shadow under the top lip
		ci.draw_line(Vector2(r.position.x + 7, r.position.y + 2 + i), Vector2(r.end.x - 2, r.position.y + 2 + i), Color(0, 0, 0, 0.28 - i * 0.08), 1.0)
	if not filled:
		var c := r.get_center()
		var s := roundf(minf(r.size.x, r.size.y) * 0.13)
		var pc := Color("#9B9788")
		ci.draw_rect(Rect2(c.x - s, c.y - 1, s * 2, 2), pc)
		ci.draw_rect(Rect2(c.x - 1, c.y - s, 2, s * 2), pc)
''', '''	if _b321():   # set 321: GPT socket A (double gold trim, TL + BR cut), owner pick; state colour (lock / merge ...) = ring over it
		_nine(ci, _tex("bench_socket"), r, 34.0, 0.24, Color.WHITE)
		if line != null and filled: _ring(ci, _cut(r.grow(-1.0), 7.0), line, 1.4)
		if not filled:   # D1: smaller + dimmer plus (target)
			var c2 := r.get_center()
			var s2 := minf(r.size.x, r.size.y) * 0.09
			ci.draw_rect(Rect2(c2.x - s2, c2.y - 0.7, s2 * 2, 1.4), Color("#8E8C80"))
			ci.draw_rect(Rect2(c2.x - 0.7, c2.y - s2, 1.4, s2 * 2), Color("#8E8C80"))
		return
	var p := _cut(r, 6.0)
	_grad(ci, p, Color("#253034"), Color("#171F21"), r)   # r47 GPT
	_ring(ci, _cut(r.grow(1.0), 6.4), Color(Color(RIM), 0.9), 1.5)
	if line == null or not filled: _bevel(ci, _cut(r.grow(-0.5), 5.8), [4, 5, 0, 1], 1.2, 0.75)   # r46: dimmer gold on secondary
	else: _ring(ci, _cut(r.grow(-0.5), 5.8), line, 1.2)
	for i in 3:   # sunk: inner shadow under the top lip
		ci.draw_line(Vector2(r.position.x + 7, r.position.y + 2 + i), Vector2(r.end.x - 2, r.position.y + 2 + i), Color(0, 0, 0, 0.28 - i * 0.08), 1.0)
	if not filled:
		var c := r.get_center()
		var s := roundf(minf(r.size.x, r.size.y) * 0.13)
		var pc := Color("#9B9788")
		ci.draw_rect(Rect2(c.x - s, c.y - 1, s * 2, 2), pc)
		ci.draw_rect(Rect2(c.x - 1, c.y - s, 2, s * 2), pc)
''')
rep('static func slot(ci: Control, filled: bool, shop: bool, line: Variant) -> void:\n',
    'static func _b321() -> bool: return OS.get_environment("S321BENCH") != "0"   # set 321 bench pieces on (default)\n\nstatic func slot(ci: Control, filled: bool, shop: bool, line: Variant) -> void:\n')
open(p, 'w', encoding='utf-8', newline='\n').write(src); print('ok')
