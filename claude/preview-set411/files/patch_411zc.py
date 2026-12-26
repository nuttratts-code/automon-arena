# set 411zc: builds S1 (beams, honeycomb shield) + the blade of light into the sample. Reads bak-411zb + g/out/fx_zb.gd, writes g/scripts. Run again = same result.
import re, io
B = 'bak-411zb/'; G = 'g/scripts/ui/'
rd = lambda p: io.open(p, encoding='utf-8', newline='').read()
def wr(p, s): io.open(p, 'w', encoding='utf-8', newline='').write(s)
def sub(s, a, b, n=1):
    assert s.count(a) == n, (s.count(a), a[:80])
    return s.replace(a, b)

# ---- the shader: copied from the still, only the looks the owner picked
z = rd('g/out/fx_zb.gd').replace('\r\n', '\n')
sh = z[z.index('const SH_B := """') + len('const SH_B := """'):]
sh = sh[:sh.index('"""')]
def cut(s, a, b): # drop from marker a up to marker b
    i = s.index(a); return s[:i] + s[s.index(b, i):]
sh = cut(sh, '} else if (kind == 2)', '} else if (kind == 3)')
sh = cut(sh, '} else if (kind == 4)', '} else if (kind == 6)')
sh = sub(sh, 'uniform float front = 0.0;', 'uniform float front = 0.0;\nuniform float fade = 1.0;   // 1 = full, 0 = given way to a newer one\nuniform float turn = 0.0;   // blade: how it lies\nuniform float flip = 1.0;   // blade: -1 = goes upwards')
sh = sub(sh, '\t\tvec2 s = p; s.x *= way; float c0', '\t\tp *= 1.25; p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; // room for a turned blade\n\t\tvec2 s = p; s.x *= way; float c0')
sh = sub(sh, 'float g = exp(-r * r * 16.0);', 'float g = exp(-r * r * 16.0) * front; // the soft light only with the first blade (no strobe)')
sh = sub(sh, 'ALBEDO = c; ALPHA = clamp(a, 0.0, 1.0);', 'ALBEDO = c * fade; ALPHA = clamp(a, 0.0, 1.0) * fade;')
wr(G + 'afx_buf.gd', rd('afx_buf.src.gd').replace('\r\n', '\n').replace('@@SHADER@@', sh))

# ---- plain hit: only the drawing of one slash changes
h = rd(B + 'afx_hit.gd'); crlf = '\r\n' in h; h = h.replace('\r\n', '\n')
i = h.index('static func _slash(')
h = h[:i] + rd('slash.src.gd').replace('\r\n', '\n')
h = sub(h, 'a white slash with a black edge goes through the body,', 'a blade of light with a torn tail goes through the body (411zc; before: white with a black edge),')
h = re.sub(r'const EDGE := .*\n', "const BLADE := 2.5    # width of the blade's picture, in body sizes\n", h)
h = re.sub(r'const WHITE := .*\nconst BLACK := .*\n', 'const BUF := preload("res://scripts/ui/afx_buf.gd")\n', h)
h = sub(h, 'const TURN := [0.0, 0.0, -0.45, 0.40, -0.20]', 'const TURN := [0.0, 0.0, -0.20, 0.35, -0.10]')
wr(G + 'afx_hit.gd', h.replace('\n', '\r\n') if crlf else h)

# ---- attack_fx.gd: a list more
a = rd(B + 'attack_fx.gd'); crlf = '\r\n' in a; a = a.replace('\r\n', '\n')
a = sub(a, 'const HIT := preload("res://scripts/ui/afx_hit.gd") # 411za\n', 'const HIT := preload("res://scripts/ui/afx_hit.gd") # 411za\nconst BUF := preload("res://scripts/ui/afx_buf.gd") # 411zc\n')
a = sub(a, 'var jerks: Array = [] ', 'var bufs: Array = []        # 411zc: shield, buffs, heal (afx_buf.gd)\nvar cards := {}             # 411zc: quads of afx_buf.gd, used again every picture\nvar jerks: Array = [] ')
a = sub(a, 'SHADOW_CASTING_SETTING_OFF\n\t\tadd_child(m)\n', 'SHADOW_CASTING_SETTING_OFF\n\t\tadd_child(m)\n\tBUF.warm(self) # 411zc: needs _air\n')
a = sub(a, 'func _cut_ticks(', 'func buf(group: String, id: Variant, kind: String) -> void: # 411zc: kind = "shield" or a key of BUF.TAG\n\tBUF.add(self, group, id, kind)\n\nfunc _cut_ticks(')
a = sub(a, '\thits = []\n\tticks = []\n', '\thits = []\n\tticks = []\n\tbufs = []\n')
a = sub(a, 'or not hits.is_empty()):', 'or not hits.is_empty() or not bufs.is_empty()):')
a = sub(a, '\t_draw()\n\t_jerk_draw()\n', '\tBUF.step(self, dt)\n\t_draw()\n\t_jerk_draw()\n')
a = sub(a, 'func _draw() -> void:\n\t_q = {}\n', 'func _draw() -> void:\n\t_q = {}\n\tBUF.begin(self)\n')
a = sub(a, 'TICK.draw(self, f, v, tint)\n', 'TICK.draw(self, f, v, tint)\n\tBUF.draw(self)\n\tBUF.end(self)\n')
wr(G + 'attack_fx.gd', a.replace('\n', '\r\n') if crlf else a)

# ---- numbers of shield / buffs / heal: own colour, own places, the damage numbers keep their four
n = rd(B + 'dmg_num.gd'); crlf = '\r\n' in n; n = n.replace('\r\n', '\n')
n = sub(n, 'const MOST := 4\n', 'const BUF := preload("res://scripts/ui/afx_buf.gd") # 411zc: why = "+" and what it is\nconst MOST := 4\n')
n = sub(n, '\tvar mine := live.filter(func(f): return f["g"] == group and f["id"] == id)\n\tif mine.size() >= MOST:\n\t\t(mine[0]["n"] as Node).queue_free()\n\t\tlive.erase(mine[0])\n\t\tmine.remove_at(0)\n',
 '\tvar mine := live.filter(func(f): return f["g"] == group and f["id"] == id)\n\tvar good := why.begins_with("+") # 411zc: at most MOST of each sort, a buff never pushes a damage number out\n\tvar same := mine.filter(func(f): return str(f["why"]).begins_with("+") == good)\n\tif same.size() >= MOST:\n\t\t(same[0]["n"] as Node).queue_free()\n\t\tlive.erase(same[0])\n\t\tmine.erase(same[0])\n')
n = sub(n, '\tn.color = COLS.get(why, Color(1, 1, 1))\n', '\tn.color = BUF.color(BUF.WHAT.get(why.substr(1), "heal")) if good else COLS.get(why, Color(1, 1, 1))\n')
n = sub(n, 'and why in LOW and float(f["t"]) < 0.04', 'and (why in LOW or why.begins_with("+")) and float(f["t"]) < 0.04')
n = sub(n, '\t\tvar p: Vector2 = stage.on_screen(v["home"] + ', '\t\tvar p: Vector2 = stage.on_screen((BUF.stands(v) if str(f["why"]).begins_with("+") else v["home"]) + ')
wr(G + 'dmg_num.gd', n.replace('\n', '\r\n') if crlf else n)

# ---- the fight's events
v = rd(B + 'battle_view.gd'); crlf = '\r\n' in v; v = v.replace('\r\n', '\n')
v = sub(v, 'func apply(e: Dictionary) -> void:\n\tver += 1\n', '''# set 411zc: shield, buffs, heal = a picture (one per colour) + a number in its colour. Bad states, cooldown, cleanse, steal, reflect: none yet
func _good(e: Dictionary) -> void:
	if fast or speed >= 8.0 or not e.has("to") or float(e.get("amount", 0.0)) <= 0.0:
		return
	var what := str(e.get("what", "")) if e["k"] == "buff" else str(e["k"])
	if not AFX.BUF.WHAT.has(what) or not units.has(int(e["to"])) or units[int(e["to"])]["down"]:
		return
	if afx != null and is_instance_valid(afx): afx.buf("battle", int(e["to"]), AFX.BUF.WHAT[what])
	_num(int(e["to"]), float(e["amount"]), "+" + what)

func apply(e: Dictionary) -> void:
	ver += 1
	if e["k"] in ["armor", "heal", "buff", "atkUp"]: _good(e)
''')
v = sub(v, 'func _num_hit(e: Dictionary) -> void:\n', 'func _num_hit(e: Dictionary) -> void:\n\tif speed >= 8.0: return # 411zc: no number there, and it must not climb on one left from before\n')
wr(G + 'battle_view.gd', v.replace('\n', '\r\n') if crlf else v)

# ---- demo page: key B
import os, shutil
if not os.path.exists('bak-411zb-demo.gd'): shutil.copyfile('g/scripts/fx411_demo.gd', 'bak-411zb-demo.gd')
d = rd('bak-411zb-demo.gd'); crlf = '\r\n' in d; d = d.replace('\r\n', '\n')
d = sub(d, '· 0 ตีหลายที (2 5 100) ·', '· 0 ตีหลายที (2 5 100) · B โล่/ฮีล/บัฟ ·')
d = sub(d, 'func tick(k: String) -> void:', '''const GOOD := ["armor", "heal", "atkUp", "burnHitUp", "shockHitUp", "multiUp"]
var g_n := 0
func good() -> void: # 411zc: shield, heal, buffs in turn on the own team (sample values)
	if fx == null: return
	var who: Array = uid.values()
	var to: Variant = who[g_n % who.size()]
	var what: String = GOOD[g_n % GOOD.size()]
	g_n += 1
	auto = 0.0
	fx.buf("battle", to, AFX.BUF.WHAT[what])
	if num_on: app.battle.view._num(to, 8.0, "+" + what)

func tick(k: String) -> void:''')
d = sub(d, '\t\tKEY_5: if fx', '\t\tKEY_B: good()\n\t\tKEY_5: if fx')
wr('g/scripts/fx411_demo.gd', d.replace('\n', '\r\n') if crlf else d)
print('OK')
